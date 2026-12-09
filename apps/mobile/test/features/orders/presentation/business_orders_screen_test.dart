import 'dart:async';

import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/features/agents/presentation/screens/agents_list_screen.dart';
import 'package:docagents/features/orders/domain/entities/order_entities.dart';
import 'package:docagents/features/orders/presentation/business_orders_messages.dart';
import 'package:docagents/features/orders/presentation/screens/business_order_detail_screen.dart';
import 'package:docagents/features/orders/presentation/screens/business_orders_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/agents_fixtures.dart';
import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/orders_fixtures.dart';
import '../../../helpers/pump_app.dart';

/// Spec 009 (CA-1 a CA-4): la barra del admin y la lista de pedidos.
void main() {
  late MockAuthRepository auth;
  late MockBusinessOrdersRepository orders;
  late MockAgentsRepository agents;

  setUpAll(registerOrdersFallbacks);

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasStoredSession()).thenAnswer((_) async => true);
    when(() => auth.refreshSession()).thenAnswer((_) async => adminUser);
    orders = MockBusinessOrdersRepository();
    when(orders.pendingCount).thenAnswer((_) async => 3);
    when(
      () => orders.listOrders(
        filter: any(named: 'filter'),
        before: any(named: 'before'),
      ),
    ).thenAnswer(
      (_) async => OrdersPage(
        orders: [
          orderSummary(customerName: 'Ana Pérez'),
          orderSummary(
            id: 'o2',
            number: 'P-000002',
            status: OrderStatus.cancelled,
            customerName: 'Luis Gómez',
            agentName: 'Jabones',
          ),
        ],
      ),
    );
    agents = MockAgentsRepository();
    when(agents.listAgents).thenAnswer(
      (_) async => [
        summary(name: 'Velas Aurora'),
        summary(id: 'a2', name: 'Jabones'),
      ],
    );
  });

  Future<void> openOrders(WidgetTester tester, {Size? size}) async {
    await pumpApp(
      tester,
      auth,
      agentsRepository: agents,
      businessOrdersRepository: orders,
      screenSize: size,
    );
    await tester.tap(find.text(businessOrdersTitle));
    await tester.pumpAndSettle();
  }

  OrderFilter lastFilter() =>
      verify(
            () => orders.listOrders(
              filter: captureAny(named: 'filter'),
              before: any(named: 'before'),
            ),
          ).captured.last
          as OrderFilter;

  testWidgets(
    'P1, CA-3: barra con Agentes y Pedidos; la insignia cuenta los Pendientes',
    (tester) async {
      await pumpApp(
        tester,
        auth,
        agentsRepository: agents,
        businessOrdersRepository: orders,
      );
      expect(find.byType(AgentsListScreen), findsOneWidget);
      expect(find.text('Agentes'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);

      when(orders.pendingCount).thenAnswer((_) async => 120);
      await tester.tap(find.text(businessOrdersTitle).last);
      await tester.pumpAndSettle();
      expect(find.byType(BusinessOrdersScreen), findsOneWidget);
      // Abrir la pestaña vuelve a contar.
      expect(find.text('99+'), findsOneWidget);
    },
  );

  testWidgets('CA-3: sin pendientes no hay insignia', (tester) async {
    when(orders.pendingCount).thenAnswer((_) async => 0);
    await openOrders(tester);
    expect(find.byType(Badge), findsWidgets);
    expect(
      tester
          .widgetList<Badge>(find.byType(Badge))
          .every((b) => !b.isLabelVisible),
      isTrue,
    );
  });

  testWidgets(
    'CA-1: cada fila con número, consumidor, agente, total y estado',
    (tester) async {
      await openOrders(tester);
      expect(find.text('P-000001'), findsOneWidget);
      expect(find.textContaining('Ana Pérez · Velas Aurora'), findsOneWidget);
      expect(find.textContaining('Luis Gómez · Jabones'), findsOneWidget);
      expect(find.text('Q 90,00'), findsNWidgets(2));
      expect(find.text('Pendiente'), findsWidgets);
      expect(find.text('Cancelado'), findsWidgets);
      expect(lastFilter(), const OrderFilter());
    },
  );

  testWidgets('CA-2: filtrar por estado y por agente', (tester) async {
    await openOrders(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Pendiente'));
    await tester.pumpAndSettle();
    expect(lastFilter(), const OrderFilter(status: OrderStatus.pending));
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Pendiente'))
          .selected,
      isTrue,
    );

    await tester.tap(find.byType(DropdownButtonFormField<String?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jabones').last);
    await tester.pumpAndSettle();
    expect(
      lastFilter(),
      const OrderFilter(status: OrderStatus.pending, agentId: 'a2'),
    );

    await tester.tap(find.widgetWithText(ChoiceChip, allStatusesLabel));
    await tester.pumpAndSettle();
    expect(lastFilter(), const OrderFilter(agentId: 'a2'));
  });

  testWidgets(
    'CA-4: sin pedidos explica de dónde llegan; con filtro, otro texto',
    (tester) async {
      when(
        () => orders.listOrders(
          filter: any(named: 'filter'),
          before: any(named: 'before'),
        ),
      ).thenAnswer((_) async => const OrdersPage(orders: []));
      await openOrders(tester);
      expect(find.text(emptyBusinessOrdersTitle), findsOneWidget);
      expect(find.text(emptyBusinessOrdersMessage), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Entregado'));
      await tester.pumpAndSettle();
      expect(find.text(emptyFilteredOrdersTitle), findsOneWidget);
    },
  );

  testWidgets('CA-1: "Ver más pedidos" carga la página siguiente', (
    tester,
  ) async {
    when(() => orders.listOrders(filter: any(named: 'filter'))).thenAnswer(
      (_) async => OrdersPage(
        orders: [orderSummary(customerName: 'Ana Pérez')],
        nextCursor: 'o1',
      ),
    );
    when(
      () => orders.listOrders(
        filter: any(named: 'filter'),
        before: 'o1',
      ),
    ).thenAnswer(
      (_) async => OrdersPage(
        orders: [
          orderSummary(id: 'o0', number: 'P-000000', customerName: 'Eva'),
        ],
      ),
    );
    await openOrders(tester);
    await tester.tap(find.text('Ver más pedidos'));
    await tester.pumpAndSettle();
    expect(find.text('P-000000'), findsOneWidget);
    expect(find.text('Ver más pedidos'), findsNothing);
  });

  testWidgets('CA-2: desde un agente, la lista queda fija en ese agente', (
    tester,
  ) async {
    await pumpApp(
      tester,
      auth,
      agentsRepository: agents,
      businessOrdersRepository: orders,
    );
    unawaited(appRouter(tester).push(AppRoutes.agentOrders('a1')));
    await tester.pumpAndSettle();
    expect(find.text('Pedidos de Velas Aurora'), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<String?>), findsNothing);
    expect(lastFilter(), const OrderFilter(agentId: 'a1'));

    await tester.tap(find.widgetWithText(ChoiceChip, 'Enviado'));
    await tester.pumpAndSettle();
    expect(
      lastFilter(),
      const OrderFilter(status: OrderStatus.shipped, agentId: 'a1'),
    );
  });

  testWidgets('tocar un pedido abre su detalle', (tester) async {
    await openOrders(tester);
    await tester.tap(find.text('P-000001'));
    await tester.pumpAndSettle();
    expect(find.byType(BusinessOrderDetailScreen), findsOneWidget);
  });

  testWidgets('no desborda en un teléfono angosto', (tester) async {
    await openOrders(tester, size: const Size(320, 640));
    expect(tester.takeException(), isNull);
  });
}
