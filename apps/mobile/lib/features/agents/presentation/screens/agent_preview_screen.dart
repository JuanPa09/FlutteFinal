import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/agent/agent_public_card.dart';
import '../../../../core/widgets/agent/chat_welcome_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/message_banner.dart';
import '../../../auth/presentation/controllers/current_user.dart';
import '../../domain/entities/agent.dart';
import '../../domain/entities/agent_analysis.dart';
import '../agent_messages.dart';
import '../controllers/agent_detail_controller.dart';
import '../widgets/agent_avatar_view.dart';

/// CA-12
const previewNotice =
    'Vista previa: así verán tu agente los consumidores. Desde aquí no se '
    'puede conversar.';

/// Vista previa del agente (spec 004, CA-11, CA-12): la tarjeta del catálogo y la
/// pantalla de inicio del chat, con la configuración guardada. Funciona en Borrador
/// y en Publicado.
class AgentPreviewScreen extends ConsumerWidget {
  const AgentPreviewScreen({required this.agentId, super.key});

  final String agentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agent = ref.watch(agentDetailProvider(agentId));
    return agent.when(
      skipLoadingOnReload: true,
      data: (agent) => _PreviewView(agent: agent),
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Vista previa')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Vista previa')),
        body: ErrorView(
          error: error,
          describe: agentFailureMessage,
          onRetry: () => ref.invalidate(agentDetailProvider(agentId)),
        ),
      ),
    );
  }
}

class _PreviewView extends ConsumerWidget {
  const _PreviewView({required this.agent});

  final AgentDetail agent;

  Widget _avatar(double size) => AgentAvatarView(
    agentId: agent.id,
    name: agent.name,
    avatarVersion: agent.avatarVersion,
    size: size,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final businessName = ref.watch(currentUserProvider)?.businessName;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Vista previa'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Catálogo', icon: Icon(Icons.storefront_outlined)),
              Tab(text: 'Chat', icon: Icon(Icons.chat_bubble_outline)),
            ],
          ),
        ),
        body: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: MessageBanner(
                message: previewNotice,
                kind: MessageBannerKind.info,
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        'Así aparece en el catálogo',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      AgentPublicCard(
                        avatar: _avatar(56),
                        name: agent.name,
                        // Spec 005, CA-2: el negocio del admin, como lo verán.
                        businessName: businessName,
                        description: agent.description,
                        takesOrders: agent.effectiveType == AgentType.sales,
                      ),
                    ],
                  ),
                  ChatWelcomeView(
                    avatar: _avatar(88),
                    name: agent.name,
                    welcomeMessage: agent.config.effectiveWelcome,
                    suggestedQuestions: agent.config.suggestedQuestions,
                    // CA-12: las preguntas se ven pero no se envían.
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
