import 'dart:typed_data';

import '../entities/catalog_entities.dart';

/// Lo que ve el consumidor (spec 005). Lanza `Failure`; un agente que dejó de estar
/// Publicado → `NotFoundFailure` (CA-11).
abstract interface class CatalogRepository {
  /// CA-1 a CA-8
  Future<CatalogPage> browse(CatalogQuery query, {String? cursor});

  /// CA-9 a CA-11
  Future<CatalogAgent> getAgent(String id);

  /// CA-13, CA-14
  Future<List<FavoriteItem>> listFavorites();

  /// CA-12: idempotente.
  Future<void> setFavorite(String agentId, {required bool favorite});

  /// RN-5.5: la imagen de un agente Publicado.
  Future<Uint8List> getAvatar(String agentId);
}
