import 'dart:async';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/features/orders/domain/entities/order_entities.dart';
import 'package:docagents/features/orders/presentation/orders_messages.dart';
import 'package:docagents/features/orders/presentation/screens/order_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/orders_fixtures.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late MockAuthRepository auth;
  late MockOrdersRepository orders;

  setUpAll(registerOrdersFallbacks);

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasStoredSession()).thenAnswer((_) async => true);
    when(() => auth.refreshSession()).thenAnswer((_) async => consumerUser);
    orders = MockOrdersRepository();
  });

  void serveList(OrdersPage Function(String? before) page) => when(
    () => orders.listOrders(before: any(named: 'before')),
  ).thenAnswer((i) async => page(i.namedArguments[#before] as String?));

  Future<void> openOrders(WidgetTester tester, {Size? size}) async {
    await pumpApp(
      tester,
      auth,
      ordersRepository: orders,
      screenSize: size ?? const Size(400, 900),
    );
    appRouter(tester).go(AppRoutes.consumerOrders);
    await tester.pumpAndSettle();
  }

  testWidgets('CA-13: número, agente y negocio, fecha, total y estado', (
    tester,
  ) async {
    serveList(
      (_) => OrdersPage(
        orders: [
          orderSummary(),
          orderSummary(
            id: 'o2',
            number: 'P-000002',
            status: OrderStatus.delivered,
            total: '1250.50',
          ),
        ],
      ),
    );
    await openOrders(tester);
    expect(find.text(ordersTitle), findsOneWidget);
    expect(find.text('P-000001'), findsOneWidget);
    expect(
      find.textContaining('Velas Aurora · Velas del Lago'),
      findsNWidgets(2),
    );
    expect(find.textContaining('08/12/2026'), findsNWidgets(2));
    expect(find.text('Q 90,00'), findsOneWidget);
    expect(find.text('Q 1.250,50'), findsOneWidget);
    expect(find.text('Pendiente'), findsOneWidget);
    expect(find.text('Entregado'), findsOneWidget);
    expect(find.text(moreOrdersLabel), findsNothing);
  });

  testWidgets('CA-15: sin pedidos explica cómo hacerlos', (tester) async {
    serveList((_) => const OrdersPage(orders: []));
    await openOrders(tester);
    expect(find.text(emptyOrdersTitle), findsOneWidget);
    expect(find.text(emptyOrdersMessage), findsOneWidget);
  });

  testWidgets('CA-13: "Ver más pedidos" carga la página siguiente', (
    tester,
  ) async {
    serveList(
      (before) => before == null
          ? OrdersPage(orders: [orderSummary()], nextCursor: 'o1')
          : OrdersPage(
              orders: [orderSummary(id: 'o2', number: 'P-000002')],
            ),
    );
    await openOrders(tester);
    await tester.tap(find.text(moreOrdersLabel));
    await tester.pumpAndSettle();
    expect(find.text('P-000002'), findsOneWidget);
    expect(find.text(moreOrdersLabel), findsNothing);
    verify(() => orders.listOrders(before: 'o1')).called(1);
  });

  testWidgets('un error se puede reintentar', (tester) async {
    var calls = 0;
    when(() => orders.listOrders(before: any(named: 'before'))).thenAnswer((
      _,
    ) async {
      if (calls++ == 0) throw const Failure.network();
      return OrdersPage(orders: [orderSummary()]);
    });
    await openOrders(tester);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('P-000001'), findsOneWidget);
  });

  testWidgets('CA-14, CA-16: el detalle con productos, entrega y contacto', (
    tester,
  ) async {
    serveList((_) => OrdersPage(orders: [orderSummary()]));
    when(() => orders.getOrder('o1')).thenAnswer((_) async => order());
    await openOrders(tester, size: const Size(400, 1400));
    await tester.tap(find.text('P-000001'));
    await tester.pumpAndSettle();

    expect(find.byType(OrderDetailScreen), findsOneWidget);
    expect(find.text('P-000001'), findsOneWidget);
    expect(find.textContaining('2 × Vela de lavanda'), findsOneWidget);
    expect(find.textContaining('Q 45,00 c/u'), findsOneWidget);
    expect(find.text('Q 90,00'), findsNWidgets(2));
    expect(find.text('Ana Pérez'), findsOneWidget);
    expect(find.text('+502 5555-1234'), findsOneWidget);
    expect(find.text('Zona 10, Ciudad de Guatemala'), findsOneWidget);
    expect(find.text('Nota: Tocar el timbre'), findsOneWidget);
    expect(find.text(cancelNotice('WhatsApp 5555-1234')), findsOneWidget);
  });

  testWidgets(
    'spec 009 (CA-13b, CA-7): un pedido cancelado muestra el motivo y el historial',
    (tester) async {
      serveList(
        (_) =>
            OrdersPage(orders: [orderSummary(status: OrderStatus.cancelled)]),
      );
      when(() => orders.getOrder('o1')).thenAnswer(
        (_) async => order(
          summary: orderSummary(status: OrderStatus.cancelled),
          cancelReason: 'Se agotó la vela de lavanda',
          history: [
            OrderStatusChange(
              status: OrderStatus.pending,
              at: DateTime.utc(2026, 12, 8, 16),
            ),
            OrderStatusChange(
              status: OrderStatus.cancelled,
              at: DateTime.utc(2026, 12, 9, 10),
            ),
          ],
        ),
      );
      await openOrders(tester, size: const Size(400, 1400));
      expect(find.text('Cancelado'), findsOneWidget);
      await tester.tap(find.text('P-000001'));
      await tester.pumpAndSettle();

      expect(
        find.text(cancelledByBusinessMessage('Se agotó la vela de lavanda')),
        findsOneWidget,
      );
      expect(find.text('Historial'), findsOneWidget);
      expect(find.text('Pendiente'), findsOneWidget);
      // El chip y el historial.
      expect(find.text('Cancelado'), findsNWidgets(2));
      // Ya no aplica el aviso de "no se puede cancelar".
      expect(find.text(cancelNotice('WhatsApp 5555-1234')), findsNothing);
    },
  );

  testWidgets('CA-16: sin contacto del negocio, un aviso general', (
    tester,
  ) async {
    when(
      () => orders.getOrder('o1'),
    ).thenAnswer((_) async => order(note: null, fallbackContact: null));
    await pumpApp(tester, auth, ordersRepository: orders);
    unawaited(appRouter(tester).push(AppRoutes.consumerOrder('o1')));
    await tester.pumpAndSettle();
    expect(find.text(cancelNotice(null)), findsOneWidget);
    expect(find.textContaining('Nota:'), findsNothing);
  });

  testWidgets('un pedido que no existe', (tester) async {
    when(() => orders.getOrder('x')).thenThrow(const Failure.notFound());
    await pumpApp(tester, auth, ordersRepository: orders);
    unawaited(appRouter(tester).push(AppRoutes.consumerOrder('x')));
    await tester.pumpAndSettle();
    expect(find.text('No encontramos este pedido'), findsOneWidget);
  });

  testWidgets('no desborda en un teléfono angosto', (tester) async {
    serveList(
      (_) => OrdersPage(
        orders: [
          orderSummary(total: '999999999.99', status: OrderStatus.shipped),
        ],
      ),
    );
    await openOrders(tester, size: const Size(320, 640));
    expect(tester.takeException(), isNull);
  });
}
