import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/presentation/failure_messages.dart';
import '../../../../core/presentation/formatters.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../auth/presentation/widgets/account_menu_button.dart';
import '../../../catalog/presentation/catalog_messages.dart';
import '../../../catalog/presentation/widgets/catalog_avatar.dart';
import '../../domain/entities/chat_entities.dart';
import '../chat_messages.dart';
import '../controllers/conversations_controller.dart';

/// "Conversaciones" (spec 006, CA-18, CA-19, CA-22): de la más reciente a la más antigua.
class ConversationsScreen extends ConsumerWidget {
  const ConversationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversations = ref.watch(conversationsProvider);
    Future<void> refresh() => ref.refresh(conversationsProvider.future);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Conversaciones'),
        actions: const [AccountMenuButton()],
      ),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: conversations.when(
          skipLoadingOnRefresh: true,
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              ErrorView(
                error: error,
                describe: failureMessage,
                onRetry: () => ref.invalidate(conversationsProvider),
              ),
            ],
          ),
          data: (items) => items.isEmpty
              ? const _Empty()
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, index) =>
                      _ConversationTile(conversation: items[index]),
                ),
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.conversation});

  final ConversationSummary conversation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final last = conversation.lastMessage;
    final business = conversation.businessName.isEmpty
        ? null
        : 'de ${conversation.businessName}';
    final preview = switch (last) {
      null => null,
      LastMessage(role: ChatRole.user, :final text) => 'Tú: $text',
      LastMessage(:final text) => text,
    };
    final tile = ListTile(
      leading: CatalogAvatar(
        agentId: conversation.agentId,
        name: conversation.agentName,
        avatarVersion: conversation.avatarVersion,
        size: 48,
      ),
      title: Text(
        conversation.agentName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              ?business,
              if (!conversation.available) unavailableLabel,
            ].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
          if (preview != null)
            Text(preview, maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
      trailing: last == null
          ? null
          : Text(
              formatRelativeDate(last.createdAt),
              style: theme.textTheme.bodySmall,
            ),
      // CA-22: también se abre si no está disponible (historial en solo lectura).
      onTap: () => context.push(AppRoutes.agentChat(conversation.agentId)),
    );
    return conversation.available ? tile : Opacity(opacity: 0.6, child: tile);
  }
}

/// CA-19
class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.all(32),
    children: [
      const SizedBox(height: 64),
      Icon(
        Icons.chat_bubble_outline,
        size: 56,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      const SizedBox(height: 16),
      Text(
        emptyConversationsMessage,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    ],
  );
}
