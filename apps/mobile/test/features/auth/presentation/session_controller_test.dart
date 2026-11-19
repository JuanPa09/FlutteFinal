import 'dart:async';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/core/providers.dart';
import 'package:docagents/features/auth/data/auth_data_providers.dart';
import 'package:docagents/features/auth/presentation/controllers/session_controller.dart';
import 'package:docagents/features/auth/presentation/controllers/session_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/auth_fixtures.dart';

void main() {
  late MockAuthRepository repository;

  setUpAll(registerAuthFallbacks);

  setUp(() {
    repository = MockAuthRepository();
    when(() => repository.hasStoredSession()).thenAnswer((_) async => false);
    when(() => repository.clearLocalSession()).thenAnswer((_) async {});
    when(() => repository.logout()).thenAnswer((_) async {});
  });

  ProviderContainer createContainer() => ProviderContainer.test(
    overrides: [authRepositoryProvider.overrideWithValue(repository)],
  );

  /// Espera a que el estado deje de ser `SessionUnknown`.
  Future<SessionState> settled(ProviderContainer container) async {
    final completer = Completer<SessionState>();
    final subscription = container.listen<SessionState>(
      sessionControllerProvider,
      (_, next) {
        if (next is! SessionUnknown && !completer.isCompleted) {
          completer.complete(next);
        }
      },
      fireImmediately: true,
    );
    final state = await completer.future.timeout(const Duration(seconds: 2));
    subscription.close();
    return state;
  }

  group('restauración al abrir la app', () {
    test('empieza en SessionUnknown (Splash)', () {
      final container = createContainer();
      expect(container.read(sessionControllerProvider), isA<SessionUnknown>());
    });

    test(
      'CA-11: con sesión válida queda Authenticated sin pedir credenciales',
      () async {
        when(() => repository.hasStoredSession()).thenAnswer((_) async => true);
        when(
          () => repository.refreshSession(),
        ).thenAnswer((_) async => adminUser);

        final state = await settled(createContainer());
        expect(state, isA<Authenticated>());
        expect((state as Authenticated).user, adminUser);
      },
    );

    test('sin sesión guardada queda Unauthenticated sin motivo', () async {
      final state = await settled(createContainer()) as Unauthenticated;
      expect(state.reason, isNull);
    });

    test('CA-12: sesión rechazada → Unauthenticated(sessionExpired)', () async {
      when(() => repository.hasStoredSession()).thenAnswer((_) async => true);
      when(
        () => repository.refreshSession(),
      ).thenThrow(const Failure.sessionExpired());

      final state = await settled(createContainer()) as Unauthenticated;
      expect(state.reason, UnauthenticatedReason.sessionExpired);
    });
  });

  group('acciones', () {
    test('CA-7: login exitoso → Authenticated', () async {
      when(
        () => repository.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => consumerUser);
      final container = createContainer();
      await settled(container);

      await container
          .read(sessionControllerProvider.notifier)
          .login(email: 'ana@ejemplo.com', password: 'Secreta123');

      expect(container.read(sessionControllerProvider), isA<Authenticated>());
    });

    test('login fallido propaga el Failure y no cambia el estado', () async {
      when(
        () => repository.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(const Failure.invalidCredentials());
      final container = createContainer();
      await settled(container);

      await expectLater(
        container
            .read(sessionControllerProvider.notifier)
            .login(email: 'a', password: 'b'),
        throwsA(const Failure.invalidCredentials()),
      );
      expect(container.read(sessionControllerProvider), isA<Unauthenticated>());
    });

    test('CA-3: registro exitoso → Authenticated', () async {
      when(
        () => repository.register(any()),
      ).thenAnswer((_) async => consumerUser);
      final container = createContainer();
      await settled(container);

      await container
          .read(sessionControllerProvider.notifier)
          .register(consumerRegistration);
      expect(container.read(sessionControllerProvider), isA<Authenticated>());
    });

    test('CA-15: logout → Unauthenticated sin motivo', () async {
      when(() => repository.hasStoredSession()).thenAnswer((_) async => true);
      when(
        () => repository.refreshSession(),
      ).thenAnswer((_) async => consumerUser);
      final container = createContainer();
      await settled(container);

      await container.read(sessionControllerProvider.notifier).logout();

      verify(() => repository.logout()).called(1);
      final state =
          container.read(sessionControllerProvider) as Unauthenticated;
      expect(state.reason, isNull);
    });
  });

  group('expiración durante el uso (CA-12)', () {
    test('un aviso del interceptor cierra la sesión con motivo', () async {
      when(() => repository.hasStoredSession()).thenAnswer((_) async => true);
      when(
        () => repository.refreshSession(),
      ).thenAnswer((_) async => consumerUser);
      final container = createContainer();
      await settled(container);

      container.read(sessionEventsProvider).notifyExpired();
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      final state =
          container.read(sessionControllerProvider) as Unauthenticated;
      expect(state.reason, UnauthenticatedReason.sessionExpired);
      verify(() => repository.clearLocalSession()).called(1);
    });

    test('se ignora si ya no había sesión', () async {
      final container = createContainer();
      await settled(container);

      await container.read(sessionControllerProvider.notifier).expire();

      final state =
          container.read(sessionControllerProvider) as Unauthenticated;
      expect(state.reason, isNull);
      verifyNever(() => repository.clearLocalSession());
    });
  });
}
