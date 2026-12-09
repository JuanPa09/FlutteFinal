import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/failure_messages.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/agent/chat_welcome_view.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../catalog/presentation/widgets/catalog_avatar.dart';
import '../chat_messages.dart';
import '../controllers/conversation_controller.dart';
import '../widgets/chat_view.dart';
import '../widgets/consumer_proposal_card.dart';
import '../widgets/link_confirmation.dart';

/// El chat con un agente (spec 006, CA-1 a CA-9, CA-17, CA-20 a CA-24).
///
/// [initialQuestion] es una pregunta sugerida tocada en la ficha (CA-3): se envía una
/// sola vez, cuando carga la conversación.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({required this.agentId, this.initialQuestion, super.key});

  final String agentId;
  final String? initialQuestion;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen>
    with WidgetsBindingObserver {
  bool _initialSent = false;

  ConversationController get _controller =>
      ref.read(conversationProvider(widget.agentId).notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// CA-8: al volver a primer plano se reengancha a una respuesta a medias.
  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    if (lifecycle == AppLifecycleState.resumed) _controller.resumeIfNeeded();
  }

  void _showError(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(chatFailureMessage(error))));
  }

  Future<void> _restart() async {
    final confirmed = await showConfirmDialog(
      context,
      title: restartTitle,
      message: restartMessage,
      confirmLabel: 'Reiniciar',
      destructive: true,
    );
    if (!confirmed) return;
    try {
      await _controller.restart();
    } on Failure catch (failure) {
      _showError(failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = conversationProvider(widget.agentId);
    ref.listen(provider, (_, next) {
      final question = widget.initialQuestion;
      if (!_initialSent && question != null && next.hasValue) {
        _initialSent = true;
        _controller.send(question);
      }
    });
    final conversation = ref.watch(provider);
    return conversation.when(
      skipLoadingOnReload: true,
      data: (state) => _ChatBody(
        state: state,
        onRestart: _restart,
        onError: _showError,
        controller: _controller,
      ),
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: error is NotFoundFailure
            ? const _NotAvailable()
            : ErrorView(
                error: error,
                describe: failureMessage,
                onRetry: () => ref.invalidate(provider),
              ),
      ),
    );
  }
}

class _ChatBody extends ConsumerWidget {
  const _ChatBody({
    required this.state,
    required this.onRestart,
    required this.onError,
    required this.controller,
  });

  final ConversationState state;
  final VoidCallback onRestart;
  final ValueChanged<Object> onError;
  final ConversationController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agent = state.agent;
    final theme = Theme.of(context);
    Widget avatar(double size) => CatalogAvatar(
      agentId: agent.id,
      name: agent.name,
      avatarVersion: agent.avatarVersion,
      size: size,
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            avatar(36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(agent.name, overflow: TextOverflow.ellipsis),
                  if (agent.businessName.isNotEmpty)
                    Text(
                      'de ${agent.businessName}',
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<void>(
            tooltip: 'Más opciones',
            itemBuilder: (_) => [
              PopupMenuItem(
                enabled: state.messages.isNotEmpty,
                onTap: onRestart,
                child: const Text(restartTitle),
              ),
            ],
          ),
        ],
      ),
      body: ChatView(
        messages: state.messages,
        welcomeMessage: agent.welcomeMessage,
        isReplying: state.isReplying,
        loadingOlder: state.loadingOlder,
        onLoadOlder: state.olderCursor == null
            ? null
            : () => controller.loadOlder().catchError(onError),
        onSend: controller.send,
        onStop: () => controller.stop().catchError(onError),
        onRetry: controller.retry,
        onLinkTap: (uri) => openLinkWithConfirmation(context, ref, uri),
        // Spec 008, CA-2: la tarjeta de la propuesta de pedido.
        proposalBuilder: (proposal) => ConsumerProposalCard(
          key: ValueKey(proposal.id),
          agentId: agent.id,
          proposal: proposal,
        ),
        blockedMessage: agent.available ? null : chatNotAvailableMessage,
        emptyView: ChatWelcomeView(
          avatar: avatar(88),
          name: agent.name,
          details: agent.businessName.isEmpty
              ? null
              : Text(
                  'de ${agent.businessName}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
          welcomeMessage: agent.welcomeMessage,
          suggestedQuestions: agent.suggestedQuestions,
          // CA-3: tocar una pregunta la envía.
          onQuestionSelected: agent.available ? controller.send : null,
        ),
      ),
    );
  }
}

/// CA-22: el agente no existe o dejó de estar Publicado y no hay conversación.
class _NotAvailable extends StatelessWidget {
  const _NotAvailable();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            chatNotAvailableMessage,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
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
