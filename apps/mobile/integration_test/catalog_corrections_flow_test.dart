// Prueba de punta a punta de la spec 011 en simulador contra el backend real, con el
// modelo falso (AI_PROVIDER=fake, sin costo).
//
// Ejecutar con: scripts/integration-test.sh <dispositivo>
import 'package:docagents/core/storage/secure_session_storage.dart';
import 'package:docagents/features/agents/presentation/screens/agent_detail_screen.dart';
import 'package:docagents/features/agents/presentation/screens/agents_list_screen.dart';
import 'package:docagents/features/agents/presentation/screens/catalog_screen.dart';
import 'package:docagents/features/auth/presentation/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support.dart';

/// La miel aparece dos veces con precios distintos (posible duplicado).
const _document = '''
Miel del Valle — lista de precios
Miel de abeja 500 g — Q60.00
Polen — Q45.00
Propóleo — Q50.00
Miel de abeja 500 g — Q65.00
Envíos a todo el país.
''';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async => SecureSessionStorage().clear());

  /// El detalle es largo: espera y desplaza hasta el elemento.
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

  Future<void> savePrice(WidgetTester tester) async {
    await hideKeyboard(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await waitFor(tester, find.text('Precio guardado'));
  }

  Future<void> openMenu(WidgetTester tester, String name) async {
    final menu = find.byTooltip('Opciones de $name');
    await tester.ensureVisible(menu);
    await tester.tap(menu);
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('Corrección del catálogo (spec 011)', (tester) async {
    final adminEmail = uniqueEmail('admin-catalogo');
    final seeder = ApiSeeder();
    await seeder.registerAdmin(adminEmail, business: 'Miel del Valle');
    await seeder.prepareAgent(
      name: 'Colmena Viva',
      description: 'Productos de la colmena',
      document: _document,
    );

    await launchApp(tester);
    await waitFor(tester, find.byType(LoginScreen));
    await login(tester, adminEmail, password);
    await waitFor(tester, find.byType(AgentsListScreen));
    await waitFor(tester, find.text('Colmena Viva'));
    await tester.tap(find.text('Colmena Viva'));
    await waitFor(tester, find.byType(AgentDetailScreen));

    // CA-9: "Lo que aprendió el agente" avisa del duplicado y lleva al catálogo.
    await scrollAndWait(
      tester,
      find.text('Revisa tu catálogo: 1 producto con precios distintos.'),
    );
    await tapText(tester, 'Revisar el catálogo');
    await waitFor(tester, find.byType(CatalogScreen));
    expect(find.text('3 productos · GTQ'), findsOneWidget);

    // CA-7, CA-8: elegir el precio de la miel entre los encontrados.
    await waitFor(
      tester,
      find.text('Posible duplicado. Precios encontrados: Q 60,00 · Q 65,00'),
    );
    await tapText(tester, 'Elegir el precio');
    await waitFor(tester, find.text('Precios en tu documentación'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Q 65,00'));
    await tester.pump();
    await savePrice(tester);
    expect(find.textContaining('Posible duplicado'), findsNothing);
    expect(find.textContaining('precios distintos'), findsNothing);

    // CA-3, CA-2: corregir el precio del polen.
    await openMenu(tester, 'Polen');
    await tapText(tester, 'Corregir precio');
    await waitFor(tester, find.text('Precio en tu documentación'));
    await tester.enterText(find.byType(TextField), '42,5');
    await tester.pump();
    await savePrice(tester);
    await waitFor(tester, find.text('Q 42,50'));
    expect(find.text('Documento: Q 45,00'), findsOneWidget);

    // CA-10: retirar el propóleo.
    await openMenu(tester, 'Propóleo');
    await tapText(tester, 'Retirar');
    await waitFor(tester, find.text('Retiraste «Propóleo» del catálogo'));
    expect(find.text('Retirado'), findsOneWidget);

    // La vista previa del detalle muestra el catálogo vigente y ya no avisa.
    await tester.pageBack();
    await waitFor(tester, find.byType(AgentDetailScreen));
    await scrollAndWait(tester, find.text('Ver catálogo completo (4)'));
    expect(find.text('Q 65,00'), findsOneWidget);
    expect(find.text('Q 42,50'), findsOneWidget);
    expect(find.text('Precio corregido'), findsNWidgets(2));
    expect(find.text('Retirado'), findsOneWidget);
    expect(find.textContaining('Revisa tu catálogo'), findsNothing);
  });
}
