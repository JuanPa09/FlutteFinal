import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/failure_messages.dart';
import '../../../../core/widgets/agent/agent_avatar.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../auth/presentation/widgets/account_menu_button.dart';
import '../../domain/entities/catalog_entities.dart';
import '../catalog_messages.dart';
import '../controllers/favorites_controller.dart';
import '../widgets/catalog_card_tile.dart';
import '../widgets/favorite_button.dart';

/// Favoritos (spec 005, CA-12 a CA-16, CA-18).
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final overrides = ref.watch(favoriteOverridesProvider);
    Future<void> refresh() => ref.refresh(favoritesProvider.future);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favoritos'),
        actions: const [AccountMenuButton()],
      ),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: favorites.when(
          skipLoadingOnRefresh: true,
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              ErrorView(
                error: error,
                describe: failureMessage,
                onRetry: () => ref.invalidate(favoritesProvider),
              ),
            ],
          ),
          data: (items) {
            // CA-12: lo que se acaba de desmarcar desaparece al instante.
            final visible = [
              for (final item in items)
                if (overrides[item.id] != false) item,
            ];
            if (visible.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(32),
                children: [
                  const SizedBox(height: 64),
                  Icon(
                    Icons.favorite_border,
                    size: 56,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    emptyFavoritesMessage,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              );
            }
            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: visible.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = visible[index];
                return item.available
                    ? CatalogCardTile(
                        card: CatalogCard(
                          id: item.id,
                          name: item.name,
                          businessName: item.businessName,
                          takesOrders: item.takesOrders,
                          isFavorite: true,
                          description: item.description,
                          avatarVersion: item.avatarVersion,
                        ),
                        trailing: FavoriteButton(
                          agentId: item.id,
                          isFavoriteOnServer: true,
                        ),
                      )
                    : _UnavailableFavorite(item: item);
              },
            );
          },
        ),
      ),
    );
  }
}

/// CA-14: atenuado, sin abrir la ficha, con "Quitar".
class _UnavailableFavorite extends ConsumerWidget {
  const _UnavailableFavorite({required this.item});

  final FavoriteItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Opacity(
      opacity: 0.6,
      child: Card.outlined(
        child: ListTile(
          leading: AgentAvatar(name: item.name),
          title: Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            '${item.businessName.isEmpty ? '' : 'de ${item.businessName} · '}'
            '$unavailableLabel',
            style: theme.textTheme.bodySmall,
          ),
          trailing: TextButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              try {
                await ref
                    .read(favoriteOverridesProvider.notifier)
                    .toggle(item.id, current: true);
              } on Failure catch (failure) {
                messenger
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(content: Text(favoriteFailureMessage(failure))),
                  );
              }
            },
            child: const Text('Quitar'),
          ),
        ),
      ),
    );
  }
}
