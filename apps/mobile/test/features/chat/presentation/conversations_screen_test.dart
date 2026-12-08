import 'dart:async';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/catalog/presentation/catalog_messages.dart';
import 'package:docagents/features/chat/domain/entities/chat_entities.dart';
import 'package:docagents/features/chat/presentation/chat_messages.dart';
import 'package:docagents/features/chat/presentation/screens/chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/chat_fixtures.dart';
import '../../../helpers/pump_app.dart';

ConversationSummary summary(
  String id,
  String name, {
  bool available = true,
  LastMessage? last,
}) => ConversationSummary(
  agentId: id,
  agentName: name,
  businessName: 'Tienda Natural',
  available: available,
  lastMessage: last,
);

void main() {
  late MockAuthRepository auth;
  late MockChatRepository chat;

  setUpAll(registerChatFallbacks);

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasStoredSession()).thenAnswer((_) async => true);
    when(() => auth.refreshSession()).thenAnswer((_) async => consumerUser);
    chat = MockChatRepository();
    when(
      () => chat.getThread(any(), before: any(named: 'before')),
    ).thenAnswer((_) async => chatThread());
  });

  Future<void> openConversations(WidgetTester tester) async {
    await pumpApp(tester, auth, chatRepository: chat);
    await tester.tap(find.text('Conversaciones').last);
    await tester.pumpAndSettle();
  }

  testWidgets('CA-18: en orden, con el negocio, el último mensaje y cuándo', (
    tester,
  ) async {
    final now = DateTime.now();
    when(chat.listConversations).thenAnswer(
      (_) async => [
        summary(
          'a2',
          'Soporte SaaS',
          last: LastMessage(
            role: ChatRole.user,
            text: '¿Cómo cambio mi plan?',
            createdAt: now,
          ),
        ),
        summary(
          'a1',
          'Jabones Sofía',
          last: LastMessage(
            role: ChatRole.assistant,
            text: 'Sí, hacemos envíos.',
            createdAt: now.subtract(const Duration(minutes: 5)),
          ),
        ),
      ],
    );
    await openConversations(tester);

    final first = tester.getTopLeft(find.text('Soporte SaaS'));
    final second = tester.getTopLeft(find.text('Jabones Sofía'));
    expect(first.dy, lessThan(second.dy));
    expect(find.text('Tú: ¿Cómo cambio mi plan?'), findsOneWidget);
    expect(find.text('Sí, hacemos envíos.'), findsOneWidget);
    expect(find.text('de Tienda Natural'), findsNWidgets(2));
    expect(find.text('hace 5 min'), findsOneWidget);
  });

  testWidgets('CA-19: sin conversaciones muestra el mensaje', (tester) async {
    when(chat.listConversations).thenAnswer((_) async => []);
    await openConversations(tester);
    expect(find.text(emptyConversationsMessage), findsOneWidget);
  });

  testWidgets('CA-22: no disponible se ve atenuado y abre el historial', (
    tester,
  ) async {
    when(
      chat.listConversations,
    ).thenAnswer((_) async => [summary('a1', 'Jabones', available: false)]);
    await openConversations(tester);
    expect(find.text('de Tienda Natural · $unavailableLabel'), findsOneWidget);
    expect(find.byType(Opacity), findsWidgets);

    await tester.tap(find.text('Jabones'));
    await tester.pumpAndSettle();
    expect(tester.widget<ChatScreen>(find.byType(ChatScreen)).agentId, 'a1');
  });

  testWidgets('sin conexión: el error con "Reintentar"', (tester) async {
    var fail = true;
    when(chat.listConversations).thenAnswer((_) async {
      if (fail) {
        fail = false;
        throw const Failure.network();
      }
      return [summary('a1', 'Jabones')];
    });
    await openConversations(tester);
    expect(find.textContaining('conexión'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Jabones'), findsOneWidget);
  });

  testWidgets('después de conversar, la lista se actualiza', (tester) async {
    var conversations = <ConversationSummary>[];
    when(chat.listConversations).thenAnswer((_) async => conversations);
    when(
      () => chat.sendMessage(
        any(),
        clientMessageId: any(named: 'clientMessageId'),
        text: any(named: 'text'),
      ),
    ).thenAnswer((_) {
      conversations = [
        summary(
          'a1',
          'Jabones Sofía',
          last: LastMessage(
            role: ChatRole.assistant,
            text: 'Hola',
            createdAt: DateTime.now(),
          ),
        ),
      ];
      return Stream.fromIterable(replyEvents(user: userMessage('u1', 'hola')));
    });
    await openConversations(tester);
    expect(find.text(emptyConversationsMessage), findsOneWidget);

    // Desde Explorar no hay agentes; se abre el chat directamente.
    await tester.tap(find.text('Conversaciones').last);
    unawaited(
      appRouter(tester).push('/consumer/agents/a1/chat', extra: 'hola'),
    );
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Jabones Sofía'), findsOneWidget);
    expect(find.text('Hola'), findsOneWidget);
  });
}
