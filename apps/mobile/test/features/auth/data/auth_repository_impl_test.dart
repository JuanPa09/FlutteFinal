import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/core/network/access_token_holder.dart';
import 'package:docagents/core/storage/secure_session_storage.dart';
import 'package:docagents/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:docagents/features/auth/data/models/auth_response_dto.dart';
import 'package:docagents/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:docagents/features/auth/domain/entities/role.dart';
import 'package:docagents/features/auth/domain/entities/user.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fake_http_adapter.dart';

class MockRemote extends Mock implements AuthRemoteDataSource {}

void main() {
  late MockRemote remote;
  late SecureSessionStorage storage;
  late AccessTokenHolder accessToken;
  late AuthRepositoryImpl repository;

  final session = AuthResponseDto.fromJson(authJson);
  const ana = User(
    id: 'u1',
    email: 'ana@ejemplo.com',
    fullName: 'Ana Pérez',
    role: Role.consumer,
  );

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    remote = MockRemote();
    storage = SecureSessionStorage();
    accessToken = AccessTokenHolder();
    repository = AuthRepositoryImpl(
      remote: remote,
      storage: storage,
      accessToken: accessToken,
    );
  });

  group('login', () {
    test(
      'CA-7: guarda el refresh token en disco y el access token solo en memoria',
      () async {
        when(
          () => remote.login(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) async => session);

        final user = await repository.login(
          email: 'ana@ejemplo.com',
          password: 'x',
        );

        expect(user, ana);
        expect(accessToken.token, 'access-1');
        expect(await storage.readRefreshToken(), 'refresh-1');
        expect(await storage.readUserJson(), isNot(contains('access-1')));
      },
    );

    test('propaga el Failure sin guardar nada', () async {
      when(
        () => remote.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(const Failure.invalidCredentials());

      await expectLater(
        repository.login(email: 'a', password: 'b'),
        throwsA(const Failure.invalidCredentials()),
      );
      expect(await repository.hasStoredSession(), isFalse);
      expect(accessToken.token, isNull);
    });

    test('un rol desconocido en la respuesta → UnknownFailure', () async {
      final weird = AuthResponseDto.fromJson({
        ...authJson,
        'user': {...userJson, 'role': 'SUPERADMIN'},
      });
      when(
        () => remote.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => weird);
      await expectLater(
        repository.login(email: 'a', password: 'b'),
        throwsA(isA<UnknownFailure>()),
      );
    });
  });

  group('refreshSession', () {
    test('CA-11: renueva con el refresh token guardado', () async {
      await storage.save(refreshToken: 'viejo', userJson: '{}');
      when(() => remote.refresh('viejo')).thenAnswer((_) async => session);

      expect(await repository.refreshSession(), ana);
      expect(await storage.readRefreshToken(), 'refresh-1');
      expect(accessToken.token, 'access-1');
    });

    test('CA-12: sin sesión guardada → SessionExpired', () async {
      await expectLater(
        repository.refreshSession(),
        throwsA(const Failure.sessionExpired()),
      );
      verifyNever(() => remote.refresh(any()));
    });

    test('CA-12: si el servidor la rechaza, limpia el dispositivo', () async {
      await storage.save(refreshToken: 'viejo', userJson: '{}');
      accessToken.token = 'access-viejo';
      when(
        () => remote.refresh('viejo'),
      ).thenThrow(const Failure.sessionExpired());

      await expectLater(
        repository.refreshSession(),
        throwsA(const Failure.sessionExpired()),
      );
      expect(await repository.hasStoredSession(), isFalse);
      expect(accessToken.token, isNull);
    });

    test('sin red NO borra la sesión guardada', () async {
      await storage.save(refreshToken: 'viejo', userJson: '{}');
      when(() => remote.refresh('viejo')).thenThrow(const Failure.network());

      await expectLater(
        repository.refreshSession(),
        throwsA(const Failure.network()),
      );
      expect(await repository.hasStoredSession(), isTrue);
    });
  });

  group('cachedUser', () {
    test('devuelve el usuario guardado tras iniciar sesión', () async {
      when(
        () => remote.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => session);
      await repository.login(email: 'a', password: 'b');
      expect(await repository.cachedUser(), ana);
    });

    test('ignora una caché corrupta', () async {
      await storage.save(refreshToken: 'r', userJson: 'no es json');
      expect(await repository.cachedUser(), isNull);
    });
  });

  group('logout (CA-15)', () {
    setUp(() async {
      await storage.save(refreshToken: 'refresh-1', userJson: '{}');
      accessToken.token = 'access-1';
    });

    test('revoca en el servidor y limpia el dispositivo', () async {
      when(() => remote.logout('refresh-1')).thenAnswer((_) async {});
      await repository.logout();
      verify(() => remote.logout('refresh-1')).called(1);
      expect(await repository.hasStoredSession(), isFalse);
      expect(accessToken.token, isNull);
    });

    test('limpia el dispositivo aunque no haya conexión', () async {
      when(() => remote.logout(any())).thenThrow(const Failure.network());
      await repository.logout();
      expect(await repository.hasStoredSession(), isFalse);
      expect(accessToken.token, isNull);
    });
  });
}
