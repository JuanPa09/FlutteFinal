import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../catalog_messages.dart';
import '../controllers/favorites_controller.dart';

/// Corazón para marcar o desmarcar un favorito (CA-12). Cambia al instante; si el
/// servidor lo rechaza, vuelve atrás y muestra el motivo (CA-18).
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({
    required this.agentId,
    required this.isFavoriteOnServer,
    super.key,
  });

  final String agentId;
  final bool isFavoriteOnServer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorite =
        ref.watch(favoriteOverridesProvider)[agentId] ?? isFavoriteOnServer;
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: favorite ? 'Quitar de favoritos' : 'Agregar a favoritos',
      isSelected: favorite,
      icon: const Icon(Icons.favorite_border),
      selectedIcon: Icon(Icons.favorite, color: colors.error),
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        try {
          await ref
              .read(favoriteOverridesProvider.notifier)
              .toggle(agentId, current: favorite);
        } on Failure catch (failure) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(favoriteFailureMessage(failure))),
            );
        }
      },
    );
  }
}
