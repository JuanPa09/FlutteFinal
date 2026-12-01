import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_error_mapper.dart';
import '../../domain/entities/agent_analysis.dart';
import '../../domain/entities/agent_config.dart';
import '../../domain/entities/picked_file.dart';
import '../../domain/entities/upload_cancellation.dart';
import '../../domain/repositories/agents_repository.dart';
import '../models/agent_dtos.dart';

/// Llamadas HTTP a `/agents/*` (plan 002 §4). Convierte los errores en [Failure];
/// una subida cancelada lanza [UploadCancelled].
class AgentsRemoteDataSource {
  AgentsRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<AgentSummaryDto>> listAgents() => _guard(() async {
    final response = await _dio.get<List<dynamic>>('/agents');
    return (response.data ?? const [])
        .cast<Map<String, dynamic>>()
        .map(AgentSummaryDto.fromJson)
        .toList();
  });

  Future<AgentDetailDto> getAgent(String id) =>
      _detail(() => _dio.get<Map<String, dynamic>>(_agentPath(id)));

  Future<AgentDetailDto> createAgent({
    required String name,
    String? description,
  }) => _detail(
    () => _dio.post<Map<String, dynamic>>(
      '/agents',
      data: {'name': name.trim(), 'description': ?_clean(description)},
    ),
  );

  /// Envía siempre `description`: una cadena vacía la borra (CA-8).
  Future<AgentDetailDto> updateAgent(
    String id, {
    required String name,
    String? description,
  }) => _detail(
    () => _dio.patch<Map<String, dynamic>>(
      _agentPath(id),
      data: {'name': name.trim(), 'description': description?.trim() ?? ''},
    ),
  );

  Future<void> deleteAgent(String id) =>
      _guard(() => _dio.delete<void>(_agentPath(id)));

  Future<SourceDto> addUrl(String agentId, String url) => _source(
    () => _dio.post<Map<String, dynamic>>(
      '${_agentPath(agentId)}/sources/urls',
      data: {'url': url.trim()},
    ),
  );

  /// multipart/form-data con el campo `file`, un archivo por petición (CA-15).
  Future<SourceDto> uploadFile(
    String agentId,
    PickedFile file, {
    UploadProgress? onProgress,
    UploadCancellation? cancellation,
  }) async {
    final cancelToken = CancelToken();
    cancellation?.onCancel(cancelToken.cancel);
    try {
      return await _source(
        () async => _dio.post<Map<String, dynamic>>(
          '${_agentPath(agentId)}/sources/files',
          data: FormData.fromMap({
            'file': await MultipartFile.fromFile(
              file.path,
              filename: file.name,
            ),
          }),
          onSendProgress: onProgress,
          cancelToken: cancelToken,
        ),
      );
    } on Failure {
      if (cancelToken.isCancelled) throw const UploadCancelled();
      rethrow;
    }
  }

  Future<void> deleteSource(String agentId, String sourceId) => _guard(
    () => _dio.delete<void>(
      '${_agentPath(agentId)}/sources/${Uri.encodeComponent(sourceId)}',
    ),
  );

  // --- Spec 003 ---

  Future<CatalogDto> getCatalog(String agentId) => _guard(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${_agentPath(agentId)}/catalog',
    );
    return CatalogDto.fromJson(_body(response));
  });

  Future<void> retrySource(String agentId, String sourceId) => _guard(
    () => _dio.post<void>(
      '${_agentPath(agentId)}/sources/${Uri.encodeComponent(sourceId)}/retry',
    ),
  );

  Future<void> reprocess(String agentId) =>
      _guard(() => _dio.post<void>('${_agentPath(agentId)}/reprocess'));

  Future<void> retryAnalysis(String agentId) =>
      _guard(() => _dio.post<void>('${_agentPath(agentId)}/analysis/retry'));

  Future<AnalysisDto> setType(String agentId, AgentTypeChoice choice) =>
      _guard(() async {
        final response = await _dio.put<Map<String, dynamic>>(
          '${_agentPath(agentId)}/type',
          data: {
            'type': switch (choice) {
              AgentTypeChoice.informative => 'INFORMATIVE',
              AgentTypeChoice.suggested => 'SUGGESTED',
            },
          },
        );
        return AnalysisDto.fromJson(_body(response));
      });

  Future<AnalysisDto> setCurrency(String agentId, String currency) =>
      _guard(() async {
        final response = await _dio.put<Map<String, dynamic>>(
          '${_agentPath(agentId)}/currency',
          data: {'currency': currency},
        );
        return AnalysisDto.fromJson(_body(response));
      });

  // --- Spec 004 ---

  Future<AgentDetailDto> saveConfig(String agentId, AgentConfigInput config) =>
      _detail(
        () => _dio.put<Map<String, dynamic>>(
          '${_agentPath(agentId)}/config',
          data: agentConfigToJson(config),
        ),
      );

  /// multipart/form-data con el campo `image` (plan 004 §5).
  Future<String> uploadAvatar(
    String agentId,
    Uint8List bytes, {
    required String fileName,
  }) => _guard(() async {
    final response = await _dio.put<Map<String, dynamic>>(
      '${_agentPath(agentId)}/avatar',
      data: FormData.fromMap({
        'image': MultipartFile.fromBytes(bytes, filename: fileName),
      }),
    );
    return _body(response)['avatarVersion'] as String;
  });

  Future<void> deleteAvatar(String agentId) =>
      _guard(() => _dio.delete<void>('${_agentPath(agentId)}/avatar'));

  Future<Uint8List> getAvatar(String agentId) => _guard(() async {
    final Response<List<int>> response;
    try {
      response = await _dio.get<List<int>>(
        '${_agentPath(agentId)}/avatar',
        options: Options(responseType: ResponseType.bytes),
      );
    } on DioException catch (e) {
      // Pedida en bytes, la respuesta de error también llega en bytes: se decodifica
      // para que el mapeo de errores lea el código (p. ej. 404 → NotFoundFailure).
      if (e.response case Response(data: final List<int> bytes)) {
        e.response!.data = _decodeJson(bytes);
      }
      rethrow;
    }
    final data = response.data;
    if (data == null || data.isEmpty) {
      throw const Failure.unknown(message: 'Imagen vacía');
    }
    return Uint8List.fromList(data);
  });

  Future<AgentDetailDto> publish(String agentId) => _detail(
    () => _dio.post<Map<String, dynamic>>('${_agentPath(agentId)}/publish'),
  );

  Future<AgentDetailDto> unpublish(String agentId) => _detail(
    () => _dio.post<Map<String, dynamic>>('${_agentPath(agentId)}/unpublish'),
  );

  static Object? _decodeJson(List<int> bytes) {
    try {
      return jsonDecode(utf8.decode(bytes));
    } on FormatException {
      return null;
    }
  }

  String _agentPath(String id) => '/agents/${Uri.encodeComponent(id)}';

  static String? _clean(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  Future<AgentDetailDto> _detail(
    Future<Response<Map<String, dynamic>>> Function() request,
  ) => _guard(() async => AgentDetailDto.fromJson(_body(await request())));

  Future<SourceDto> _source(
    Future<Response<Map<String, dynamic>>> Function() request,
  ) => _guard(() async => SourceDto.fromJson(_body(await request())));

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
      // Respuesta con forma inesperada (JSON distinto al contrato).
      throw Failure.unknown(message: 'Respuesta inválida: $e');
    }
  }
}
