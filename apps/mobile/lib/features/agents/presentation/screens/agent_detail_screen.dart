import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/formatters.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/error_view.dart';
import '../../data/agents_data_providers.dart';
import '../../domain/entities/agent.dart';
import '../../domain/entities/agent_analysis.dart';
import '../../domain/entities/source.dart';
import '../agent_messages.dart';
import '../behavior_labels.dart';
import '../controllers/agent_detail_controller.dart';
import '../controllers/upload_queue_controller.dart';
import '../widgets/add_url_dialog.dart';
import '../widgets/agent_avatar_editor.dart';
import '../widgets/agent_status_chip.dart';
import '../widgets/knowledge_section.dart';
import '../widgets/publication_card.dart';
import '../widgets/source_tile.dart';
import '../widgets/upload_item_tile.dart';

/// Detalle de un agente: datos, fuentes y acciones (spec 002: CA-9, CA-16 a CA-20, CA-22).
class AgentDetailScreen extends ConsumerWidget {
  const AgentDetailScreen({required this.agentId, super.key});

  final String agentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agent = ref.watch(agentDetailProvider(agentId));
    return agent.when(
      skipLoadingOnReload: true,
      data: (agent) => _AgentDetailView(agent: agent),
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: error is NotFoundFailure
            ? const _AgentNotFound() // CA-22
            : ErrorView(
                error: error,
                describe: agentFailureMessage,
                onRetry: () => ref.invalidate(agentDetailProvider(agentId)),
              ),
      ),
    );
  }
}

enum _AgentMenu { reprocess, delete }

class _AgentDetailView extends ConsumerStatefulWidget {
  const _AgentDetailView({required this.agent});

  final AgentDetail agent;

  @override
  ConsumerState<_AgentDetailView> createState() => _AgentDetailViewState();
}

class _AgentDetailViewState extends ConsumerState<_AgentDetailView> {
  /// Spec 004: "Ver fuentes" desplaza el detalle hasta esta sección.
  final _sourcesKey = GlobalKey();

  AgentDetail get agent => widget.agent;

  void _showSources() {
    final target = _sourcesKey.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  AgentDetailController _controller(WidgetRef ref) =>
      ref.read(agentDetailProvider(agent.id).notifier);

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _addUrl(BuildContext context) async {
    if (await showAddUrlDialog(context, agent.id) && context.mounted) {
      _showMessage(context, 'URL agregada');
    }
  }

  /// CA-11: abre el selector del teléfono y encola los archivos elegidos.
  Future<void> _uploadFiles(BuildContext context, WidgetRef ref) async {
    final files = await ref.read(filePickerServiceProvider).pickFiles();
    if (files.isEmpty) return;
    final result = ref
        .read(uploadQueueProvider(agent.id).notifier)
        .enqueue(files, currentSourceCount: agent.sources.length);
    if (result.overLimit > 0 && context.mounted) {
      // Caso borde §6: se suben solo los que caben.
      final count = result.overLimit;
      _showMessage(
        context,
        '$count ${count == 1 ? 'archivo no se subió' : 'archivos no se subieron'}: '
        'alcanzaste el máximo de $maxSourcesPerAgent fuentes',
      );
    }
  }

  /// Spec 003, CA-7
  Future<void> _retrySource(
    BuildContext context,
    WidgetRef ref,
    Source source,
  ) async {
    try {
      await _controller(ref).retrySource(source.id);
    } on Failure catch (failure) {
      if (context.mounted) _showMessage(context, agentFailureMessage(failure));
    }
  }

  /// CA-20; spec 004 CA-20: la última fuente Lista de un Publicado no se quita
  /// (el servidor también lo valida).
  Future<void> _deleteSource(
    BuildContext context,
    WidgetRef ref,
    Source source,
  ) async {
    if (agent.isLastReadySource(source)) {
      _showMessage(
        context,
        'Despublica el agente para quitar su última fuente',
      );
      return;
    }
    final confirmed = await showConfirmDialog(
      context,
      title: '¿Quitar esta fuente?',
      message: '"${source.label}" se eliminará de forma permanente.',
      confirmLabel: 'Quitar',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await _controller(ref).deleteSource(source.id);
      if (context.mounted) _showMessage(context, 'Fuente eliminada');
    } on Failure catch (failure) {
      if (context.mounted) _showMessage(context, agentFailureMessage(failure));
    }
  }

  /// Spec 003, CA-17
  Future<void> _reprocess(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: '¿Volver a procesar todo?',
      message:
          'Se volverán a leer todas las fuentes (las páginas web se descargarán de nuevo) '
          'y se analizará otra vez el agente.',
      confirmLabel: 'Procesar',
    );
    if (!confirmed || !context.mounted) return;
    try {
      await _controller(ref).reprocess();
      if (context.mounted) {
        _showMessage(context, 'Procesando de nuevo todas las fuentes');
      }
    } on Failure catch (failure) {
      if (context.mounted) _showMessage(context, agentFailureMessage(failure));
    }
  }

