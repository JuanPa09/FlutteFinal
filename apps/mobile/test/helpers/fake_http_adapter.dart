import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Respuesta simulada: status + body JSON, o bytes crudos (p. ej. una imagen).
class FakeResponse {
  const FakeResponse(this.statusCode, [this.body]) : bytes = null;

  const FakeResponse.bytes(this.statusCode, Uint8List this.bytes) : body = null;

  final int statusCode;
  final Object? body;
  final Uint8List? bytes;
}

typedef FakeHandler = Future<FakeResponse> Function(RequestOptions options);

/// Reemplaza la capa de red de dio para probar sin servidor.
/// Guarda las peticiones recibidas para poder verificarlas.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.handler);

  FakeHandler handler;
  final List<RequestOptions> requests = [];

  /// Cuerpos crudos enviados (p. ej. multipart). Consumir el stream es lo que
  /// hace que dio informe el progreso de subida.
  final List<Uint8List> bodies = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (requestStream != null) {
      final builder = BytesBuilder(copy: false);
      await requestStream.forEach(builder.add);
      bodies.add(builder.takeBytes());
    }
    final response = await handler(options);
    if (response.bytes case final bytes?) {
      return ResponseBody.fromBytes(
        bytes,
        response.statusCode,
        headers: {
          Headers.contentTypeHeader: ['image/webp'],
        },
      );
    }
    return ResponseBody.fromString(
      response.body == null ? '' : jsonEncode(response.body),
      response.statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio fakeDio(FakeHttpAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = adapter;

DioException connectionError() => DioException.connectionError(
  requestOptions: RequestOptions(path: '/x'),
  reason: 'sin red',
);

Map<String, Object?> errorBody(
  String code, [
  Map<String, Object?> details = const {},
]) => {'code': code, 'message': 'msg', 'details': details};

const userJson = {
  'id': 'u1',
  'email': 'ana@ejemplo.com',
  'fullName': 'Ana Pérez',
  'role': 'CONSUMER',
  'businessName': null,
};

const authJson = {
  'accessToken': 'access-1',
  'refreshToken': 'refresh-1',
  'user': userJson,
};
