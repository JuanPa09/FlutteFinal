// Prueba de punta a punta de la spec 001 en simulador/dispositivo contra el backend real.
//
// Requiere el backend corriendo (ver README → "Prueba de integración") y se ejecuta con:
//   flutter test integration_test -d <dispositivo> --dart-define=API_BASE_URL=http://localhost:3001
import 'package:docagents/app.dart';
import 'package:docagents/core/config/env.dart';
import 'package:docagents/core/network/dio_client.dart';
import 'package:docagents/core/providers.dart';
import 'package:docagents/core/router/app_router.dart';
import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/core/storage/secure_session_storage.dart';
import 'package:docagents/features/agents/presentation/screens/agents_list_screen.dart';
import 'package:docagents/features/auth/presentation/screens/login_screen.dart';
import 'package:docagents/features/catalog/presentation/screens/explore_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async => SecureSessionStorage().clear());

  testWidgets('Recorrido del administrador (CA-2, 3, 4, 7, 8, 9, 11, 13, 15)', (
    tester,
  ) async {
    final email = uniqueEmail('admin');
    await launchApp(tester);
    await waitFor(tester, find.byType(LoginScreen));

    // CA-2, CA-3, CA-13: registro como admin → panel con su negocio.
    await register(
      tester,
      role: 'Administrador',
      name: 'Carlos Ruiz',
      email: email,
      business: 'Tienda Natural',
    );
    // Desde la spec 002 el admin entra a "Mis agentes", con su negocio en el encabezado.
    await waitFor(tester, find.byType(AgentsListScreen));
    expect(find.text('Tienda Natural'), findsOneWidget);

    // CA-11: al "reabrir" la app entra sin pedir credenciales (refresh real + Keychain).
    await launchApp(tester);
    await waitFor(tester, find.byType(AgentsListScreen));

    // CA-15: cerrar sesión → login, sin aviso de expiración; al reabrir sigue sin sesión.
    await logout(tester);
    expect(
      find.text('Tu sesión expiró, vuelve a iniciar sesión'),
      findsNothing,
    );
    await launchApp(tester);
    await waitFor(tester, find.byType(LoginScreen));

    // CA-7: login con credenciales correctas (correo con otras mayúsculas).
    await login(tester, email.toUpperCase(), password);
    await waitFor(tester, find.byType(AgentsListScreen));
    await logout(tester);

    // CA-4: registrar de nuevo el mismo correo.
    await register(
      tester,
      role: 'Administrador',
      name: 'Otro Admin',
      email: email,
      business: 'Otra Tienda',
    );
    await waitFor(tester, find.text('Ya existe una cuenta con este correo'));
    await tester.pageBack();
    await waitFor(tester, find.byType(LoginScreen));

    // CA-8: contraseña incorrecta (4 veces).
    for (var i = 0; i < 4; i++) {
      await login(tester, email, 'Incorrecta1');
      await waitFor(tester, find.text('Correo o contraseña incorrectos'));
      await tester.pump(const Duration(milliseconds: 300));
    }
    // CA-9: el quinto intento bloquea la cuenta e indica cuánto falta.
    await login(tester, email, 'Incorrecta1');
    await waitFor(
      tester,
      find.text(
        'Demasiados intentos fallidos. Podrás intentarlo de nuevo en 15 minutos',
      ),
    );
  });

  testWidgets('Recorrido del consumidor (CA-3, 13, 14)', (tester) async {
    await launchApp(tester);
    await waitFor(tester, find.byType(LoginScreen));

    await register(
      tester,
      role: 'Consumidor',
      name: 'Ana Pérez',
      email: uniqueEmail('consumer'),
    );
    // Spec 005: el consumidor entra a Explorar (reemplaza la bienvenida de RN-1.9).
    await waitFor(tester, find.byType(ExploreScreen));

    // CA-14: intentar abrir el área de admin lo devuelve a su área.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DocAgentsApp)),
    );
    container.read(routerProvider).go(AppRoutes.admin);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(AgentsListScreen), findsNothing);
    expect(find.byType(ExploreScreen), findsOneWidget);
  });

  testWidgets('CA-12: un refresh token reutilizado cierra la sesión', (
    tester,
  ) async {
    await launchApp(tester);
    await waitFor(tester, find.byType(LoginScreen));
    await register(
      tester,
      role: 'Consumidor',
      name: 'Luis Gómez',
      email: uniqueEmail('stolen'),
    );
    await waitFor(tester, find.byType(ExploreScreen));

    // Alguien "roba" el refresh token y lo usa antes que la app.
    final stolen = await SecureSessionStorage().readRefreshToken();
    final api = createDio(baseUrl: Env.apiBaseUrl);
    await api.post<Object?>('/auth/refresh', data: {'refreshToken': stolen});

    // Al reabrir, la app presenta el token ya usado: el servidor detecta el reuso.
    await launchApp(tester);
    await waitFor(
      tester,
      find.text('Tu sesión expiró, vuelve a iniciar sesión'),
    );
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets(
    'CA-16: sin servidor muestra el error de conexión y conserva los datos',
    (tester) async {
      await launchApp(
        tester,
        extraOverrides: [
          // Puerto cerrado: error de socket real de la plataforma.
          dioProvider.overrideWithValue(
            createDio(baseUrl: 'http://127.0.0.1:9'),
          ),
        ],
      );
      await waitFor(tester, find.byType(LoginScreen));

      await login(tester, 'ana@ejemplo.com', password);
      await waitFor(
        tester,
        find.text(
          'No pudimos conectarnos. Revisa tu conexión e inténtalo de nuevo',
        ),
      );
      final emailField = tester.widget<TextFormField>(
        field('Correo electrónico'),
      );
      expect(emailField.controller!.text, 'ana@ejemplo.com');
    },
  );
}
