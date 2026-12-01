import 'dart:async';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/agents/data/agents_data_providers.dart';
import 'package:docagents/features/agents/domain/entities/picked_file.dart';
import 'package:docagents/features/agents/domain/entities/source.dart';
import 'package:docagents/features/agents/domain/entities/upload_cancellation.dart';
import 'package:docagents/features/agents/presentation/controllers/agent_detail_controller.dart';
import 'package:docagents/features/agents/presentation/controllers/upload_queue_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/agents_fixtures.dart';

PickedFile file(String name, {int size = 1000}) =>
    PickedFile(name: name, path: '/tmp/$name', sizeBytes: size);

Source sourceFor(PickedFile f) =>
    fileSource.copyWith(id: 'src-${f.name}', fileName: f.name);

/// Deja correr las subidas simuladas (microtareas y temporizadores cortos).
Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  late MockAgentsRepository repository;
  late ProviderContainer container;

  setUpAll(registerAgentsFallbacks);

  setUp(() {
    repository = MockAgentsRepository();
    when(() => repository.getAgent('a1')).thenAnswer((_) async => detail());
    when(() => repository.listAgents()).thenAnswer((_) async => []);
    container = ProviderContainer.test(
      overrides: [agentsRepositoryProvider.overrideWithValue(repository)],
    );
    container.listen(agentDetailProvider('a1'), (_, _) {});
  });

  UploadQueueController queue() =>
      container.read(uploadQueueProvider('a1').notifier);
  List<UploadItem> items() => container.read(uploadQueueProvider('a1'));

  void uploadsSucceed({void Function(int sent, int total)? reportWith}) {
    when(
      () => repository.uploadFile(
        'a1',
        any(),
        onProgress: any(named: 'onProgress'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((invocation) async {
      final picked = invocation.positionalArguments[1] as PickedFile;
      final onProgress =
          invocation.namedArguments[#onProgress] as void Function(int, int)?;
      onProgress?.call(500, 1000);
      onProgress?.call(1000, 1000);
      return sourceFor(picked);
    });
  }

  test(
    'CA-11/CA-15: sube varios archivos de a uno y los agrega al detalle',
    () async {
      await container.read(agentDetailProvider('a1').future);
      final order = <String>[];
      when(
        () => repository.uploadFile(
          'a1',
          any(),
          onProgress: any(named: 'onProgress'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((invocation) async {
        final picked = invocation.positionalArguments[1] as PickedFile;
        order.add('inicio ${picked.name}');
        await Future<void>.delayed(const Duration(milliseconds: 5));
        order.add('fin ${picked.name}');
        return sourceFor(picked);
      });

      final result = queue().enqueue([
        file('a.pdf'),
        file('b.csv'),
      ], currentSourceCount: 0);
      expect(result.queued, 2);
      await settle();

      expect(order, ['inicio a.pdf', 'fin a.pdf', 'inicio b.csv', 'fin b.csv']);
      expect(items(), isEmpty);
      final sources = container.read(agentDetailProvider('a1')).value!.sources;
      expect(sources.map((s) => s.fileName), ['b.csv', 'a.pdf']);
    },
  );

  test('CA-15: informa el progreso mientras sube', () async {
    final release = Completer<void>();
    final progressSeen = <double>[];
    when(
      () => repository.uploadFile(
        'a1',
        any(),
        onProgress: any(named: 'onProgress'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((invocation) async {
      final onProgress =
          invocation.namedArguments[#onProgress] as void Function(int, int);
      onProgress(300, 1000);
      progressSeen.add(items().single.progress);
      await release.future;
      return fileSource;
    });

    queue().enqueue([file('a.pdf')], currentSourceCount: 0);
    await settle();

    expect(items().single.status, UploadStatus.uploading);
    expect(progressSeen.single, closeTo(0.3, 0.001));
    release.complete();
    await settle();
  });

  test('CA-12/CA-13: rechaza localmente formato y tamaño sin subir', () async {
    uploadsSucceed();
    final result = queue().enqueue([
      file('foto.jpg'),
      file('enorme.pdf', size: 21 * 1024 * 1024),
      file('ok.pdf'),
    ], currentSourceCount: 0);
    await settle();

    expect(result.rejected, 2);
    expect(result.queued, 1);
    final rejected = items()
        .where((i) => i.status == UploadStatus.rejected)
        .toList();
    expect(rejected.map((i) => i.rejection), [
      'Formato no permitido. Usa PDF, TXT, Markdown o CSV',
      'El archivo supera el máximo de 20 MB',
    ]);
    verify(
      () => repository.uploadFile(
        'a1',
        any(),
        onProgress: any(named: 'onProgress'),
        cancellation: any(named: 'cancellation'),
      ),
    ).called(1);
  });

  test(
    'CA-15: si uno falla, los demás continúan y el fallido se reintenta',
    () async {
      var attempts = 0;
      when(
        () => repository.uploadFile(
          'a1',
          any(),
          onProgress: any(named: 'onProgress'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((invocation) async {
        final picked = invocation.positionalArguments[1] as PickedFile;
        if (picked.name == 'falla.pdf' && attempts++ == 0) {
          throw const Failure.network();
        }
        return sourceFor(picked);
      });

      queue().enqueue([
        file('falla.pdf'),
        file('bien.pdf'),
      ], currentSourceCount: 0);
      await settle();

      expect(items().single.file.name, 'falla.pdf');
      expect(items().single.status, UploadStatus.failed);
      expect(items().single.failure, const Failure.network());

      queue().retry(items().single.id);
      await settle();
      expect(items(), isEmpty);
    },
  );

  test(
    'CA-21 / caso borde: solo encola los archivos que caben en el límite',
    () async {
      uploadsSucceed();
      final result = queue().enqueue([
        file('a.pdf'),
        file('b.pdf'),
        file('c.pdf'),
      ], currentSourceCount: maxSourcesPerAgent - 1);
      expect(result.queued, 1);
      expect(result.overLimit, 2);
    },
  );

  test(
    'cuenta las subidas en curso para calcular el espacio disponible',
    () async {
      final release = Completer<void>();
      when(
        () => repository.uploadFile(
          'a1',
          any(),
          onProgress: any(named: 'onProgress'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async {
        await release.future;
        return fileSource;
      });

      queue().enqueue([
        file('a.pdf'),
      ], currentSourceCount: maxSourcesPerAgent - 2);
      final second = queue().enqueue([
        file('b.pdf'),
        file('c.pdf'),
      ], currentSourceCount: maxSourcesPerAgent - 2);
      expect(second.queued, 1);
      expect(second.overLimit, 1);
      release.complete();
      await settle();
    },
  );

  test('cancelAll detiene la subida en curso y vacía la cola', () async {
    UploadCancellation? received;
    when(
      () => repository.uploadFile(
        'a1',
        any(),
        onProgress: any(named: 'onProgress'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((invocation) async {
      received = invocation.namedArguments[#cancellation] as UploadCancellation;
      final done = Completer<Source>();
      received!.onCancel(() => done.completeError(const UploadCancelled()));
      return done.future;
    });

    queue().enqueue([file('a.pdf'), file('b.pdf')], currentSourceCount: 0);
    await settle();
    queue().cancelAll();
    await settle();

    expect(received!.isCancelled, isTrue);
    expect(items(), isEmpty);
    verify(
      () => repository.uploadFile(
        'a1',
        any(),
        onProgress: any(named: 'onProgress'),
        cancellation: any(named: 'cancellation'),
      ),
    ).called(1);
  });

  test('eliminar el agente cancela sus subidas (caso borde §6)', () async {
    when(() => repository.deleteAgent('a1')).thenAnswer((_) async {});
    final release = Completer<Source>();
    when(
      () => repository.uploadFile(
        'a1',
        any(),
        onProgress: any(named: 'onProgress'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((invocation) {
      (invocation.namedArguments[#cancellation] as UploadCancellation).onCancel(
        () => release.completeError(const UploadCancelled()),
      );
      return release.future;
    });
    await container.read(agentDetailProvider('a1').future);

    queue().enqueue([file('a.pdf')], currentSourceCount: 0);
    await settle();
    await container.read(agentDetailProvider('a1').notifier).deleteAgent();
    await settle();

    expect(items(), isEmpty);
  });

  test('descartar quita un rechazado o fallido', () {
    queue().enqueue([file('foto.jpg')], currentSourceCount: 0);
    queue().dismiss(items().single.id);
    expect(items(), isEmpty);
  });
}
