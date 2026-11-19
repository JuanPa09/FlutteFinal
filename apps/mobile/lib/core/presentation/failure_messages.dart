import '../errors/failure.dart';

/// Textos que ve el usuario para cada [Failure] (textos exactos de la spec 001).
///
/// El `switch` es exhaustivo: si se agrega un tipo de Failure, esto no compila
/// hasta darle un mensaje.
String failureMessage(Failure failure) => switch (failure) {
  NetworkFailure() =>
    'No pudimos conectarnos. Revisa tu conexión e inténtalo de nuevo',
  InvalidCredentialsFailure() => 'Correo o contraseña incorrectos',
  EmailTakenFailure() => 'Ya existe una cuenta con este correo',
  AccountLockedFailure(:final retryAfter) =>
    'Demasiados intentos fallidos. Podrás intentarlo de nuevo '
        '${formatWaitTime(retryAfter)}',
  SessionExpiredFailure() => sessionExpiredMessage,
  ValidationFailure() => 'Revisa los campos marcados',
  UnknownFailure() => 'Ocurrió un error inesperado. Inténtalo de nuevo',
};

/// CA-12
const sessionExpiredMessage = 'Tu sesión expiró, vuelve a iniciar sesión';

/// CA-9: "cuánto falta", redondeando hacia arriba a minutos.
String formatWaitTime(Duration wait) {
  if (wait.inSeconds < 60) return 'en menos de un minuto';
  final minutes = (wait.inSeconds / 60).ceil();
  return minutes == 1 ? 'en 1 minuto' : 'en $minutes minutos';
}
