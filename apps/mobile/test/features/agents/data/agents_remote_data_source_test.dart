import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/agents/data/datasources/agents_remote_data_source.dart';
import 'package:docagents/features/agents/domain/entities/picked_file.dart';
import 'package:docagents/features/agents/domain/entities/upload_cancellation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_http_adapter.dart';
import 'agents_fixtures.dart';

void main() {
  late FakeHttpAdapter adapter;
  late AgentsRemoteDataSource dataSource;

  setUp(() {
    adapter = FakeHttpAdapter(
      (_) async => const FakeResponse(200, agentDetailJson),
    );
    dataSource = AgentsRemoteDataSource(fakeDio(adapter));
  });

  group('agentes', () {
    test('lista los agentes', () async {
      adapter.handler = (_) async =>
          const FakeResponse(200, [agentSummaryJson]);
      final agents = await dataSource.listAgents();
      expect(adapter.requests.single.path, '/agents');
      expect(agents.single.name, 'Tienda Natural');
      expect(agents.single.updatedAt, DateTime.utc(2026, 11, 30, 12));
    });

    test('crea con datos limpios y omite una descripción vacía', () async {
      await dataSource.createAgent(name: '  Tienda  ', description: '   ');
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.data, {'name': 'Tienda'});
    });

    test('al editar envía la descripción vacía para borrarla (CA-8)', () async {
      await dataSource.updateAgent('a1', name: 'Tienda', description: null);
      final request = adapter.requests.single;
      expect(request.method, 'PATCH');
      expect(request.path, '/agents/a1');
      expect(request.data, {'name': 'Tienda', 'description': ''});
    });

    test('CA-22: un agente ajeno o inexistente → NotFoundFailure', () async {
      adapter.handler = (_) async => FakeResponse(404, errorBody('NOT_FOUND'));
      await expectLater(
        dataSource.getAgent('ajeno'),
        throwsA(const Failure.notFound()),
      );
    });

    test('una regla de negocio → RejectedFailure con su código', () async {
      adapter.handler = (_) async =>
          FakeResponse(409, errorBody('AGENT_NAME_TAKEN'));
      await expectLater(
        dataSource.createAgent(name: 'Tienda'),
        throwsA(
          isA<RejectedFailure>().having(
            (f) => f.code,
            'code',
            'AGENT_NAME_TAKEN',
          ),
        ),
      );
    });

    test('CA-23: sin conexión → NetworkFailure', () async {
      adapter.handler = (_) async => throw connectionError();
      await expectLater(
        dataSource.listAgents(),
        throwsA(const Failure.network()),
      );
    });

    test('una respuesta con otra forma → UnknownFailure', () async {
      adapter.handler = (_) async => const FakeResponse(200, {'ok': true});
      await expectLater(
        dataSource.getAgent('a1'),
        throwsA(isA<UnknownFailure>()),
      );
    });

    test('codifica los ids en la ruta', () async {
      adapter.handler = (_) async => const FakeResponse(204);
      await dataSource.deleteSource('a/1', 's?2');
      expect(adapter.requests.single.uri.path, '/agents/a%2F1/sources/s%3F2');
    });
  });

  group('fuentes', () {
    test('agrega una URL', () async {
      adapter.handler = (_) async => const FakeResponse(201, sourceUrlJson);
      final source = await dataSource.addUrl(
        'a1',
        '  https://docs.ejemplo.com/guia ',
      );
      expect(adapter.requests.single.path, '/agents/a1/sources/urls');
      expect(adapter.requests.single.data, {
        'url': 'https://docs.ejemplo.com/guia',
      });
      expect(source.type, 'URL');
    });

    group('subida de archivos (CA-11, CA-15)', () {
      late File tempFile;

      setUp(() async {
        final dir = await Directory.systemTemp.createTemp('docagents-upload-');
        tempFile = File('${dir.path}/catalogo.pdf')
          ..writeAsBytesSync(utf8.encode('%PDF-1.7 ${'x' * 50000}'));
        addTearDown(() => dir.delete(recursive: true));
      });

      PickedFile picked() => PickedFile(
        name: 'Catálogo Jabón.pdf',
        path: tempFile.path,
        sizeBytes: tempFile.lengthSync(),
      );

      test('envía el archivo como multipart e informa el progreso', () async {
        adapter.handler = (_) async => const FakeResponse(201, sourceFileJson);
        final progress = <double>[];

        final source = await dataSource.uploadFile(
          'a1',
          picked(),
          onProgress: (sent, total) => progress.add(sent / total),
        );

        final request = adapter.requests.single;
        expect(request.path, '/agents/a1/sources/files');
        expect(request.contentType, startsWith('multipart/form-data'));
        final body = latin1.decode(adapter.bodies.single);
        expect(body, contains('name="file"'));
        expect(body, contains('%PDF-1.7'));
        expect(progress, isNotEmpty);
        expect(progress.last, 1.0);
        expect(source.fileName, 'Catálogo.pdf');
      });

      test('una subida cancelada lanza UploadCancelled', () async {
        final release = Completer<void>();
        adapter.handler = (_) async {
          await release.future;
          return const FakeResponse(201, sourceFileJson);
        };
        final cancellation = UploadCancellation();

        final upload = dataSource.uploadFile(
          'a1',
          picked(),
          cancellation: cancellation,
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        cancellation.cancel();

        await expectLater(upload, throwsA(isA<UploadCancelled>()));
        release.complete();
      });

      test(
        'CA-14: contenido rechazado por el servidor → RejectedFailure',
        () async {
          adapter.handler = (_) async =>
              FakeResponse(422, errorBody('FILE_CONTENT_MISMATCH'));
          await expectLater(
            dataSource.uploadFile('a1', picked()),
            throwsA(
              isA<RejectedFailure>().having(
                (f) => f.code,
                'code',
                'FILE_CONTENT_MISMATCH',
              ),
            ),
          );
        },
      );
    });
  });

  test('el cliente base no tiene interceptores que alteren estas pruebas', () {
    expect(
      fakeDio(adapter).interceptors.whereType<QueuedInterceptor>(),
      isEmpty,
    );
  });
}
