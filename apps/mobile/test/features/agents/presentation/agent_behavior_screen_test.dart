import 'dart:async';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/features/agents/domain/entities/agent.dart';
import 'package:docagents/features/agents/domain/entities/agent_config.dart';
import 'package:docagents/features/agents/presentation/behavior_labels.dart';
import 'package:docagents/features/agents/presentation/screens/agent_behavior_screen.dart';
import 'package:docagents/features/agents/presentation/screens/agent_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/agents_fixtures.dart';
import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/pump_app.dart';

const defaultWelcome = '¡Hola! Soy Tienda Natural. ¿En qué te puedo ayudar?';

final _welcome = find.widgetWithText(TextFormField, 'Mensaje de bienvenida');
final _instructions = find.widgetWithText(
  TextFormField,
  'Instrucciones adicionales (opcional)',
);
final _contact = find.widgetWithText(
  TextFormField,
  'Contacto de respaldo (opcional)',
);
final _save = find.widgetWithText(FilledButton, 'Guardar');

AgentDetail configured({
  String? welcomeMessage,
  AgentTone tone = AgentTone.professional,
  List<String> questions = const ['¿Hacen envíos?', '¿Qué me recomiendas?'],
  String? contact = 'WhatsApp 5555-1234',
}) => detail().copyWith(
  config: AgentConfig(
    defaultWelcomeMessage: defaultWelcome,
    welcomeMessage: welcomeMessage,
    tone: tone,
    extraInstructions: 'Recomienda el jabón de avena',
    suggestedQuestions: questions,
    fallbackContact: contact,
  ),
);

