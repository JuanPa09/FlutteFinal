import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/formatters.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/message_banner.dart';
import '../../domain/entities/agent.dart';
import '../../domain/entities/agent_analysis.dart';
import '../../domain/entities/catalog.dart';
import '../agent_messages.dart';
import '../catalog_messages.dart';
import '../controllers/agent_detail_controller.dart';
import '../ingestion_messages.dart';
import 'currency_picker.dart';

/// "Lo que aprendió el agente" (spec 003: CA-9 a CA-19, CA-21).
class KnowledgeSection extends ConsumerWidget {
  const KnowledgeSection({required this.agent, super.key});

  final AgentDetail agent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysis = agent.analysis;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Lo que aprendió el agente',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              if (analysis.updating) const _UpdatingChip(), // CA-16
            ],
          ),
          const SizedBox(height: 12),
          ..._content(context, ref, analysis),
        ],
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    WidgetRef ref,
    AgentAnalysis analysis,
  ) {
    final failed = analysis.status == AnalysisStatus.failed;
    final failureBanner = [
      MessageBanner(message: analysisFailureMessage(analysis.failureCode)),
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: () =>
              _run(context, () => _controller(ref).retryAnalysis()),
          icon: const Icon(Icons.refresh),
          label: const Text('Reintentar análisis'),
        ),
      ),
      const SizedBox(height: 16),
    ];

    if (!analysis.hasResult) {
      if (failed) return failureBanner; // CA-19
      if (analysis.isInProgress) {
        return const [_Waiting(text: 'Analizando la documentación…')];
      }
      if (agent.sources.any((s) => s.isInProgress)) {
        return const [_Waiting(text: 'Leyendo tus fuentes…')];
      }
      return const [
        _Hint(text: 'Agrega al menos una fuente que se pueda leer'),
      ]; // CA-18
    }

    return [
      if (failed) ...failureBanner,
      Text(analysis.summary!, style: Theme.of(context).textTheme.bodyLarge),
      if (analysis.analyzedAt case final at?) ...[
        const SizedBox(height: 4),
        Text(
          'Analizado ${formatRelativeDate(at)}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
      const SizedBox(height: 16),
      _TypeCard(
        analysis: analysis,
        onChoose: (choice) =>
            _run(context, () => _controller(ref).setType(choice)),
      ),
      if (analysis.effectiveType == AgentType.sales) ...[
        const SizedBox(height: 12),
        _CurrencyCard(
          analysis: analysis,
          onPick: () async {
            final code = await showCurrencyPicker(
              context,
              current: analysis.currency,
            );
            if (code != null && context.mounted) {
              await _run(context, () => _controller(ref).setCurrency(code));
            }
          },
        ),
      ],
      if (analysis.productCount > 0) ...[
        const SizedBox(height: 12),
        _CatalogPreview(agentId: agent.id, analysis: analysis),
      ],
      if (analysis.mcpServers.isNotEmpty) ...[
        const SizedBox(height: 12),
        _McpServers(servers: analysis.mcpServers),
      ],
    ];
  }

  AgentDetailController _controller(WidgetRef ref) =>
      ref.read(agentDetailProvider(agent.id).notifier);

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } on Failure catch (failure) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(agentFailureMessage(failure))));
      }
    }
  }
}

class _UpdatingChip extends StatelessWidget {
  const _UpdatingChip();

  @override
  Widget build(BuildContext context) {
    return const Chip(
      avatar: SizedBox.square(
        dimension: 12,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      label: Text('Actualizando…'),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ],
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}

/// CA-10, CA-12, CA-13
class _TypeCard extends StatelessWidget {
  const _TypeCard({required this.analysis, required this.onChoose});

  final AgentAnalysis analysis;
  final ValueChanged<AgentTypeChoice> onChoose;

  @override
  Widget build(BuildContext context) {
    final suggestsSales = analysis.suggestedType == AgentType.sales;
    final overridden =
        analysis.typeOverride == AgentType.informative && suggestsSales;

    return _Section(
      title: 'Tipo de agente',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (suggestsSales)
            SegmentedButton<AgentType>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: AgentType.sales,
                  icon: Icon(Icons.shopping_bag_outlined),
                  label: Text('Ventas'),
                ),
                ButtonSegment(
                  value: AgentType.informative,
                  icon: Icon(Icons.info_outline),
                  label: Text('Informativo'),
                ),
              ],
              selected: {analysis.effectiveType ?? AgentType.sales},
              onSelectionChanged: (selection) => onChoose(
                selection.first == AgentType.informative
                    ? AgentTypeChoice.informative
                    : AgentTypeChoice.suggested,
              ),
            )
          else
            const Chip(
              avatar: Icon(Icons.info_outline, size: 18),
              label: Text('Informativo'),
            ),
          const SizedBox(height: 8),
          Text(analysis.typeReason ?? ''),
          if (!suggestsSales)
            Text(
              'Para recibir pedidos, la documentación debe incluir productos con precio.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          if (overridden) ...[
            const SizedBox(height: 8),
            Text(
              'Elegiste Informativo: el agente responderá preguntas pero no tomará pedidos.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            TextButton(
              onPressed: () => onChoose(AgentTypeChoice.suggested),
              child: const Text('Usar la sugerencia (Ventas)'),
            ),
          ],
        ],
      ),
    );
  }
}

