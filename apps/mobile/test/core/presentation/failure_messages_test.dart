import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/core/presentation/failure_messages.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('usa los textos exactos de la spec', () {
    expect(
      failureMessage(const Failure.invalidCredentials()),
      'Correo o contraseña incorrectos',
    );
    expect(
      failureMessage(const Failure.emailTaken()),
      'Ya existe una cuenta con este correo',
    );
    expect(
      failureMessage(const Failure.network()),
      'No pudimos conectarnos. Revisa tu conexión e inténtalo de nuevo',
    );
    expect(
      failureMessage(const Failure.sessionExpired()),
      'Tu sesión expiró, vuelve a iniciar sesión',
    );
  });

  test('CA-9: indica cuánto falta para desbloquear', () {
    expect(
      failureMessage(
        const Failure.accountLocked(retryAfter: Duration(minutes: 15)),
      ),
      'Demasiados intentos fallidos. Podrás intentarlo de nuevo en 15 minutos',
    );
  });

  group('formatWaitTime', () {
    test('redondea hacia arriba a minutos', () {
      expect(formatWaitTime(const Duration(seconds: 61)), 'en 2 minutos');
      expect(formatWaitTime(const Duration(seconds: 60)), 'en 1 minuto');
      expect(formatWaitTime(const Duration(seconds: 899)), 'en 15 minutos');
    });

    test('menos de un minuto', () {
      expect(
        formatWaitTime(const Duration(seconds: 30)),
        'en menos de un minuto',
      );
    });
  });
}
