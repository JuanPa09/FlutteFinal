import 'dart:async';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/features/chat/domain/entities/chat_entities.dart';
import 'package:docagents/features/orders/domain/entities/order_entities.dart';
import 'package:docagents/features/orders/presentation/orders_messages.dart';
import 'package:docagents/features/orders/presentation/screens/order_detail_screen.dart';
import 'package:docagents/features/orders/presentation/widgets/proposal_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/catalog_fixtures.dart';
import '../../../helpers/chat_fixtures.dart';
import '../../../helpers/orders_fixtures.dart';
import '../../../helpers/pump_app.dart';

/// Spec 008: la propuesta en el chat, la hoja de datos de entrega y sus resultados.
void main() {
  late MockAuthRepository auth;
  late MockChatRepository chat;
  late MockOrdersRepository orders;
  late StreamController<ReplyEvent> events;

  setUpAll(() {
    registerChatFallbacks();
    registerCatalogFallbacks();
    registerOrdersFallbacks();
  });

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasStoredSession()).thenAnswer((_) async => true);
    when(() => auth.refreshSession()).thenAnswer((_) async => consumerUser);
    chat = MockChatRepository();
    orders = MockOrdersRepository();
    events = StreamController<ReplyEvent>();
    when(chat.listConversations).thenAnswer((_) async => []);
    when(
      () => chat.sendMessage(
        any(),
        clientMessageId: any(named: 'clientMessageId'),
        text: any(named: 'text'),
      ),
    ).thenAnswer((_) => events.stream);
    when(orders.deliveryDefaults).thenAnswer(
      (_) async => const DeliveryDefaults(
        phone: '5555-1234',
        address: 'Zona 10, Ciudad de Guatemala',
      ),
    );
    when(
      () => orders.listOrders(before: any(named: 'before')),
    ).thenAnswer((_) async => const OrdersPage(orders: []));
  });

  /// Una conversación cuya última respuesta trae [p].
  void threadWith(OrderProposal p) =>
      when(() => chat.getThread('a1', before: any(named: 'before'))).thenAnswer(
        (_) async => chatThread(
          messages: [
            userMessage('u1', 'Quiero 2 velas de lavanda'),
            chatMessage(
              'r1',
              text: 'Te preparé la propuesta.',
            ).copyWith(proposal: p),
          ],
        ),
      );

  Future<void> openChat(WidgetTester tester) async {
    await pumpApp(
      tester,
      auth,
      chatRepository: chat,
      ordersRepository: orders,
      screenSize: const Size(400, 1000),
    );
    unawaited(appRouter(tester).push(AppRoutes.agentChat('a1')));
    await tester.pumpAndSettle();
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.text(confirmOrderLabel));
    await tester.pumpAndSettle();
    expect(find.text(deliveryTitle), findsOneWidget);
  }

  Future<void> submitSheet(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, confirmOrderLabel).last);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'CA-2: la propuesta llega por el chat y se muestra como tarjeta',
    (tester) async {
      when(
        () => chat.getThread('a1', before: any(named: 'before')),
      ).thenAnswer((_) async => chatThread());
      await openChat(tester);
      await tester.enterText(find.byType(TextField), 'Quiero 2 velas');
      await tester.pump();
      await tester.tap(find.byTooltip('Enviar'));
      await tester.pump();
      events
        ..add(MessageSaved(userMessage('u1', 'Quiero 2 velas')))
        ..add(
          ReplyStarted(
            chatMessage('r1', text: '', status: MessageStatus.streaming),
          ),
        )
        ..add(const ReplyDelta('Te preparé la propuesta.'))
        ..add(ReplyProposal(proposal()));
      await tester.pumpAndSettle();

      expect(find.text(proposalTitle), findsOneWidget);
      expect(find.text('2 × Vela de lavanda\nQ 45,00 c/u'), findsOneWidget);
      expect(find.text('Q 90,00'), findsNWidgets(2)); // subtotal y total
      expect(find.text(confirmOrderLabel), findsOneWidget);
      expect(find.text(discardProposalLabel), findsOneWidget);
    },
  );

  testWidgets(
    'CA-6, CA-11: confirmar con los datos previos crea el pedido y lo enlaza',
    (tester) async {
      threadWith(proposal());
      when(() => orders.confirm('p1', any())).thenAnswer(
        (_) async => order(summary: orderSummary(number: 'P-000123')),
      );
      when(() => orders.getOrder('o1')).thenAnswer((_) async => order());
      await openChat(tester);
      await openSheet(tester);
      // Los datos del último pedido ya están escritos.
      expect(find.text('5555-1234'), findsOneWidget);
      expect(find.text('Zona 10, Ciudad de Guatemala'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, noteLabel),
        'Tocar el timbre',
      );
      await submitSheet(tester);

      verify(
        () => orders.confirm(
          'p1',
          const DeliveryDetails(
            phone: '5555-1234',
            address: 'Zona 10, Ciudad de Guatemala',
            note: 'Tocar el timbre',
          ),
        ),
      ).called(1);
      expect(find.text(orderConfirmedMessage('P-000123')), findsOneWidget);
      expect(find.text('Pedido P-000123 confirmado'), findsOneWidget);
      expect(find.text(confirmOrderLabel), findsNothing);

      await tester.tap(find.text(viewOrderLabel));
      await tester.pumpAndSettle();
      expect(find.byType(OrderDetailScreen), findsOneWidget);
    },
  );

  testWidgets('CA-6b: datos inválidos se explican sin enviar', (tester) async {
    threadWith(proposal());
    await openChat(tester);
    await openSheet(tester);
    await tester.enterText(find.widgetWithText(TextField, phoneLabel), '12');
    await tester.enterText(find.widgetWithText(TextField, addressLabel), ' ');
    await submitSheet(tester);
    expect(
      find.text('Escribe un teléfono válido (de 7 a 20 dígitos)'),
      findsOneWidget,
    );
    expect(find.text('Escribe la dirección de entrega'), findsOneWidget);
    verifyNever(() => orders.confirm(any(), any()));
  });

  testWidgets('CA-6: cancelar con cambios pide confirmación', (tester) async {
    threadWith(proposal());
    await openChat(tester);
    await openSheet(tester);
    await tester.enterText(find.widgetWithText(TextField, noteLabel), 'algo');
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text(discardDeliveryTitle), findsOneWidget);
    await tester.tap(find.text('Descartar').last);
    await tester.pumpAndSettle();
    expect(find.text(deliveryTitle), findsNothing);
    verifyNever(() => orders.confirm(any(), any()));
  });

  testWidgets(
    'CA-7: si cambió un precio, la tarjeta se actualiza y lo explica',
    (tester) async {
      threadWith(proposal());
      when(() => orders.confirm('p1', any())).thenThrow(
        ProposalOutdated(
          code: 'PROPOSAL_CHANGED',
          message: 'La propuesta cambió. Revísala y vuelve a confirmar.',
          proposal: proposal(
            items: const [
              OrderLine(
                name: 'Vela de lavanda',
                quantity: 2,
                unitPrice: '48.00',
                subtotal: '96.00',
              ),
            ],
            total: '96.00',
            changeNote:
                'El precio de Vela de lavanda cambió de Q45,00 a Q48,00.',
          ),
        ),
      );
      await openChat(tester);
      await openSheet(tester);
      await submitSheet(tester);

      expect(find.text(deliveryTitle), findsNothing);
      expect(
        find.text('La propuesta cambió. Revísala y vuelve a confirmar.'),
        findsOneWidget,
      );
      expect(
        find.text('El precio de Vela de lavanda cambió de Q45,00 a Q48,00.'),
        findsOneWidget,
      );
      expect(find.text('Q 96,00'), findsNWidgets(2));
      // Sigue abierta: se puede volver a confirmar.
      expect(find.text(confirmOrderLabel), findsOneWidget);
    },
  );

  testWidgets('RN-8.6: el límite de pendientes se explica', (tester) async {
    threadWith(proposal());
    when(() => orders.confirm('p1', any())).thenThrow(
      const ProposalOutdated(
        code: 'PENDING_LIMIT',
        message: 'Ya tienes 10 pedidos pendientes con este negocio.',
      ),
    );
    await openChat(tester);
    await openSheet(tester);
    await submitSheet(tester);
    expect(
      find.text('Ya tienes 10 pedidos pendientes con este negocio.'),
      findsOneWidget,
    );
  });

  testWidgets('un error de red se muestra en la hoja y se puede reintentar', (
    tester,
  ) async {
    threadWith(proposal());
    when(() => orders.confirm('p1', any())).thenThrow(const Failure.network());
    await openChat(tester);
    await openSheet(tester);
    await submitSheet(tester);
    expect(find.text(deliveryTitle), findsOneWidget);
    expect(find.textContaining('conexión'), findsOneWidget);
  });

  testWidgets('CA-10: descartar', (tester) async {
    threadWith(proposal());
    when(
      () => orders.discard('p1'),
    ).thenAnswer((_) async => proposal(status: ProposalStatus.discarded));
    await openChat(tester);
    await tester.tap(find.text(discardProposalLabel));
    await tester.pumpAndSettle();
    expect(find.text('Descartaste esta propuesta'), findsOneWidget);
    expect(find.text(confirmOrderLabel), findsNothing);
  });

  testWidgets('CA-5, CA-9: reemplazada y vencida no se pueden confirmar', (
    tester,
  ) async {
    when(() => chat.getThread('a1', before: any(named: 'before'))).thenAnswer(
      (_) async => chatThread(
        messages: [
          chatMessage(
            'r1',
            text: 'Primera',
          ).copyWith(proposal: proposal(status: ProposalStatus.replaced)),
          chatMessage('r2', text: 'Segunda').copyWith(
            proposal: proposal(id: 'p2', status: ProposalStatus.expired),
          ),
        ],
      ),
    );
    await openChat(tester);
    expect(
      find.text('Reemplazada por una propuesta más nueva'),
      findsOneWidget,
    );
    expect(
      find.text('Esta propuesta venció; pídele al agente una nueva'),
      findsOneWidget,
    );
    expect(find.text(confirmOrderLabel), findsNothing);
  });

  testWidgets('la tarjeta no desborda en un teléfono angosto', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(320, 640)),
          child: Scaffold(
            body: SingleChildScrollView(
              child: ProposalCard(
                proposal: proposal(
                  items: const [
                    OrderLine(
                      name: 'Vela aromática de lavanda y eucalipto en frasco',
                      quantity: 99,
                      unitPrice: '999999.99',
                      subtotal: '98999999.01',
                    ),
                  ],
                  total: '98999999.01',
                  changeNote: 'El precio cambió.',
                ),
                onConfirm: () {},
                onDiscard: () {},
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
