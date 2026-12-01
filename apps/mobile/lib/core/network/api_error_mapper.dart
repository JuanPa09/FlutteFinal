import 'package:dio/dio.dart';

import '../errors/failure.dart';

/// Traduce errores HTTP al `Failure` correspondiente.
///
/// El backend responde `{ code, message, details }` (plan 001 §5.3);
/// la app decide por `code`, nunca por el texto.
Failure mapDioException(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
      return const Failure.network();
    case DioExceptionType.badResponse:
      return _fromResponse(error.response);
    case DioExceptionType.cancel:
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      // dio reporta como `unknown` los SocketException de algunas plataformas.
      return error.error is Exception &&
              error.error.toString().contains('SocketException')
          ? const Failure.network()
          : Failure.unknown(message: error.message);
  }
}

/// CA-16: los 502/503/504 significan que el servidor no responde.
const _unavailableStatuses = {502, 503, 504};

Failure _fromResponse(Response<Object?>? response) {
  final status = response?.statusCode;
  if (status != null && _unavailableStatuses.contains(status)) {
    return const Failure.network();
  }

  final body = response?.data;
  if (body is! Map<String, Object?>) {
    return Failure.unknown(message: 'HTTP $status');
  }
  final details = body['details'];
  final detailsMap = details is Map<String, Object?>
      ? details
      : const <String, Object?>{};

  return switch (body['code']) {
    'EMAIL_TAKEN' => const Failure.emailTaken(),
    'INVALID_CREDENTIALS' => const Failure.invalidCredentials(),
    'ACCOUNT_LOCKED' => Failure.accountLocked(
      retryAfter: Duration(seconds: _asInt(detailsMap['retryAfterSeconds'])),
    ),
    'SESSION_EXPIRED' => const Failure.sessionExpired(),
    'VALIDATION_ERROR' => Failure.validation(
      fieldErrors: _fieldErrors(detailsMap['fields']),
    ),
    'NOT_FOUND' => const Failure.notFound(),
    final String code when status != null && status >= 400 && status < 500 =>
      Failure.rejected(
        code: code,
        message: body['message'] as String?,
        details: detailsMap,
      ),
    _ => Failure.unknown(message: body['message'] as String?),
  };
}

int _asInt(Object? value) => switch (value) {
  final int v => v,
  final num v => v.ceil(),
  final String v => int.tryParse(v) ?? 0,
  _ => 0,
};

Map<String, List<String>> _fieldErrors(Object? fields) {
  if (fields is! Map<String, Object?>) return const {};
  return {
    for (final entry in fields.entries)
      if (entry.value is List<Object?>)
        entry.key: (entry.value! as List<Object?>).whereType<String>().toList(),
  };
}
