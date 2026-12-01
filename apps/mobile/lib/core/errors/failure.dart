import 'package:freezed_annotation/freezed_annotation.dart';

part 'failure.freezed.dart';

/// Errores de negocio que la capa de datos entrega a la de presentación.
///
/// Es una unión sellada: un `switch` sobre `Failure` obliga a manejar todos los casos.
/// Los textos que ve el usuario se resuelven en presentación (plan 001 §6.4).
@freezed
sealed class Failure with _$Failure implements Exception {
  /// Sin conexión o el servidor no respondió (CA-16).
  const factory Failure.network() = NetworkFailure;

  /// Correo o contraseña incorrectos (CA-8).
  const factory Failure.invalidCredentials() = InvalidCredentialsFailure;

  /// Ya existe una cuenta con ese correo (CA-4).
  const factory Failure.emailTaken() = EmailTakenFailure;

  /// Cuenta bloqueada por intentos fallidos (CA-9).
  const factory Failure.accountLocked({required Duration retryAfter}) =
      AccountLockedFailure;

  /// La sesión venció o dejó de ser válida (CA-12).
  const factory Failure.sessionExpired() = SessionExpiredFailure;

  /// El servidor rechazó campos del formulario (CA-5).
  const factory Failure.validation({
    @Default({}) Map<String, List<String>> fieldErrors,
  }) = ValidationFailure;

  /// El recurso no existe o no es del usuario (spec 002, CA-22).
  const factory Failure.notFound() = NotFoundFailure;

  /// El servidor rechazó la operación por una regla de negocio identificada por [code]
  /// (p. ej. `AGENT_NAME_TAKEN`). Cada feature traduce sus códigos a mensajes;
  /// [message] es el texto del servidor, que sirve de respaldo.
  const factory Failure.rejected({
    required String code,
    String? message,
    @Default({}) Map<String, Object?> details,
  }) = RejectedFailure;

  /// Cualquier otro error. `message` es solo informativo.
  const factory Failure.unknown({String? message}) = UnknownFailure;
}
