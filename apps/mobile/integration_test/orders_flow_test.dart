// Prueba de punta a punta de la spec 008 en simulador contra el backend real, con el
// modelo falso (AI_PROVIDER=fake, sin costo): `[pedir …]` y `[estado]`.
//
// Ejecutar con: scripts/integration-test.sh <dispositivo>
import 'package:docagents/core/storage/secure_session_storage.dart';
import 'package:docagents/features/auth/presentation/screens/login_screen.dart';
import 'package:docagents/features/catalog/presentation/screens/catalog_agent_screen.dart';
import 'package:docagents/features/catalog/presentation/screens/explore_screen.dart';
import 'package:docagents/features/chat/presentation/screens/chat_screen.dart';
import 'package:docagents/features/orders/presentation/orders_messages.dart';
import 'package:docagents/features/orders/presentation/screens/order_detail_screen.dart';
import 'package:docagents/features/orders/presentation/screens/orders_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support.dart';

const _catalog = '''
Velas Luna — Catálogo
Vela de lavanda — Q45.00
Vela de vainilla — Q40.00
Envíos a todo el país.
''';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async => SecureSessionStorage().clear());

  Finder richText(String text) => find.textContaining(text, findRichText: true);

  Future<void> send(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
    await tester.tap(find.byTooltip('Enviar'));
    await tester.pump();
  }

  testWidgets('Pedido desde el chat (spec 008)', (tester) async {
    final store = ApiSeeder();
    await store.registerAdmin(
      uniqueEmail('admin-pedidos'),
      business: 'Velas de la Luna',
    );
    await store.publishAgent(
      name: 'Velas Luna',
      description: 'Velas artesanales',
      document: _catalog,
    );

    await launchApp(tester);
    await waitFor(tester, find.byType(LoginScreen));
    await register(
      tester,
      role: 'Consumidor',
      name: 'Ana Pérez',
      email: uniqueEmail('consumidor-pedidos'),
    );
    await waitFor(tester, find.byType(ExploreScreen));
    await waitFor(tester, find.text('Velas Luna'));
    await tester.tap(find.text('Velas Luna'));
    await waitFor(tester, find.byType(CatalogAgentScreen));
    await tapText(tester, 'Conversar');
    await waitFor(tester, find.byType(ChatScreen));

    // CA-1, CA-2: el agente arma la propuesta y la app la muestra como tarjeta.
    await send(tester, '[pedir vela de lavanda x2]');
    await waitFor(tester, find.text(proposalTitle));
    expect(find.text('2 × Vela de lavanda\nQ 45,00 c/u'), findsOneWidget);
    expect(richText('Total Q90,00'), findsOneWidget);

    // CA-6: confirmar con los datos de entrega.
    await tester.ensureVisible(find.text(confirmOrderLabel));
    await tester.tap(find.text(confirmOrderLabel));
    await waitFor(tester, find.text(deliveryTitle));
    await tester.enterText(
      find.widgetWithText(TextField, phoneLabel),
      '+502 5555-1234',
    );
    await tester.enterText(
      find.widgetWithText(TextField, addressLabel),
      'Zona 10, Ciudad de Guatemala',
    );
    await hideKeyboard(tester);
    await tester.tap(find.widgetWithText(FilledButton, confirmOrderLabel).last);
    // CA-11: la tarjeta queda confirmada con el número del pedido.
    await waitFor(tester, find.textContaining('confirmado'));
    final number = RegExp(r'P-\d{6}')
        .firstMatch(
          tester.widgetList<Text>(find.textContaining('Pedido P-')).first.data!,
        )!
        .group(0)!;
    expect(find.text(confirmOrderLabel), findsNothing);

    // CA-14: el detalle desde la tarjeta.
    await tester.tap(find.text(viewOrderLabel));
    await waitFor(tester, find.byType(OrderDetailScreen));
    await waitFor(tester, find.text('Zona 10, Ciudad de Guatemala'));
    // El chip y, desde la spec 009, el historial (CA-7).
    expect(find.text('Pendiente'), findsNWidgets(2));
    expect(find.textContaining('2 × Vela de lavanda'), findsOneWidget);
    await tester.pageBack();
    await waitFor(tester, find.byType(ChatScreen));
    // El aviso "Pedido … confirmado" tapa el campo de texto unos segundos.
    ScaffoldMessenger.of(
      tester.element(find.byType(ChatScreen)),
    ).hideCurrentSnackBar();
    await tester.pumpAndSettle();

    // CA-17: el agente consulta el estado.
    await send(tester, '[estado]');
    await waitFor(tester, richText('"status":"Pendiente"'));
    expect(richText(number), findsWidgets);

    // CA-13: el pedido aparece en la pestaña Pedidos.
    await tester.pageBack(); // chat → ficha
    await waitFor(tester, find.byType(CatalogAgentScreen));
    await tester.pageBack(); // ficha → Explorar
    await waitFor(tester, find.byType(ExploreScreen));
    await tester.tap(find.text('Pedidos').last);
    await waitFor(tester, find.byType(OrdersScreen));
    await waitFor(tester, find.text(number));
    expect(find.text('Pendiente'), findsOneWidget);
  });
}
