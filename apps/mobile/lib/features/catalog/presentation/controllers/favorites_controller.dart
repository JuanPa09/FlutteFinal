import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/no_retry.dart';
import '../../../auth/presentation/controllers/current_user.dart';
import '../../domain/entities/catalog_entities.dart';
import '../providers/catalog_usecase_providers.dart';

/// "Favoritos" (spec 005, CA-13, CA-14).
final favoritesProvider = FutureProvider.autoDispose<List<FavoriteItem>>(
  (ref) => ref.read(listFavoritesProvider)(),
  retry: noRetry,
);

/// Estado optimista de los favoritos, compartido por Explorar, la ficha y Favoritos
/// (CA-12): `agentId → favorito` tiene prioridad sobre lo que trajo el servidor.
final favoriteOverridesProvider =
    NotifierProvider<FavoriteToggleController, Map<String, bool>>(
      FavoriteToggleController.new,
    );

/// Marca o desmarca al instante y confirma con el servidor (plan 005 §5.1).
///
/// - Los envíos de un mismo agente van **en orden**: con un doble toque, el servidor
///   termina en el último estado elegido (caso borde de la spec).
/// - Si un envío falla, se vuelve al estado anterior y el error llega a quien tocó (CA-18).
class FavoriteToggleController extends Notifier<Map<String, bool>> {
  final _queues = <String, Future<void>>{};

  @override
  Map<String, bool> build() {
    // Otra sesión, otros favoritos.
    ref.watch(currentUserProvider.select((user) => user?.id));
    _queues.clear();
    return const {};
  }

  bool isFavorite(String agentId, {required bool fromServer}) =>
      state[agentId] ?? fromServer;

  /// Lanza `Failure` si el servidor rechaza el cambio (ya revertido).
  Future<void> toggle(String agentId, {required bool current}) {
    final next = !current;
    state = {...state, agentId: next};
    final previous = _queues[agentId] ?? Future<void>.value();
    // Un fallo anterior no bloquea a los siguientes.
    final send = previous
        .catchError((Object _) {})
        .then((_) => _send(agentId, next, previousValue: current));
    _queues[agentId] = send;
    return send;
  }

  Future<void> _send(
    String agentId,
    bool value, {
    required bool previousValue,
  }) async {
    try {
      await ref.read(setFavoriteProvider)(agentId, favorite: value);
      ref.invalidate(favoritesProvider);
    } on Failure {
      // Solo se revierte si nadie eligió otra cosa mientras tanto.
      if (ref.mounted && state[agentId] == value) {
        state = {...state, agentId: previousValue};
      }
      rethrow;
    }
  }
}
