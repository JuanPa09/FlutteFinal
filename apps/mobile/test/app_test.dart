import 'package:docagents/features/auth/presentation/screens/login_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/auth_fixtures.dart';
import 'helpers/pump_app.dart';

void main() {
  testWidgets('la app arranca y, sin sesión, muestra el login', (tester) async {
    final repository = MockAuthRepository();
    when(repository.hasStoredSession).thenAnswer((_) async => false);

    await pumpApp(tester, repository);

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
