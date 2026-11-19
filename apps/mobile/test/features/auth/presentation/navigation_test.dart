import 'dart:async';

import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/features/admin_home/presentation/admin_home_screen.dart';
import 'package:docagents/features/auth/domain/entities/user.dart';
import 'package:docagents/features/auth/presentation/controllers/session_controller.dart';
import 'package:docagents/features/auth/presentation/screens/login_screen.dart';
import 'package:docagents/features/auth/presentation/screens/splash_screen.dart';
import 'package:docagents/features/consumer_home/presentation/consumer_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late MockAuthRepository repository;

  setUp(() {
    repository = MockAuthRepository();
    when(() => repository.hasStoredSession()).thenAnswer((_) async => false);
    when(() => repository.clearLocalSession()).thenAnswer((_) async {});
  });

  void restoresAs(User user) {
    when(() => repository.hasStoredSession()).thenAnswer((_) async => true);
    when(() => repository.refreshSession()).thenAnswer((_) async => user);
  }

  testWidgets('muestra el Splash mientras restaura la sesión', (tester) async {
    final pending = Completer<bool>();
    when(() => repository.hasStoredSession()).thenAnswer((_) => pending.future);

    await pumpApp(tester, repository, settle: false);
    await tester.pump();
    expect(find.byType(SplashScreen), findsOneWidget);

    pending.complete(false);
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('sin sesión lleva al login', (tester) async {
    await pumpApp(tester, repository);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('CA-11/CA-13 + RN-1.9: admin entra a su panel de bienvenida', (
    tester,
  ) async {
    restoresAs(adminUser);
    await pumpApp(tester, repository);

    expect(find.byType(AdminHomeScreen), findsOneWidget);
    expect(find.text('¡Hola, Carlos Ruiz!'), findsOneWidget);
    expect(find.text('Tienda Natural'), findsOneWidget);
  });

  testWidgets('CA-11/CA-13 + RN-1.9: consumidor entra al catálogo', (
    tester,
  ) async {
    restoresAs(consumerUser);
    await pumpApp(tester, repository);

    expect(find.byType(ConsumerHomeScreen), findsOneWidget);
    expect(find.text('¡Hola, Ana Pérez!'), findsOneWidget);
  });

  testWidgets('CA-14: un consumidor no puede abrir el panel de admin', (
    tester,
  ) async {
    restoresAs(consumerUser);
    await pumpApp(tester, repository);

    appRouter(tester).go(AppRoutes.admin);
    await tester.pumpAndSettle();

    expect(find.byType(AdminHomeScreen), findsNothing);
    expect(find.byType(ConsumerHomeScreen), findsOneWidget);
  });

  testWidgets('CA-14: un admin no puede abrir el área de consumidor', (
    tester,
  ) async {
    restoresAs(adminUser);
    await pumpApp(tester, repository);

    appRouter(tester).go(AppRoutes.consumer);
    await tester.pumpAndSettle();

    expect(find.byType(AdminHomeScreen), findsOneWidget);
  });

  testWidgets('el home no permite volver atrás al login', (tester) async {
    restoresAs(consumerUser);
    await pumpApp(tester, repository);

    expect(appRouter(tester).canPop(), isFalse);
  });

  testWidgets('CA-12: si la sesión expira durante el uso, vuelve al login', (
    tester,
  ) async {
    restoresAs(adminUser);
    await pumpApp(tester, repository);
    expect(find.byType(AdminHomeScreen), findsOneWidget);

    await appContainer(
      tester,
    ).read(sessionControllerProvider.notifier).expire();
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('el Splash muestra el nombre de la app', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
    expect(find.text('DocAgents'), findsOneWidget);
  });
}
