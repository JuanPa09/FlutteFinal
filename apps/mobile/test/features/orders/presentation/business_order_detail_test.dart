import 'dart:async';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/features/orders/domain/entities/order_entities.dart';
import 'package:docagents/features/orders/presentation/business_orders_messages.dart';
import 'package:docagents/features/orders/presentation/controllers/business_order_detail_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/orders_fixtures.dart';
import '../../../helpers/pump_app.dart';

/// Spec 009 (CA-5 a CA-13c): el detalle del admin y sus acciones.
void main() {
  late MockAuthRepository auth;
  late MockBusinessOrdersRepository orders;
  late List<String> dialed;
  late List<String> copied;

  setUpAll(registerOrdersFallbacks);

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasStoredSession()).thenAnswer((_) async => true);
    when(() => auth.refreshSession()).thenAnswer((_) async => adminUser);
    orders = MockBusinessOrdersRepository();
    when(orders.pendingCount).thenAnswer((_) async => 1);
    when(
      () => orders.listOrders(
        filter: any(named: 'filter'),
        before: any(named: 'before'),
      ),
    ).thenAnswer((_) async => const OrdersPage(orders: []));
    when(() => orders.getOrder('o1')).thenAnswer((_) async => businessOrder());
    dialed = [];
    copied = [];
  });

  Future<void> openDetail(WidgetTester tester, {Size? size}) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await pumpApp(
      tester,
      auth,
      businessOrdersRepository: orders,
      screenSize: size ?? const Size(400, 1400),
      overrides: [
        phoneDialerProvider.overrideWithValue((phone) async {
          dialed.add(phone);
          return true;
        }),
      ],
    );
    unawaited(appRouter(tester).push(AppRoutes.adminOrder('o1')));
    await tester.pumpAndSettle();
  }

  Future<void> confirmDialog(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(FilledButton, label).last);
    await tester.pumpAndSettle();
  }

  testWidgets('CA-5, CA-7: datos, productos, entrega e historial', (
    tester,
  ) async {
    when(
      () => orders.getOrder('o1'),
    ).thenAnswer((_) async => businessOrder(status: OrderStatus.confirmed));
    await openDetail(tester);
    expect(find.text('P-000001'), findsOneWidget);
    expect(find.text('Velas Aurora'), findsOneWidget);
    expect(find.text('2 × Vela de lavanda\nQ 45,00 c/u'), findsOneWidget);
    expect(find.text('Q 90,00'), findsNWidgets(2));
    expect(find.text('Ana Pérez'), findsOneWidget);
    expect(find.text('+502 5555-1234'), findsOneWidget);
    expect(find.text('Zona 10, Ciudad de Guatemala'), findsOneWidget);
    expect(find.text('Nota: Tocar el timbre'), findsOneWidget);
    expect(find.text(historySectionTitle), findsOneWidget);
    // El chip y el historial.
    expect(find.text('Confirmado'), findsNWidgets(2));
    expect(find.text('Pendiente'), findsOneWidget);
  });

  testWidgets(
    'CA-8, CA-9: una sola acción; pide confirmación y avanza al siguiente',
    (tester) async {
      when(
        () => orders.advance('o1', OrderStatus.pending),
      ).thenAnswer((_) async => businessOrder(status: OrderStatus.confirmed));
      await openDetail(tester);
      expect(find.text('Marcar como enviado'), findsNothing);

      await tester.tap(find.text('Confirmar pedido'));
      await tester.pumpAndSettle();
      expect(find.text('¿Confirmar el pedido P-000001?'), findsOneWidget);
      expect(find.text(advanceConfirmMessage), findsOneWidget);
      // Cancelar el diálogo no cambia nada.
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      verifyNever(() => orders.advance(any(), any()));

      when(orders.pendingCount).thenAnswer((_) async => 0);
      await tester.tap(find.text('Confirmar pedido'));
      await tester.pumpAndSettle();
      await confirmDialog(tester, 'Confirmar pedido');
      verify(() => orders.advance('o1', OrderStatus.pending)).called(1);
      expect(find.text('Pedido P-000001: Confirmado'), findsOneWidget);
      expect(find.text('Marcar como enviado'), findsOneWidget);
      // CA-3: al volver, la insignia refleja el cambio.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        tester
            .widgetList<Badge>(find.byType(Badge))
            .every((b) => !b.isLabelVisible),
        isTrue,
      );
    },
  );

  testWidgets('CA-9: Enviado → "¿Marcar … como Entregado?"', (tester) async {
    when(
      () => orders.getOrder('o1'),
    ).thenAnswer((_) async => businessOrder(status: OrderStatus.shipped));
    await openDetail(tester);
    // CA-13c: un Enviado ya no se cancela.
    expect(find.text(cancelOrderLabel), findsNothing);
    await tester.tap(find.text('Marcar como entregado'));
    await tester.pumpAndSettle();
    expect(find.text('¿Marcar P-000001 como Entregado?'), findsOneWidget);
  });

  testWidgets('RN-9.2: Entregado y Cancelado no tienen acciones', (
    tester,
  ) async {
    when(() => orders.getOrder('o1')).thenAnswer(
      (_) async => businessOrder(
        status: OrderStatus.cancelled,
        cancelReason: 'Se agotó la vela de lavanda',
      ),
    );
    await openDetail(tester);
    expect(find.byType(FilledButton), findsNothing);
    expect(find.text(cancelOrderLabel), findsNothing);
    expect(
      find.text('$cancelReasonTitle: Se agotó la vela de lavanda'),
      findsOneWidget,
    );
  });

  testWidgets('CA-10: si ya cambió, se ve el estado actual y se explica', (
    tester,
  ) async {
    when(() => orders.advance('o1', OrderStatus.pending)).thenThrow(
      OrderStatusChanged(
        message: 'Este pedido ya está Enviado.',
        order: businessOrder(status: OrderStatus.shipped),
      ),
    );
    await openDetail(tester);
    await tester.tap(find.text('Confirmar pedido'));
    await tester.pumpAndSettle();
    await confirmDialog(tester, 'Confirmar pedido');
    expect(find.text('Este pedido ya está Enviado.'), findsOneWidget);
    expect(find.text('Marcar como entregado'), findsOneWidget);
  });

  testWidgets('sin conexión al avanzar: no cambia y lo dice', (tester) async {
    when(
      () => orders.advance('o1', OrderStatus.pending),
    ).thenThrow(const Failure.network());
    await openDetail(tester);
    await tester.tap(find.text('Confirmar pedido'));
    await tester.pumpAndSettle();
    await confirmDialog(tester, 'Confirmar pedido');
    expect(find.textContaining('conexión'), findsOneWidget);
    expect(find.text('Confirmar pedido'), findsOneWidget);
  });

  group('cancelar (CA-13)', () {
    Future<void> openSheet(WidgetTester tester) async {
      await openDetail(tester);
      await tester.tap(find.text(cancelOrderLabel));
      await tester.pumpAndSettle();
      expect(find.text(cancelSheetTitle('P-000001')), findsOneWidget);
    }

    testWidgets('el motivo es obligatorio y se envía sin espacios', (
      tester,
    ) async {
      when(
        () => orders.cancel('o1', OrderStatus.pending, 'Se agotó'),
      ).thenAnswer(
        (_) async => businessOrder(
          status: OrderStatus.cancelled,
          cancelReason: 'Se agotó',
        ),
      );
      await openSheet(tester);
      await tester.tap(find.widgetWithText(FilledButton, cancelOrderLabel));
      await tester.pumpAndSettle();
      expect(find.text('Escribe el motivo de la cancelación'), findsOneWidget);
      verifyNever(() => orders.cancel(any(), any(), any()));

      await tester.enterText(find.byType(TextField), '  Se agotó  ');
      await tester.tap(find.widgetWithText(FilledButton, cancelOrderLabel));
      await tester.pumpAndSettle();
      verify(
        () => orders.cancel('o1', OrderStatus.pending, 'Se agotó'),
      ).called(1);
      expect(find.text(cancelSheetTitle('P-000001')), findsNothing);
      expect(find.text('Pedido P-000001: Cancelado'), findsOneWidget);
      expect(find.text('$cancelReasonTitle: Se agotó'), findsOneWidget);
      expect(find.text('Confirmar pedido'), findsNothing);
    });

    testWidgets('volver con texto pide descartarlo', (tester) async {
      await openSheet(tester);
      await tester.enterText(find.byType(TextField), 'Agotado');
      await tester.tap(find.text(cancelBackLabel));
      await tester.pumpAndSettle();
      expect(find.text(discardReasonTitle), findsOneWidget);
      await tester.tap(find.text('Descartar'));
      await tester.pumpAndSettle();
      expect(find.text(cancelSheetTitle('P-000001')), findsNothing);
      verifyNever(() => orders.cancel(any(), any(), any()));
    });

    testWidgets('CA-13c: si ya se envió, se cierra y lo explica', (
      tester,
    ) async {
      when(() => orders.cancel('o1', OrderStatus.pending, 'Agotado')).thenThrow(
        OrderStatusChanged(
          message: 'Este pedido ya está Enviado.',
          order: businessOrder(status: OrderStatus.shipped),
        ),
      );
      await openSheet(tester);
      await tester.enterText(find.byType(TextField), 'Agotado');
      await tester.tap(find.widgetWithText(FilledButton, cancelOrderLabel));
      await tester.pumpAndSettle();
      expect(find.text(cancelSheetTitle('P-000001')), findsNothing);
      expect(find.text('Este pedido ya está Enviado.'), findsOneWidget);
      expect(find.text(cancelOrderLabel), findsNothing);
    });
  });

  testWidgets('CA-6: llamar y copiar el teléfono y la dirección', (
    tester,
  ) async {
    await openDetail(tester);
    await tester.tap(find.byTooltip(callLabel));
    await tester.pumpAndSettle();
    expect(dialed, ['+502 5555-1234']);

    await tester.tap(find.byTooltip(copyPhoneLabel));
    await tester.pumpAndSettle();
    expect(find.text(phoneCopiedMessage), findsOneWidget);
    await tester.tap(find.byTooltip(copyAddressLabel));
    await tester.pumpAndSettle();
    expect(copied, ['+502 5555-1234', 'Zona 10, Ciudad de Guatemala']);
  });

  testWidgets('CA-15: un pedido ajeno o inexistente', (tester) async {
    when(() => orders.getOrder('o1')).thenThrow(const Failure.notFound());
    await openDetail(tester);
    expect(find.text('No encontramos este pedido'), findsOneWidget);
  });

  testWidgets('no desborda en un teléfono angosto', (tester) async {
    await openDetail(tester, size: const Size(320, 640));
    expect(tester.takeException(), isNull);
  });
}
