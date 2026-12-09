import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/agents/presentation/screens/admin_shell.dart';
import '../../features/agents/presentation/screens/agent_behavior_screen.dart';
import '../../features/agents/presentation/screens/agent_detail_screen.dart';
import '../../features/agents/presentation/screens/agent_form_screen.dart';
import '../../features/agents/presentation/screens/agent_preview_screen.dart';
import '../../features/agents/presentation/screens/agents_list_screen.dart';
import '../../features/agents/presentation/screens/catalog_screen.dart';
import '../../features/auth/presentation/controllers/session_controller.dart';
import '../../features/auth/presentation/controllers/session_state.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/catalog/presentation/screens/catalog_agent_screen.dart';
import '../../features/catalog/presentation/screens/consumer_shell.dart';
import '../../features/catalog/presentation/screens/explore_screen.dart';
import '../../features/catalog/presentation/screens/favorites_screen.dart';
import '../../features/chat/presentation/screens/chat_screen.dart';
import '../../features/chat/presentation/screens/conversations_screen.dart';
import '../../features/orders/presentation/screens/business_order_detail_screen.dart';
import '../../features/orders/presentation/screens/business_orders_screen.dart';
import '../../features/orders/presentation/screens/order_detail_screen.dart';
import '../../features/orders/presentation/screens/orders_screen.dart';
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
      // Spec 009 (P1): barra inferior del admin con "Agentes" y "Pedidos".
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AdminShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.admin,
                builder: (_, _) => const AgentsListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.adminOrders,
                builder: (_, _) => const BusinessOrdersScreen(),
              ),
            ],
          ),
        ],
      ),
      // Spec 009: el detalle de un pedido, encima de la barra.
      GoRoute(
        path: '${AppRoutes.adminOrders}/:id',
        builder: (_, state) =>
            BusinessOrderDetailScreen(orderId: state.pathParameters['id']!),
      ),
      // Spec 002. Los agentes van encima de la barra. "new" se declara antes que ":id".
      GoRoute(
        path: '${AppRoutes.admin}/agents/new',
        builder: (_, _) => const AgentFormScreen(),
      ),
      GoRoute(
        path: '${AppRoutes.admin}/agents/:id',
        builder: (_, state) =>
            AgentDetailScreen(agentId: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, state) =>
                AgentFormScreen(agentId: state.pathParameters['id']),
          ),
          GoRoute(
            path: 'catalog',
            builder: (_, state) =>
                CatalogScreen(agentId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'behavior',
            builder: (_, state) =>
                AgentBehaviorScreen(agentId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'preview',
            builder: (_, state) =>
                AgentPreviewScreen(agentId: state.pathParameters['id']!),
          ),
          // Spec 009 (CA-2): los pedidos de este agente.
          GoRoute(
            path: 'orders',
            builder: (_, state) =>
                BusinessOrdersScreen(agentId: state.pathParameters['id']),
          ),
        ],
      ),
      // Spec 005 (CA-17): barra inferior; cada pestaña conserva su estado.
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => ConsumerShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.consumer,
                builder: (_, _) => const ExploreScreen(),
              ),
            ],
          ),
          // Spec 006 (CA-18): entre Explorar y Favoritos.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.consumerConversations,
                builder: (_, _) => const ConversationsScreen(),
              ),
            ],
          ),
          // Spec 008 (CA-13): entre Conversaciones y Favoritos.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.consumerOrders,
                builder: (_, _) => const OrdersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.consumerFavorites,
                builder: (_, _) => const FavoritesScreen(),
              ),
            ],
          ),
        ],
      ),
      // Spec 008: el detalle de un pedido, encima del shell.
      GoRoute(
        path: '${AppRoutes.consumerOrders}/:id',
        builder: (_, state) =>
            OrderDetailScreen(orderId: state.pathParameters['id']!),
      ),
      // La ficha va encima del shell, sin barra inferior.
      GoRoute(
        path: '${AppRoutes.consumer}/agents/:id',
        builder: (_, state) =>
            CatalogAgentScreen(agentId: state.pathParameters['id']!),
        routes: [
          // Spec 006: el chat, también sin barra inferior. Una pregunta sugerida de la
          // ficha llega por `extra` (no se reenvía al reconstruir la ruta).
          GoRoute(
            path: 'chat',
            builder: (_, state) => ChatScreen(
              agentId: state.pathParameters['id']!,
              initialQuestion: state.extra is String
                  ? state.extra! as String
                  : null,
            ),
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    session.dispose();
  });
  return router;
});
