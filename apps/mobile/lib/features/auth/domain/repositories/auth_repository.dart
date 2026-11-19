import '../entities/registration_data.dart';
import '../entities/user.dart';

/// Contrato de autenticación. Todas las operaciones lanzan `Failure` cuando fallan.
abstract interface class AuthRepository {
  /// Crea la cuenta e inicia sesión (CA-3).
  Future<User> register(RegistrationData data);

  /// CA-7. Lanza `InvalidCredentialsFailure` o `AccountLockedFailure`.
  Future<User> login({required String email, required String password});

  /// Renueva la sesión guardada con el servidor (CA-11).
  /// Lanza `SessionExpiredFailure` si no hay sesión o ya no es válida (CA-12),
  /// y en ese caso también limpia el dispositivo.
  Future<User> refreshSession();

  /// ¿Hay una sesión guardada en el dispositivo?
  Future<bool> hasStoredSession();

  /// Último usuario guardado, para arrancar sin conexión (plan 001 §6.4).
  Future<User?> cachedUser();

  /// CA-15: avisa al servidor si puede y SIEMPRE limpia el dispositivo.
  Future<void> logout();

  /// Borra la sesión del dispositivo sin llamar al servidor.
  Future<void> clearLocalSession();
}
