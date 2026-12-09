/// Rutas de la app (plan 001 §6.2, plan 002 §5.3).
abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const admin = '/admin';
  static const consumer = '/consumer';

  static const publicRoutes = {login, register};

  // Spec 002: gestión de agentes (dentro del área del admin).
  static const newAgent = '/admin/agents/new';
  static String agentDetail(String id) => '/admin/agents/$id';
  static String agentEdit(String id) => '/admin/agents/$id/edit';

  // Spec 003
  static String agentCatalog(String id) => '/admin/agents/$id/catalog';

  // Spec 004
  static String agentBehavior(String id) => '/admin/agents/$id/behavior';
  static String agentPreview(String id) => '/admin/agents/$id/preview';

  // Spec 009: pedidos del admin.
  static const adminOrders = '/admin/orders';
  static String adminOrder(String id) => '/admin/orders/$id';
  static String agentOrders(String id) => '/admin/agents/$id/orders';

  // Spec 005: área del consumidor (Explorar es `consumer`).
  static const consumerFavorites = '/consumer/favorites';
  static String catalogAgent(String id) => '/consumer/agents/$id';

  // Spec 006: chat del consumidor.
  static const consumerConversations = '/consumer/conversations';

  // Spec 008: "Mis pedidos" y el detalle de un pedido.
  static const consumerOrders = '/consumer/orders';
  static String consumerOrder(String id) => '/consumer/orders/$id';
  static String agentChat(String id) => '/consumer/agents/$id/chat';
}
