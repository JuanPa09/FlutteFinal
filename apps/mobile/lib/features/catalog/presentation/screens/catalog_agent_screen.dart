import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/failure_messages.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/agent/agent_public_card.dart';
import '../../../../core/widgets/agent/chat_welcome_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../domain/entities/catalog_entities.dart';
import '../catalog_messages.dart';
import '../controllers/catalog_agent_controller.dart';
import '../widgets/catalog_avatar.dart';
import '../widgets/favorite_button.dart';

/// Ficha del agente (spec 005, CA-9 a CA-12).
class CatalogAgentScreen extends ConsumerWidget {
  const CatalogAgentScreen({required this.agentId, super.key});

  final String agentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agent = ref.watch(catalogAgentProvider(agentId));
    return agent.when(
      skipLoadingOnReload: true,
      data: (agent) => _Profile(agent: agent),
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: error is NotFoundFailure
            ? const _NotAvailable() // CA-11
            : ErrorView(
                error: error,
                describe: failureMessage,
                onRetry: () => ref.invalidate(catalogAgentProvider(agentId)),
              ),
      ),
    );
  }
}

class _Profile extends StatelessWidget {
  const _Profile({required this.agent});

  final CatalogAgent agent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        actions: [
          // CA-12: comparte el estado con Explorar y Favoritos.
          FavoriteButton(
            agentId: agent.id,
            isFavoriteOnServer: agent.isFavorite,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ChatWelcomeView(
              avatar: CatalogAvatar(
                agentId: agent.id,
                name: agent.name,
                avatarVersion: agent.avatarVersion,
                size: 88,
              ),
              name: agent.name,
              details: Column(
                children: [
                  if (agent.businessName.isNotEmpty)
                    Text(
                      'de ${agent.businessName}',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  if (agent.takesOrders) ...[
                    const SizedBox(height: 8),
                    const TakesOrdersLabel(),
                  ],
                  if (agent.description case final description?) ...[
                    const SizedBox(height: 12),
                    Text(
                      description,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],
                ],
              ),
              welcomeMessage: agent.welcomeMessage,
              suggestedQuestions: agent.suggestedQuestions,
              // CA-10: hasta la spec 006 las preguntas no se pueden enviar.
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // CA-10: deshabilitado hasta que exista el chat (spec 006).
                  FilledButton.icon(
                    onPressed: null,
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: const Text('Conversar'),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Disponible pronto',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// CA-11
class _NotAvailable extends StatelessWidget {
  const _NotAvailable();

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
              Icons.visibility_off_outlined,
              size: 56,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              notAvailableMessage,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.go(AppRoutes.consumer),
              child: const Text('Volver a Explorar'),
            ),
          ],
        ),
      ),
    );
  }
}
