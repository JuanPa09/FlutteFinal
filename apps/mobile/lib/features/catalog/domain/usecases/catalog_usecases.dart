import 'dart:typed_data';

import '../entities/catalog_entities.dart';
import '../repositories/catalog_repository.dart';

// Casos de uso de la spec 005. Todos son `async` (lección de la spec 001).

/// RN-5.3: menos de 2 caracteres no se buscan.
const minSearchLength = 2;

/// RN-5.3: sin espacios alrededor y con los internos colapsados; null si no alcanza para buscar.
String? normalizeSearch(String? raw) {
  final text = raw?.trim().replaceAll(RegExp(r'\s+'), ' ') ?? '';
  return text.length < minSearchLength ? null : text;
}

/// CA-1 a CA-8
class BrowseCatalog {
  const BrowseCatalog(this._repository);
  final CatalogRepository _repository;

  Future<CatalogPage> call(CatalogQuery query, {String? cursor}) async =>
      _repository.browse(
        query.copyWith(text: normalizeSearch(query.text)),
        cursor: cursor,
      );
}

/// CA-9 a CA-11
class GetCatalogAgent {
  const GetCatalogAgent(this._repository);
  final CatalogRepository _repository;

  Future<CatalogAgent> call(String id) async => _repository.getAgent(id);
}

/// CA-13, CA-14
class ListFavorites {
  const ListFavorites(this._repository);
  final CatalogRepository _repository;

  Future<List<FavoriteItem>> call() async => _repository.listFavorites();
}

/// CA-12
class SetFavorite {
  const SetFavorite(this._repository);
  final CatalogRepository _repository;

  Future<void> call(String agentId, {required bool favorite}) async =>
      _repository.setFavorite(agentId, favorite: favorite);
}

/// RN-5.5
class GetCatalogAvatar {
  const GetCatalogAvatar(this._repository);
  final CatalogRepository _repository;

  Future<Uint8List> call(String agentId) async =>
      _repository.getAvatar(agentId);
}
