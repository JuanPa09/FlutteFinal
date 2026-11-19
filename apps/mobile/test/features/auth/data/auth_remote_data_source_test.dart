import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/core/network/request_flags.dart';
import 'package:docagents/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:docagents/features/auth/domain/entities/registration_data.dart';
import 'package:docagents/features/auth/domain/entities/role.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_http_adapter.dart';

void main() {
  late FakeHttpAdapter adapter;
  late AuthRemoteDataSource dataSource;

  setUp(() {
    adapter = FakeHttpAdapter((_) async => const FakeResponse(200, authJson));
    dataSource = AuthRemoteDataSource(fakeDio(adapter));
  });

  group('register', () {
    test(
      'envía los datos normalizados y marca la petición como pública',
      () async {
        adapter.handler = (_) async => const FakeResponse(201, authJson);
        final response = await dataSource.register(
          const RegistrationData(
            fullName: '  Ana Pérez ',
            email: ' ANA@Ejemplo.com ',
            password: 'Secreta123',
            role: Role.consumer,
            businessName: 'ignorado',
          ),
        );

        final request = adapter.requests.single;
        expect(request.path, '/auth/register');
        expect(request.extra[RequestFlags.skipAuth], isTrue);
        expect(request.data, {
          'fullName': 'Ana Pérez',
          'email': 'ana@ejemplo.com',
          'password': 'Secreta123',
          'role': 'CONSUMER',
        });
        expect(response.accessToken, 'access-1');
        expect(response.user.email, 'ana@ejemplo.com');
      },
    );

    test('CA-2: un admin envía el nombre del negocio', () async {
      await dataSource.register(
        const RegistrationData(
          fullName: 'Carlos',
          email: 'carlos@tienda.com',
          password: 'Secreta123',
          role: Role.admin,
          businessName: ' Tienda Natural ',
        ),
      );
      final body = adapter.requests.single.data as Map<String, Object?>;
      expect(body['role'], 'ADMIN');
      expect(body['businessName'], 'Tienda Natural');
    });

    test('CA-4: correo duplicado → EmailTakenFailure', () async {
      adapter.handler = (_) async =>
          FakeResponse(409, errorBody('EMAIL_TAKEN'));
      await expectLater(
        dataSource.register(
          const RegistrationData(
            fullName: 'Ana',
            email: 'ana@ejemplo.com',
            password: 'Secreta123',
            role: Role.consumer,
          ),
        ),
        throwsA(const Failure.emailTaken()),
      );
    });
  });

  group('login', () {
    test('CA-7: envía credenciales y devuelve la sesión', () async {
      final response = await dataSource.login(
        email: 'Ana@Ejemplo.com',
        password: 'x',
      );
      final request = adapter.requests.single;
      expect(request.path, '/auth/login');
      expect(request.extra[RequestFlags.skipAuth], isTrue);
      expect(
        (request.data as Map<String, Object?>)['email'],
        'ana@ejemplo.com',
      );
      expect(response.refreshToken, 'refresh-1');
    });

    test('CA-8: credenciales inválidas', () async {
      adapter.handler = (_) async =>
          FakeResponse(401, errorBody('INVALID_CREDENTIALS'));
      await expectLater(
        dataSource.login(email: 'a', password: 'b'),
        throwsA(const Failure.invalidCredentials()),
      );
    });

    test('CA-9: cuenta bloqueada', () async {
      adapter.handler = (_) async => FakeResponse(
        423,
        errorBody('ACCOUNT_LOCKED', {'retryAfterSeconds': 900}),
      );
      await expectLater(
        dataSource.login(email: 'a', password: 'b'),
        throwsA(const Failure.accountLocked(retryAfter: Duration(minutes: 15))),
      );
    });

    test('CA-16: sin conexión → NetworkFailure', () async {
      adapter.handler = (_) async => throw connectionError();
      await expectLater(
        dataSource.login(email: 'a', password: 'b'),
        throwsA(const Failure.network()),
      );
    });

    test('una respuesta con forma inesperada → UnknownFailure', () async {
      adapter.handler = (_) async => const FakeResponse(200, {'ok': true});
      await expectLater(
        dataSource.login(email: 'a', password: 'b'),
        throwsA(isA<UnknownFailure>()),
      );
    });
  });

  test('refresh es público y envía el refresh token', () async {
    await dataSource.refresh('refresh-1');
    final request = adapter.requests.single;
    expect(request.path, '/auth/refresh');
    expect(request.extra[RequestFlags.skipAuth], isTrue);
    expect(request.data, {'refreshToken': 'refresh-1'});
  });

  test('logout NO es público (lleva access token)', () async {
    adapter.handler = (_) async => const FakeResponse(204);
    await dataSource.logout('refresh-1');
    final request = adapter.requests.single;
    expect(request.path, '/auth/logout');
    expect(request.extra[RequestFlags.skipAuth], isNull);
  });
}
