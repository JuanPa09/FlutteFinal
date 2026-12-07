import 'dart:typed_data';

import '../../domain/entities/catalog_entities.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/catalog_remote_data_source.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl(this._remote);

  final CatalogRemoteDataSource _remote;

  @override
  Future<CatalogPage> browse(CatalogQuery query, {String? cursor}) async =>
      (await _remote.browse(query, cursor: cursor)).toDomain();

  @override
  Future<CatalogAgent> getAgent(String id) async =>
      (await _remote.getAgent(id)).toDomain();

  @override
  Future<List<FavoriteItem>> listFavorites() async => [
    for (final item in await _remote.listFavorites()) item.toDomain(),
  ];

  @override
  Future<void> setFavorite(String agentId, {required bool favorite}) =>
      _remote.setFavorite(agentId, favorite: favorite);

  @override
  Future<Uint8List> getAvatar(String agentId) => _remote.getAvatar(agentId);
}
