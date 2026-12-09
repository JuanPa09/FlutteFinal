// Prueba de punta a punta de la spec 003 en simulador contra el backend real.
//
// El backend corre con el worker en segundo plano y AI_PROVIDER=fake (determinista y sin costo).
// El comportamiento real de Claude se valida con `npm run eval:ingestion` (con costo y aprobación).
//
// Ejecutar con: scripts/integration-test.sh <dispositivo>
import 'dart:convert';

import 'package:docagents/core/storage/secure_session_storage.dart';
import 'package:docagents/features/agents/data/agents_data_providers.dart';
import 'package:docagents/features/agents/presentation/screens/agent_detail_screen.dart';
import 'package:docagents/features/agents/presentation/screens/agent_form_screen.dart';
import 'package:docagents/features/agents/presentation/screens/catalog_screen.dart';
import 'package:docagents/features/auth/presentation/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support.dart';

const _catalog = '''
Tienda Natural — Catálogo 2026
Jabón de avena — Q25.00
Champú de romero — Q48.50
Crema de manos — Q30.00
Hacemos pedidos con nuestro servidor MCP: https://mcp.tienda-natural.example/mcp
Envíos a todo el país en 48 horas.
''';

const _analysisReady = 'Encontramos 3 productos con precio';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async => SecureSessionStorage().clear());

  /// Espera a [finder] desplazando la pantalla hacia abajo si hace falta
  /// (las listas solo construyen lo que está cerca de la vista).
  Future<void> scrollAndWait(
    WidgetTester tester,
    Finder finder, {
    Duration timeout = const Duration(seconds: 40),
  }) async {
    final end = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 500));
      if (finder.evaluate().isNotEmpty) {
        await tester.ensureVisible(finder.first);
        await tester.pump(const Duration(milliseconds: 300));
        return;
      }
      final scrollable = find.byType(Scrollable);
      if (scrollable.evaluate().isNotEmpty) {
        await tester.drag(
          scrollable.first,
          const Offset(0, -250),
          warnIfMissed: false,
        );
      }
    }
    throw TestFailure('No apareció: $finder');
  }

  Future<void> waitUntilGone(WidgetTester tester, Finder finder) async {
    final end = DateTime.now().add(const Duration(seconds: 40));
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 500));
      if (finder.evaluate().isEmpty) return;
    }
    throw TestFailure('No desapareció: $finder');
  }

  Future<void> scrollToTop(WidgetTester tester) async {
    await tester.fling(
      find.byType(Scrollable).first,
      const Offset(0, 3000),
      3000,
    );
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('Ingesta y clasificación de punta a punta (spec 003)', (
    tester,
  ) async {
    final picker = DiskFilePicker();
    await launchApp(
      tester,
      extraOverrides: [filePickerServiceProvider.overrideWithValue(picker)],
    );
    await waitFor(tester, find.byType(LoginScreen));
    await register(
      tester,
      role: 'Administrador',
      name: 'Inés Morales',
      email: uniqueEmail('ingesta'),
      business: 'Tienda Natural',
    );
    await waitFor(tester, find.text('Aún no tienes agentes'));

    await tapText(tester, 'Crear mi primer agente');
    await waitFor(tester, find.byType(AgentFormScreen));
    await type(tester, 'Nombre del agente', 'Asistente de la tienda');
    await tapText(tester, 'Crear agente');
    await waitFor(tester, find.byType(AgentDetailScreen));
    expect(
      find.text('Agrega al menos una fuente que se pueda leer'),
      findsOneWidget,
    ); // CA-18

    // CA-1, CA-2, CA-9: se sube el catálogo y, sin recargar, se procesa y se analiza solo.
    picker.next = [await writeFile('catalogo-2026.txt', utf8.encode(_catalog))];
    await tapText(tester, 'Subir archivo');
    await scrollAndWait(tester, find.text(_analysisReady));

    // CA-10, CA-11, CA-14, CA-21: tipo, catálogo con precios, moneda y MCP.
    expect(find.text('Lo que aprendió el agente'), findsOneWidget);
    await scrollAndWait(
      tester,
      find.text('GTQ (detectada en la documentación)'),
    );
    await scrollAndWait(tester, find.text('Q 25,00'));
    await scrollAndWait(
      tester,
      find.text('https://mcp.tienda-natural.example/mcp'),
    );
    expect(find.text('No se conecta en esta versión'), findsOneWidget);
    await scrollAndWait(tester, find.text('Lista'));

    // CA-12, CA-13: pasar a Informativo y volver a la sugerencia.
    await scrollToTop(tester);
    await scrollAndWait(tester, find.text('Informativo'));
    await tester.tap(find.text('Informativo'));
    await scrollAndWait(tester, find.text('Usar la sugerencia (Ventas)'));
    await tester.tap(find.text('Usar la sugerencia (Ventas)'));
    await waitUntilGone(tester, find.text('Usar la sugerencia (Ventas)'));

    // CA-11: catálogo completo.
    await scrollAndWait(tester, find.text('Ver catálogo completo (3)'));
    await tester.tap(find.text('Ver catálogo completo (3)'));
    await waitFor(tester, find.byType(CatalogScreen));
    await scrollAndWait(tester, find.text('Champú de romero'));
    expect(find.text('3 productos · GTQ'), findsOneWidget);
    await tester.pageBack();
    await waitFor(tester, find.byType(AgentDetailScreen));

    // CA-7: una página que no se puede descargar queda Con error, con su motivo.
    await scrollAndWait(tester, find.text('Agregar URL'));
    await tester.tap(find.text('Agregar URL'));
    await waitFor(tester, find.text('URL de la página'));
    await type(
      tester,
      'URL de la página',
      'https://no-existe.docagents-prueba.invalid/faq',
    );
    await tapText(tester, 'Agregar');
    await scrollAndWait(
      tester,
      find.text(
        'Con error: No pudimos descargar la página. Puede que no responda',
      ),
    );
    expect(find.text('Reintentar'), findsOneWidget);

    // CA-17 + CA-16: volver a procesar todo; al terminar, el análisis sigue al día.
    await scrollToTop(tester);
    await tester.tap(find.byTooltip('Más opciones'));
    await waitFor(tester, find.text('Volver a procesar todo'));
    await tapText(tester, 'Volver a procesar todo');
    await tester.tap(find.widgetWithText(FilledButton, 'Procesar'));
    await waitFor(tester, find.text('Procesando de nuevo todas las fuentes'));
    await waitUntilGone(tester, find.text('Actualizando…'));
    await scrollToTop(tester);
    await scrollAndWait(tester, find.text(_analysisReady));
  });
}