/// CA-21
class _CurrencyCard extends StatelessWidget {
  const _CurrencyCard({required this.analysis, required this.onPick});

  final AgentAnalysis analysis;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final currency = analysis.currency;
    if (analysis.currencyRequired || currency == null) {
      return _Section(
        title: 'Moneda',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const MessageBanner(
              kind: MessageBannerKind.info,
              message:
                  'La documentación no indica la moneda de los precios. Elígela para poder vender.',
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: onPick,
              icon: const Icon(Icons.payments_outlined),
              label: const Text('Elegir moneda'),
            ),
          ],
        ),
      );
    }
    final detected = analysis.detectedCurrency == currency;
    return _Section(
      title: 'Moneda',
      trailing: TextButton(onPressed: onPick, child: const Text('Cambiar')),
      child: Text(
        detected ? '$currency (detectada en la documentación)' : currency,
      ),
    );
  }
}

/// CA-11; spec 011: precios vigentes y lo que el admin tiene pendiente (CA-9).
class _CatalogPreview extends StatelessWidget {
  const _CatalogPreview({required this.agentId, required this.analysis});

  final String agentId;
  final AgentAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final count = analysis.productCount;
    final colors = Theme.of(context).colorScheme;
    final review = analysis.catalogReview;
    return _Section(
      title: 'Catálogo ($count ${count == 1 ? 'producto' : 'productos'})',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (review.hasPending) ...[
            MessageBanner(
              kind: MessageBannerKind.info,
              message: catalogReviewNotice(review),
            ),
            const SizedBox(height: 8),
          ],
          for (final product in analysis.productsPreview)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(product.name),
              subtitle: switch (_label(product)) {
                final label? => Text(label),
                null => null,
              },
              leading: product.needsReview
                  ? Icon(Icons.warning_amber, color: colors.error)
                  : null,
              trailing: Text(
                product.price == null
                    ? pendingPriceLabel
                    : formatPrice(
                        product.price!,
                        product.currency ?? analysis.currency,
                      ),
              ),
            ),
          TextButton(
            onPressed: () => context.push(AppRoutes.agentCatalog(agentId)),
            child: Text(
              review.hasPending
                  ? 'Revisar el catálogo'
                  : 'Ver catálogo completo ($count)',
            ),
          ),
        ],
      ),
    );
  }

  String? _label(CatalogItem item) {
    if (item.withdrawn) return withdrawnLabel;
    return switch (item.review) {
      CatalogItemReview.duplicate => 'Posible duplicado',
      CatalogItemReview.conflict => 'Precio por revisar',
      CatalogItemReview.none => item.corrected ? correctedLabel : null,
    };
  }
}

/// Spec 003, CA-14 (enmendado por la 009, P4).
const mcpNotConnectedLabel = 'No se conecta en esta versión';

/// CA-14
class _McpServers extends StatelessWidget {
  const _McpServers({required this.servers});

  final List<McpServer> servers;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return _Section(
      title: 'Servidores MCP detectados',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final server in servers)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    server.url,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(server.description),
                  const SizedBox(height: 4),
                  // Fila en lugar de Chip: el motivo puede ocupar varias líneas.
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        server.allowed ? Icons.link_off : Icons.block,
                        size: 16,
                        color: server.allowed
                            ? colors.onSurfaceVariant
                            : colors.error,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          server.allowed
                              // Spec 009 (P4): la 010 queda fuera del MVP.
                              ? mcpNotConnectedLabel
                              : 'No permitido: ${server.rejectionReason ?? ''}',
                          style: TextStyle(
                            color: server.allowed ? null : colors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          Text(
            'La conexión a estos servidores se aprueba más adelante.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
