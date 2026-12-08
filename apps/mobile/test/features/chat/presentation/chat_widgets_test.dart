import 'package:docagents/features/chat/domain/entities/chat_entities.dart';
import 'package:docagents/features/chat/presentation/chat_messages.dart';
import 'package:docagents/features/chat/presentation/widgets/chat_composer.dart';
import 'package:docagents/features/chat/presentation/widgets/chat_view.dart';
import 'package:docagents/features/chat/presentation/widgets/formatted_text.dart';
import 'package:docagents/features/chat/presentation/widgets/link_confirmation.dart';
import 'package:docagents/features/chat/presentation/widgets/message_bubble.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget child, {List<Uri>? launched}) => ProviderScope(
  overrides: [
    linkLauncherProvider.overrideWithValue((uri) async {
      launched?.add(uri);
      return true;
    }),
  ],
  child: MaterialApp(home: Scaffold(body: child)),
);

ChatMessage msg(
  String id, {
  ChatRole role = ChatRole.assistant,
  String text = 'Hola',
  MessageStatus status = MessageStatus.complete,
  String? failureMessage,
}) => ChatMessage(
  id: id,
  role: role,
  text: text,
  status: status,
  createdAt: DateTime(2026, 12, 7),
  failureMessage: failureMessage,
);

/// Busca el TextSpan con ese texto dentro de los Text.rich.
TextSpan? spanWithText(WidgetTester tester, String text) {
  TextSpan? found;
  for (final widget in tester.widgetList<RichText>(find.byType(RichText))) {
    widget.text.visitChildren((span) {
      if (span is TextSpan && span.text == text) {
        found = span;
        return false;
      }
      return true;
    });
  }
  return found;
}

/// Estilo efectivo (heredado de los padres) del fragmento con ese texto.
TextStyle? effectiveStyle(WidgetTester tester, String text) {
  TextStyle? result;
  void walk(InlineSpan span, TextStyle inherited) {
    if (span is! TextSpan) return;
    final style = inherited.merge(span.style);
    if (span.text == text) result = style;
    for (final child in span.children ?? const <InlineSpan>[]) {
      walk(child, style);
    }
  }

  for (final widget in tester.widgetList<RichText>(find.byType(RichText))) {
    walk(widget.text, const TextStyle());
  }
  return result;
}

