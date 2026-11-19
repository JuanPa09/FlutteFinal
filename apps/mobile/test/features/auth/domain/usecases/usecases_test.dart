import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/auth/domain/entities/registration_data.dart';
import 'package:docagents/features/auth/domain/entities/role.dart';
import 'package:docagents/features/auth/domain/usecases/login.dart';
import 'package:docagents/features/auth/domain/usecases/logout.dart';
import 'package:docagents/features/auth/domain/usecases/register.dart';
import 'package:docagents/features/auth/domain/usecases/restore_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/auth_fixtures.dart';

void main() {
  late MockAuthRepository repository;

  setUpAll(registerAuthFallbacks);
  setUp(() => repository = MockAuthRepository());

  group('RestoreSession (CA-11, CA-12)', () {
    late RestoreSession restore;

    setUp(() {
      restore = RestoreSession(repository);
      when(() => repository.hasStoredSession()).thenAnswer((_) async => true);
    });

    test('sin sesión guardada → NoSession, sin llamar al servidor', () async {
      when(() => repository.hasStoredSession()).thenAnswer((_) async => false);
      expect(await restore(), isA<NoSession>());
      verifyNever(() => repository.refreshSession());
    });

    test('sesión válida → RestoredUser con datos frescos', () async {
      when(
        () => repository.refreshSession(),
      ).thenAnswer((_) async => consumerUser);
      final result = await restore();
      expect(result, isA<RestoredUser>());
      expect((result as RestoredUser).user, consumerUser);
      expect(result.offline, isFalse);
    });

    test('sesión rechazada → ExpiredSession', () async {
      when(
        () => repository.refreshSession(),
      ).thenThrow(const Failure.sessionExpired());
      expect(await restore(), isA<ExpiredSession>());
    });

    test('sin conexión → entra con el usuario en caché (offline)', () async {
      when(
        () => repository.refreshSession(),
      ).thenThrow(const Failure.network());
      when(() => repository.cachedUser()).thenAnswer((_) async => adminUser);
      final result = await restore() as RestoredUser;
      expect(result.user, adminUser);
      expect(result.offline, isTrue);
    });

    test('sin conexión y sin caché → NoSession', () async {
      when(
        () => repository.refreshSession(),
      ).thenThrow(const Failure.network());
      when(() => repository.cachedUser()).thenAnswer((_) async => null);
      expect(await restore(), isA<NoSession>());
    });

    test('error inesperado del servidor → también usa la caché', () async {
      when(
        () => repository.refreshSession(),
      ).thenThrow(const Failure.unknown());
      when(() => repository.cachedUser()).thenAnswer((_) async => consumerUser);
      expect(await restore(), isA<RestoredUser>());
    });
  });

  group('Login (CA-7)', () {
    test('normaliza el correo antes de enviarlo', () async {
      when(
        () => repository.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => consumerUser);
      await Login(repository)(
        email: '  ANA@Ejemplo.com ',
        password: 'Secreta123',
      );
      verify(
        () =>
            repository.login(email: 'ana@ejemplo.com', password: 'Secreta123'),
      ).called(1);
    });

    test('propaga el Failure', () async {
      when(
        () => repository.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(const Failure.invalidCredentials());
      await expectLater(
        Login(repository)(email: 'a', password: 'b'),
        throwsA(const Failure.invalidCredentials()),
      );
    });
  });

  group('Register (CA-2, CA-3)', () {
    test('limpia los datos y descarta el negocio de un consumidor', () async {
      when(
        () => repository.register(any()),
      ).thenAnswer((_) async => consumerUser);
      await Register(repository)(
        const RegistrationData(
          fullName: '  Ana ',
          email: ' ANA@x.com',
          password: 'Secreta123',
          role: Role.consumer,
          businessName: 'No aplica',
        ),
      );
      final sent =
          verify(() => repository.register(captureAny())).captured.single
              as RegistrationData;
      expect(sent.fullName, 'Ana');
      expect(sent.email, 'ana@x.com');
      expect(sent.businessName, isNull);
    });

    test('conserva el negocio de un admin', () async {
      when(() => repository.register(any())).thenAnswer((_) async => adminUser);
      await Register(repository)(
        const RegistrationData(
          fullName: 'Carlos',
          email: 'carlos@tienda.com',
          password: 'Secreta123',
          role: Role.admin,
          businessName: ' Tienda Natural ',
        ),
      );
      final sent =
          verify(() => repository.register(captureAny())).captured.single
              as RegistrationData;
      expect(sent.businessName, 'Tienda Natural');
    });
  });

  test('Logout (CA-15) delega en el repositorio', () async {
    when(() => repository.logout()).thenAnswer((_) async {});
    await Logout(repository)();
    verify(() => repository.logout()).called(1);
  });
}
