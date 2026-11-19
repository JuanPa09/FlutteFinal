import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin_home/presentation/admin_home_screen.dart';
import '../../features/auth/presentation/controllers/session_controller.dart';
import '../../features/auth/presentation/controllers/session_state.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/consumer_home/presentation/consumer_home_screen.dart';
import 'app_routes.dart';
import 'redirect.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Puente Riverpod → go_router: cada cambio de sesión vuelve a evaluar el redirect.
  final session = ValueNotifier<SessionState>(
    ref.read(sessionControllerProvider),
  );
  ref.listen<SessionState>(
    sessionControllerProvider,
    (_, next) => session.value = next,
  );

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: session,
    redirect: (_, state) =>
        resolveRedirect(session.value, state.matchedLocation),
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, _) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.admin,
        builder: (_, _) => const AdminHomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.consumer,
        builder: (_, _) => const ConsumerHomeScreen(),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    session.dispose();
  });
  return router;
});