void main() {
  group('FormattedText (CA-9)', () {
    testWidgets('negritas, cursivas, títulos y listas', (tester) async {
      await tester.pumpWidget(
        host(
          const FormattedText(
            '## Jabones\n\n**Avena**: Q25 y *Lavanda*.\n\n- Piel sensible\n- Sin perfume\n\n1. Uno\n2. Dos',
          ),
        ),
      );
      expect(find.text('Jabones'), findsOneWidget);
      expect(effectiveStyle(tester, 'Avena')?.fontWeight, FontWeight.w700);
      expect(effectiveStyle(tester, 'Lavanda')?.fontStyle, FontStyle.italic);
      expect(
        effectiveStyle(tester, ': Q25 y ')?.fontWeight,
        isNot(FontWeight.w700),
      );
      expect(find.text('•'), findsNWidgets(2));
      expect(find.text('Piel sensible'), findsOneWidget);
      expect(find.text('2.'), findsOneWidget);
    });

    testWidgets('HTML, código, tablas e imágenes se muestran como texto', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const FormattedText(
            '<b>hola</b> y `código` ![logo](https://x.com/a.png)\n\n| a | b |\n|---|---|',
          ),
        ),
      );
      expect(
        find.textContaining('<b>hola</b>', findRichText: true),
        findsOneWidget,
      );
      expect(find.textContaining('código', findRichText: true), findsOneWidget);
      expect(
        find.textContaining('| a | b |', findRichText: true),
        findsOneWidget,
      );
      expect(find.byType(Image), findsNothing);
    });

    testWidgets(
      'los enlaces se ven completos y piden confirmación antes de abrirse',
      (tester) async {
        final launched = <Uri>[];
        await tester.pumpWidget(
          host(
            Consumer(
              builder: (context, ref, _) => FormattedText(
                'Mira [el catálogo](https://tienda.com/catalogo) o https://x.org',
                onLinkTap: (uri) => openLinkWithConfirmation(context, ref, uri),
              ),
            ),
            launched: launched,
          ),
        );
        final link = spanWithText(
          tester,
          'el catálogo (https://tienda.com/catalogo)',
        )!;
        expect(spanWithText(tester, 'https://x.org'), isNotNull);

        (link.recognizer! as TapGestureRecognizer).onTap!();
        await tester.pumpAndSettle();
        expect(
          find.text('Vas a salir de DocAgents para abrir tienda.com'),
          findsOneWidget,
        );
        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();
        expect(launched, isEmpty);

        (link.recognizer! as TapGestureRecognizer).onTap!();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Abrir'));
        await tester.pumpAndSettle();
        expect(launched, [Uri.parse('https://tienda.com/catalogo')]);
      },
    );

    testWidgets('un enlace que no es http(s) no se puede tocar', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const FormattedText('[llamar](tel:5555) y [x](javascript:alert(1))'),
        ),
      );
      expect(spanWithText(tester, 'llamar')?.recognizer, isNull);
      expect(spanWithText(tester, 'x')?.recognizer, isNull);
    });
  });

  group('MessageBubble', () {
    testWidgets('CA-4: en curso y sin texto muestra "Escribiendo…"', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          MessageBubble(
            message: msg('r', text: '', status: MessageStatus.streaming),
          ),
        ),
      );
      expect(find.text(typingLabel), findsOneWidget);
    });

    testWidgets('spec 007, CA-9: consultando el catálogo, con o sin texto', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          MessageBubble(
            message: msg(
              'r',
              text: '',
              status: MessageStatus.streaming,
            ).copyWith(searchingCatalog: true),
          ),
        ),
      );
      expect(find.text(catalogSearchLabel), findsOneWidget);
      expect(find.text(typingLabel), findsNothing);

      await tester.pumpWidget(
        host(
          MessageBubble(
            message: msg(
              'r',
              text: 'Déjame revisar.',
              status: MessageStatus.streaming,
            ).copyWith(searchingCatalog: true),
          ),
        ),
      );
      expect(find.text('Déjame revisar.', findRichText: true), findsOneWidget);
      expect(find.text(catalogSearchLabel), findsOneWidget);
    });

    testWidgets('CA-5: detenida conserva el texto y lo indica', (tester) async {
      await tester.pumpWidget(
        host(
          MessageBubble(
            message: msg('r', text: 'Mitad', status: MessageStatus.stopped),
          ),
        ),
      );
      expect(find.text('Mitad', findRichText: true), findsOneWidget);
      expect(find.text(stoppedLabel), findsOneWidget);
    });

    testWidgets('CA-7: fallida muestra el motivo y "Reintentar"', (
      tester,
    ) async {
      var retried = 0;
      await tester.pumpWidget(
        host(
          MessageBubble(
            message: msg(
              'r',
              text: '',
              status: MessageStatus.failed,
              failureMessage: 'No pudimos generar la respuesta.',
            ),
            onRetry: () => retried++,
          ),
        ),
      );
      expect(find.text('No pudimos generar la respuesta.'), findsOneWidget);
      await tester.tap(find.text(retryLabel));
      expect(retried, 1);
    });

    testWidgets('CA-7: un mensaje no enviado lo indica con "Reintentar"', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          MessageBubble(
            message: msg(
              'u',
              role: ChatRole.user,
              status: MessageStatus.notSent,
            ),
            onRetry: () {},
          ),
        ),
      );
      expect(find.text(notSentLabel), findsOneWidget);
      expect(find.text(retryLabel), findsOneWidget);
    });
  });

  group('ChatComposer (CA-5, CA-6)', () {
    Future<List<String>> pumpComposer(
      WidgetTester tester, {
      bool replying = false,
      VoidCallback? onStop,
    }) async {
      final sent = <String>[];
      await tester.pumpWidget(
        host(
          ChatComposer(
            onSend: sent.add,
            onStop: onStop ?? () {},
            isReplying: replying,
          ),
        ),
      );
      return sent;
    }

    IconButton sendButton(WidgetTester tester) =>
        tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.send));

    testWidgets('no envía vacío ni solo espacios; envía y limpia', (
      tester,
    ) async {
      final sent = await pumpComposer(tester);
      expect(sendButton(tester).onPressed, isNull);
      await tester.enterText(find.byType(TextField), '   ');
      await tester.pump();
      expect(sendButton(tester).onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'hola');
      await tester.pump();
      await tester.tap(find.byTooltip('Enviar'));
      await tester.pump();
      expect(sent, ['hola']);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
    });

    testWidgets(
      'cerca del límite dice cuántos caracteres quedan; no pasa de 2.000',
      (tester) async {
        await pumpComposer(tester);
        await tester.enterText(find.byType(TextField), 'a' * 1799);
        await tester.pump();
        expect(find.textContaining('Quedan'), findsNothing);
        await tester.enterText(find.byType(TextField), 'a' * 1850);
        await tester.pump();
        expect(find.text('Quedan 150 caracteres'), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'a' * 2100);
        await tester.pump();
        expect(find.text('Quedan 0 caracteres'), findsOneWidget);
      },
    );

    testWidgets('mientras responde: "Detener" en lugar de "Enviar"', (
      tester,
    ) async {
      var stopped = 0;
      await pumpComposer(tester, replying: true, onStop: () => stopped++);
      expect(find.byTooltip('Enviar'), findsNothing);
      await tester.tap(find.byTooltip('Detener'));
      expect(stopped, 1);
    });
  });

  group('ChatView', () {
    Widget view({
      List<ChatMessage> messages = const [],
      String? blocked,
      VoidCallback? onLoadOlder,
      bool loadingOlder = false,
    }) => ChatView(
      messages: messages,
      welcomeMessage: '¡Hola! Soy Jabones.',
      emptyView: const Center(child: Text('Pantalla de inicio')),
      isReplying: false,
      onSend: (_) {},
      onStop: () {},
      onRetry: (_) {},
      onLoadOlder: onLoadOlder,
      loadingOlder: loadingOlder,
      blockedMessage: blocked,
    );

    testWidgets('CA-2: sin mensajes, la pantalla de inicio', (tester) async {
      await tester.pumpWidget(host(view()));
      expect(find.text('Pantalla de inicio'), findsOneWidget);
      expect(find.byType(ChatComposer), findsOneWidget);
    });

    testWidgets('CA-2: con mensajes, la bienvenida va primero', (tester) async {
      await tester.pumpWidget(
        host(
          view(
            messages: [
              msg('u', role: ChatRole.user, text: 'hola'),
              msg('r'),
            ],
          ),
        ),
      );
      final welcome = tester.getTopLeft(
        find.text('¡Hola! Soy Jabones.', findRichText: true),
      );
      final first = tester.getTopLeft(find.text('hola'));
      expect(welcome.dy, lessThan(first.dy));
    });

    testWidgets(
      'CA-21: si hay anteriores, no muestra la bienvenida y los carga al subir',
      (tester) async {
        var loads = 0;
        await tester.pumpWidget(
          host(
            view(
              messages: [
                for (var i = 0; i < 30; i++) msg('m$i', text: 'Mensaje $i'),
              ],
              onLoadOlder: () => loads++,
            ),
          ),
        );
        expect(
          find.text('¡Hola! Soy Jabones.', findRichText: true),
          findsNothing,
        );
        await tester.fling(find.byType(ListView), const Offset(0, 3000), 3000);
        await tester.pumpAndSettle();
        expect(loads, greaterThan(0));
      },
    );

    testWidgets('CA-22: bloqueado reemplaza el campo por el motivo', (
      tester,
    ) async {
      await tester.pumpWidget(host(view(blocked: chatNotAvailableMessage)));
      expect(find.text(chatNotAvailableMessage), findsOneWidget);
      expect(find.byType(ChatComposer), findsNothing);
    });
  });
}