void main() {
  late MockAuthRepository auth;
  late MockAgentsRepository agents;

  setUpAll(registerAgentsFallbacks);

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasStoredSession()).thenAnswer((_) async => true);
    when(() => auth.refreshSession()).thenAnswer((_) async => adminUser);
    agents = MockAgentsRepository();
    when(() => agents.listAgents()).thenAnswer((_) async => [summary()]);
  });

  Future<void> open(
    WidgetTester tester,
    AgentDetail agent, {
    double width = 400,
  }) async {
    tester.view.physicalSize = Size(width, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(() => agents.getAgent('a1')).thenAnswer((_) async => agent);
    await pumpApp(tester, auth, agentsRepository: agents);
    unawaited(appRouter(tester).push(AppRoutes.agentDetail('a1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comportamiento'));
    await tester.pumpAndSettle();
  }

  void saveAnswers(Future<AgentDetail> Function(AgentConfigInput) answer) {
    when(() => agents.saveConfig('a1', any())).thenAnswer(
      (invocation) =>
          answer(invocation.positionalArguments[1] as AgentConfigInput),
    );
  }

  AgentConfigInput savedInput() =>
      verify(() => agents.saveConfig('a1', captureAny())).captured.single
          as AgentConfigInput;

  Future<void> scrollTo(WidgetTester tester, Finder finder) =>
      tester.ensureVisible(finder.first);

  group('cargar y guardar (CA-1, CA-2, CA-7)', () {
    testWidgets('muestra la configuración guardada y la bienvenida sugerida', (
      tester,
    ) async {
      await open(tester, configured());

      expect(find.byType(AgentBehaviorScreen), findsOneWidget);
      // CA-2: sin bienvenida propia, la sugerida aparece como pista.
      expect(
        tester
            .widget<TextField>(
              find.descendant(of: _welcome, matching: find.byType(TextField)),
            )
            .decoration
            ?.hintText,
        defaultWelcome,
      );
      expect(find.text('Recomienda el jabón de avena'), findsOneWidget);
      expect(find.text('¿Hacen envíos?'), findsOneWidget);
      expect(find.text('WhatsApp 5555-1234'), findsOneWidget);
    });

    testWidgets(
      'guarda todo limpio, vuelve al detalle y lo muestra actualizado',
      (tester) async {
        saveAnswers(
          (input) async => configured(
            welcomeMessage: input.welcomeMessage,
            tone: input.tone,
            questions: input.suggestedQuestions,
          ),
        );
        await open(tester, configured());

        await tester.enterText(_welcome, '  ¡Bienvenido a la tienda!  ');
        await tester.tap(find.text(agentToneLabel(AgentTone.friendly)));
        await tester.enterText(_contact, '   ');
        await scrollTo(tester, _save);
        await tester.tap(_save);
        await tester.pumpAndSettle();

        expect(
          savedInput(),
          const AgentConfigInput(
            welcomeMessage: '¡Bienvenido a la tienda!',
            tone: AgentTone.friendly,
            extraInstructions: 'Recomienda el jabón de avena',
            suggestedQuestions: ['¿Hacen envíos?', '¿Qué me recomiendas?'],
          ),
        );
        expect(find.byType(AgentDetailScreen), findsOneWidget);
        expect(find.byType(AgentBehaviorScreen), findsNothing);
        expect(find.text('Comportamiento guardado'), findsOneWidget);
        expect(
          find.text('Tono cercano · 2 preguntas sugeridas'),
          findsOneWidget,
        );
      },
    );
  });

  group('tono e instrucciones (CA-3, CA-4)', () {
    testWidgets('ofrece los tres tonos con un ejemplo de cada uno', (
      tester,
    ) async {
      await open(tester, configured());
      for (final tone in AgentTone.values) {
        expect(find.text(agentToneLabel(tone)), findsOneWidget);
        expect(find.text(agentToneExample(tone)), findsOneWidget);
      }
      final group = tester.widget<RadioGroup<AgentTone>>(
        find.byType(RadioGroup<AgentTone>),
      );
      expect(group.groupValue, AgentTone.professional);
    });

    testWidgets('avisa que las instrucciones no cambian las reglas', (
      tester,
    ) async {
      await open(tester, configured());
      expect(find.text(instructionsNotice), findsOneWidget);
    });
  });

  group('preguntas sugeridas (CA-5)', () {
    Future<void> addQuestion(WidgetTester tester, String text) async {
      await scrollTo(tester, find.text('Agregar pregunta'));
      await tester.tap(find.text('Agregar pregunta'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Pregunta'),
        text,
      );
      await tester.tap(find.text('Listo'));
      await tester.pumpAndSettle();
    }

    testWidgets('agrega preguntas hasta 4 y luego deshabilita el botón', (
      tester,
    ) async {
      await open(tester, configured());

      await addQuestion(tester, '  ¿Cuál es el horario?  ');
      await addQuestion(tester, '¿Aceptan tarjeta?');

      expect(find.text('¿Cuál es el horario?'), findsOneWidget);
      expect(find.text('Agregar pregunta'), findsNothing);
      final full = find.widgetWithText(TextButton, 'Ya tienes 4 preguntas');
      expect(tester.widget<TextButton>(full).onPressed, isNull);
    });

    testWidgets('no acepta una pregunta vacía ni una repetida', (tester) async {
      await open(tester, configured());

      await addQuestion(tester, '   ');
      expect(
        find.text('Cada pregunta debe tener entre 1 y 100 caracteres'),
        findsOneWidget,
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Pregunta'),
        ' ¿HACEN ENVÍOS? ',
      );
      await tester.tap(find.text('Listo'));
      await tester.pumpAndSettle();
      expect(find.text('Ya agregaste esa pregunta'), findsOneWidget);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('¿HACEN ENVÍOS?'), findsNothing);
    });

    testWidgets('edita, quita y reordena; se guarda en ese orden', (
      tester,
    ) async {
      saveAnswers((_) async => configured());
      await open(tester, configured(questions: const ['Uno', 'Dos', 'Tres']));

      // Editar "Dos" → "Dos bis"
      await scrollTo(tester, find.text('Dos'));
      await tester.tap(find.byTooltip('Editar pregunta').at(1));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Pregunta'),
        'Dos bis',
      );
      await tester.tap(find.text('Listo'));
      await tester.pumpAndSettle();

      // Quitar "Uno"
      await tester.tap(find.byTooltip('Quitar pregunta').first);
      await tester.pumpAndSettle();

      // Reordenar: "Tres" primero (equivale a arrastrarla arriba).
      tester
          .widget<ReorderableListView>(find.byType(ReorderableListView))
          .onReorder(1, 0);
      await tester.pumpAndSettle();

      await scrollTo(tester, _save);
      await tester.tap(_save);
      await tester.pumpAndSettle();

      expect(savedInput().suggestedQuestions, ['Tres', 'Dos bis']);
    });
  });

  group('errores (CA-6)', () {
    testWidgets('un error del servidor se muestra en su campo y no sale', (
      tester,
    ) async {
      saveAnswers(
        (_) async => throw const Failure.validation(
          fieldErrors: {
            'welcomeMessage': [
              'El mensaje de bienvenida puede tener hasta 300 caracteres',
            ],
          },
        ),
      );
      await open(tester, configured());

      await scrollTo(tester, _save);
      await tester.tap(_save);
      await tester.pumpAndSettle();

      expect(find.text('Revisa los campos marcados'), findsOneWidget);
      expect(
        find.text('El mensaje de bienvenida puede tener hasta 300 caracteres'),
        findsOneWidget,
      );
      expect(find.byType(AgentBehaviorScreen), findsOneWidget);
    });

    testWidgets('sin conexión conserva lo escrito', (tester) async {
      saveAnswers((_) async => throw const Failure.network());
      await open(tester, configured());

      await tester.enterText(_instructions, 'Ofrece envío gratis');
      await scrollTo(tester, _save);
      await tester.tap(_save);
      await tester.pumpAndSettle();

      expect(find.textContaining('conexión'), findsOneWidget);
      expect(find.text('Ofrece envío gratis'), findsOneWidget);
      expect(find.byType(AgentBehaviorScreen), findsOneWidget);
    });
  });

  group('salir sin guardar (CA-7)', () {
    Future<void> goBack(WidgetTester tester) async {
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }

    testWidgets('sin cambios sale sin preguntar', (tester) async {
      await open(tester, configured());
      await goBack(tester);
      expect(find.byType(AgentDetailScreen), findsOneWidget);
    });

    testWidgets('espacios agregados no cuentan como cambio', (tester) async {
      await open(tester, configured());
      await tester.enterText(_contact, '  WhatsApp 5555-1234 ');
      await goBack(tester);
      expect(find.byType(AgentBehaviorScreen), findsNothing);
    });

    testWidgets(
      'con cambios pregunta; "Cancelar" se queda y "Descartar" sale',
      (tester) async {
        await open(tester, configured());
        await tester.tap(find.text(agentToneLabel(AgentTone.concise)));
        await tester.pump();

        await goBack(tester);
        expect(find.text('¿Descartar los cambios?'), findsOneWidget);
        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();
        expect(find.byType(AgentBehaviorScreen), findsOneWidget);

        await goBack(tester);
        await tester.tap(find.text('Descartar'));
        await tester.pumpAndSettle();
        expect(find.byType(AgentDetailScreen), findsOneWidget);
        verifyNever(() => agents.saveConfig(any(), any()));
      },
    );
  });

  testWidgets('no desborda en un teléfono angosto con textos largos', (
    tester,
  ) async {
    await open(
      tester,
      configured(
        questions: [for (var i = 0; i < 4; i++) '${'Pregunta larga ' * 6}$i'],
        contact: 'c' * 200,
      ),
      width: 320,
    );
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(_save);
    expect(tester.takeException(), isNull);
  });
}
