import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Un evento de Server-Sent Events (plan 006 §4.3). `data` es el JSON ya decodificado.
class SseEvent {
  const SseEvent(this.event, this.data);

  final String event;
  final Object? data;

  @override
  String toString() => 'SseEvent($event, $data)';
}

/// El servidor manda `: ping` cada 15 s (ADR-0008): un minuto sin datos es una conexión
/// muerta.
const sseReceiveTimeout = Duration(seconds: 60);

/// Abre una petición que responde `text/event-stream` y entrega sus eventos.
///
/// Los errores HTTP previos al stream (validación, 404, 409, 429…) llegan en bytes: se
/// decodifican como JSON para que el mapeo de errores lea el código, igual que en
/// `getBytes`. Cancelar la suscripción cierra la conexión.
Stream<SseEvent> openSse(
  Dio dio,
  String path, {
  String method = 'GET',
  Object? body,
}) async* {
  final cancel = CancelToken();
  try {
    final Response<ResponseBody> response;
    try {
      response = await dio.request<ResponseBody>(
        path,
        data: body,
        cancelToken: cancel,
        options: Options(
          method: method,
          responseType: ResponseType.stream,
          receiveTimeout: sseReceiveTimeout,
          headers: {'Accept': 'text/event-stream'},
        ),
      );
    } on DioException catch (e) {
      if (e.response case Response(data: final ResponseBody errorBody)) {
        e.response!.data = await _decodeJson(errorBody.stream);
      }
      rethrow;
    }
    final responseBody = response.data;
    if (responseBody == null) return;
    yield* parseSse(responseBody.stream);
  } finally {
    // Si quien escucha cancela (p. ej. sale de la pantalla), se corta la conexión.
    if (!cancel.isCancelled) cancel.cancel();
  }
}

/// Separa un flujo de bytes SSE en eventos: líneas `event:` y `data:`, terminados por
/// una línea vacía; los comentarios (`: ping`) se ignoran.
Stream<SseEvent> parseSse(Stream<Uint8List> bytes) async* {
  String? event;
  final data = <String>[];
  final lines = bytes
      .cast<List<int>>()
      .transform(utf8.decoder)
      .transform(const LineSplitter());
  await for (final line in lines) {
    if (line.isEmpty) {
      if (event != null || data.isNotEmpty) {
        yield SseEvent(event ?? 'message', _parseData(data.join('\n')));
      }
      event = null;
      data.clear();
    } else if (line.startsWith(':')) {
      continue;
    } else if (line.startsWith('event:')) {
      event = line.substring(6).trim();
    } else if (line.startsWith('data:')) {
      data.add(line.substring(5).trimLeft());
    }
  }
}

Object? _parseData(String raw) {
  try {
    return jsonDecode(raw);
  } on FormatException {
    return raw;
  }
}

Future<Object?> _decodeJson(Stream<Uint8List> stream) async {
  try {
    final builder = BytesBuilder(copy: false);
    await stream.forEach(builder.add);
    return jsonDecode(utf8.decode(builder.takeBytes()));
  } on Object {
    return null;
  }
}
