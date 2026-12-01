// Prueba de punta a punta de la spec 005 en simulador contra el backend real.
//
// Los agentes publicados se preparan por HTTP (ApiSeeder); el consumidor recorre la app.
//
// Ejecutar con: scripts/integration-test.sh <dispositivo>
import 'dart:convert';

import 'package:docagents/core/storage/secure_session_storage.dart';
import 'package:docagents/features/auth/presentation/screens/login_screen.dart';
import 'package:docagents/features/catalog/presentation/catalog_messages.dart';
import 'package:docagents/features/catalog/presentation/screens/catalog_agent_screen.dart';
import 'package:docagents/features/catalog/presentation/screens/explore_screen.dart';
import 'package:docagents/features/catalog/presentation/screens/favorites_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support.dart';

const _catalog = '''
Jabones Sofía — Catálogo 2026
Jabón de avena — Q25.00
Jabón de miel — Q28.00
Envíos a todo el país.
''';

const _faq = '''
Preguntas frecuentes de Soporte Ágil
Para cambiar tu contraseña abre Ajustes y elige Seguridad.
Para cancelar tu suscripción escríbenos desde la app.
''';

/// PNG de 1×1: el servidor lo re-codifica (ADR-0007).
final _logo = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async => SecureSessionStorage().clear());

  Future<void> pullToRefresh(WidgetTester tester, Finder anchor) async {
    await tester.fling(anchor, const Offset(0, 400), 1000);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  testWidgets('Catálogo y favoritos de punta a punta (spec 005)', (
    tester,
  ) async {
    // Preparación por HTTP: dos negocios, cada uno con un agente publicado.
    final store = ApiSeeder();
    await store.registerAdmin(
      uniqueEmail('tienda'),
      business: 'Tienda Natural',
    );
    final jabones = await store.publishAgent(
      name: 'Jabones Sofía',
      description: 'Jabones artesanales para piel sensible',
      document: _catalog,
    );
    await store.uploadAvatar(jabones, _logo);

    final saas = ApiSeeder();
    await saas.registerAdmin(uniqueEmail('saas'), business: 'SaaS Ágil');
    final soporte = await saas.publishAgent(
      name: 'Soporte Ágil',
      description: 'Ayuda con tu suscripción',
      document: _faq,
    );

    // Consumidor.
    await launchApp(tester);
    await waitFor(tester, find.byType(LoginScreen));
    await register(
      tester,
      role: 'Consumidor',
      name: 'Ana Pérez',
      email: uniqueEmail('consumidor'),
    );
    await waitFor(tester, find.byType(ExploreScreen));

    // CA-1, CA-2: los dos agentes, con su negocio; la imagen subida reemplaza las iniciales.
    await waitFor(tester, find.text('Soporte Ágil'));
    expect(find.text('Jabones Sofía'), findsOneWidget);
    expect(find.text('de Tienda Natural'), findsOneWidget);
    expect(find.text('de SaaS Ágil'), findsOneWidget);
    expect(find.text('JS'), findsNothing); // RN-5.5: se ve el logo
    expect(find.text('SÁ'), findsOneWidget); // sin imagen: iniciales

    // CA-6: búsqueda sin tilde.
    await tester.enterText(find.byType(SearchBar), 'jabon');
    await waitFor(tester, find.text('de Tienda Natural'));
    expect(find.text('Soporte Ágil'), findsNothing);

    // CA-8: sin resultados → limpiar.
    await tester.enterText(find.byType(SearchBar), 'zapatos');
    await waitFor(tester, find.text('No encontramos agentes para «zapatos»'));
    await tester.tap(find.text('Limpiar búsqueda'));
    await waitFor(tester, find.text('Soporte Ágil'));

    // CA-7: "Toman pedidos".
    await tester.tap(find.widgetWithText(FilterChip, 'Toman pedidos'));
    await waitFor(tester, find.text('Jabones Sofía'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Soporte Ágil'), findsNothing);
    await tester.tap(find.widgetWithText(FilterChip, 'Toman pedidos'));
    await waitFor(tester, find.text('Soporte Ágil'));

    // CA-9, CA-10, CA-12: ficha, "Conversar" deshabilitado y favorito.
    await tester.tap(find.text('Soporte Ágil'));
    await waitFor(tester, find.byType(CatalogAgentScreen));
    await waitFor(
      tester,
      find.text('¡Hola! Soy Soporte Ágil. ¿En qué te puedo ayudar?'),
    );
    expect(find.text('Disponible pronto'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Conversar'))
          .onPressed,
      isNull,
    );
    await tester.tap(find.byTooltip('Agregar a favoritos'));
    await waitFor(tester, find.byTooltip('Quitar de favoritos'));
    await tester.pageBack();
    await waitFor(tester, find.byType(ExploreScreen));

    // CA-13: aparece en Favoritos.
    await tester.tap(find.text('Favoritos').last);
    await waitFor(tester, find.byType(FavoritesScreen));
    await waitFor(tester, find.text('Ayuda con tu suscripción'));

    // CA-14 (RN-4.7): el admin lo despublica → queda "No disponible por ahora".
    await saas.unpublish(soporte);
    await pullToRefresh(tester, find.text('Soporte Ágil'));
    await waitFor(tester, find.text('de SaaS Ágil · $unavailableLabel'));
    await tester.tap(find.text('Quitar'));
    await waitFor(tester, find.text(emptyFavoritesMessage));

    // RN-5.1: ya no aparece en Explorar.
    await tester.tap(find.text('Explorar').last);
    await waitFor(tester, find.byType(ExploreScreen));
    await pullToRefresh(tester, find.text('Jabones Sofía'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Soporte Ágil'), findsNothing);
    expect(find.text('Jabones Sofía'), findsOneWidget);
  });
}