  /// CA-9; spec 004 CA-18: un Publicado no se elimina (el servidor también lo valida).
  Future<void> _deleteAgent(BuildContext context, WidgetRef ref) async {
    if (agent.isPublished) {
      _showMessage(context, 'Despublica el agente antes de eliminarlo');
      return;
    }
    final confirmed = await showConfirmDialog(
      context,
      title: '¿Eliminar "${agent.name}"?',
      message: deleteAgentMessage(agent.undeliveredOrders),
      confirmLabel: 'Eliminar',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await _controller(ref).deleteAgent();
      if (context.mounted) context.go(AppRoutes.admin);
    } on Failure catch (failure) {
      if (context.mounted) _showMessage(context, agentFailureMessage(failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final uploads = ref.watch(uploadQueueProvider(agent.id));
    final uploadQueue = ref.read(uploadQueueProvider(agent.id).notifier);
    return Scaffold(
      appBar: AppBar(
        title: Text(agent.name),
        actions: [
          IconButton(
            tooltip: 'Editar',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(AppRoutes.agentEdit(agent.id)),
          ),
          PopupMenuButton<_AgentMenu>(
            tooltip: 'Más opciones',
            onSelected: (option) => switch (option) {
              _AgentMenu.reprocess => _reprocess(context, ref),
              _AgentMenu.delete => _deleteAgent(context, ref),
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: _AgentMenu.reprocess,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.sync),
                  title: Text('Volver a procesar todo'),
                ),
              ),
              PopupMenuItem(
                value: _AgentMenu.delete,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.delete_outline,
                    color: theme.colorScheme.error,
                  ),
                  title: const Text('Eliminar agente'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(agentDetailProvider(agent.id).future),
        // No es un ListView perezoso: "Ver fuentes" (spec 004) necesita que la sección
        // de fuentes exista aunque esté fuera de la pantalla. Son 20 fuentes como máximo.
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 96),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AgentAvatarEditor(agent: agent), // spec 004
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AgentStatusChip(status: agent.status),
                              const SizedBox(height: 6),
                              Text(
                                'Creado el ${formatDate(agent.createdAt)}',
                                style: theme.textTheme.bodySmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      agent.description ?? 'Sin descripción',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: agent.description == null
                            ? theme.colorScheme.onSurfaceVariant
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Spec 004
              PublicationCard(agent: agent, onShowSources: _showSources),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.tune),
                title: const Text('Comportamiento'),
                subtitle: Text(behaviorSummary(agent.config)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.agentBehavior(agent.id)),
              ),
              ListTile(
                leading: const Icon(Icons.visibility_outlined),
                title: const Text('Vista previa'),
                subtitle: const Text('Cómo lo verán los consumidores'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.agentPreview(agent.id)),
              ),
              // Spec 009 (CA-2): los pedidos de este agente.
              if (agent.effectiveType == AgentType.sales ||
                  agent.undeliveredOrders > 0)
                ListTile(
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: const Text(agentOrdersTileTitle),
                  subtitle: Text(
                    agentOrdersTileSubtitle(agent.undeliveredOrders),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.agentOrders(agent.id)),
                ),
              const Divider(height: 1),
              KnowledgeSection(agent: agent), // spec 003
              const Divider(height: 1),
              Padding(
                key: _sourcesKey,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fuentes (${agent.sources.length})',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: () => _uploadFiles(context, ref),
                          icon: const Icon(Icons.upload_file),
                          label: const Text('Subir archivo'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _addUrl(context),
                          icon: const Icon(Icons.add_link),
                          label: const Text('Agregar URL'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              for (final item in uploads)
                UploadItemTile(
                  item: item,
                  onRetry: () => uploadQueue.retry(item.id),
                  onDismiss: () => uploadQueue.dismiss(item.id),
                ),
              if (agent.sources.isEmpty && uploads.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Agrega archivos o URLs para que tu agente aprenda de ellos.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                for (final source in agent.sources)
                  SourceTile(
                    source: source,
                    onDelete: () => _deleteSource(context, ref, source),
                    onRetry: () => _retrySource(context, ref, source),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// CA-22: igual si el agente no existe o es de otro admin.
class _AgentNotFound extends StatelessWidget {
  const _AgentNotFound();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off,
              size: 56,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text('Este agente no existe', style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.go(AppRoutes.admin),
              child: const Text('Volver a mis agentes'),
            ),
          ],
        ),
      ),
    );
  }
}
