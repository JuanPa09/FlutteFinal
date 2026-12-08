// Prueba de punta a punta de las specs 006 y 007 en simulador contra el backend real, con el
// modelo falso (AI_PROVIDER=fake, sin costo). El comportamiento real de Claude se valida
// con la evaluación (`npm run eval:chat`).
//
// Ejecutar con: scripts/integration-test.sh <dispositivo>
import 'package:docagents/core/storage/secure_session_storage.dart';
import 'package:docagents/features/agents/presentation/screens/agent_preview_screen.dart';
import 'package:docagents/features/agents/presentation/screens/agents_list_screen.dart';
import 'package:docagents/features/auth/presentation/screens/login_screen.dart';
import 'package:docagents/features/catalog/presentation/screens/catalog_agent_screen.dart';
import 'package:docagents/features/catalog/presentation/screens/explore_screen.dart';
import 'package:docagents/features/chat/presentation/chat_messages.dart';
import 'package:docagents/features/chat/presentation/screens/chat_screen.dart';
import 'package:docagents/features/chat/presentation/screens/conversations_screen.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support.dart';

const _catalog = '''
Velas Aurora — Catálogo 2026
Vela de lavanda — Q45.00
Vela de vainilla — Q40.00
Envíos a todo el país.
''';

String _reply(String agent, String text) =>
    'Respuesta de prueba de $agent a: «$text»';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async => SecureSessionStorage().clear());

  /// El texto de un mensaje con formato vive en un Text.rich.
  Finder richText(String text) => find.text(text, findRichText: true);

  /// El detalle del agente es largo: espera y desplaza hasta el elemento.
  Future<void> scrollAndWait(WidgetTester tester, Finder finder) async {
    final end = DateTime.now().add(const Duration(seconds: 20));
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 300));
      if (finder.evaluate().isNotEmpty) {
        await tester.ensureVisible(finder.first);
        await tester.pump(const Duration(milliseconds: 300));
        return;
      }
    }
    throw TestFailure('No apareció: $finder');
  }

  /// El enlace tocable de las respuestas (un TextSpan con recognizer).
  TapGestureRecognizer linkIn(WidgetTester tester) {
    TapGestureRecognizer? found;
    for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
      rich.text.visitChildren((span) {
        if (span is TextSpan && span.recognizer is TapGestureRecognizer) {
          found = span.recognizer! as TapGestureRecognizer;
          return false;
        }
        return true;
      });
    }
    return found ?? (throw TestFailure('No hay enlaces tocables'));
  }

  Future<void> send(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
    await tester.tap(find.byTooltip('Enviar'));
    await tester.pump();
  }

  testWidgets('Chat con un agente y conversación de prueba (spec 006)', (
    tester,
  ) async {
    // Preparación por HTTP: un agente Publicado y otro en Borrador del mismo admin.
    final adminEmail = uniqueEmail('admin-chat');
    final store = ApiSeeder();
    await store.registerAdmin(adminEmail, business: 'Velas del Lago');
    await store.publishAgent(
      name: 'Velas Aurora',
      description: 'Velas artesanales',
      document: _catalog,
      suggestedQuestions: ['¿Hacen envíos?'],
    );
    await store.prepareAgent(
      name: 'Borrador de prueba',
      description: 'Todavía no publicado',
      document: _catalog,
    );

    // --- Consumidor ---
    await launchApp(tester);
    await waitFor(tester, find.byType(LoginScreen));
    await register(
      tester,
      role: 'Consumidor',
      name: 'Ana Pérez',
      email: uniqueEmail('consumidor-chat'),
    );
    await waitFor(tester, find.byType(ExploreScreen));
    await waitFor(tester, find.text('Velas Aurora'));

    // CA-1, CA-3: la pregunta sugerida de la ficha abre el chat y se envía.
    await tester.tap(find.text('Velas Aurora'));
    await waitFor(tester, find.byType(CatalogAgentScreen));
    await waitFor(tester, find.widgetWithText(ActionChip, '¿Hacen envíos?'));
    await tester.tap(find.widgetWithText(ActionChip, '¿Hacen envíos?'));
    await waitFor(tester, find.byType(ChatScreen));
    // CA-4: la respuesta llega por streaming y queda completa.
    await waitFor(tester, richText(_reply('Velas Aurora', '¿Hacen envíos?')));
    expect(find.text('¿Hacen envíos?'), findsOneWidget);
    // CA-2: la bienvenida queda como primer mensaje.
    expect(
      richText('¡Hola! Soy Velas Aurora. ¿En qué te puedo ayudar?'),
      findsOneWidget,
    );

    // CA-9: formato básico y enlace con confirmación.
    await send(tester, 'Muéstrame el [formato]');
    await waitFor(tester, find.text('Jabones'));
    await waitFor(
      tester,
      find.textContaining('https://example.com/jabones', findRichText: true),
    );
    linkIn(tester).onTap!();
    await waitFor(
      tester,
      find.text('Vas a salir de DocAgents para abrir example.com'),
    );
    await tester.tap(find.text('Cancelar'));
    await tester.pump(const Duration(milliseconds: 500));

    // Spec 007, CA-1, CA-9: el agente consulta el catálogo con el MCP interno.
    await send(tester, '[buscar lavanda]');
    await waitFor(tester, find.text(catalogSearchLabel));
    await waitFor(
      tester,
      richText('Encontré 1 producto: Vela de lavanda (Q45.00)'),
    );
    expect(find.text(catalogSearchLabel), findsNothing);

    // CA-17, CA-18: la conversación aparece en "Conversaciones".
    await tester.pageBack(); // chat → ficha
    await waitFor(tester, find.byType(CatalogAgentScreen));
    await tester.pageBack(); // ficha → Explorar
    await waitFor(tester, find.byType(ExploreScreen));
    await tester.tap(find.text('Conversaciones').last);
    await waitFor(tester, find.byType(ConversationsScreen));
    await waitFor(tester, find.text('Velas Aurora'));

    // CA-17: al volver, el historial sigue ahí. CA-20: reiniciar.
    await tester.tap(find.text('Velas Aurora'));
    await waitFor(tester, find.byType(ChatScreen));
    await waitFor(tester, richText(_reply('Velas Aurora', '¿Hacen envíos?')));
    await tester.tap(find.byTooltip('Más opciones'));
    await waitFor(tester, find.text(restartTitle));
    await tester.tap(find.text(restartTitle));
    await waitFor(tester, find.text(restartMessage));
    await tester.tap(find.widgetWithText(FilledButton, 'Reiniciar'));
    await waitFor(tester, find.widgetWithText(ActionChip, '¿Hacen envíos?'));
    expect(richText(_reply('Velas Aurora', '¿Hacen envíos?')), findsNothing);
    await tester.pageBack();
    await waitFor(tester, find.byType(ConversationsScreen));
    await waitFor(tester, find.text(emptyConversationsMessage));
    await logout(tester);

    // --- Admin: conversación de prueba con el agente en Borrador (CA-25, CA-26) ---
    await login(tester, adminEmail, password);
    await waitFor(tester, find.byType(AgentsListScreen));
    await waitFor(tester, find.text('Borrador de prueba'));
    await tester.tap(find.text('Borrador de prueba'));
    await scrollAndWait(tester, find.text('Vista previa'));
    await tapText(tester, 'Vista previa');
    await waitFor(tester, find.byType(AgentPreviewScreen));
    await tester.tap(find.text('Chat'));
    await waitFor(tester, find.text(testChatNotice));
    await send(tester, 'hola');
    await waitFor(tester, richText(_reply('Borrador de prueba', 'hola')));

    // CA-26: no se guarda: al salir y volver, está vacía.
    await tester.pageBack();
    await scrollAndWait(tester, find.text('Vista previa'));
    await tapText(tester, 'Vista previa');
    await waitFor(tester, find.byType(AgentPreviewScreen));
    await tester.tap(find.text('Chat'));
    await waitFor(tester, find.text(testChatNotice));
    expect(richText(_reply('Borrador de prueba', 'hola')), findsNothing);
  });
}
