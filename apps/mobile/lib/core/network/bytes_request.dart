import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../errors/failure.dart';

/// Descarga un recurso binario (p. ej. la imagen de un agente, spec 004 y 005).
///
/// Pedida en bytes, la respuesta de error también llega en bytes: se decodifica como JSON
/// para que el mapeo de errores lea el código (p. ej. 404 → `NotFoundFailure`). Los
/// `DioException` se propagan; quien llama los convierte en `Failure`.
Future<Uint8List> getBytes(Dio dio, String path) async {
  final Response<List<int>> response;
  try {
    response = await dio.get<List<int>>(
      path,
      options: Options(responseType: ResponseType.bytes),
    );
  } on DioException catch (e) {
    if (e.response case Response(data: final List<int> bytes)) {
      e.response!.data = _decodeJson(bytes);
    }
    rethrow;
  }
  final data = response.data;
  if (data == null || data.isEmpty) {
    throw const Failure.unknown(message: 'Respuesta vacía');
  }
  return Uint8List.fromList(data);
}

Object? _decodeJson(List<int> bytes) {
  try {
    return jsonDecode(utf8.decode(bytes));
  } on FormatException {
    return null;
  }
}
