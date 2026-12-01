import 'dart:async';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/features/agents/domain/entities/agent.dart';
import 'package:docagents/features/agents/presentation/agent_messages.dart';
import 'package:docagents/features/agents/presentation/screens/agent_detail_screen.dart';
import 'package:docagents/features/agents/presentation/screens/agent_form_screen.dart';
import 'package:docagents/features/agents/presentation/screens/agents_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/agents_fixtures.dart';
import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/pump_app.dart';

final _name = find.widgetWithText(TextFormField, 'Nombre del agente');
final _description = find.widgetWithText(
  TextFormField,
  'Descripción (opcional)',
);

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

  void createAnswers(Future<AgentDetail> Function() answer) {
    when(
      () => agents.createAgent(
        name: any(named: 'name'),
        description: any(named: 'description'),
      ),
    ).thenAnswer((_) => answer());
  }

  Future<void> openNew(WidgetTester tester) async {
    await pumpApp(tester, auth, agentsRepository: agents);
    unawaited(appRouter(tester).push(AppRoutes.newAgent));
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(FilledButton, label));
    await tester.pump();
  }

  group('crear', () {
    testWidgets('CA-5/CA-6: crea con datos limpios y abre el detalle', (
      tester,
    ) async {
      createAnswers(() async => detail(id: 'nuevo', name: 'Tienda'));
      await openNew(tester);

      await tester.enterText(_name, '  Tienda  ');
      await tester.enterText(_description, '  Catálogo 2026 ');
      await submit(tester, 'Crear agente');
      await tester.pumpAndSettle();

      verify(
        () => agents.createAgent(name: 'Tienda', description: 'Catálogo 2026'),
      ).called(1);
      expect(
        tester
            .widget<AgentDetailScreen>(find.byType(AgentDetailScreen))
            .agentId,
        'nuevo',
      );

      // "Atrás" vuelve a la lista (el formulario fue reemplazado), que se recargó.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(AgentsListScreen), findsOneWidget);
      verify(() => agents.listAgents()).called(2);
    });

    testWidgets('CA-5: valida el nombre antes de enviar', (tester) async {
      await openNew(tester);

      await submit(tester, 'Crear agente');
      expect(find.text('El nombre es obligatorio'), findsOneWidget);

      await tester.enterText(_name, 'Ab');
      await tester.pump();
      expect(
        find.text('El nombre debe tener entre 3 y 60 caracteres'),
        findsOneWidget,
      );
      verifyNever(
        () => agents.createAgent(
          name: any(named: 'name'),
          description: any(named: 'description'),
        ),
      );
    });

    testWidgets('RN-2.3: no se pueden escribir más de 60/300 caracteres', (
      tester,
    ) async {
      await openNew(tester);
      await tester.enterText(_name, 'x' * 80);
      await tester.enterText(_description, 'y' * 400);
      await tester.pump();

      expect(
        tester.widget<TextFormField>(_name).controller!.text,
        hasLength(60),
      );
      expect(
        tester.widget<TextFormField>(_description).controller!.text,
        hasLength(300),
      );
    });

    testWidgets(
      'CA-7: nombre repetido se marca en el campo y se limpia al editar',
      (tester) async {
        createAnswers(
          () async => throw const Failure.rejected(code: 'AGENT_NAME_TAKEN'),
        );
        await openNew(tester);

        await tester.enterText(_name, 'Tienda');
        await submit(tester, 'Crear agente');
        await tester.pumpAndSettle();

        expect(find.text('Ya tienes un agente con ese nombre'), findsOneWidget);
        expect(find.byType(AgentFormScreen), findsOneWidget);

        await tester.enterText(_name, 'Tienda 2');
        await tester.pump();
        expect(find.text('Ya tienes un agente con ese nombre'), findsNothing);
      },
    );

    testWidgets('CA-10: al alcanzar el límite explica el motivo', (
      tester,
    ) async {
      createAnswers(
        () async => throw const Failure.rejected(
          code: 'AGENT_LIMIT_REACHED',
          details: {'max': 20},
        ),
      );
      await openNew(tester);

      await tester.enterText(_name, 'Otro agente');
      await submit(tester, 'Crear agente');
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Alcanzaste el máximo de 20 agentes. Elimina uno para crear otro',
        ),
        findsOneWidget,
      );
    });

    testWidgets('CA-23: sin conexión avisa y conserva lo escrito', (
      tester,
    ) async {
      createAnswers(() async => throw const Failure.network());
      await openNew(tester);

      await tester.enterText(_name, 'Tienda');
      await tester.enterText(_description, 'Mi catálogo');
      await submit(tester, 'Crear agente');
      await tester.pumpAndSettle();

      expect(
        find.text(
          'No pudimos conectarnos. Revisa tu conexión e inténtalo de nuevo',
        ),
        findsOneWidget,
      );
      expect(tester.widget<TextFormField>(_name).controller!.text, 'Tienda');
      expect(
        tester.widget<TextFormField>(_description).controller!.text,
        'Mi catálogo',
      );
    });

    testWidgets('mientras guarda muestra carga y no envía dos veces', (
      tester,
    ) async {
      final pending = Completer<AgentDetail>();
      createAnswers(() => pending.future);
      await openNew(tester);

      await tester.enterText(_name, 'Tienda');
      await submit(tester, 'Crear agente');
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await tester.tap(find.byType(FilledButton), warnIfMissed: false);
      await tester.pump();

      verify(
        () => agents.createAgent(
          name: any(named: 'name'),
          description: any(named: 'description'),
        ),
      ).called(1);
      pending.complete(detail(id: 'nuevo'));
      await tester.pumpAndSettle();
    });
  });

  group('editar (CA-8)', () {
    setUp(() {
      when(() => agents.getAgent('a1')).thenAnswer(
        (_) async =>
            detail(name: 'Tienda Natural', description: 'Catálogo 2026'),
      );
    });

    Future<void> openEdit(WidgetTester tester) async {
      await pumpApp(tester, auth, agentsRepository: agents);
      unawaited(appRouter(tester).push(AppRoutes.agentDetail('a1')));
      await tester.pumpAndSettle();
      unawaited(appRouter(tester).push(AppRoutes.agentEdit('a1')));
      await tester.pumpAndSettle();
    }

    testWidgets('precarga los datos actuales', (tester) async {
      await openEdit(tester);

      expect(find.text('Editar agente'), findsOneWidget);
      expect(
        tester.widget<TextFormField>(_name).controller!.text,
        'Tienda Natural',
      );
      expect(
        tester.widget<TextFormField>(_description).controller!.text,
        'Catálogo 2026',
      );
    });

    testWidgets('guarda los cambios y vuelve al detalle', (tester) async {
      when(
        () => agents.updateAgent(
          'a1',
          name: any(named: 'name'),
          description: any(named: 'description'),
        ),
      ).thenAnswer(
        (_) async => detail(name: 'Tienda Verde', description: null),
      );
      await openEdit(tester);

      await tester.enterText(_name, 'Tienda Verde');
      await tester.enterText(_description, '');
      await submit(tester, 'Guardar cambios');
      await tester.pumpAndSettle();

      verify(
        () => agents.updateAgent('a1', name: 'Tienda Verde', description: null),
      ).called(1);
      expect(find.byType(AgentFormScreen), findsNothing);
      expect(find.byType(AgentDetailScreen), findsOneWidget);
    });

    testWidgets('aplica la regla de nombre repetido', (tester) async {
      when(
        () => agents.updateAgent(
          'a1',
          name: any(named: 'name'),
          description: any(named: 'description'),
        ),
      ).thenThrow(const Failure.rejected(code: 'AGENT_NAME_TAKEN'));
      await openEdit(tester);

      await tester.enterText(_name, 'Soporte');
      await submit(tester, 'Guardar cambios');
      await tester.pumpAndSettle();

      expect(find.text('Ya tienes un agente con ese nombre'), findsOneWidget);
    });

    testWidgets('si el agente ya no existe lo indica', (tester) async {
      when(() => agents.getAgent('a1')).thenThrow(const Failure.notFound());
      await openEdit(tester);
      expect(find.text('Este agente ya no existe'), findsOneWidget);
    });
  });

  test('agentFailureMessage traduce los códigos de la spec 002', () {
    expect(
      agentFailureMessage(const Failure.rejected(code: 'URL_ALREADY_ADDED')),
      'Esta URL ya está agregada',
    );
    expect(
      agentFailureMessage(
        const Failure.rejected(code: 'FILE_TOO_LARGE', details: {'maxMb': 20}),
      ),
      'El archivo supera el máximo de 20 MB',
    );
    expect(
      agentFailureMessage(const Failure.notFound()),
      'Este agente ya no existe',
    );
    expect(
      agentFailureMessage(
        const Failure.rejected(code: 'NUEVO', message: 'Texto del servidor'),
      ),
      'Texto del servidor',
    );
  });
}
