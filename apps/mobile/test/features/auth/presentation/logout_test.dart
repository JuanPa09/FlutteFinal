import 'dart:async';

import 'package:docagents/features/agents/presentation/screens/agents_list_screen.dart';
import 'package:docagents/features/auth/domain/entities/user.dart';
import 'package:docagents/features/auth/presentation/screens/login_screen.dart';
import 'package:docagents/features/consumer_home/presentation/consumer_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/pump_app.dart';

final _consumerLogoutButton = find.widgetWithText(
  OutlinedButton,
  'Cerrar sesión',
);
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

  /// Consumidor: botón en su home (RN-1.9). Admin: menú de cuenta en "Mis agentes" (spec 002, CA-4).
  Future<void> startLogout(WidgetTester tester, User user) async {
    if (user.isAdmin) {
      await tester.tap(find.byTooltip('Cuenta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cerrar sesión'));
    } else {
      await tester.tap(_consumerLogoutButton);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('RN-1.9: el home del consumidor muestra "Cerrar sesión"', (
    tester,
  ) async {
    await signedInAs(tester, consumerUser);
    expect(_consumerLogoutButton, findsOneWidget);
  });

  testWidgets(
    'spec 002 CA-4: "Mis agentes" ofrece cerrar sesión en el menú de cuenta',
    (tester) async {
      await signedInAs(tester, adminUser);
      expect(find.byType(AgentsListScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Cuenta'));
      await tester.pumpAndSettle();

      expect(find.text('Carlos Ruiz'), findsOneWidget);
      expect(find.text('carlos@tienda.com'), findsOneWidget);
      expect(find.text('Cerrar sesión'), findsOneWidget);
    },
  );

  testWidgets('CA-15: pide confirmación antes de cerrar sesión', (
    tester,
  ) async {
    await signedInAs(tester, consumerUser);
    await startLogout(tester, consumerUser);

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
    await startLogout(tester, consumerUser);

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
      await startLogout(tester, user);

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

    await startLogout(tester, consumerUser);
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
