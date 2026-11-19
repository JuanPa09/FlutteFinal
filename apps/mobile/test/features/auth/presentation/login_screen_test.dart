import 'dart:async';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/auth/domain/entities/user.dart';
import 'package:docagents/features/auth/presentation/screens/login_screen.dart';
import 'package:docagents/features/auth/presentation/screens/register_screen.dart';
import 'package:docagents/features/consumer_home/presentation/consumer_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/pump_app.dart';

final _emailField = find.widgetWithText(TextFormField, 'Correo electrónico');
final _passwordField = find.widgetWithText(TextFormField, 'Contraseña');
final _submitButton = find.widgetWithText(FilledButton, 'Iniciar sesión');

void main() {
  late MockAuthRepository repository;

  setUp(() {
    repository = MockAuthRepository();
    when(() => repository.hasStoredSession()).thenAnswer((_) async => false);
  });

  void loginAnswers(Future<User> Function() answer) {
    when(
      () => repository.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) => answer());
  }

  Future<void> fillAndSubmit(
    WidgetTester tester, {
    String email = 'ana@ejemplo.com',
    String password = 'Secreta123',
  }) async {
    await tester.enterText(_emailField, email);
    await tester.enterText(_passwordField, password);
    await tester.tap(_submitButton);
    await tester.pump();
  }

  testWidgets('CA-7: credenciales correctas llevan al home del rol', (
    tester,
  ) async {
    loginAnswers(() async => consumerUser);
    await pumpApp(tester, repository);

    await fillAndSubmit(tester, email: '  ANA@Ejemplo.com ');
    await tester.pumpAndSettle();

    verify(
      () => repository.login(email: 'ana@ejemplo.com', password: 'Secreta123'),
    ).called(1);
    expect(find.byType(ConsumerHomeScreen), findsOneWidget);
  });

  testWidgets('CA-8: credenciales incorrectas muestran el mensaje genérico', (
    tester,
  ) async {
    loginAnswers(() async => throw const Failure.invalidCredentials());
    await pumpApp(tester, repository);

    await fillAndSubmit(tester);
    await tester.pumpAndSettle();

    expect(find.text('Correo o contraseña incorrectos'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('CA-9: cuenta bloqueada indica cuánto falta', (tester) async {
    loginAnswers(
      () async =>
          throw const Failure.accountLocked(retryAfter: Duration(minutes: 15)),
    );
    await pumpApp(tester, repository);

    await fillAndSubmit(tester);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Demasiados intentos fallidos. Podrás intentarlo de nuevo en 15 minutos',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'CA-10: mientras valida muestra carga y evita envíos duplicados',
    (tester) async {
      final pending = Completer<User>();
      loginAnswers(() => pending.future);
      await pumpApp(tester, repository);

      await fillAndSubmit(tester);

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.byType(FilledButton));
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      verify(
        () => repository.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).called(1);

      pending.complete(consumerUser);
      await tester.pumpAndSettle();
    },
  );

  testWidgets('CA-16: sin conexión muestra el mensaje y conserva lo escrito', (
    tester,
  ) async {
    loginAnswers(() async => throw const Failure.network());
    await pumpApp(tester, repository);

    await fillAndSubmit(
      tester,
      email: 'ana@ejemplo.com',
      password: 'Secreta123',
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'No pudimos conectarnos. Revisa tu conexión e inténtalo de nuevo',
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<TextFormField>(_emailField).controller!.text,
      'ana@ejemplo.com',
    );
    expect(
      tester.widget<TextFormField>(_passwordField).controller!.text,
      'Secreta123',
    );
  });

  testWidgets('CA-12: tras una sesión expirada muestra el aviso', (
    tester,
  ) async {
    when(() => repository.hasStoredSession()).thenAnswer((_) async => true);
    when(
      () => repository.refreshSession(),
    ).thenThrow(const Failure.sessionExpired());
    await pumpApp(tester, repository);

    expect(
      find.text('Tu sesión expiró, vuelve a iniciar sesión'),
      findsOneWidget,
    );
  });

  testWidgets('campos vacíos se marcan sin llamar al servidor', (tester) async {
    await pumpApp(tester, repository);

    await tester.tap(_submitButton);
    await tester.pump();

    expect(find.text('El correo es obligatorio'), findsOneWidget);
    expect(find.text('La contraseña es obligatoria'), findsOneWidget);
    verifyNever(
      () => repository.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('la contraseña está oculta y se puede mostrar', (tester) async {
    await pumpApp(tester, repository);
    EditableText passwordText() => tester.widget<EditableText>(
      find.descendant(of: _passwordField, matching: find.byType(EditableText)),
    );

    expect(passwordText().obscureText, isTrue);
    await tester.tap(find.byTooltip('Mostrar contraseña'));
    await tester.pump();
    expect(passwordText().obscureText, isFalse);
  });

  testWidgets('el enlace lleva al registro y se puede volver', (tester) async {
    await pumpApp(tester, repository);

    await tester.tap(find.text('¿No tienes cuenta? Crea una'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
