import '../../../../core/errors/failure.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Resultado de intentar restaurar la sesión al abrir la app.
sealed class RestoredSession {
  const RestoredSession();
}

/// Hay sesión. [offline] indica que se usó el usuario en caché porque no hubo conexión.
final class RestoredUser extends RestoredSession {
  const RestoredUser(this.user, {this.offline = false});

  final User user;
  final bool offline;
}

/// No había sesión guardada.
final class NoSession extends RestoredSession {
  const NoSession();
}

/// Había sesión, pero el servidor la rechazó (CA-12).
final class ExpiredSession extends RestoredSession {
  const ExpiredSession();
}

/// CA-11: al abrir la app, entra sin pedir credenciales si la sesión sigue viva.
///
/// Sin conexión entra con el usuario en caché; la siguiente llamada al servidor
/// validará la sesión (plan 001 §6.4).
class RestoreSession {
  const RestoreSession(this._repository);

  final AuthRepository _repository;

  Future<RestoredSession> call() async {
    if (!await _repository.hasStoredSession()) return const NoSession();

    try {
      return RestoredUser(await _repository.refreshSession());
    } on SessionExpiredFailure {
      return const ExpiredSession();
    } on Failure {
      final cached = await _repository.cachedUser();
      return cached == null
          ? const NoSession()
          : RestoredUser(cached, offline: true);
    }
  }
}
