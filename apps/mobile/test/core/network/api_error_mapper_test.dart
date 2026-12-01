import 'package:dio/dio.dart';
import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/core/network/api_error_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http_adapter.dart';

DioException badResponse(int status, Object? body) {
  final options = RequestOptions(path: '/x');
  return DioException.badResponse(
    statusCode: status,
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: status, data: body),
  );
}

void main() {
  group('mapDioException', () {
    test('CA-16: errores de conexión y timeouts → network', () {
      final options = RequestOptions(path: '/x');
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.connectionError,
      ]) {
        expect(
          mapDioException(DioException(requestOptions: options, type: type)),
          const Failure.network(),
          reason: '$type',
        );
      }
      expect(mapDioException(connectionError()), const Failure.network());
    });

    test('CA-16: 502/503/504 → network (el servidor no responde)', () {
      for (final status in [502, 503, 504]) {
        expect(
          mapDioException(badResponse(status, null)),
          const Failure.network(),
        );
      }
    });

    test('CA-4: EMAIL_TAKEN', () {
      expect(
        mapDioException(badResponse(409, errorBody('EMAIL_TAKEN'))),
        const Failure.emailTaken(),
      );
    });

    test('CA-8: INVALID_CREDENTIALS', () {
      expect(
        mapDioException(badResponse(401, errorBody('INVALID_CREDENTIALS'))),
        const Failure.invalidCredentials(),
      );
    });

    test('CA-9: ACCOUNT_LOCKED con el tiempo restante', () {
      final failure = mapDioException(
        badResponse(
          423,
          errorBody('ACCOUNT_LOCKED', {'retryAfterSeconds': 600}),
        ),
      );
      expect(
        failure,
        const Failure.accountLocked(retryAfter: Duration(minutes: 10)),
      );
    });

    test('CA-12: SESSION_EXPIRED', () {
      expect(
        mapDioException(badResponse(401, errorBody('SESSION_EXPIRED'))),
        const Failure.sessionExpired(),
      );
    });

    test('CA-5: VALIDATION_ERROR conserva los errores por campo', () {
      final failure = mapDioException(
        badResponse(
          400,
          errorBody('VALIDATION_ERROR', {
            'fields': {
              'email': ['Ingresa un correo válido'],
            },
          }),
        ),
      );
      expect(
        failure,
        const Failure.validation(
          fieldErrors: {
            'email': ['Ingresa un correo válido'],
          },
        ),
      );
    });

    test('NOT_FOUND → notFound (spec 002, CA-22)', () {
      expect(
        mapDioException(badResponse(404, errorBody('NOT_FOUND'))),
        const Failure.notFound(),
      );
    });

    test('otros códigos 4xx → rejected con código, mensaje y detalles', () {
      expect(
        mapDioException(
          badResponse(409, errorBody('AGENT_LIMIT_REACHED', {'max': 20})),
        ),
        const Failure.rejected(
          code: 'AGENT_LIMIT_REACHED',
          message: 'msg',
          details: {'max': 20},
        ),
      );
      expect(
        mapDioException(badResponse(429, errorBody('TOO_MANY_REQUESTS'))),
        isA<RejectedFailure>().having(
          (f) => f.code,
          'code',
          'TOO_MANY_REQUESTS',
        ),
      );
    });

    test('errores 5xx o cuerpos inválidos → unknown', () {
      expect(
        mapDioException(badResponse(500, errorBody('INTERNAL_ERROR'))),
        isA<UnknownFailure>(),
      );
      expect(
        mapDioException(badResponse(500, 'html de error')),
        isA<UnknownFailure>(),
      );
      expect(
        mapDioException(badResponse(400, {'sin': 'code'})),
        isA<UnknownFailure>(),
      );
    });
  });
}
