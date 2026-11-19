import 'package:dio/dio.dart';
import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/core/network/access_token_holder.dart';
import 'package:docagents/core/network/auth_interceptor.dart';
import 'package:docagents/core/network/request_flags.dart';
import 'package:docagents/core/session/session_events.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http_adapter.dart';

/// Servidor simulado: solo acepta el token vigente en [validToken].
class FakeServer {
  String validToken = 'nuevo';

  Future<FakeResponse> handle(RequestOptions options) async {
    if (options.extra[RequestFlags.skipAuth] == true) {
      return FakeResponse(401, errorBody('INVALID_CREDENTIALS'));
    }
    final auth = options.headers['Authorization'];
    return auth == 'Bearer $validToken'
        ? const FakeResponse(200, {'ok': true})
        : FakeResponse(401, errorBody('SESSION_EXPIRED'));
  }
}

void main() {
  late FakeServer server;
  late FakeHttpAdapter adapter;
  late AccessTokenHolder tokens;
  late SessionEvents events;
  late Dio dio;
  late int refreshCalls;
  late Future<void> Function() refreshBehavior;
  late int expiredEvents;

  setUp(() {
    server = FakeServer();
    adapter = FakeHttpAdapter(server.handle);
    tokens = AccessTokenHolder()..token = 'viejo';
    events = SessionEvents();
    expiredEvents = 0;
    events.onExpired.listen((_) => expiredEvents++);
    refreshCalls = 0;
    refreshBehavior = () async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      tokens.token = 'nuevo';
    };
    dio = fakeDio(adapter);
    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        tokens: tokens,
        refreshSession: () {
          refreshCalls++;
          return refreshBehavior();
        },
        events: events,
      ),
    );
  });

  tearDown(() => events.dispose());

  Future<void> flushEvents() => Future<void>.delayed(Duration.zero);

  test('agrega el access token en rutas protegidas', () async {
    tokens.token = 'nuevo';
    await dio.get<Object?>('/protegida');
    expect(adapter.requests.single.headers['Authorization'], 'Bearer nuevo');
  });

  test('no agrega el token en rutas públicas', () async {
    await expectLater(
      dio.post<Object?>(
        '/auth/login',
        options: Options(extra: RequestFlags.public),
      ),
      throwsA(isA<DioException>()),
    );
    expect(adapter.requests.single.headers['Authorization'], isNull);
  });

  test('ante un 401 renueva una vez y reintenta con el token nuevo', () async {
    final response = await dio.get<Object?>('/protegida');

    expect(response.statusCode, 200);
    expect(refreshCalls, 1);
    expect(adapter.requests, hasLength(2));
    expect(adapter.requests.last.headers['Authorization'], 'Bearer nuevo');
  });

  test('candado: 401 simultáneos comparten UNA sola renovación', () async {
    final responses = await Future.wait([
      dio.get<Object?>('/a'),
      dio.get<Object?>('/b'),
      dio.get<Object?>('/c'),
    ]);

    expect(responses.map((r) => r.statusCode), everyElement(200));
    expect(refreshCalls, 1);
  });

  test(
    'si otra petición ya renovó el token, reintenta sin renovar de nuevo',
    () async {
      // La petición sale con el token viejo, pero al volver el holder ya tiene el nuevo.
      adapter.handler = (options) async {
        tokens.token = 'nuevo';
        return server.handle(options);
      };
      final response = await dio.get<Object?>('/protegida');
      expect(response.statusCode, 200);
      expect(refreshCalls, 0);
    },
  );

  test('un 401 en una ruta pública (login) NO dispara renovación', () async {
    await expectLater(
      dio.post<Object?>(
        '/auth/login',
        options: Options(extra: RequestFlags.public),
      ),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          401,
        ),
      ),
    );
    expect(refreshCalls, 0);
  });

  test(
    'CA-12: si la renovación dice que la sesión expiró, avisa y propaga el 401',
    () async {
      refreshBehavior = () async => throw const Failure.sessionExpired();

      await expectLater(
        dio.get<Object?>('/protegida'),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.statusCode,
            'status',
            401,
          ),
        ),
      );
      await flushEvents();
      expect(expiredEvents, 1);
      expect(adapter.requests, hasLength(1));
    },
  );

  test(
    'sin red durante la renovación: error de conexión y la sesión NO expira',
    () async {
      refreshBehavior = () async => throw const Failure.network();

      await expectLater(
        dio.get<Object?>('/protegida'),
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.connectionError,
          ),
        ),
      );
      await flushEvents();
      expect(expiredEvents, 0);
    },
  );

  test('no entra en bucle si el reintento también recibe 401', () async {
    server.validToken = 'ninguno';

    await expectLater(
      dio.get<Object?>('/protegida'),
      throwsA(isA<DioException>()),
    );
    expect(refreshCalls, 1);
    expect(adapter.requests, hasLength(2));
  });

  test('otros errores pasan sin tocar la sesión', () async {
    adapter.handler = (_) async => FakeResponse(403, errorBody('FORBIDDEN'));
    await expectLater(dio.get<Object?>('/admin'), throwsA(isA<DioException>()));
    expect(refreshCalls, 0);
  });

  test(
    'tras una renovación fallida, la siguiente puede volver a intentar',
    () async {
      refreshBehavior = () async => throw const Failure.network();
      await expectLater(dio.get<Object?>('/a'), throwsA(isA<DioException>()));

      refreshBehavior = () async => tokens.token = 'nuevo';
      final response = await dio.get<Object?>('/b');
      expect(response.statusCode, 200);
      expect(refreshCalls, 2);
    },
  );
}
