import 'dart:async';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/features/agents/presentation/screens/agents_list_screen.dart';
import 'package:docagents/features/auth/domain/entities/registration_data.dart';
import 'package:docagents/features/auth/domain/entities/role.dart';
import 'package:docagents/features/auth/domain/entities/user.dart';
import 'package:docagents/features/auth/presentation/screens/login_screen.dart';
import 'package:docagents/features/auth/presentation/screens/register_screen.dart';
import 'package:docagents/features/consumer_home/presentation/consumer_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/pump_app.dart';

Finder field(String label) => find.widgetWithText(TextFormField, label);
final _submit = find.widgetWithText(FilledButton, 'Crear cuenta');

void main() {
  late MockAuthRepository repository;

  setUpAll(registerAuthFallbacks);

  setUp(() {
    repository = MockAuthRepository();
    when(() => repository.hasStoredSession()).thenAnswer((_) async => false);
  });

  /// Pantalla de teléfono (390x844) y navegación login → registro.
  Future<void> openRegister(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpApp(tester, repository);
    unawaited(appRouter(tester).push(AppRoutes.register));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String label, String text) async {
    await tester.ensureVisible(field(label));
    await tester.enterText(field(label), text);
  }

  Future<void> chooseRole(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pump();
  }

  Future<void> tapSubmit(WidgetTester tester) async {
    await tester.ensureVisible(_submit);
    await tester.tap(_submit);
    await tester.pump();
  }

  Future<void> fillValidConsumer(WidgetTester tester) async {
    await chooseRole(tester, 'Consumidor');
    await type(tester, 'Nombre completo', 'Ana Pérez');
    await type(tester, 'Correo electrónico', 'ana@ejemplo.com');
    await type(tester, 'Contraseña', 'Secreta123');
    await type(tester, 'Confirmar contraseña', 'Secreta123');
  }

  void registerAnswers(Future<User> Function() answer) {
    when(() => repository.register(any())).thenAnswer((_) => answer());
  }

  testWidgets('CA-1: pide nombre, correo, contraseña, confirmación y rol', (
    tester,
  ) async {
    await openRegister(tester);

    expect(field('Nombre completo'), findsOneWidget);
    expect(field('Correo electrónico'), findsOneWidget);
    expect(field('Contraseña'), findsOneWidget);
    expect(field('Confirmar contraseña'), findsOneWidget);
    expect(find.text('Consumidor'), findsOneWidget);
    expect(find.text('Administrador'), findsOneWidget);
  });

  testWidgets(
    'CA-2: el nombre del negocio aparece solo al elegir Administrador',
    (tester) async {
      await openRegister(tester);
      expect(field('Nombre del negocio'), findsNothing);

      await chooseRole(tester, 'Administrador');
      expect(field('Nombre del negocio'), findsOneWidget);

      await chooseRole(tester, 'Consumidor');
      expect(field('Nombre del negocio'), findsNothing);
    },
  );

  testWidgets('CA-2: el nombre del negocio es obligatorio para admins', (
    tester,
  ) async {
    await openRegister(tester);
    await chooseRole(tester, 'Administrador');
    await type(tester, 'Nombre completo', 'Carlos Ruiz');
    await type(tester, 'Correo electrónico', 'carlos@tienda.com');
    await type(tester, 'Contraseña', 'Secreta123');
    await type(tester, 'Confirmar contraseña', 'Secreta123');

    await tapSubmit(tester);

    expect(find.text('El nombre del negocio es obligatorio'), findsOneWidget);
    verifyNever(() => repository.register(any()));
  });

  testWidgets('CA-3: un consumidor se registra y entra a su home', (
    tester,
  ) async {
    registerAnswers(() async => consumerUser);
    await openRegister(tester);
    await fillValidConsumer(tester);

    await tapSubmit(tester);
    await tester.pumpAndSettle();

    final sent =
        verify(() => repository.register(captureAny())).captured.single
            as RegistrationData;
    expect(sent.role, Role.consumer);
    expect(sent.email, 'ana@ejemplo.com');
    expect(sent.businessName, isNull);
    expect(find.byType(ConsumerHomeScreen), findsOneWidget);
    expect(appRouter(tester).canPop(), isFalse);
  });

  testWidgets('CA-3: un admin se registra y ve su panel con el negocio', (
    tester,
  ) async {
    registerAnswers(() async => adminUser);
    await openRegister(tester);
    await chooseRole(tester, 'Administrador');
    await type(tester, 'Nombre completo', 'Carlos Ruiz');
    await type(tester, 'Nombre del negocio', 'Tienda Natural');
    await type(tester, 'Correo electrónico', 'carlos@tienda.com');
    await type(tester, 'Contraseña', 'Secreta123');
    await type(tester, 'Confirmar contraseña', 'Secreta123');

    await tapSubmit(tester);
    await tester.pumpAndSettle();

    final sent =
        verify(() => repository.register(captureAny())).captured.single
            as RegistrationData;
    expect(sent.businessName, 'Tienda Natural');
    expect(find.byType(AgentsListScreen), findsOneWidget);
    expect(find.text('Tienda Natural'), findsOneWidget);
  });

  testWidgets('CA-4: correo ya registrado se marca en el campo de correo', (
    tester,
  ) async {
    registerAnswers(() async => throw const Failure.emailTaken());
    await openRegister(tester);
    await fillValidConsumer(tester);

    await tapSubmit(tester);
    await tester.pumpAndSettle();

    expect(find.text('Ya existe una cuenta con este correo'), findsOneWidget);
    expect(find.byType(RegisterScreen), findsOneWidget);

    // Al corregir el correo, el error del servidor desaparece.
    await type(tester, 'Correo electrónico', 'otra@ejemplo.com');
    await tester.pump();
    expect(find.text('Ya existe una cuenta con este correo'), findsNothing);
  });

  testWidgets('CA-5: errores por campo antes de enviar', (tester) async {
    await openRegister(tester);
    await type(tester, 'Nombre completo', 'A');
    await type(tester, 'Correo electrónico', 'no-es-correo');
    await type(tester, 'Contraseña', 'corta');
    await type(tester, 'Confirmar contraseña', 'distinta');

    await tapSubmit(tester);

    expect(
      find.text('Elige si eres administrador o consumidor'),
      findsOneWidget,
    );
    expect(
      find.text('El nombre debe tener entre 2 y 80 caracteres'),
      findsOneWidget,
    );
    expect(find.text('Ingresa un correo válido'), findsOneWidget);
    expect(
      find.text(
        'La contraseña debe tener al menos 8 caracteres, una letra y un número',
      ),
      findsOneWidget,
    );
    expect(find.text('Las contraseñas no coinciden'), findsOneWidget);
    verifyNever(() => repository.register(any()));
  });

  testWidgets('CA-5: errores de campo que devuelve el servidor', (
    tester,
  ) async {
    registerAnswers(
      () async => throw const Failure.validation(
        fieldErrors: {
          'fullName': ['El nombre no es válido'],
        },
      ),
    );
    await openRegister(tester);
    await fillValidConsumer(tester);

    await tapSubmit(tester);
    await tester.pumpAndSettle();

    expect(find.text('Revisa los campos marcados'), findsOneWidget);
    expect(find.text('El nombre no es válido'), findsOneWidget);
  });

  testWidgets('CA-6: indicador de carga y sin envíos duplicados', (
    tester,
  ) async {
    final pending = Completer<User>();
    registerAnswers(() => pending.future);
    await openRegister(tester);
    await fillValidConsumer(tester);

    await tapSubmit(tester);

    // Mientras carga, el botón muestra el indicador en lugar del texto.
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    await tester.pump();
    verify(() => repository.register(any())).called(1);

    pending.complete(consumerUser);
    await tester.pumpAndSettle();
  });

  testWidgets('CA-16: sin conexión avisa y conserva los datos', (tester) async {
    registerAnswers(() async => throw const Failure.network());
    await openRegister(tester);
    await fillValidConsumer(tester);

    await tapSubmit(tester);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'No pudimos conectarnos. Revisa tu conexión e inténtalo de nuevo',
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<TextFormField>(field('Nombre completo')).controller!.text,
      'Ana Pérez',
    );
  });

  testWidgets('el enlace vuelve al login', (tester) async {
    await openRegister(tester);
    final link = find.text('¿Ya tienes cuenta? Inicia sesión');
    await tester.ensureVisible(link);
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
