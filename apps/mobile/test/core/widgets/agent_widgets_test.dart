import 'dart:convert';
import 'dart:typed_data';

import 'package:docagents/core/presentation/agent_identity.dart';
import 'package:docagents/core/widgets/agent/agent_avatar.dart';
import 'package:docagents/core/widgets/agent/agent_public_card.dart';
import 'package:docagents/core/widgets/agent/chat_welcome_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// PNG de 1×1 válido.
final pngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

Future<void> pumpWidgetAt(
  WidgetTester tester,
  Widget child, {
  double width = 400,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
}

void main() {
  group('AgentAvatar (CA-10)', () {
    testWidgets('sin imagen muestra las iniciales sobre el color del nombre', (
      tester,
    ) async {
      await pumpWidgetAt(
        tester,
        const Center(child: AgentAvatar(name: 'Tienda Sofía', size: 64)),
      );

      expect(find.text('TS'), findsOneWidget);
      final box = tester.widget<ColoredBox>(
        find.descendant(
          of: find.byType(AgentAvatar),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(box.color, avatarColorOf('Tienda Sofía'));
      expect(tester.getSize(find.byType(AgentAvatar)), const Size(64, 64));
    });

    testWidgets('con imagen la muestra en lugar de las iniciales', (
      tester,
    ) async {
      await pumpWidgetAt(
        tester,
        Center(
          child: AgentAvatar(name: 'Tienda', image: MemoryImage(pngBytes)),
        ),
      );
      expect(find.byType(Image), findsOneWidget);
      expect(find.text('T'), findsNothing);
    });

    testWidgets('si la imagen no se puede leer vuelve a las iniciales', (
      tester,
    ) async {
      await pumpWidgetAt(
        tester,
        Center(
          child: AgentAvatar(
            name: 'Tienda',
            image: MemoryImage(Uint8List.fromList([1, 2, 3, 4])),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      expect(find.text('T'), findsOneWidget);
    });

    testWidgets(
      'se anuncia como "Imagen de <nombre>" a los lectores de pantalla',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpWidgetAt(
          tester,
          const Center(child: AgentAvatar(name: 'Tienda Sofía')),
        );
        expect(find.bySemanticsLabel('Imagen de Tienda Sofía'), findsOneWidget);
        semantics.dispose();
      },
    );

    testWidgets('las iniciales caben aunque la letra del sistema sea grande', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpWidgetAt(
        tester,
        const Center(child: AgentAvatar(name: 'Tienda Sofía', size: 40)),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('AgentPublicCard: negocio y acción (spec 005, CA-2)', () {
    testWidgets('muestra "de <negocio>" y el widget de la derecha', (
      tester,
    ) async {
      await pumpWidgetAt(
        tester,
        const AgentPublicCard(
          avatar: AgentAvatar(name: 'Jabones'),
          name: 'Jabones',
          businessName: 'Tienda Natural',
          takesOrders: false,
          trailing: Icon(Icons.favorite_border, key: Key('accion')),
        ),
      );
      expect(find.text('de Tienda Natural'), findsOneWidget);
      expect(find.byKey(const Key('accion')), findsOneWidget);
    });

    testWidgets('sin negocio (o vacío) no muestra la línea', (tester) async {
      await pumpWidgetAt(
        tester,
        const AgentPublicCard(
          avatar: AgentAvatar(name: 'X'),
          name: 'Jabones',
          businessName: '',
          takesOrders: false,
        ),
      );
      expect(find.textContaining('de '), findsNothing);
    });

    testWidgets('con negocio largo y acción no desborda a 320 px', (
      tester,
    ) async {
      await pumpWidgetAt(
        tester,
        AgentPublicCard(
          avatar: const AgentAvatar(name: 'X', size: 56),
          name: 'Nombre larguísimo ' * 5,
          businessName: 'Negocio con un nombre muy largo ' * 4,
          description: 'Descripción. ' * 20,
          takesOrders: true,
          trailing: IconButton(
            onPressed: () {},
            icon: const Icon(Icons.favorite_border),
          ),
        ),
        width: 320,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('AgentPublicCard (CA-11)', () {
    Widget card({bool takesOrders = true, String? description}) =>
        AgentPublicCard(
          avatar: const AgentAvatar(name: 'Tienda Sofía', size: 56),
          name: 'Tienda Sofía',
          description: description,
          takesOrders: takesOrders,
        );

    testWidgets(
      'muestra imagen, nombre, descripción y "Toma pedidos" si es de Ventas',
      (tester) async {
        await pumpWidgetAt(tester, card(description: 'Jabones artesanales'));
        expect(find.text('TS'), findsOneWidget);
        expect(find.text('Tienda Sofía'), findsOneWidget);
        expect(find.text('Jabones artesanales'), findsOneWidget);
        expect(find.text('Toma pedidos'), findsOneWidget);
      },
    );

    testWidgets('un agente Informativo no muestra "Toma pedidos"', (
      tester,
    ) async {
      await pumpWidgetAt(tester, card(takesOrders: false));
      expect(find.text('Toma pedidos'), findsNothing);
    });

    testWidgets('textos largos no desbordan en un teléfono angosto', (
      tester,
    ) async {
      await pumpWidgetAt(
        tester,
        AgentPublicCard(
          avatar: const AgentAvatar(name: 'X', size: 56),
          name: 'Nombre larguísimo de un agente ' * 4,
          description: 'Descripción muy larga. ' * 30,
          takesOrders: true,
        ),
        width: 320,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('al tocarla avisa', (tester) async {
      var taps = 0;
      await pumpWidgetAt(
        tester,
        AgentPublicCard(
          avatar: const AgentAvatar(name: 'X'),
          name: 'Tienda',
          takesOrders: false,
          onTap: () => taps++,
        ),
      );
      await tester.tap(find.text('Tienda'));
      expect(taps, 1);
    });
  });

  group('ChatWelcomeView (CA-11, CA-12)', () {
    Widget view({
      List<String> questions = const ['¿Hacen envíos?', '¿Qué me recomiendas?'],
      ValueChanged<String>? onSelected,
    }) => ChatWelcomeView(
      avatar: const AgentAvatar(name: 'Tienda Sofía', size: 88),
      name: 'Tienda Sofía',
      welcomeMessage: '¡Hola! Soy Tienda Sofía. ¿En qué te puedo ayudar?',
      suggestedQuestions: questions,
      onQuestionSelected: onSelected,
    );

    testWidgets('muestra imagen, nombre, bienvenida y preguntas', (
      tester,
    ) async {
      await pumpWidgetAt(tester, view());
      expect(find.text('TS'), findsOneWidget);
      expect(find.text('Tienda Sofía'), findsOneWidget);
      expect(
        find.text('¡Hola! Soy Tienda Sofía. ¿En qué te puedo ayudar?'),
        findsOneWidget,
      );
      expect(find.widgetWithText(ActionChip, '¿Hacen envíos?'), findsOneWidget);
      expect(
        find.widgetWithText(ActionChip, '¿Qué me recomiendas?'),
        findsOneWidget,
      );
    });

    testWidgets('CA-12: sin callback las preguntas no se pueden enviar', (
      tester,
    ) async {
      await pumpWidgetAt(tester, view());
      final chip = tester.widget<ActionChip>(
        find.widgetWithText(ActionChip, '¿Hacen envíos?'),
      );
      expect(chip.onPressed, isNull);
    });

    testWidgets('con callback, tocar una pregunta la envía', (tester) async {
      final selected = <String>[];
      await pumpWidgetAt(tester, view(onSelected: selected.add));
      await tester.tap(find.text('¿Hacen envíos?'));
      expect(selected, ['¿Hacen envíos?']);
    });

    testWidgets('sin preguntas no muestra chips', (tester) async {
      await pumpWidgetAt(tester, view(questions: const []));
      expect(find.byType(ActionChip), findsNothing);
    });

    testWidgets('4 preguntas largas y una bienvenida larga no desbordan', (
      tester,
    ) async {
      await pumpWidgetAt(
        tester,
        ChatWelcomeView(
          avatar: const AgentAvatar(name: 'X', size: 88),
          name: 'Tienda',
          welcomeMessage: 'Bienvenido. ' * 25,
          suggestedQuestions: [for (var i = 0; i < 4; i++) '${'p' * 99}$i'],
        ),
        width: 320,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
