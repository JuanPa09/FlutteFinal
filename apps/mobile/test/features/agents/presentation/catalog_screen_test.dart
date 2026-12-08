import 'dart:async';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/features/agents/domain/entities/catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/agents_fixtures.dart';
import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/pump_app.dart';

const _fullCatalog = Catalog(
  currency: 'GTQ',
  review: CatalogReview(duplicates: 1),
  items: [
    CatalogItem(
      key: 'p1',
      name: 'Jabón de avena y miel',
      price: '25.00',
      description: 'Jabón artesanal para piel sensible.',
      uses: 'Rostro y cuerpo',
      precautions: 'No usar si hay alergia a la miel',
    ),
    CatalogItem(
      key: 'p2',
      name: 'Miel de abeja 500 g',
      price: '60.00',
      review: CatalogItemReview.duplicate,
    ),
    CatalogItem(
      key: 'p3',
      name: 'Miel de abeja 500 g',
      price: '65.00',
      review: CatalogItemReview.duplicate,
    ),
    CatalogItem(
      key: 'p4',
      name: 'Difusor de bambú',
      price: '1250.50',
      currency: 'USD',
    ),
  ],
);

void main() {
  late MockAuthRepository auth;
  late MockAgentsRepository agents;

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasStoredSession()).thenAnswer((_) async => true);
    when(() => auth.refreshSession()).thenAnswer((_) async => adminUser);
    agents = MockAgentsRepository();
    when(() => agents.listAgents()).thenAnswer((_) async => [summary()]);
  });

  Future<void> openCatalog(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 4000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpApp(tester, auth, agentsRepository: agents);
    unawaited(appRouter(tester).push(AppRoutes.agentCatalog('a1')));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'CA-11: muestra cada producto con precio, descripción, usos y precauciones',
    (tester) async {
      when(() => agents.getCatalog('a1')).thenAnswer((_) async => _fullCatalog);
      await openCatalog(tester);

      expect(find.text('4 productos · GTQ'), findsOneWidget);
      expect(find.text('Jabón de avena y miel'), findsOneWidget);
      expect(find.text('Q 25,00'), findsOneWidget);
      expect(find.text('Jabón artesanal para piel sensible.'), findsOneWidget);
      expect(find.textContaining('Rostro y cuerpo'), findsOneWidget);
      expect(
        find.textContaining('No usar si hay alergia a la miel'),
        findsOneWidget,
      );
    },
  );

  testWidgets('un producto con su propia moneda usa esa moneda', (
    tester,
  ) async {
    when(() => agents.getCatalog('a1')).thenAnswer((_) async => _fullCatalog);
    await openCatalog(tester);
    expect(find.text('\$ 1.250,50'), findsOneWidget);
  });

  testWidgets('caso borde: los posibles duplicados se destacan con un aviso', (
    tester,
  ) async {
    when(() => agents.getCatalog('a1')).thenAnswer((_) async => _fullCatalog);
    await openCatalog(tester);

    expect(
      find.textContaining('Hay productos repetidos con precios distintos'),
      findsOneWidget,
    );
    expect(find.text('Posible duplicado con otro precio'), findsNWidgets(2));
    expect(find.text('Q 60,00'), findsOneWidget);
    expect(find.text('Q 65,00'), findsOneWidget);
  });

  testWidgets('CA-21: sin moneda lo indica y muestra solo el número', (
    tester,
  ) async {
    when(() => agents.getCatalog('a1')).thenAnswer(
      (_) async => const Catalog(
        items: [CatalogItem(key: 'p1', name: 'Vela', price: '12.50')],
      ),
    );
    await openCatalog(tester);

    expect(find.textContaining('no indica la moneda'), findsOneWidget);
    expect(find.text('12,50'), findsOneWidget);
    expect(find.text('1 producto'), findsOneWidget);
  });

  testWidgets('sin productos muestra un estado vacío', (tester) async {
    when(
      () => agents.getCatalog('a1'),
    ).thenAnswer((_) async => const Catalog());
    await openCatalog(tester);
    expect(
      find.text('Este agente no tiene productos con precio'),
      findsOneWidget,
    );
  });

  testWidgets('CA-20: un agente ajeno o borrado', (tester) async {
    when(() => agents.getCatalog('a1')).thenThrow(const Failure.notFound());
    await openCatalog(tester);
    expect(find.text('Este agente ya no existe'), findsOneWidget);
  });

  testWidgets('un error de red se puede reintentar', (tester) async {
    var calls = 0;
    when(() => agents.getCatalog('a1')).thenAnswer((_) async {
      if (calls++ == 0) throw const Failure.network();
      return _fullCatalog;
    });
    await openCatalog(tester);

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Jabón de avena y miel'), findsOneWidget);
  });
}
