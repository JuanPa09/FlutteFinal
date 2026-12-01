import 'dart:async';

import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/features/agents/domain/entities/agent.dart';
import 'package:docagents/features/agents/domain/entities/source.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/agents_fixtures.dart';
import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late MockAuthRepository auth;
  late MockAgentsRepository agents;

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasStoredSession()).thenAnswer((_) async => true);
    when(() => auth.refreshSession()).thenAnswer((_) async => adminUser);
    agents = MockAgentsRepository();
    when(() => agents.listAgents()).thenAnswer((_) async => [summary()]);
  });

  Future<void> openDetail(WidgetTester tester) async {
    // Pantalla alta: todas las fuentes caben sin desplazarse (el ListView es perezoso).
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, auth, agentsRepository: agents);
    unawaited(appRouter(tester).push(AppRoutes.agentDetail('a1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  AgentDetail withSources(List<Source> sources) => detail(sources: sources);

  testWidgets('CA-1: muestra cada estado de las fuentes', (tester) async {
    when(() => agents.getAgent('a1')).thenAnswer(
      (_) async => withSources([
        fileSource.copyWith(
          id: 's1',
          fileName: 'a.pdf',
          status: SourceStatus.pending,
        ),
        fileSource.copyWith(
          id: 's2',
          fileName: 'b.pdf',
          status: SourceStatus.processing,
        ),
        fileSource.copyWith(
          id: 's3',
          fileName: 'c.pdf',
          status: SourceStatus.ready,
        ),
      ]),
    );
    await openDetail(tester);

    expect(find.text('Pendiente de procesar'), findsOneWidget);
    expect(find.text('Procesando…'), findsOneWidget);
    expect(find.text('Lista'), findsOneWidget);
    expect(find.text('Reintentar'), findsNothing);
  });

  testWidgets(
    'CA-7: una fuente con error muestra el motivo y se puede reintentar',
    (tester) async {
      when(() => agents.getAgent('a1')).thenAnswer(
        (_) async => withSources([
          urlSource.copyWith(
            status: SourceStatus.failed,
            failureCode: 'NO_CONTENT',
          ),
        ]),
      );
      when(() => agents.retrySource('a1', 's1')).thenAnswer((_) async {});
      await openDetail(tester);

      expect(
        find.text('Con error: No pudimos leer contenido en esta página'),
        findsOneWidget,
      );

      await tester.tap(find.text('Reintentar'));
      await tester.pump();

      verify(() => agents.retrySource('a1', 's1')).called(1);
      expect(find.text('Pendiente de procesar'), findsOneWidget);
    },
  );

  testWidgets('CA-6 y CA-8: motivos de seguridad y de límite', (tester) async {
    when(() => agents.getAgent('a1')).thenAnswer(
      (_) async => withSources([
        urlSource.copyWith(
          status: SourceStatus.failed,
          failureCode: 'URL_NOT_ALLOWED',
        ),
        fileSource.copyWith(
          status: SourceStatus.failed,
          failureCode: 'KNOWLEDGE_LIMIT',
        ),
      ]),
    );
    await openDetail(tester);

    expect(
      find.text('Con error: Esta dirección no está permitida'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Con error: La documentación del agente supera el máximo permitido',
      ),
      findsOneWidget,
    );
  });

  testWidgets('CA-2: el estado se actualiza solo, sin recargar', (
    tester,
  ) async {
    final responses = [
      withSources([fileSource.copyWith(status: SourceStatus.processing)]),
      withSources([fileSource.copyWith(status: SourceStatus.ready)]),
    ];
    when(() => agents.getAgent('a1')).thenAnswer(
      (_) async =>
          responses.length > 1 ? responses.removeAt(0) : responses.first,
    );
    await openDetail(tester);
    expect(find.text('Procesando…'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3)); // un ciclo de consulta
    await tester.pump();

    expect(find.text('Lista'), findsOneWidget);
    expect(find.text('Procesando…'), findsNothing);
    // Al terminar ya no consulta más (no quedan temporizadores vivos al cerrar el test).
    await tester.pump(const Duration(seconds: 10));
    verify(() => agents.getAgent('a1')).called(2);
  });
}
