import 'dart:async';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/features/chat/domain/entities/chat_entities.dart';
import 'package:docagents/features/chat/presentation/chat_messages.dart';
import 'package:docagents/features/chat/presentation/controllers/conversation_controller.dart';
import 'package:docagents/features/chat/presentation/screens/chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/catalog_fixtures.dart';
import '../../../helpers/chat_fixtures.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late MockAuthRepository auth;
  late MockChatRepository chat;
  late StreamController<ReplyEvent> events;

  setUpAll(() {
    registerChatFallbacks();
    registerCatalogFallbacks();
  });

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasStoredSession()).thenAnswer((_) async => true);
    when(() => auth.refreshSession()).thenAnswer((_) async => consumerUser);
    chat = MockChatRepository();
    events = StreamController<ReplyEvent>();
    when(chat.listConversations).thenAnswer((_) async => []);
    when(
      () => chat.getThread('a1', before: any(named: 'before')),
    ).thenAnswer((_) async => chatThread());
    when(
      () => chat.sendMessage(
        any(),
        clientMessageId: any(named: 'clientMessageId'),
        text: any(named: 'text'),
      ),
    ).thenAnswer((_) => events.stream);
  });

  Future<void> openChat(WidgetTester tester, {Object? extra}) async {
    await pumpApp(tester, auth, chatRepository: chat);
    unawaited(appRouter(tester).push(AppRoutes.agentChat('a1'), extra: extra));
    await tester.pumpAndSettle();
  }

  Future<void> typeAndSend(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(); // el botón se habilita en el siguiente frame
    await tester.tap(find.byTooltip('Enviar'));
    await tester.pump();
  }

  void verifySent(String text) => verify(
    () => chat.sendMessage(
      'a1',
      clientMessageId: any(named: 'clientMessageId'),
      text: text,
    ),
  ).called(1);

  testWidgets(
    'CA-2: sin mensajes, la pantalla de inicio con el negocio y las preguntas',
    (tester) async {
      await openChat(tester);
      expect(find.text('Jabones Sofía'), findsWidgets);
      expect(find.text('de Tienda Natural'), findsWidgets);
      expect(
        find.text('¡Hola! Soy Jabones Sofía. ¿En qué te puedo ayudar?'),
        findsOneWidget,
      );
      expect(find.widgetWithText(ActionChip, '¿Hacen envíos?'), findsOneWidget);
    },
  );

  testWidgets('CA-3: tocar una pregunta sugerida la envía', (tester) async {
    await openChat(tester);
    await tester.tap(find.widgetWithText(ActionChip, '¿Hacen envíos?'));
    await tester.pump();
    verifySent('¿Hacen envíos?');
    expect(find.text('¿Hacen envíos?'), findsOneWidget); // ya como mensaje
  });

  testWidgets(
    'CA-3: la pregunta tocada en la ficha se envía al abrir, una sola vez',
    (tester) async {
      await openChat(tester, extra: '¿Hacen envíos?');
      await tester.pump();
      verifySent('¿Hacen envíos?');
    },
  );

  testWidgets(
    'spec 007, CA-9: "Consultando el catálogo…" y luego la respuesta',
    (tester) async {
      await openChat(tester);
      await typeAndSend(tester, '¿Tienen lavanda?');
      await tester.pump();
      events
        ..add(MessageSaved(userMessage('u1', '¿Tienen lavanda?')))
        ..add(
          ReplyStarted(
            chatMessage('r1', text: '', status: MessageStatus.streaming),
          ),
        )
        ..add(const ReplyActivity(searching: true));
      await tester.pump();
      expect(find.text(catalogSearchLabel), findsOneWidget);
      expect(find.text(typingLabel), findsNothing);

      events.add(const ReplyDelta('Sí, a Q45.'));
      await tester.pump();
      expect(find.text(catalogSearchLabel), findsNothing);
      expect(find.text('Sí, a Q45.', findRichText: true), findsOneWidget);
    },
  );

  testWidgets('CA-4: "Escribiendo…" y luego la respuesta con formato', (
    tester,
  ) async {
    await openChat(tester);
    await typeAndSend(tester, 'hola');
    await tester.pump();
    events
      ..add(MessageSaved(userMessage('u1', 'hola')))
      ..add(
        ReplyStarted(
          chatMessage('r1', text: '', status: MessageStatus.streaming),
        ),
      );
    await tester.pump();
    expect(find.text(typingLabel), findsOneWidget);

    events
      ..add(const ReplyDelta('**Hola**, '))
      ..add(const ReplyDelta('bienvenida.'));
    await tester.pump();
    expect(find.text(typingLabel), findsNothing);
    expect(find.text('Hola, bienvenida.', findRichText: true), findsOneWidget);
    // La bienvenida pasa a ser el primer mensaje.
    expect(
      find.text(
        '¡Hola! Soy Jabones Sofía. ¿En qué te puedo ayudar?',
        findRichText: true,
      ),
      findsOneWidget,
    );
  });

  testWidgets('CA-5: "Detener" guarda la respuesta como detenida', (
    tester,
  ) async {
    when(() => chat.stopReply('r1')).thenAnswer(
      (_) async =>
          chatMessage('r1', text: 'Hola', status: MessageStatus.stopped),
    );
    await openChat(tester);
    await typeAndSend(tester, 'hola');
    events
      ..add(MessageSaved(userMessage('u1', 'hola')))
      ..add(
        ReplyStarted(
          chatMessage('r1', text: '', status: MessageStatus.streaming),
        ),
      )
      ..add(const ReplyDelta('Hola'));
    await tester.pump();
    expect(find.byTooltip('Enviar'), findsNothing);

    await tester.tap(find.byTooltip('Detener'));
    await tester.pumpAndSettle();
    verify(() => chat.stopReply('r1')).called(1);
    expect(find.text(stoppedLabel), findsOneWidget);
    expect(find.byTooltip('Enviar'), findsOneWidget);
  });

  testWidgets(
    'CA-24: al llegar al límite, el mensaje dice por qué no se envió',
    (tester) async {
      await openChat(tester);
      await typeAndSend(tester, 'hola');
      events.addError(const Failure.rejected(code: 'DAILY_LIMIT_REACHED'));
      await tester.pumpAndSettle();
      expect(find.text('$notSentLabel. $dailyLimitMessage'), findsOneWidget);
      expect(find.text(retryLabel), findsOneWidget);
    },
  );

  testWidgets(
    'CA-20: reiniciar pide confirmación y vuelve a la pantalla de inicio',
    (tester) async {
      when(() => chat.getThread('a1', before: any(named: 'before'))).thenAnswer(
        (_) async => chatThread(
          messages: [userMessage('u1', 'hola'), chatMessage('r1')],
        ),
      );
      when(() => chat.restartConversation('a1')).thenAnswer((_) async {});
      await openChat(tester);

      await tester.tap(find.byTooltip('Más opciones'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(restartTitle));
      await tester.pumpAndSettle();
      expect(find.text(restartMessage), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      verifyNever(() => chat.restartConversation(any()));

      await tester.tap(find.byTooltip('Más opciones'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(restartTitle));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reiniciar'));
      await tester.pumpAndSettle();
      verify(() => chat.restartConversation('a1')).called(1);
      expect(find.widgetWithText(ActionChip, '¿Hacen envíos?'), findsOneWidget);
    },
  );

  testWidgets(
    'CA-22: con el agente no disponible, el historial queda en solo lectura',
    (tester) async {
      when(() => chat.getThread('a1', before: any(named: 'before'))).thenAnswer(
        (_) async => chatThread(
          agent: chatAgent(available: false),
          messages: [
            userMessage('u1', 'hola'),
            chatMessage('r1', text: 'Respuesta vieja'),
          ],
        ),
      );
      await openChat(tester);
      expect(find.text('Respuesta vieja', findRichText: true), findsOneWidget);
      expect(find.text(chatNotAvailableMessage), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    },
  );

  testWidgets(
    'CA-22: sin conversación y no disponible → mensaje y volver a Explorar',
    (tester) async {
      when(
        () => chat.getThread('a1', before: any(named: 'before')),
      ).thenAnswer((_) async => throw const Failure.notFound());
      await openChat(tester);
      expect(find.text(chatNotAvailableMessage), findsOneWidget);
      await tester.tap(find.text('Volver a Explorar'));
      await tester.pumpAndSettle();
      expect(find.byType(ChatScreen), findsNothing);
    },
  );

  testWidgets(
    'CA-8: al volver a primer plano se reengancha a la respuesta a medias',
    (tester) async {
      when(() => chat.getThread('a1', before: any(named: 'before'))).thenAnswer(
        (_) async => chatThread(
          messages: [
            userMessage('u1', 'hola'),
            chatMessage('r1', text: '', status: MessageStatus.streaming),
          ],
        ),
      );
      var attempts = 0;
      when(() => chat.resumeReply('r1')).thenAnswer((_) {
        attempts++;
        return attempts == 1
            ? Stream.error(const Failure.network())
            : Stream.fromIterable([
                ReplyDone(chatMessage('r1', text: 'Completa')),
              ]);
      });
      await openChat(tester);
      expect(attempts, 1);

      expect(find.text(connectionLostMessage), findsOneWidget);

      // La app pasa a segundo plano y vuelve: se reengancha sola.
      for (final lifecycle in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(lifecycle);
      }
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(find.text('Completa', findRichText: true), findsOneWidget);
    },
  );
}
