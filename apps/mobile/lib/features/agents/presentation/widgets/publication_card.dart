import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/formatters.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../domain/entities/agent.dart';
import '../../domain/entities/publication.dart';
import '../agent_messages.dart';
import '../controllers/agent_detail_controller.dart';
import '../publication_messages.dart';
import 'currency_picker.dart';

/// Tarjeta "Publicación" del detalle (spec 004, CA-13 a CA-17, CA-19).
///
/// Los requisitos y los avisos los calcula el servidor; aquí solo se muestran,
/// con un acceso directo para resolver cada uno cuando lo hay.
class PublicationCard extends ConsumerStatefulWidget {
  const PublicationCard({
    required this.agent,
    required this.onShowSources,
    super.key,
  });

  final AgentDetail agent;

  /// Desplaza el detalle hasta las fuentes.
  final VoidCallback onShowSources;

  @override
  ConsumerState<PublicationCard> createState() => _PublicationCardState();
}

class _PublicationCardState extends ConsumerState<PublicationCard> {
  bool _busy = false;

  AgentDetail get _agent => widget.agent;

  /// Spec 011 (RN-11.7)
  void _openCatalog() => context.push(AppRoutes.agentCatalog(_agent.id));

  AgentDetailController get _controller =>
      ref.read(agentDetailProvider(_agent.id).notifier);

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _run(Future<void> Function() action, {String? done}) async {
    setState(() => _busy = true);
    try {
      await action();
      if (done != null && mounted) _showMessage(done);
    } on Failure catch (failure) {
      if (!mounted) return;
      _showMessage(agentFailureMessage(failure));
      // CA-14: algo cambió desde otro dispositivo; se muestran los requisitos reales.
      if (failure case RejectedFailure(code: 'AGENT_NOT_PUBLISHABLE')) {
        await _controller.reload().catchError((_) {});
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _publish() async {
    final confirmed = await showConfirmDialog(
      context,
      title: '¿Publicar "${_agent.name}"?',
      message: publishMessage(_agent.name),
      confirmLabel: 'Publicar',
    );
    if (confirmed && mounted) {
      await _run(_controller.publish, done: 'Agente publicado');
    }
  }

  Future<void> _unpublish() async {
    final confirmed = await showConfirmDialog(
      context,
      title: '¿Despublicar "${_agent.name}"?',
      message: unpublishMessage(_agent.name),
      confirmLabel: 'Despublicar',
    );
    if (confirmed && mounted) {
      await _run(_controller.unpublish, done: 'Agente despublicado');
    }
  }

  Future<void> _pickCurrency() async {
    final code = await showCurrencyPicker(
      context,
      current: _agent.analysis.currency,
    );
    if (code != null && mounted) {
      await _run(() => _controller.setCurrency(code));
    }
  }

  Future<void> _retryAnalysis() => _run(_controller.retryAnalysis);

  /// CA-13: el acceso directo de cada motivo, si lo hay.
  _Shortcut? _shortcutFor(RequirementReason? reason) => switch (reason) {
    RequirementReason.descriptionMissing => _Shortcut(
      'Agregar descripción',
      () => context.push(AppRoutes.agentEdit(_agent.id)),
    ),
    RequirementReason.noReadySources || RequirementReason.analysisMissing =>
      _Shortcut('Ver fuentes', widget.onShowSources),
    RequirementReason.analysisFailed => _Shortcut(
      'Reintentar análisis',
      _retryAnalysis,
    ),
    RequirementReason.currencyMissing => _Shortcut(
      'Elegir moneda',
      _pickCurrency,
    ),
    RequirementReason.processing || RequirementReason.unknown || null => null,
  };

  _Shortcut? _attentionShortcut(AttentionReason reason) => switch (reason) {
    AttentionReason.analysisFailed => _Shortcut(
      'Reintentar análisis',
      _retryAnalysis,
    ),
    AttentionReason.noReadySources => _Shortcut(
      'Ver fuentes',
      widget.onShowSources,
    ),
    AttentionReason.currencyMissing => _Shortcut(
      'Elegir moneda',
      _pickCurrency,
    ),
    AttentionReason.catalogReview || AttentionReason.noProductsOffered =>
      _Shortcut('Ver catálogo', _openCatalog),
    AttentionReason.unknown => null,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final publication = _agent.publication;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Publicación', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (_agent.isPublished)
            ..._published(theme, publication)
          else
            ..._draft(theme, publication),
        ],
      ),
    );
  }

