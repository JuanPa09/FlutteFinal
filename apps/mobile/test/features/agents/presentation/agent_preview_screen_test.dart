import 'dart:async';

import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/core/widgets/agent/agent_public_card.dart';
import 'package:docagents/core/widgets/agent/chat_welcome_view.dart';
import 'package:docagents/features/agents/domain/entities/agent.dart';
import 'package:docagents/features/agents/domain/entities/agent_analysis.dart';
import 'package:docagents/features/agents/domain/entities/agent_config.dart';
import 'package:docagents/features/agents/presentation/screens/agent_preview_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/agents_fixtures.dart';
import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/pump_app.dart';

const defaultWelcome = '¡Hola! Soy Tienda Natural. ¿En qué te puedo ayudar?';

AgentDetail agentWith({
  AgentType? type = AgentType.sales,
  String? welcome,
  List<String> questions = const ['¿Hacen envíos?', '¿Qué me recomiendas?'],
  AgentStatus status = AgentStatus.draft,
  String? description = 'Jabones artesanales',
}) => detail(description: description).copyWith(
  status: status,
  effectiveType: type,
  config: AgentConfig(
    defaultWelcomeMessage: defaultWelcome,
    welcomeMessage: welcome,
    suggestedQuestions: questions,
  ),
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

  Future<void> openPreview(
    WidgetTester tester,
    AgentDetail agent, {
    double width = 400,
  }) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(() => agents.getAgent('a1')).thenAnswer((_) async => agent);
    await pumpApp(tester, auth, agentsRepository: agents);
    unawaited(appRouter(tester).push(AppRoutes.agentPreview('a1')));
    await tester.pumpAndSettle();
  }

  Future<void> openChatTab(WidgetTester tester) async {
    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();
  }

  testWidgets('CA-12: indica que es una vista previa', (tester) async {
    await openPreview(tester, agentWith());
    expect(find.text(previewNotice), findsOneWidget);
  });

  testWidgets(
    'CA-11: la tarjeta del catálogo muestra imagen, nombre, descripción y "Toma pedidos"',
    (tester) async {
      await openPreview(tester, agentWith());

      final card = find.byType(AgentPublicCard);
      expect(card, findsOneWidget);
      expect(
        find.descendant(of: card, matching: find.text('TN')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('Tienda Natural')),
        findsOneWidget,
      );
      expect(find.text('Jabones artesanales'), findsOneWidget);
      expect(find.text('Toma pedidos'), findsOneWidget);
      // Spec 005, CA-2: con el negocio del admin, como lo verán los consumidores.
      expect(find.text('de Tienda Natural'), findsOneWidget);
    },
  );

  testWidgets('un agente Informativo no muestra "Toma pedidos"', (
    tester,
  ) async {
    await openPreview(tester, agentWith(type: AgentType.informative));
    expect(find.text('Toma pedidos'), findsNothing);
  });

  testWidgets(
    'CA-11: el inicio del chat usa la bienvenida predeterminada si no hay otra',
    (tester) async {
      await openPreview(tester, agentWith());
      await openChatTab(tester);

      expect(find.byType(ChatWelcomeView), findsOneWidget);
      expect(find.text(defaultWelcome), findsOneWidget);
      expect(find.text('¿Hacen envíos?'), findsOneWidget);
    },
  );

  testWidgets('usa la bienvenida escrita por el admin', (tester) async {
    await openPreview(tester, agentWith(welcome: '¡Bienvenido a la tienda!'));
    await openChatTab(tester);
    expect(find.text('¡Bienvenido a la tienda!'), findsOneWidget);
    expect(find.text(defaultWelcome), findsNothing);
  });

  testWidgets('CA-12: las preguntas sugeridas no se pueden enviar', (
    tester,
  ) async {
    await openPreview(tester, agentWith());
    await openChatTab(tester);

    for (final question in ['¿Hacen envíos?', '¿Qué me recomiendas?']) {
      final chip = tester.widget<ActionChip>(
        find.widgetWithText(ActionChip, question),
      );
      expect(chip.onPressed, isNull);
    }
  });

  testWidgets('sin preguntas sugeridas no muestra chips', (tester) async {
    await openPreview(tester, agentWith(questions: const []));
    await openChatTab(tester);
    expect(find.byType(ActionChip), findsNothing);
  });

  testWidgets('CA-12: también funciona con el agente Publicado', (
    tester,
  ) async {
    await openPreview(tester, agentWith(status: AgentStatus.published));
    expect(find.byType(AgentPublicCard), findsOneWidget);
  });

  testWidgets('se abre desde el detalle del agente', (tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(() => agents.getAgent('a1')).thenAnswer((_) async => agentWith());
    await pumpApp(tester, auth, agentsRepository: agents);
    unawaited(appRouter(tester).push(AppRoutes.agentDetail('a1')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Vista previa'));
    await tester.pumpAndSettle();

    expect(find.byType(AgentPreviewScreen), findsOneWidget);
  });

  testWidgets('no desborda en un teléfono angosto', (tester) async {
    await openPreview(
      tester,
      agentWith(
        description: 'Descripción larga. ' * 20,
        welcome: 'Bienvenida larga. ' * 15,
        questions: [for (var i = 0; i < 4; i++) '${'Pregunta ' * 10}$i'],
      ),
      width: 320,
    );
    expect(tester.takeException(), isNull);
    await openChatTab(tester);
    expect(tester.takeException(), isNull);
  });
}
