import '../../features/auth/domain/entities/role.dart';
import '../../features/auth/presentation/controllers/session_state.dart';
import 'app_routes.dart';

/// Decide a dónde debe ir el usuario según su sesión y su rol.
/// Devuelve `null` si puede quedarse en [location].
///
/// - Restaurando la sesión → Splash.
/// - Sin sesión → solo login o registro.
/// - Con sesión → solo su área; cualquier otra ruta lo lleva a su home (CA-13, CA-14).
String? resolveRedirect(SessionState session, String location) {
  switch (session) {
    case SessionUnknown():
      return location == AppRoutes.splash ? null : AppRoutes.splash;

    case Unauthenticated():
      return AppRoutes.publicRoutes.contains(location) ? null : AppRoutes.login;

    case Authenticated(:final user):
      final home = homeFor(user.role);
      return _isInside(location, home) ? null : home;
  }
}

/// CA-13: cada rol tiene su zona de entrada.
String homeFor(Role role) => switch (role) {
  Role.admin => AppRoutes.admin,
  Role.consumer => AppRoutes.consumer,
};

bool _isInside(String location, String area) =>
    location == area || location.startsWith('$area/');
