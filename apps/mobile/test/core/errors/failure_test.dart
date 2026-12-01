import 'package:docagents/core/errors/failure.dart';
import 'package:flutter_test/flutter_test.dart';

/// Si se agrega un tipo de Failure, este switch deja de compilar:
/// así nos aseguramos de que la UI lo maneje.
String describe(Failure failure) => switch (failure) {
  NetworkFailure() => 'network',
  InvalidCredentialsFailure() => 'invalidCredentials',
  EmailTakenFailure() => 'emailTaken',
  AccountLockedFailure(:final retryAfter) => 'locked ${retryAfter.inMinutes}',
  SessionExpiredFailure() => 'sessionExpired',
  ValidationFailure(:final fieldErrors) => 'validation ${fieldErrors.keys}',
  NotFoundFailure() => 'notFound',
  RejectedFailure(:final code) => 'rejected $code',
  UnknownFailure() => 'unknown',
};

void main() {
  test('el switch sobre Failure es exhaustivo', () {
    expect(
      describe(const Failure.accountLocked(retryAfter: Duration(minutes: 15))),
      'locked 15',
    );
    expect(describe(const Failure.network()), 'network');
  });

  test('igualdad por valor', () {
    expect(
      const Failure.accountLocked(retryAfter: Duration(seconds: 900)),
      const Failure.accountLocked(retryAfter: Duration(minutes: 15)),
    );
    expect(
      const Failure.validation(
        fieldErrors: {
          'email': ['x'],
        },
      ),
      const Failure.validation(
        fieldErrors: {
          'email': ['x'],
        },
      ),
    );
  });

  test('se puede lanzar como excepción', () {
    expect(
      () => throw const Failure.sessionExpired(),
      throwsA(isA<SessionExpiredFailure>()),
    );
  });
}
