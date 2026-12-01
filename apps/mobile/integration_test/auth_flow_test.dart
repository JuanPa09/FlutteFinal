// Prueba de punta a punta de la spec 001 en simulador/dispositivo contra el backend real.
//
// Requiere el backend corriendo (ver README → "Prueba de integración") y se ejecuta con:
//   flutter test integration_test -d <dispositivo> --dart-define=API_BASE_URL=http://localhost:3001
import 'package:docagents/app.dart';
import 'package:docagents/composition_root.dart';
import 'package:docagents/core/config/env.dart';
import 'package:docagents/core/network/dio_client.dart';
import 'package:docagents/core/providers.dart';
import 'package:docagents/core/router/app_router.dart';
import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/core/storage/secure_session_storage.dart';
import 'package:docagents/features/agents/presentation/screens/agents_list_screen.dart';
import 'package:docagents/features/auth/presentation/screens/login_screen.dart';
import 'package:docagents/features/auth/presentation/screens/register_screen.dart';
import 'package:docagents/features/consumer_home/presentation/consumer_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

const _password = 'Secreta123';
final _runId = DateTime.now().millisecondsSinceEpoch;

String uniqueEmail(String prefix) => '$prefix-$_runId@docagents.test';

Finder field(String label) => find.widgetWithText(TextFormField, label);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async => SecureSessionStorage().clear());

  /// Monta la app "desde cero", como si se abriera de nuevo (estado en memoria vacío).
  Future<void> launchApp(
    WidgetTester tester, {
    List<Override> extraOverrides = const [],
  }) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [...appProviderOverrides, ...extraOverrides],
        child: const DocAgentsApp(),
      ),
    );
  }

  /// Espera (con red real) a que aparezca [finder].
  Future<void> waitFor(
    WidgetTester tester,
    Finder finder, {
    Duration timeout = const Duration(seconds: 20),
  }) async {
    final end = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 100));
      if (finder.evaluate().isNotEmpty) {
        // Deja terminar la animación de transición: al acabar, la pantalla
        // anterior queda "offstage" y los finders dejan de verla.
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        return;
      }
    }
    throw TestFailure('No apareció: $finder');
  }

  Future<void> type(WidgetTester tester, String label, String text) async {
    await tester.ensureVisible(field(label));
    await tester.enterText(field(label), text);
    await tester.pump();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pump();
  }

  Future<void> login(WidgetTester tester, String email, String password) async {
    await type(tester, 'Correo electrónico', email);
    await type(tester, 'Contraseña', password);
    await tester.tap(find.widgetWithText(FilledButton, 'Iniciar sesión'));
    await tester.pump();
  }

  /// Admin: menú de cuenta en "Mis agentes" (spec 002). Consumidor: botón en su home.
  Future<void> logout(WidgetTester tester) async {
    final menu = find.byTooltip('Cuenta');
    if (menu.evaluate().isNotEmpty) {
      await tester.tap(menu);
      await waitFor(tester, find.text('Cerrar sesión'));
      await tester.tap(find.text('Cerrar sesión'));
    } else {
      await tester.tap(find.widgetWithText(OutlinedButton, 'Cerrar sesión'));
    }
    await waitFor(tester, find.text('¿Cerrar sesión?'));
    await tester.tap(find.widgetWithText(FilledButton, 'Cerrar sesión'));
    await waitFor(tester, find.byType(LoginScreen));
  }

  Future<void> register(
    WidgetTester tester, {
    required String role,
    required String name,
    required String email,
    String? business,
  }) async {
    await tapText(tester, '¿No tienes cuenta? Crea una');
    await waitFor(tester, find.byType(RegisterScreen));
    await tapText(tester, role);
    await type(tester, 'Nombre completo', name);
    if (business != null) await type(tester, 'Nombre del negocio', business);
    await type(tester, 'Correo electrónico', email);
    await type(tester, 'Contraseña', _password);
    await type(tester, 'Confirmar contraseña', _password);
    final submit = find.widgetWithText(FilledButton, 'Crear cuenta');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pump();
  }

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
    await login(tester, email.toUpperCase(), _password);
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
    await waitFor(tester, find.byType(ConsumerHomeScreen));
    expect(find.text('¡Hola, Ana Pérez!'), findsOneWidget);

    // CA-14: intentar abrir el área de admin lo devuelve a su área.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DocAgentsApp)),
    );
    container.read(routerProvider).go(AppRoutes.admin);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(AgentsListScreen), findsNothing);
    expect(find.byType(ConsumerHomeScreen), findsOneWidget);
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
    await waitFor(tester, find.byType(ConsumerHomeScreen));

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

      await login(tester, 'ana@ejemplo.com', _password);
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
