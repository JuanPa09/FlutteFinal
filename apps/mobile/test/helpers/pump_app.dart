import 'package:docagents/app.dart';
import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/core/router/app_router.dart';
import 'package:docagents/features/agents/data/agents_data_providers.dart';
import 'package:docagents/features/agents/domain/repositories/agents_repository.dart';
import 'package:docagents/features/auth/data/auth_data_providers.dart';
import 'package:docagents/features/auth/domain/repositories/auth_repository.dart';
import 'package:docagents/features/catalog/data/catalog_data_providers.dart';
import 'package:docagents/features/catalog/domain/entities/catalog_entities.dart';
import 'package:docagents/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:docagents/features/chat/data/chat_data_providers.dart';
import 'package:docagents/features/chat/domain/repositories/chat_repository.dart';
import 'package:docagents/features/orders/data/orders_data_providers.dart';
import 'package:docagents/features/orders/domain/entities/order_entities.dart';
import 'package:docagents/features/orders/domain/repositories/business_orders_repository.dart';
import 'package:docagents/features/orders/domain/repositories/orders_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'agents_fixtures.dart';
import 'catalog_fixtures.dart';
import 'chat_fixtures.dart';
import 'orders_fixtures.dart';

/// Monta la app completa con repositorios simulados. Ningún widget test hace red real:
/// si no se indica [agentsRepository], el admin ve una lista de agentes vacía.
Future<void> pumpApp(
  WidgetTester tester,
  AuthRepository repository, {
  AgentsRepository? agentsRepository,
  CatalogRepository? catalogRepository,
  ChatRepository? chatRepository,
  OrdersRepository? ordersRepository,
  BusinessOrdersRepository? businessOrdersRepository,
  List<Override> overrides = const [],
  bool settle = true,

  /// Tamaño lógico de la pantalla. Las pantallas largas (detalle del agente) usan
  /// [tallScreen]: sus listas son perezosas y no construyen lo que queda fuera.
  Size? screenSize,
}) async {
  if (screenSize != null) {
    tester.view.physicalSize = screenSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        agentsRepositoryProvider.overrideWithValue(
          agentsRepository ?? emptyAgentsRepository(),
        ),
        catalogRepositoryProvider.overrideWithValue(
          catalogRepository ?? emptyCatalogRepository(),
        ),
        chatRepositoryProvider.overrideWithValue(
          chatRepository ?? emptyChatRepository(),
        ),
        ordersRepositoryProvider.overrideWithValue(
          ordersRepository ?? emptyOrdersRepository(),
        ),
        businessOrdersRepositoryProvider.overrideWithValue(
          businessOrdersRepository ?? emptyBusinessOrdersRepository(),
        ),
        ...overrides,
      ],
      child: const DocAgentsApp(),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

/// Teléfono alto: todo el detalle de un agente cabe sin desplazarse.
const tallScreen = Size(800, 2400);

MockAgentsRepository emptyAgentsRepository() {
  final repository = MockAgentsRepository();
  when(repository.listAgents).thenAnswer((_) async => []);
  return repository;
}

/// Catálogo sin agentes publicados ni favoritos (spec 005).
MockCatalogRepository emptyCatalogRepository() {
  registerCatalogFallbacks();
  final repository = MockCatalogRepository();
  when(
    () => repository.browse(any(), cursor: any(named: 'cursor')),
  ).thenAnswer((_) async => const CatalogPage(items: []));
  when(repository.listFavorites).thenAnswer((_) async => []);
  when(
    () => repository.getAgent(any()),
  ).thenAnswer((_) async => throw const Failure.notFound());
  return repository;
}

ProviderContainer appContainer(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(DocAgentsApp)));

GoRouter appRouter(WidgetTester tester) =>
    appContainer(tester).read(routerProvider);

/// Spec 008: sin pedidos.
MockOrdersRepository emptyOrdersRepository() {
  registerOrdersFallbacks();
  final repository = MockOrdersRepository();
  when(
    () => repository.listOrders(before: any(named: 'before')),
  ).thenAnswer((_) async => const OrdersPage(orders: []));
  when(
    repository.deliveryDefaults,
  ).thenAnswer((_) async => const DeliveryDefaults());
  return repository;
}

/// Spec 009: el admin sin pedidos.
MockBusinessOrdersRepository emptyBusinessOrdersRepository() {
  registerOrdersFallbacks();
  final repository = MockBusinessOrdersRepository();
  when(
    () => repository.listOrders(
      filter: any(named: 'filter'),
      before: any(named: 'before'),
    ),
  ).thenAnswer((_) async => const OrdersPage(orders: []));
  when(repository.pendingCount).thenAnswer((_) async => 0);
  return repository;
}
