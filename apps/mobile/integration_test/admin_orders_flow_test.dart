// Prueba de punta a punta de la spec 009 en simulador contra el backend real, con el
// modelo falso (AI_PROVIDER=fake, sin costo).
//
// Ejecutar con: scripts/integration-test.sh <dispositivo>
import 'package:docagents/core/storage/secure_session_storage.dart';
import 'package:docagents/features/agents/presentation/screens/agents_list_screen.dart';
import 'package:docagents/features/auth/presentation/screens/login_screen.dart';
import 'package:docagents/features/orders/presentation/business_orders_messages.dart';
import 'package:docagents/features/orders/presentation/screens/business_order_detail_screen.dart';
import 'package:docagents/features/orders/presentation/screens/business_orders_screen.dart';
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

  Future<void> confirmDialog(WidgetTester tester, String label) async {
    await waitFor(tester, find.byType(AlertDialog));
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, label),
      ),
    );
    await tester.pump();
  }

  Future<void> hideSnackBar(WidgetTester tester) async {
    ScaffoldMessenger.of(
      tester.element(find.byType(BusinessOrderDetailScreen)),
    ).hideCurrentSnackBar();
    await tester.pumpAndSettle();
  }

  testWidgets('El admin atiende los pedidos (spec 009)', (tester) async {
    final adminEmail = uniqueEmail('admin-pedidos-009');
    final store = ApiSeeder();
    await store.registerAdmin(adminEmail, business: 'Velas de la Luna');
    final agentId = await store.publishAgent(
      name: 'Velas Luna',
      description: 'Velas artesanales',
      document: _catalog,
    );
    final consumerEmail = uniqueEmail('consumidor-009');
    final consumer = await store.placeOrder(
      agentId,
      consumerEmail: consumerEmail,
      request: '[pedir vela de lavanda x2]',
    );
    await store.placeOrder(
      agentId,
      consumerEmail: consumerEmail,
      request: '[pedir vela de vainilla x1]',
    );
    final placed = await store.consumerOrders(consumer);
    final vainilla = placed[0]['number'] as String; // el más reciente
    final lavanda = placed[1]['number'] as String;

    await launchApp(tester);
    await waitFor(tester, find.byType(LoginScreen));
    await login(tester, adminEmail, password);
    await waitFor(tester, find.byType(AgentsListScreen));

    // CA-3: la insignia cuenta los 2 Pendientes.
    await waitFor(tester, find.text('2'));
    await tester.tap(find.text(businessOrdersTitle).last);
    await waitFor(tester, find.byType(BusinessOrdersScreen));
    // CA-1: los dos, el más reciente primero, con el consumidor.
    await waitFor(tester, find.text(vainilla));
    expect(find.text(lavanda), findsOneWidget);
    expect(find.textContaining('Ana Pérez · Velas Luna'), findsNWidgets(2));

    // CA-8, CA-9: confirmar y enviar el de vainilla.
    await tester.tap(find.text(vainilla));
    await waitFor(tester, find.byType(BusinessOrderDetailScreen));
    await waitFor(tester, find.text('Zona 10, Ciudad de Guatemala'));
    await tester.tap(find.widgetWithText(FilledButton, 'Confirmar pedido'));
    await confirmDialog(tester, 'Confirmar pedido');
    await waitFor(tester, find.text('Marcar como enviado'));
    await hideSnackBar(tester);
    await tester.tap(find.text('Marcar como enviado'));
    await confirmDialog(tester, 'Marcar como enviado');
    await waitFor(tester, find.text('Marcar como entregado'));
    // CA-7: el historial con los tres estados; CA-13c: Enviado ya no se cancela.
    expect(find.text('Enviado'), findsNWidgets(2));
    expect(find.text('Confirmado'), findsOneWidget);
    expect(find.text(cancelOrderLabel), findsNothing);
    await tester.pageBack();
    await waitFor(tester, find.byType(BusinessOrdersScreen));

    // CA-13: cancelar el de lavanda con motivo.
    await tester.tap(find.text(lavanda));
    await waitFor(tester, find.byType(BusinessOrderDetailScreen));
    await waitFor(tester, find.text(cancelOrderLabel));
    await tester.tap(find.text(cancelOrderLabel));
    await waitFor(tester, find.text(cancelSheetTitle(lavanda)));
    await tester.enterText(find.byType(TextField), 'Se agotó la lavanda');
    await hideKeyboard(tester);
    await tester.tap(find.widgetWithText(FilledButton, cancelOrderLabel));
    await waitFor(tester, find.text('$cancelReasonTitle: Se agotó la lavanda'));
    await tester.pageBack();
    await waitFor(tester, find.byType(BusinessOrdersScreen));

    // CA-2: el filtro "Cancelado" muestra solo ese.
    final cancelledChip = find.widgetWithText(ChoiceChip, 'Cancelado');
    await tester.ensureVisible(cancelledChip); // la fila de chips se desplaza
    await tester.pumpAndSettle();
    await tester.tap(cancelledChip);
    final end = DateTime.now().add(const Duration(seconds: 10));
    while (find.text(vainilla).evaluate().isNotEmpty &&
        DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text(vainilla), findsNothing);
    expect(find.text(lavanda), findsOneWidget);

    // CA-11, CA-13b: el consumidor ve los estados nuevos y el motivo.
    final after = await store.consumerOrders(consumer);
    expect(after.map((o) => o['status']), ['shipped', 'cancelled']);
    final cancelled = await store.consumerOrder(
      consumer,
      after[1]['id'] as String,
    );
    expect(cancelled['cancelReason'], 'Se agotó la lavanda');
    expect((cancelled['history'] as List).map((h) => (h as Map)['status']), [
      'pending',
      'cancelled',
    ]);
  });
}
