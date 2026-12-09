import 'dart:async';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/chat/data/chat_data_providers.dart';
import 'package:docagents/features/chat/domain/entities/chat_entities.dart';
import 'package:docagents/features/chat/presentation/chat_messages.dart';
import 'package:docagents/features/chat/presentation/controllers/conversation_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/chat_fixtures.dart';

void main() {
  late MockChatRepository repository;
  late ProviderContainer container;
  late StreamController<ReplyEvent> sendEvents;
  late List<String> sentIds;

  setUpAll(registerChatFallbacks);

  setUp(() {
    repository = MockChatRepository();
    sentIds = [];
    sendEvents = StreamController<ReplyEvent>();
    when(
      () => repository.getThread('a1', before: any(named: 'before')),
    ).thenAnswer((_) async => chatThread());
    when(repository.listConversations).thenAnswer((_) async => []);
    when(
      () => repository.sendMessage(
        any(),
        clientMessageId: any(named: 'clientMessageId'),
        text: any(named: 'text'),
      ),
    ).thenAnswer((i) {
      sentIds.add(i.namedArguments[#clientMessageId] as String);
      return sendEvents.stream;
    });
    container = ProviderContainer(
      overrides: [chatRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  final provider = conversationProvider('a1');
  ConversationController controller() => container.read(provider.notifier);
  ConversationState state() => container.read(provider).requireValue;

  Future<void> load() async {
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
  }

  Future<void> flush() => Future<void>.delayed(Duration.zero);

  test('CA-2: carga el agente y el historial', () async {
    when(
      () => repository.getThread('a1', before: any(named: 'before')),
    ).thenAnswer(
      (_) async =>
          chatThread(messages: [userMessage('u1', 'hola')], olderCursor: 'u1'),
    );
    await load();
    expect(state().agent.name, 'Jabones Sofía');
    expect(state().messages.single.text, 'hola');
    expect(state().olderCursor, 'u1');
  });

  test(
    'CA-4: el mensaje aparece al instante y la respuesta se arma con los fragmentos',
    () async {
      await load();
      controller().send('  ¿Hacen envíos?  ');
      final local = state().messages.single;
      expect(local.status, MessageStatus.sending);
      expect(local.text, '¿Hacen envíos?');
      expect(state().isReplying, isTrue);

      final saved = userMessage('u1', '¿Hacen envíos?');
      sendEvents
        ..add(MessageSaved(saved))
        ..add(
          ReplyStarted(
            chatMessage('r1', text: '', status: MessageStatus.streaming),
          ),
        )
        ..add(const ReplyDelta('Sí, '))
        ..add(const ReplyDelta('a todo el país.'));
      await flush();
      expect(state().messages.map((m) => m.id), ['u1', 'r1']);
      expect(state().messages.last.text, 'Sí, a todo el país.');
      expect(state().messages.last.status, MessageStatus.streaming);

      sendEvents.add(ReplyDone(chatMessage('r1', text: 'Sí, a todo el país.')));
      await sendEvents.close();
      await flush();
      expect(state().messages.last.status, MessageStatus.complete);
      expect(state().isReplying, isFalse);
    },
  );

  test(
    'spec 007, CA-9: consultar el catálogo marca la respuesta en curso',
    () async {
      await load();
      controller().send('¿Tienen lavanda?');
      sendEvents
        ..add(MessageSaved(userMessage('u1', '¿Tienen lavanda?')))
        ..add(
          ReplyStarted(
            chatMessage('r1', text: '', status: MessageStatus.streaming),
          ),
        )
        ..add(const ReplyActivity(searching: true));
      await flush();
      expect(state().messages.last.searchingCatalog, isTrue);

      // El primer fragmento vuelve a "escribiendo".
      sendEvents.add(const ReplyDelta('Sí'));
      await flush();
      expect(state().messages.last.searchingCatalog, isFalse);

      sendEvents
        ..add(const ReplyActivity(searching: true))
        ..add(ReplyDone(chatMessage('r1', text: 'Sí, a Q45')));
      await flush();
      expect(state().messages.last.searchingCatalog, isFalse);
      expect(state().messages.last.text, 'Sí, a Q45');
    },
  );

  test(
    'spec 007: un corte durante la consulta no deja el aviso puesto',
    () async {
      await load();
      controller().send('hola');
      sendEvents
        ..add(MessageSaved(userMessage('u1', 'hola')))
        ..add(
          ReplyStarted(
            chatMessage('r1', text: '', status: MessageStatus.streaming),
          ),
        )
        ..add(const ReplyActivity(searching: true))
        ..addError(const Failure.network());
      await flush();
      expect(state().messages.last.searchingCatalog, isFalse);
    },
  );

  test('CA-5: mientras responde no se envía otro mensaje', () async {
    await load();
    controller().send('uno');
    controller().send('dos');
    expect(state().messages, hasLength(1));
    verify(
      () => repository.sendMessage(
        any(),
        clientMessageId: any(named: 'clientMessageId'),
        text: any(named: 'text'),
      ),
    ).called(1);
  });

  test('CA-5: "Detener" guarda lo escrito como detenida', () async {
    when(() => repository.stopReply('r1')).thenAnswer(
      (_) async => chatMessage('r1', text: 'Sí', status: MessageStatus.stopped),
    );
    await load();
    controller().send('hola');
    sendEvents
      ..add(MessageSaved(userMessage('u1', 'hola')))
      ..add(
        ReplyStarted(
          chatMessage('r1', text: '', status: MessageStatus.streaming),
        ),
      )
      ..add(const ReplyDelta('Sí'));
    await flush();

    await controller().stop();
    verify(() => repository.stopReply('r1')).called(1);
    expect(state().messages.last.status, MessageStatus.stopped);
    expect(state().isReplying, isFalse);
  });

  test(
    'CA-7: si no llega al servidor queda "No enviado" y se reenvía con el mismo id',
    () async {
      await load();
      controller().send('hola');
      sendEvents.addError(const Failure.network());
      await flush();
      final notSent = state().messages.single;
      expect(notSent.status, MessageStatus.notSent);
      expect(notSent.failureMessage, contains('conexión'));

      sendEvents = StreamController<ReplyEvent>();
      controller().retry(notSent);
      expect(state().messages.single.status, MessageStatus.sending);
      expect(sentIds, hasLength(2));
      expect(sentIds.first, sentIds.last);
    },
  );

  test(
    'CA-24: al llegar al límite, el mensaje no se envía y dice por qué',
    () async {
      await load();
      controller().send('hola');
      sendEvents.addError(
        const Failure.rejected(code: 'DAILY_LIMIT_REACHED', message: 'x'),
      );
      await flush();
      expect(state().messages.single.status, MessageStatus.notSent);
      expect(state().messages.single.failureMessage, dailyLimitMessage);
    },
  );

  test(
    'CA-23: si el agente dejó de estar disponible, el chat queda en solo lectura',
    () async {
      await load();
      controller().send('hola');
      sendEvents.addError(const Failure.notFound());
      await flush();
      expect(state().agent.available, isFalse);
      expect(state().messages.single.failureMessage, chatNotAvailableMessage);
    },
  );

  test('CA-7: una respuesta fallida se reintenta en la misma fila', () async {
    final retried = StreamController<ReplyEvent>();
    when(() => repository.retryReply('r1')).thenAnswer((_) => retried.stream);
    await load();
    controller().send('hola');
    sendEvents
      ..add(MessageSaved(userMessage('u1', 'hola')))
      ..add(
        ReplyStarted(
          chatMessage('r1', text: '', status: MessageStatus.streaming),
        ),
      )
      ..add(const ReplyFailed(code: 'AI_UNAVAILABLE', message: 'No pudimos'));
    await sendEvents.close();
    await flush();
    final failed = state().messages.last;
    expect(failed.status, MessageStatus.failed);
    expect(failed.failureMessage, 'No pudimos');

    controller().retry(failed);
    retried
      ..add(
        ReplyStarted(
          chatMessage('r1', text: '', status: MessageStatus.streaming),
        ),
      )
      ..add(const ReplyDelta('Hola'))
      ..add(ReplyDone(chatMessage('r1', text: 'Hola')));
    await retried.close();
    await flush();
    expect(state().messages.map((m) => m.id), ['u1', 'r1']);
    expect(state().messages.last.status, MessageStatus.complete);
  });

  test(
    'CA-8: si se corta a mitad, "Reintentar" se reengancha en vez de pedir otra',
    () async {
      when(() => repository.resumeReply('r1')).thenAnswer(
        (_) => Stream.fromIterable([
          const ReplySnapshot('Hola, '),
          const ReplyDelta('¿qué tal?'),
          ReplyDone(chatMessage('r1', text: 'Hola, ¿qué tal?')),
        ]),
      );
      await load();
      controller().send('hola');
      sendEvents
        ..add(MessageSaved(userMessage('u1', 'hola')))
        ..add(
          ReplyStarted(
            chatMessage('r1', text: '', status: MessageStatus.streaming),
          ),
        )
        ..add(const ReplyDelta('Hola'))
        ..addError(const Failure.network());
      await flush();
      final lost = state().messages.last;
      expect(lost.failureCode, connectionLostCode);

      controller().retry(lost);
      await flush();
      verify(() => repository.resumeReply('r1')).called(1);
      verifyNever(() => repository.retryReply(any()));
      expect(state().messages.last.text, 'Hola, ¿qué tal?');
      expect(state().messages.last.status, MessageStatus.complete);
    },
  );

  test('CA-8: al abrir con una respuesta a medias, se reanuda sola', () async {
    when(
      () => repository.getThread('a1', before: any(named: 'before')),
    ).thenAnswer(
      (_) async => chatThread(
        messages: [
          userMessage('u1', 'hola'),
          chatMessage('r1', text: '', status: MessageStatus.streaming),
        ],
      ),
    );
    final resumed = StreamController<ReplyEvent>();
    when(() => repository.resumeReply('r1')).thenAnswer((_) => resumed.stream);
    await load();
    await flush();
    verify(() => repository.resumeReply('r1')).called(1);
    resumed.add(const ReplySnapshot('Mitad de la respuesta'));
    await flush();
    expect(state().messages.last.text, 'Mitad de la respuesta');
    await resumed.close();
  });

  test('CA-21: cargar anteriores los agrega arriba', () async {
    when(() => repository.getThread('a1')).thenAnswer(
      (_) async =>
          chatThread(messages: [userMessage('u3', 'tres')], olderCursor: 'u3'),
    );
    when(() => repository.getThread('a1', before: 'u3')).thenAnswer(
      (_) async => chatThread(
        messages: [userMessage('u1', 'uno'), userMessage('u2', 'dos')],
      ),
    );
    await load();
    await controller().loadOlder();
    expect(state().messages.map((m) => m.text), ['uno', 'dos', 'tres']);
    expect(state().olderCursor, isNull);
  });

  test('CA-20: reiniciar vacía la conversación', () async {
    when(
      () => repository.getThread('a1', before: any(named: 'before')),
    ).thenAnswer(
      (_) async => chatThread(messages: [userMessage('u1', 'hola')]),
    );
    when(() => repository.restartConversation('a1')).thenAnswer((_) async {});
    await load();
    await controller().restart();
    verify(() => repository.restartConversation('a1')).called(1);
    expect(state().messages, isEmpty);
  });
}
