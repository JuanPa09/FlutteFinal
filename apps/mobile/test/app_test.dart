import 'package:docagents/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('la app arranca y muestra el nombre', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: DocAgentsApp()));
    expect(find.text('DocAgents'), findsOneWidget);
  });
}
