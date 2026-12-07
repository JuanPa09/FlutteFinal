import 'dart:async';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/features/catalog/domain/entities/catalog_entities.dart';
import 'package:docagents/features/catalog/presentation/catalog_messages.dart';
import 'package:docagents/features/catalog/presentation/screens/explore_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/catalog_fixtures.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late MockAuthRepository auth;
  late MockCatalogRepository catalog;

  setUpAll(registerCatalogFallbacks);

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasStoredSession()).thenAnswer((_) async => true);
    when(() => auth.refreshSession()).thenAnswer((_) async => consumerUser);
    catalog = MockCatalogRepository();
    when(
      () => catalog.browse(any(), cursor: any(named: 'cursor')),
    ).thenAnswer((_) async => CatalogPage(items: [card()]));
    when(catalog.listFavorites).thenAnswer((_) async => []);
  });

  Future<void> openProfile(
    WidgetTester tester,
    Future<CatalogAgent> Function() answer, {
    Size? screenSize,
  }) async {
    when(() => catalog.getAgent('a1')).thenAnswer((_) => answer());
    await pumpApp(
      tester,
      auth,
      catalogRepository: catalog,
      screenSize: screenSize,
    );
    unawaited(appRouter(tester).push(AppRoutes.catalogAgent('a1')));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'CA-9: imagen, nombre, negocio, "Toma pedidos", descripción, bienvenida y preguntas',
    (tester) async {
      await openProfile(tester, () async => catalogAgent());

      expect(find.text('JS'), findsOneWidget); // iniciales
      expect(find.text('Jabones Sofía'), findsOneWidget);
      expect(find.text('de Tienda Natural'), findsOneWidget);
      expect(find.text('Toma pedidos'), findsOneWidget);
      expect(find.text('Jabones artesanales'), findsOneWidget);
      expect(
        find.text('¡Hola! Soy Jabones Sofía. ¿En qué te puedo ayudar?'),
        findsOneWidget,
      );
      expect(find.widgetWithText(ActionChip, '¿Hacen envíos?'), findsOneWidget);
    },
  );

  testWidgets('un agente Informativo no muestra "Toma pedidos"', (
    tester,
  ) async {
    await openProfile(tester, () async => catalogAgent(takesOrders: false));
    expect(find.text('Toma pedidos'), findsNothing);
  });

  testWidgets('CA-10: "Conversar" deshabilitado y preguntas sin acción', (
    tester,
  ) async {
    await openProfile(tester, () async => catalogAgent());

    final conversar = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Conversar'),
    );
    expect(conversar.onPressed, isNull);
    expect(find.text('Disponible pronto'), findsOneWidget);
    expect(
      tester
          .widget<ActionChip>(find.widgetWithText(ActionChip, '¿Hacen envíos?'))
          .onPressed,
      isNull,
    );
  });

  testWidgets('CA-12: el favorito de la ficha se refleja en Explorar', (
    tester,
  ) async {
    when(
      () => catalog.setFavorite('a1', favorite: true),
    ).thenAnswer((_) async {});
    await openProfile(tester, () async => catalogAgent());

    await tester.tap(find.byTooltip('Agregar a favoritos'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Quitar de favoritos'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(ExploreScreen), findsOneWidget);
    expect(find.byTooltip('Quitar de favoritos'), findsOneWidget);
  });

  testWidgets('CA-11: no disponible muestra el mensaje y vuelve a Explorar', (
    tester,
  ) async {
    await openProfile(tester, () async => throw const Failure.notFound());

    expect(find.text(notAvailableMessage), findsOneWidget);
    await tester.tap(find.text('Volver a Explorar'));
    await tester.pumpAndSettle();
    expect(find.byType(ExploreScreen), findsOneWidget);
  });

  testWidgets('CA-18: sin conexión permite reintentar', (tester) async {
    var fail = true;
    await openProfile(tester, () async {
      if (fail) {
        fail = false;
        throw const Failure.network();
      }
      return catalogAgent();
    });

    expect(find.textContaining('conexión'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Jabones Sofía'), findsOneWidget);
  });

  testWidgets('no desborda en un teléfono angosto con textos largos', (
    tester,
  ) async {
    await openProfile(
      tester,
      () async => catalogAgent(
        name: 'Nombre muy largo de un agente ' * 3,
        questions: [for (var i = 0; i < 4; i++) '${'Pregunta ' * 10}$i'],
      ),
      screenSize: const Size(320, 700),
    );
    expect(tester.takeException(), isNull);
  });
}
