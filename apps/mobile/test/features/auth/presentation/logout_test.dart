import 'dart:async';

import 'package:docagents/features/admin_home/presentation/admin_home_screen.dart';
import 'package:docagents/features/auth/domain/entities/user.dart';
import 'package:docagents/features/auth/presentation/screens/login_screen.dart';
import 'package:docagents/features/consumer_home/presentation/consumer_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/pump_app.dart';

final _logoutButton = find.widgetWithText(OutlinedButton, 'Cerrar sesión');
final _confirmButton = find.widgetWithText(FilledButton, 'Cerrar sesión');

void main() {
  late MockAuthRepository repository;

  setUp(() {
    repository = MockAuthRepository();
    when(() => repository.logout()).thenAnswer((_) async {});
  });

  Future<void> signedInAs(WidgetTester tester, User user) async {
    when(() => repository.hasStoredSession()).thenAnswer((_) async => true);
    when(() => repository.refreshSession()).thenAnswer((_) async => user);
    await pumpApp(tester, repository);
  }

  testWidgets('RN-1.9: ambos homes muestran "Cerrar sesión"', (tester) async {
    await signedInAs(tester, adminUser);
    expect(find.byType(AdminHomeScreen), findsOneWidget);
    expect(_logoutButton, findsOneWidget);
  });

  testWidgets('CA-15: pide confirmación antes de cerrar sesión', (
    tester,
  ) async {
    await signedInAs(tester, consumerUser);

    await tester.tap(_logoutButton);
    await tester.pumpAndSettle();

    expect(find.text('¿Cerrar sesión?'), findsOneWidget);
    expect(
      find.text(
        'Tendrás que ingresar tu correo y contraseña para volver a entrar.',
      ),
      findsOneWidget,
    );
    verifyNever(() => repository.logout());
  });

  testWidgets('cancelar no cierra la sesión', (tester) async {
    await signedInAs(tester, consumerUser);

    await tester.tap(_logoutButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.text('¿Cerrar sesión?'), findsNothing);
    expect(find.byType(ConsumerHomeScreen), findsOneWidget);
    verifyNever(() => repository.logout());
  });

  for (final (role, user) in [
    ('admin', adminUser),
    ('consumidor', consumerUser),
  ]) {
    testWidgets('CA-15: el $role confirma y vuelve al login', (tester) async {
      await signedInAs(tester, user);

      await tester.tap(_logoutButton);
      await tester.pumpAndSettle();
      await tester.tap(_confirmButton);
      await tester.pumpAndSettle();

      verify(() => repository.logout()).called(1);
      expect(find.byType(LoginScreen), findsOneWidget);
      // Fue un cierre voluntario: no se muestra el aviso de sesión expirada.
      expect(
        find.text('Tu sesión expiró, vuelve a iniciar sesión'),
        findsNothing,
      );
      expect(appRouter(tester).canPop(), isFalse);
    });
  }

  testWidgets('mientras cierra sesión, el botón muestra carga y no se repite', (
    tester,
  ) async {
    final pending = Completer<void>();
    when(() => repository.logout()).thenAnswer((_) => pending.future);
    await signedInAs(tester, consumerUser);

    await tester.tap(_logoutButton);
    await tester.pumpAndSettle();
    await tester.tap(_confirmButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final button = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text('Cerrar sesión'),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(button.onPressed, isNull);

    pending.complete();
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    verify(() => repository.logout()).called(1);
  });
}
