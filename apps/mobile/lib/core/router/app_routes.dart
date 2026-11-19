/// Rutas de la app (plan 001 §6.2).
abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const admin = '/admin';
  static const consumer = '/consumer';

  static const publicRoutes = {login, register};
}
