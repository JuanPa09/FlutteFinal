import 'dart:async';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/features/agents/data/agents_data_providers.dart';
import 'package:docagents/features/agents/domain/entities/picked_file.dart';
import 'package:docagents/features/agents/domain/entities/source.dart';
import 'package:docagents/features/agents/domain/repositories/file_picker_service.dart';
import 'package:docagents/features/agents/presentation/widgets/source_tile.dart';
import 'package:docagents/features/agents/presentation/widgets/upload_item_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/agents_fixtures.dart';
import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/pump_app.dart';

class FakeFilePicker implements FilePickerService {
  List<PickedFile> next = const [];

  @override
  Future<List<PickedFile>> pickFiles() async => next;
}

PickedFile file(String name, {int size = 2048}) =>
    PickedFile(name: name, path: '/tmp/$name', sizeBytes: size);

void main() {
  late MockAuthRepository auth;
  late MockAgentsRepository agents;
  late FakeFilePicker picker;

  setUpAll(registerAgentsFallbacks);

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasStoredSession()).thenAnswer((_) async => true);
    when(() => auth.refreshSession()).thenAnswer((_) async => adminUser);
    agents = MockAgentsRepository();
    when(() => agents.listAgents()).thenAnswer((_) async => [summary()]);
    when(() => agents.getAgent('a1')).thenAnswer((_) async => detail());
    picker = FakeFilePicker();
  });

  Future<void> openDetail(WidgetTester tester) async {
    await pumpApp(
      tester,
      auth,
      agentsRepository: agents,
      screenSize: tallScreen,
      overrides: [filePickerServiceProvider.overrideWithValue(picker)],
    );
    unawaited(appRouter(tester).push(AppRoutes.agentDetail('a1')));
    await tester.pumpAndSettle();
  }

  void uploadAnswers(
    Future<Source> Function(PickedFile, void Function(int, int)?) answer,
  ) {
    when(
      () => agents.uploadFile(
        'a1',
        any(),
        onProgress: any(named: 'onProgress'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer(
      (i) => answer(
        i.positionalArguments[1] as PickedFile,
        i.namedArguments[#onProgress] as void Function(int, int)?,
      ),
    );
  }

  testWidgets('CA-11/CA-15: sube los archivos elegidos mostrando el progreso', (
    tester,
  ) async {
    final release = Completer<void>();
    final uploaded = fileSource.copyWith(
      id: 'nuevo',
      fileName: 'catalogo-2026.pdf',
      status: SourceStatus.pending,
    );
    uploadAnswers((picked, onProgress) async {
      onProgress?.call(450, 1000);
      await release.future;
      return uploaded;
    });
    picker.next = [file('catalogo-2026.pdf')];
    await openDetail(tester);

    await tester.tap(find.text('Subir archivo'));
    await tester.pump();
    await tester.pump();

    expect(find.text('catalogo-2026.pdf'), findsOneWidget);
    expect(find.text('Subiendo… 45 %'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    // Spec 003: al terminar, la fuente queda Pendiente y la app consulta hasta que está Lista.
    when(() => agents.getAgent('a1')).thenAnswer(
      (_) async =>
          detail(sources: [uploaded.copyWith(status: SourceStatus.ready)]),
    );
    release.complete();
    await tester.pump();
    await tester.pump();

    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(
      find.text('catalogo-2026.pdf'),
      findsOneWidget,
    ); // ahora como fuente guardada
    expect(find.text('Pendiente de procesar'), findsOneWidget);
    expect(find.text('Fuentes (1)'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3)); // un ciclo de consulta
    await tester.pumpAndSettle();
    expect(find.text('Lista'), findsOneWidget);
  });

  testWidgets('CA-12/CA-13: muestra el motivo de los archivos rechazados', (
    tester,
  ) async {
    picker.next = [
      file('foto.png'),
      file('enorme.pdf', size: 30 * 1024 * 1024),
    ];
    await openDetail(tester);

    await tester.tap(find.text('Subir archivo'));
    await tester.pumpAndSettle();

    expect(
      find.text('Formato no permitido. Usa PDF, TXT, Markdown o CSV'),
      findsOneWidget,
    );
    expect(find.text('El archivo supera el máximo de 20 MB'), findsOneWidget);
    verifyNever(
      () => agents.uploadFile(
        any(),
        any(),
        onProgress: any(named: 'onProgress'),
        cancellation: any(named: 'cancellation'),
      ),
    );

    await tester.tap(find.byTooltip('Descartar').first);
    await tester.pumpAndSettle();
    expect(find.text('foto.png'), findsNothing);
  });

  testWidgets(
    'CA-14/CA-15: un fallo del servidor se muestra y se puede reintentar',
    (tester) async {
      var calls = 0;
      uploadAnswers((picked, _) async {
        if (calls++ == 0) {
          throw const Failure.rejected(code: 'FILE_CONTENT_MISMATCH');
        }
        return fileSource.copyWith(id: 'nuevo', fileName: picked.name);
      });
      picker.next = [file('factura.pdf')];
      await openDetail(tester);

      await tester.tap(find.text('Subir archivo'));
      await tester.pumpAndSettle();
      expect(
        find.text('El contenido del archivo no corresponde a su formato'),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Reintentar'));
      await tester.pumpAndSettle();
      expect(
        find.text('El contenido del archivo no corresponde a su formato'),
        findsNothing,
      );
      expect(find.text('Fuentes (1)'), findsOneWidget);
    },
  );

  testWidgets('caso borde: avisa cuántos archivos no caben en el límite', (
    tester,
  ) async {
    when(() => agents.getAgent('a1')).thenAnswer(
      (_) async => detail(
        sources: [
          for (var i = 0; i < 19; i++)
            urlSource.copyWith(id: 'u$i', url: 'https://x.com/$i'),
        ],
      ),
    );
    uploadAnswers(
      (picked, _) async => fileSource.copyWith(id: 'n', fileName: picked.name),
    );
    picker.next = [file('a.pdf'), file('b.pdf'), file('c.pdf')];
    await openDetail(tester);

    await tester.tap(find.text('Subir archivo'));
    await tester.pump();

    expect(
      find.text(
        '2 archivos no se subieron: alcanzaste el máximo de 20 fuentes',
      ),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
  });

  testWidgets('si el usuario cancela el selector no pasa nada', (tester) async {
    picker.next = const [];
    await openDetail(tester);
    await tester.tap(find.text('Subir archivo'));
    await tester.pumpAndSettle();
    expect(find.byType(UploadItemTile), findsNothing);
    expect(find.byType(SourceTile), findsNothing);
  });
}
