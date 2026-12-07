import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:docagents/core/network/sse_client.dart';
import 'package:docagents/core/utils/uuid.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  group('parseSse (plan 006 §4.3)', () {
    test('eventos completos con JSON; ignora los pings', () async {
      final events = await parseSse(
        sseChunks([
          ': ping\n\n',
          sseEvent('delta', {'text': 'Ho'}),
          sseEvent('done', {'id': 'r1'}),
        ]),
      ).toList();
      expect(events.map((e) => e.event), ['delta', 'done']);
      expect(events.first.data, {'text': 'Ho'});
    });

    test(
      'un evento partido entre fragmentos, incluso a mitad de una letra',
      () async {
        final bytes = utf8.encode(sseEvent('delta', {'text': 'Jabón ñandú'}));
        final cut = bytes.indexOf(0xC3) + 1; // dentro de la "ó"
        final events = await parseSse(
          Stream.fromIterable([
            Uint8List.fromList(bytes.sublist(0, 5)),
            Uint8List.fromList(bytes.sublist(5, cut)),
            Uint8List.fromList(bytes.sublist(cut)),
          ]),
        ).toList();
        expect(events.single.data, {'text': 'Jabón ñandú'});
      },
    );

    test(
      'varias líneas data se unen; data que no es JSON queda como texto',
      () async {
        final events = await parseSse(
          sseChunks([
            'event: x\ndata: hola\ndata: mundo\n\n',
            'data: {"a":1}\n\n',
          ]),
        ).toList();
        expect(events[0].event, 'x');
        expect(events[0].data, 'hola\nmundo');
        expect(events[1].event, 'message');
        expect(events[1].data, {'a': 1});
      },
    );
  });

  group('openSse', () {
    test('POST con cuerpo, cabecera Accept y eventos', () async {
      final adapter = FakeHttpAdapter(
        (_) async => FakeResponse.sse(
          200,
          sseChunks([
            sseEvent('delta', {'text': 'a'}),
          ]),
        ),
      );
      final events = await openSse(
        fakeDio(adapter),
        '/chat/x',
        method: 'POST',
        body: {'text': 'hola'},
      ).toList();
      expect(events.single.data, {'text': 'a'});
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.headers['Accept'], 'text/event-stream');
      expect(request.responseType, ResponseType.stream);
      expect(request.receiveTimeout, sseReceiveTimeout);
    });

    test('un error antes del stream llega con su JSON decodificado', () async {
      final adapter = FakeHttpAdapter(
        (_) async => FakeResponse(409, errorBody('REPLY_IN_PROGRESS')),
      );
      await expectLater(
        openSse(fakeDio(adapter), '/chat/x').toList(),
        throwsA(
          isA<DioException>().having(
            (e) => (e.response!.data as Map)['code'],
            'code',
            'REPLY_IN_PROGRESS',
          ),
        ),
      );
    });
  });

  test('newUuidV4: formato v4 y distinto cada vez', () {
    final id = newUuidV4();
    expect(
      id,
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
    expect(newUuidV4(), isNot(id));
  });
}
