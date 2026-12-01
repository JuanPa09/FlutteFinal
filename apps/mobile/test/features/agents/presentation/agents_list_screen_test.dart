import 'dart:async';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/agents/domain/entities/agent.dart';
import 'package:docagents/features/agents/presentation/screens/agent_detail_screen.dart';
import 'package:docagents/features/agents/presentation/screens/agent_form_screen.dart';
import 'package:docagents/features/agents/presentation/screens/agents_list_screen.dart';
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
  });

  Future<void> openAgents(WidgetTester tester) =>
      pumpApp(tester, auth, agentsRepository: agents);

  testWidgets(
    'CA-1: muestra nombre, estado y cantidad de fuentes de cada agente',
    (tester) async {
      when(() => agents.listAgents()).thenAnswer(
        (_) async => [
          summary(id: 'a1', name: 'Tienda Natural', sourceCount: 3),
          summary(
            id: 'a2',
            name: 'Soporte SaaS',
            status: AgentStatus.published,
            sourceCount: 1,
          ),
        ],
      );
      await openAgents(tester);

      expect(find.byType(AgentsListScreen), findsOneWidget);
      expect(find.text('Mis agentes'), findsOneWidget);
      expect(
        find.text('Tienda Natural'),
        findsWidgets,
      ); // nombre del agente y del negocio
      expect(find.text('Soporte SaaS'), findsOneWidget);
      expect(find.text('Borrador'), findsOneWidget);
      expect(find.text('Publicado'), findsOneWidget);
      expect(find.text('3 fuentes'), findsOneWidget);
      expect(find.text('1 fuente'), findsOneWidget);
    },
  );

  testWidgets('CA-2: respeta el orden de última modificación del servidor', (
    tester,
  ) async {
    when(() => agents.listAgents()).thenAnswer(
      (_) async => [
        summary(id: 'a2', name: 'Más reciente'),
        summary(id: 'a1', name: 'Más antiguo'),
      ],
    );
    await openAgents(tester);

    final first = tester.getTopLeft(find.text('Más reciente')).dy;
    final second = tester.getTopLeft(find.text('Más antiguo')).dy;
    expect(first, lessThan(second));
  });

  testWidgets('CA-3: sin agentes muestra el estado vacío y lleva a crear uno', (
    tester,
  ) async {
    when(() => agents.listAgents()).thenAnswer((_) async => []);
    await openAgents(tester);

    expect(find.text('Aún no tienes agentes'), findsOneWidget);
    expect(find.textContaining('Un agente es un asistente'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);

    await tester.tap(find.text('Crear mi primer agente'));
    await tester.pumpAndSettle();
    expect(find.byType(AgentFormScreen), findsOneWidget);
  });

  testWidgets('con agentes, el botón "Nuevo agente" abre el formulario', (
    tester,
  ) async {
    when(() => agents.listAgents()).thenAnswer((_) async => [summary()]);
    await openAgents(tester);

    await tester.tap(find.text('Nuevo agente'));
    await tester.pumpAndSettle();
    expect(find.byType(AgentFormScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(AgentsListScreen), findsOneWidget);
  });

  testWidgets('tocar un agente abre su detalle', (tester) async {
    when(
      () => agents.listAgents(),
    ).thenAnswer((_) async => [summary(id: 'a7', name: 'Tienda')]);
    await openAgents(tester);

    await tester.tap(find.text('Tienda'));
    await tester.pumpAndSettle();

    final detail = tester.widget<AgentDetailScreen>(
      find.byType(AgentDetailScreen),
    );
    expect(detail.agentId, 'a7');
  });

  testWidgets('muestra el negocio del admin en el encabezado', (tester) async {
    when(() => agents.listAgents()).thenAnswer((_) async => []);
    await openAgents(tester);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Tienda Natural'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('CA-23: un error de carga se puede reintentar', (tester) async {
    var calls = 0;
    when(() => agents.listAgents()).thenAnswer((_) async {
      calls++;
      if (calls == 1) throw const Failure.network();
      return [summary()];
    });
    await openAgents(tester);

    expect(
      find.text(
        'No pudimos conectarnos. Revisa tu conexión e inténtalo de nuevo',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('Tienda Natural'), findsWidgets);
    expect(calls, 2);
  });

  testWidgets('deslizar hacia abajo recarga la lista', (tester) async {
    when(() => agents.listAgents()).thenAnswer((_) async => [summary()]);
    await openAgents(tester);

    await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    verify(() => agents.listAgents()).called(2);
  });

  testWidgets('mientras carga muestra un indicador', (tester) async {
    final pending = Completer<List<AgentSummary>>();
    when(() => agents.listAgents()).thenAnswer((_) => pending.future);
    await pumpApp(tester, auth, agentsRepository: agents, settle: false);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.byType(AgentsListScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AgentsListScreen),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );

    pending.complete([]);
    await tester.pumpAndSettle();
  });
}
