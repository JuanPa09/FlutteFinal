import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_error_mapper.dart';
import '../../../../core/network/bytes_request.dart';
import '../../domain/entities/catalog_entities.dart';
import '../models/catalog_dtos.dart';

/// Llamadas HTTP a `/catalog/*` y a la imagen de un agente (plan 005 §4).
class CatalogRemoteDataSource {
  CatalogRemoteDataSource(this._dio);

  final Dio _dio;

  Future<CatalogPageDto> browse(CatalogQuery query, {String? cursor}) =>
      _guard(() async {
        final response = await _dio.get<Map<String, dynamic>>(
          '/catalog/agents',
          queryParameters: {
            'q': ?query.text,
            if (query.takesOrders) 'takesOrders': 'true',
            'cursor': ?cursor,
          },
        );
        return CatalogPageDto.fromJson(_body(response));
      });

  Future<CatalogAgentDto> getAgent(String id) => _guard(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/catalog/agents/${Uri.encodeComponent(id)}',
    );
    return CatalogAgentDto.fromJson(_body(response));
  });

  Future<List<FavoriteItemDto>> listFavorites() => _guard(() async {
    final response = await _dio.get<List<dynamic>>('/catalog/favorites');
    return (response.data ?? const [])
        .cast<Map<String, dynamic>>()
        .map(FavoriteItemDto.fromJson)
        .toList();
  });

  Future<void> setFavorite(String agentId, {required bool favorite}) =>
      _guard(() async {
        final path = '/catalog/favorites/${Uri.encodeComponent(agentId)}';
        await (favorite ? _dio.put<void>(path) : _dio.delete<void>(path));
      });

  Future<Uint8List> getAvatar(String agentId) => _guard(
    () => getBytes(_dio, '/agents/${Uri.encodeComponent(agentId)}/avatar'),
  );

  static Map<String, dynamic> _body(Response<Map<String, dynamic>> response) =>
      response.data ??
      (throw const Failure.unknown(message: 'Respuesta vacía del servidor'));

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw mapDioException(e);
    } on Failure {
      rethrow;
    } on Object catch (e) {
      throw Failure.unknown(message: 'Respuesta inválida: $e');
    }
  }
}
