import '../../domain/entities/user.dart';

/// Estado global de la sesión. El router decide la pantalla a partir de él (T15).
sealed class SessionState {
  const SessionState();
}

/// Restaurando la sesión al abrir la app → Splash.
final class SessionUnknown extends SessionState {
  const SessionUnknown();
}

final class Authenticated extends SessionState {
  const Authenticated(this.user);

  final User user;
}

enum UnauthenticatedReason {
  /// CA-12: se muestra "Tu sesión expiró, vuelve a iniciar sesión".
  sessionExpired,
}

final class Unauthenticated extends SessionState {
  const Unauthenticated({this.reason});

  final UnauthenticatedReason? reason;
}
