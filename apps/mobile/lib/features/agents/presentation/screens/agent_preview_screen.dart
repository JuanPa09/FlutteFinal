import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/agent/agent_public_card.dart';
import '../../../../core/widgets/agent/chat_welcome_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/message_banner.dart';
import '../../../auth/presentation/controllers/current_user.dart';
import '../../../chat/presentation/chat_messages.dart';
import '../../../chat/presentation/controllers/test_chat_controller.dart';
import '../../../chat/presentation/widgets/chat_view.dart';
import '../../../chat/presentation/widgets/link_confirmation.dart';
import '../../../orders/domain/entities/order_entities.dart';
import '../../../orders/presentation/orders_messages.dart';
import '../../../orders/presentation/widgets/proposal_card.dart';
import '../../domain/entities/agent.dart';
import '../../domain/entities/agent_analysis.dart';
import '../agent_messages.dart';
import '../controllers/agent_detail_controller.dart';
import '../widgets/agent_avatar_view.dart';

/// CA-12
const previewNotice = 'Vista previa: así verán tu agente los consumidores.';

/// Vista previa del agente (spec 004, CA-11, CA-12): la tarjeta del catálogo y, desde la
/// spec 006 (CA-25 a CA-27), la conversación de prueba, con la configuración guardada.
/// Funciona en Borrador y en Publicado.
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
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const MessageBanner(
                  message: previewNotice,
                  kind: MessageBannerKind.info,
                ),
                const SizedBox(height: 16),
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
            _TestChatTab(agent: agent, avatar: _avatar(88)),
          ],
        ),
      ),
    );
  }
}

/// Spec 006: la conversación de prueba (CA-25 a CA-27). No se guarda.
class _TestChatTab extends ConsumerWidget {
  const _TestChatTab({required this.agent, required this.avatar});

  final AgentDetail agent;
  final Widget avatar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = ref.watch(testChatProvider(agent.id));
    final controller = ref.read(testChatProvider(agent.id).notifier);
    // CA-27: sin un análisis completo no hay con qué responder.
    final hasKnowledge = agent.analysis.summary != null;
    return ChatView(
      messages: messages,
      welcomeMessage: agent.config.effectiveWelcome,
      isReplying: controller.isReplying,
      onSend: controller.send,
      onStop: controller.stop,
      onRetry: controller.retry,
      onLinkTap: (uri) => openLinkWithConfirmation(context, ref, uri),
      // Spec 008, CA-21: la propuesta se ve, pero en la prueba no se crean pedidos.
      proposalBuilder: (proposal) => ProposalCard(
        proposal: proposal,
        onConfirm: () => ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text(testOrderNotice))),
        onDiscard: () => controller.replaceProposal(
          proposal.copyWith(status: ProposalStatus.discarded),
        ),
      ),
      blockedMessage: hasKnowledge ? null : noKnowledgeMessage,
      notice: Row(
        children: [
          const Expanded(
            child: MessageBanner(
              message: testChatNotice,
              kind: MessageBannerKind.info,
            ),
          ),
          if (messages.isNotEmpty) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: controller.restart,
              child: const Text('Reiniciar'),
            ),
          ],
        ],
      ),
      emptyView: ChatWelcomeView(
        avatar: avatar,
        name: agent.name,
        welcomeMessage: agent.config.effectiveWelcome,
        suggestedQuestions: agent.config.suggestedQuestions,
        onQuestionSelected: hasKnowledge ? controller.send : null,
      ),
    );
  }
}
