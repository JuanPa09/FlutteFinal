import 'dart:async';

import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/core/widgets/agent/agent_public_card.dart';
import 'package:docagents/core/widgets/agent/chat_welcome_view.dart';
import 'package:docagents/features/agents/domain/entities/agent.dart';
import 'package:docagents/features/agents/domain/entities/agent_analysis.dart';
import 'package:docagents/features/agents/domain/entities/agent_config.dart';
import 'package:docagents/features/agents/presentation/screens/agent_preview_screen.dart';
import 'package:docagents/features/chat/domain/entities/chat_entities.dart';
import 'package:docagents/features/chat/presentation/chat_messages.dart';
import 'package:docagents/features/orders/presentation/orders_messages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/agents_fixtures.dart';
import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/chat_fixtures.dart';
import '../../../helpers/orders_fixtures.dart';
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

  testWidgets(
    'spec 006, CA-27: sin conocimiento no se puede conversar ni tocar las preguntas',
    (tester) async {
      await openPreview(tester, agentWith());
      await openChatTab(tester);

      expect(find.text(noKnowledgeMessage), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      for (final question in ['¿Hacen envíos?', '¿Qué me recomiendas?']) {
        final chip = tester.widget<ActionChip>(
          find.widgetWithText(ActionChip, question),
        );
        expect(chip.onPressed, isNull);
      }
    },
  );

  group('conversación de prueba (spec 006, CA-25, CA-26)', () {
    late MockChatRepository chat;
    late List<List<ChatTurn>> sent;
    late StreamController<ReplyEvent> replies;

    setUpAll(registerChatFallbacks);

    setUp(() {
      chat = MockChatRepository();
      sent = [];
      when(chat.listConversations).thenAnswer((_) async => []);
      when(() => chat.testChat('a1', any())).thenAnswer((i) {
        sent.add(List.of(i.positionalArguments[1] as List<ChatTurn>));
        replies = StreamController<ReplyEvent>();
        return replies.stream;
      });
    });

    final withKnowledge = agentWith().copyWith(
      analysis: const AgentAnalysis(
        status: AnalysisStatus.ready,
        summary: 'Tienda de jabones',
      ),
    );

    Future<void> openTestChat(WidgetTester tester, AgentDetail agent) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      when(() => agents.getAgent('a1')).thenAnswer((_) async => agent);
      await pumpApp(
        tester,
        auth,
        agentsRepository: agents,
        chatRepository: chat,
      );
      unawaited(appRouter(tester).push(AppRoutes.agentPreview('a1')));
      await tester.pumpAndSettle();
      await openChatTab(tester);
    }

    Future<void> answer(WidgetTester tester, String text) async {
      replies
        ..add(ReplyDelta(text))
        ..add(
          ReplyDone(
            ChatMessage(
              id: '',
              role: ChatRole.assistant,
              text: text,
              status: MessageStatus.complete,
              createdAt: DateTime(2026),
            ),
          ),
        );
      await replies.close();
      await tester.pumpAndSettle();
    }

    testWidgets('CA-25: avisa que no se guarda y responde con el historial', (
      tester,
    ) async {
      await openTestChat(tester, withKnowledge);
      expect(find.text(testChatNotice), findsOneWidget);

      await tester.tap(find.widgetWithText(ActionChip, '¿Hacen envíos?'));
      await tester.pump();
      await answer(tester, 'Sí, a todo el país.');
      expect(
        find.text('Sí, a todo el país.', findRichText: true),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), '¿Cuánto tarda?');
      await tester.pump();
      await tester.tap(find.byTooltip('Enviar'));
      await tester.pump();
      expect(sent.last, const [
        ChatTurn(role: ChatRole.user, text: '¿Hacen envíos?'),
        ChatTurn(role: ChatRole.assistant, text: 'Sí, a todo el país.'),
        ChatTurn(role: ChatRole.user, text: '¿Cuánto tarda?'),
      ]);
      await answer(tester, 'Dos días.');
    });

    testWidgets('spec 007, CA-14: la prueba también avisa la consulta', (
      tester,
    ) async {
      await openTestChat(tester, withKnowledge);
      await tester.tap(find.widgetWithText(ActionChip, '¿Hacen envíos?'));
      await tester.pump();
      replies.add(const ReplyActivity(searching: true));
      await tester.pump();
      expect(find.text(catalogSearchLabel), findsOneWidget);
      await answer(tester, 'Sí, a Q45.');
      expect(find.text(catalogSearchLabel), findsNothing);
    });

    testWidgets('spec 008, CA-21: la propuesta se ve, pero no crea pedidos', (
      tester,
    ) async {
      await openTestChat(tester, withKnowledge);
      tester.view.physicalSize = const Size(400, 1400); // la tarjeta es alta
      await tester.tap(find.widgetWithText(ActionChip, '¿Hacen envíos?'));
      await tester.pump();
      replies
        ..add(const ReplyDelta('Te preparé la propuesta.'))
        ..add(ReplyProposal(proposal(id: 'test-1', test: true)));
      await tester.pumpAndSettle();
      expect(find.text(proposalTitle), findsOneWidget);

      await tester.tap(find.text(confirmOrderLabel));
      await tester.pump();
      expect(find.text(testOrderNotice), findsOneWidget);

      await tester.tap(find.text(discardProposalLabel));
      await tester.pumpAndSettle();
      expect(find.text('Descartaste esta propuesta'), findsOneWidget);
      await answer(tester, 'Listo.');
    });

    testWidgets('CA-26: "Detener" corta la respuesta y conserva lo escrito', (
      tester,
    ) async {
      await openTestChat(tester, withKnowledge);
      await tester.tap(find.widgetWithText(ActionChip, '¿Hacen envíos?'));
      await tester.pump();
      replies.add(const ReplyDelta('Sí, '));
      await tester.pump();

      await tester.tap(find.byTooltip('Detener'));
      await tester.pumpAndSettle();
      expect(replies.hasListener, isFalse); // se cortó la conexión
      expect(find.text('Sí,', findRichText: true), findsOneWidget);
      expect(find.text(stoppedLabel), findsOneWidget);
    });

    testWidgets('CA-26: "Reiniciar" la vacía sin confirmación', (tester) async {
      await openTestChat(tester, withKnowledge);
      await tester.tap(find.widgetWithText(ActionChip, '¿Hacen envíos?'));
      await tester.pump();
      await answer(tester, 'Sí.');

      await tester.tap(find.text('Reiniciar'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.widgetWithText(ActionChip, '¿Hacen envíos?'), findsOneWidget);
      expect(find.text('Reiniciar'), findsNothing);
    });

    testWidgets('CA-7: si falla, "Reintentar" vuelve a pedirla', (
      tester,
    ) async {
      await openTestChat(tester, withKnowledge);
      await tester.tap(find.widgetWithText(ActionChip, '¿Hacen envíos?'));
      await tester.pump();
      replies.add(
        const ReplyFailed(code: 'AI_UNAVAILABLE', message: 'No pudimos.'),
      );
      await replies.close();
      await tester.pumpAndSettle();
      expect(find.text('No pudimos.'), findsOneWidget);

      await tester.tap(find.text(retryLabel));
      await tester.pump();
      expect(sent, hasLength(2));
      expect(sent.last, const [
        ChatTurn(role: ChatRole.user, text: '¿Hacen envíos?'),
      ]);
      await answer(tester, 'Sí.');
      expect(find.text('No pudimos.'), findsNothing);
    });

    testWidgets('CA-26: al salir de la vista previa se pierde', (tester) async {
      await openTestChat(tester, withKnowledge);
      await tester.tap(find.widgetWithText(ActionChip, '¿Hacen envíos?'));
      await tester.pump();
      await answer(tester, 'Sí.');

      await tester.pageBack();
      await tester.pumpAndSettle();
      unawaited(appRouter(tester).push(AppRoutes.agentPreview('a1')));
      await tester.pumpAndSettle();
      await openChatTab(tester);
      expect(find.text('Sí.', findRichText: true), findsNothing);
      expect(find.widgetWithText(ActionChip, '¿Hacen envíos?'), findsOneWidget);
    });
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
