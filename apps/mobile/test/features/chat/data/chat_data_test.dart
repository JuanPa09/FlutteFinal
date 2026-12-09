import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:docagents/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:docagents/features/chat/domain/entities/chat_entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_http_adapter.dart';

const agentJson = {
  'id': 'a1',
  'name': 'Jabones Sofía',
  'businessName': 'Tienda Natural',
  'description': 'Jabones artesanales',
  'takesOrders': true,
  'avatarVersion': 'v1',
  'welcomeMessage': '¡Hola!',
  'suggestedQuestions': ['¿Precios?'],
  'available': true,
};

Map<String, Object?> messageJson(
  String id, {
  String role = 'assistant',
  String status = 'complete',
  String text = 'Hola',
  Map<String, Object?>? failure,
}) => {
  'id': id,
  'role': role,
  'text': text,
  'status': status,
  'failure': failure,
  'clientMessageId': role == 'user' ? 'c-$id' : null,
  'createdAt': '2026-12-07T10:00:00.000Z',
};

void main() {
  late FakeHttpAdapter adapter;
  late ChatRepositoryImpl repository;

  setUp(() {
    adapter = FakeHttpAdapter((_) async => const FakeResponse(200));
    repository = ChatRepositoryImpl(ChatRemoteDataSource(fakeDio(adapter)));
  });

  test('historial (CA-2, CA-21): agente, mensajes y cursor', () async {
    adapter.handler = (_) async => FakeResponse(200, {
      'agent': agentJson,
      'messages': [
        messageJson('m1', role: 'user'),
        messageJson(
          'm2',
          status: 'failed',
          text: '',
          failure: {'code': 'AI_UNAVAILABLE', 'message': 'No pudimos'},
        ),
      ],
      'olderCursor': 'm1',
    });
    final thread = await repository.getThread('a1', before: 'm9');

    expect(adapter.requests.single.path, '/chat/conversations/a1');
    expect(adapter.requests.single.queryParameters, {'before': 'm9'});
    expect(thread.agent.available, isTrue);
    expect(thread.agent.suggestedQuestions, ['¿Precios?']);
    expect(thread.olderCursor, 'm1');
    expect(thread.messages.first.role, ChatRole.user);
    expect(thread.messages.first.clientMessageId, 'c-m1');
    expect(thread.messages.last.status, MessageStatus.failed);
    expect(thread.messages.last.failureCode, 'AI_UNAVAILABLE');
    expect(thread.messages.last.failureMessage, 'No pudimos');
  });

  test('un estado desconocido se muestra como completo', () async {
    adapter.handler = (_) async => FakeResponse(200, {
      'agent': agentJson,
      'messages': [messageJson('m1', status: 'archivado')],
    });
    final thread = await repository.getThread('a1');
    expect(thread.messages.single.status, MessageStatus.complete);
    expect(thread.olderCursor, isNull);
  });

  test('Conversaciones (CA-18)', () async {
    adapter.handler = (_) async => const FakeResponse(200, [
      {
        'agent': {
          'id': 'a1',
          'name': 'Jabones',
          'businessName': 'Tienda',
          'avatarVersion': null,
          'available': false,
        },
        'lastMessage': {
          'role': 'assistant',
          'text': 'Hola',
          'createdAt': '2026-12-07T10:00:00.000Z',
        },
      },
      {
        'agent': {
          'id': 'a2',
          'name': 'Otro',
          'businessName': 'X',
          'available': true,
        },
        'lastMessage': null,
      },
    ]);
    final list = await repository.listConversations();
    expect(list.first.agentName, 'Jabones');
    expect(list.first.available, isFalse);
    expect(list.first.lastMessage!.role, ChatRole.assistant);
    expect(list.last.lastMessage, isNull);
  });

  test(
    'enviar (CA-4): eventos en orden y cuerpo con el id del mensaje',
    () async {
      adapter.handler = (_) async => FakeResponse.sse(
        200,
        sseChunks([
          sseEvent('message', messageJson('u1', role: 'user')),
          sseEvent('reply', messageJson('r1', status: 'streaming', text: '')),
          sseEvent('delta', {'text': 'Ho'}),
          ': ping\n\n',
          sseEvent('delta', {'text': 'la'}),
          sseEvent('done', messageJson('r1', text: 'Hola')),
        ]),
      );
      final events = await repository
          .sendMessage('a1', clientMessageId: 'c1', text: 'hola')
          .toList();

      expect(events.map((e) => e.runtimeType), [
        MessageSaved,
        ReplyStarted,
        ReplyDelta,
        ReplyDelta,
        ReplyDone,
      ]);
      expect((events.last as ReplyDone).reply.text, 'Hola');
      final request = adapter.requests.single;
      expect(request.path, '/chat/conversations/a1/messages');
      expect(request.method, 'POST');
      expect(jsonDecode(utf8.decode(adapter.bodies.single)), {
        'clientMessageId': 'c1',
        'text': 'hola',
      });
    },
  );

  test(
    'error de la respuesta (CA-7) llega como ReplyFailed con la fila',
    () async {
      adapter.handler = (_) async => FakeResponse.sse(
        200,
        sseChunks([
          sseEvent('error', {
            'code': 'AI_UNAVAILABLE',
            'message': 'No pudimos generar la respuesta.',
            'reply': messageJson('r1', status: 'failed', text: ''),
          }),
        ]),
      );
      final event =
          (await repository.resumeReply('r1').toList()).single as ReplyFailed;
      expect(event.code, 'AI_UNAVAILABLE');
      expect(event.reply!.status, MessageStatus.failed);
      expect(adapter.requests.single.path, '/chat/messages/r1/stream');
    },
  );

  test(
    'spec 007, CA-9: el evento activity indica si consulta el catálogo',
    () async {
      adapter.handler = (_) async => FakeResponse.sse(
        200,
        sseChunks([
          sseEvent('activity', {'state': 'searching'}),
          sseEvent('activity', {'state': 'writing'}),
          sseEvent('activity', {'state': 'algo-nuevo'}),
          sseEvent('done', messageJson('r1', text: 'Hola')),
        ]),
      );
      final events = await repository.resumeReply('r1').toList();
      expect(events.whereType<ReplyActivity>().map((e) => e.searching), [
        true,
        false,
        false,
      ]);
    },
  );

  test(
    'spec 008, CA-2: el evento proposal y la propuesta del historial',
    () async {
      final proposal = {
        'id': 'p1',
        'status': 'open',
        'items': [
          {
            'productKey': 'vela',
            'name': 'Vela',
            'quantity': 2,
            'unitPrice': '45.00',
            'subtotal': '90.00',
          },
        ],
        'currency': 'GTQ',
        'total': '90.00',
        'expiresAt': '2026-12-09T18:00:00.000Z',
        'changeNote': null,
        'orderId': null,
        'orderNumber': null,
        'test': false,
      };
      adapter.handler = (_) async => FakeResponse.sse(
        200,
        sseChunks([
          sseEvent('proposal', proposal),
          sseEvent('done', {
            ...messageJson('r1', text: 'Listo'),
            'proposal': proposal,
          }),
        ]),
      );
      final events = await repository.resumeReply('r1').toList();
      final event = events.first as ReplyProposal;
      expect(event.proposal.total, '90.00');
      expect(event.proposal.items.single.quantity, 2);
      expect((events.last as ReplyDone).reply.proposal?.id, 'p1');
    },
  );

  test('reanudar (CA-8) entrega lo acumulado', () async {
    adapter.handler = (_) async => FakeResponse.sse(
      200,
      sseChunks([
        sseEvent('snapshot', {'text': 'Hola, '}),
      ]),
    );
    final event = (await repository.resumeReply('r1').toList()).single;
    expect((event as ReplySnapshot).text, 'Hola, ');
  });

  test('un corte a mitad del stream → NetworkFailure', () async {
    final controller = StreamController<Uint8List>();
    adapter.handler = (_) async => FakeResponse.sse(200, controller.stream);
    final stream = repository.sendMessage(
      'a1',
      clientMessageId: 'c1',
      text: 'hola',
    );
    final events = <ReplyEvent>[];
    final done = stream.listen(events.add).asFuture<void>();
    controller.add(
      Uint8List.fromList(utf8.encode(sseEvent('delta', {'text': 'a'}))),
    );
    controller.addError(const SocketExceptionLike());
    await expectLater(done, throwsA(isA<NetworkFailure>()));
    expect(events.single, isA<ReplyDelta>());
  });

  test('rechazos antes del stream: 404, 409 y 429', () async {
    Future<Object?> failureFor(int status, String code) async {
      adapter.handler = (_) async => FakeResponse(status, errorBody(code));
      try {
        await repository
            .sendMessage('a1', clientMessageId: 'c', text: 'x')
            .toList();
      } on Object catch (e) {
        return e;
      }
      return null;
    }

    expect(await failureFor(404, 'NOT_FOUND'), isA<NotFoundFailure>());
    expect(
      await failureFor(409, 'REPLY_IN_PROGRESS'),
      isA<RejectedFailure>().having((f) => f.code, 'code', 'REPLY_IN_PROGRESS'),
    );
    expect(
      await failureFor(429, 'DAILY_LIMIT_REACHED'),
      isA<RejectedFailure>().having(
        (f) => f.code,
        'code',
        'DAILY_LIMIT_REACHED',
      ),
    );
  });

  test('detener (CA-5) y reiniciar (CA-20)', () async {
    adapter.handler = (options) async => options.method == 'POST'
        ? FakeResponse(200, messageJson('r1', status: 'stopped', text: 'Mi'))
        : const FakeResponse(204);
    final stopped = await repository.stopReply('r1');
    expect(stopped.status, MessageStatus.stopped);
    await repository.restartConversation('a1');
    expect(adapter.requests.map((r) => '${r.method} ${r.path}'), [
      'POST /chat/messages/r1/stop',
      'DELETE /chat/conversations/a1',
    ]);
  });

  test('reintentar (CA-7) es un POST con SSE', () async {
    adapter.handler = (_) async => FakeResponse.sse(
      200,
      sseChunks([
        sseEvent('reply', messageJson('r1', status: 'streaming', text: '')),
      ]),
    );
    final events = await repository.retryReply('r1').toList();
    expect(events.single, isA<ReplyStarted>());
    expect(adapter.requests.single.method, 'POST');
    expect(adapter.requests.single.path, '/chat/messages/r1/retry');
  });

  test(
    'prueba del admin (CA-25): envía el historial y "done" sin id',
    () async {
      adapter.handler = (_) async => FakeResponse.sse(
        200,
        sseChunks([
          sseEvent('delta', {'text': 'Hola'}),
          sseEvent('done', {'status': 'stopped', 'text': 'Hola'}),
        ]),
      );
      final events = await repository.testChat('a1', const [
        ChatTurn(role: ChatRole.user, text: 'hola'),
        ChatTurn(role: ChatRole.assistant, text: 'Hola'),
        ChatTurn(role: ChatRole.user, text: '¿y?'),
      ]).toList();
      final done = events.last as ReplyDone;
      expect(done.reply.status, MessageStatus.stopped);
      expect(done.reply.text, 'Hola');
      expect(adapter.requests.single.path, '/agents/a1/test-chat');
      expect(jsonDecode(utf8.decode(adapter.bodies.single)), {
        'messages': [
          {'role': 'user', 'text': 'hola'},
          {'role': 'assistant', 'text': 'Hola'},
          {'role': 'user', 'text': '¿y?'},
        ],
      });
    },
  );
}

/// Un error de E/S cualquiera a mitad del stream.
class SocketExceptionLike implements Exception {
  const SocketExceptionLike();
}
