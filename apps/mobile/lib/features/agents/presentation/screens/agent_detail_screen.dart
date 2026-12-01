import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/formatters.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/error_view.dart';
import '../../domain/entities/agent.dart';
import '../../domain/entities/source.dart';
import '../agent_messages.dart';
import '../controllers/agent_detail_controller.dart';
import '../widgets/add_url_dialog.dart';
import '../widgets/agent_status_chip.dart';
import '../widgets/source_tile.dart';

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

enum _AgentMenu { delete }

class _AgentDetailView extends ConsumerWidget {
  const _AgentDetailView({required this.agent});

  final AgentDetail agent;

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

  /// CA-20
  Future<void> _deleteSource(
    BuildContext context,
    WidgetRef ref,
    Source source,
  ) async {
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

  /// CA-9
  Future<void> _deleteAgent(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: '¿Eliminar "${agent.name}"?',
      message:
          'Se eliminarán el agente y todas sus fuentes. '
          'Esta acción no se puede deshacer.',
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
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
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
              _AgentMenu.delete => _deleteAgent(context, ref),
            },
            itemBuilder: (_) => [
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
        child: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AgentStatusChip(status: agent.status),
                      const SizedBox(width: 8),
                      Text(
                        'Creado el ${formatDate(agent.createdAt)}',
                        style: theme.textTheme.bodySmall,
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
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Fuentes (${agent.sources.length})',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _addUrl(context),
                    icon: const Icon(Icons.add_link),
                    label: const Text('Agregar URL'),
                  ),
                ],
              ),
            ),
            if (agent.sources.isEmpty)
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
                ),
          ],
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