  List<Widget> _published(ThemeData theme, Publication publication) => [
    Text(
      publication.publishedAt == null
          ? 'Los consumidores pueden encontrarlo y conversar con él.'
          : 'Publicado el ${formatDate(publication.publishedAt!.toLocal())}. '
                'Los consumidores pueden encontrarlo y conversar con él.',
      style: theme.textTheme.bodyMedium,
    ),
    if (_agent.needsAttention) ...[
      const SizedBox(height: 12),
      _AttentionBox(
        reasons: _agent.attention,
        shortcutFor: _attentionShortcut,
        enabled: !_busy,
      ),
    ],
    const SizedBox(height: 12),
    Align(
      alignment: Alignment.centerLeft,
      child: OutlinedButton.icon(
        onPressed: _busy ? null : _unpublish,
        icon: const Icon(Icons.public_off_outlined),
        label: const Text('Despublicar'),
      ),
    ),
  ];

  List<Widget> _draft(ThemeData theme, Publication publication) => [
    Text(
      'Borrador: los consumidores todavía no lo ven. Para publicarlo necesitas:',
      style: theme.textTheme.bodyMedium,
    ),
    const SizedBox(height: 8),
    for (final requirement in publication.requirements)
      _RequirementRow(
        requirement: requirement,
        shortcut: requirement.met ? null : _shortcutFor(requirement.reason),
        enabled: !_busy,
      ),
    if (publication.failedSources > 0)
      _WarningRow(failedSourcesWarning(publication.failedSources)),
    if (publication.pendingMcpServers > 0)
      _WarningRow(pendingMcpWarning(publication.pendingMcpServers)),
    if (publication.catalogReview > 0)
      _WarningRow(catalogReviewWarning(publication.catalogReview)),
    const SizedBox(height: 12),
    Align(
      alignment: Alignment.centerLeft,
      child: FilledButton.icon(
        // CA-14: deshabilitado mientras falte algo.
        onPressed: publication.canPublish && !_busy ? _publish : null,
        icon: _busy
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.public),
        label: const Text('Publicar'),
      ),
    ),
  ];
}

class _Shortcut {
  const _Shortcut(this.label, this.onPressed);

  final String label;
  final VoidCallback onPressed;
}

class _RequirementRow extends StatelessWidget {
  const _RequirementRow({
    required this.requirement,
    required this.shortcut,
    required this.enabled,
  });

  final PublicationRequirement requirement;
  final _Shortcut? shortcut;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final met = requirement.met;
    final reason = requirement.reason;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            met ? Icons.check_circle : Icons.radio_button_unchecked,
            color: met ? colors.primary : colors.error,
            semanticLabel: met ? 'Cumplido' : 'Pendiente',
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  requirementLabel(requirement.key),
                  style: theme.textTheme.bodyLarge,
                ),
                if (!met && reason != null)
                  Text(
                    requirementReasonMessage(reason),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                if (shortcut case final shortcut?)
                  TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: enabled ? shortcut.onPressed : null,
                    child: Text(shortcut.label),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WarningRow extends StatelessWidget {
  const _WarningRow(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(child: Text(message, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}

/// CA-19
class _AttentionBox extends StatelessWidget {
  const _AttentionBox({
    required this.reasons,
    required this.shortcutFor,
    required this.enabled,
  });

  final List<AttentionReason> reasons;
  final _Shortcut? Function(AttentionReason) shortcutFor;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: colors.onErrorContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Necesita atención',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colors.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
            for (final reason in reasons) ...[
              const SizedBox(height: 8),
              Text(
                attentionMessage(reason),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onErrorContainer,
                ),
              ),
              if (shortcutFor(reason) case final shortcut?)
                TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    foregroundColor: colors.onErrorContainer,
                  ),
                  onPressed: enabled ? shortcut.onPressed : null,
                  child: Text(shortcut.label),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
