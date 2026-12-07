import 'dart:async';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/catalog/domain/entities/catalog_entities.dart';
import 'package:docagents/features/catalog/presentation/catalog_messages.dart';
import 'package:docagents/features/catalog/presentation/screens/catalog_agent_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/catalog_fixtures.dart';
import '../../../helpers/pump_app.dart';

const debounce = Duration(milliseconds: 300);

/// La lista (vertical); el campo del buscador también es un Scrollable (horizontal).
final _list = find.byWidgetPredicate(
  (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
);

List<CatalogCard> cards(int count, {int from = 0, String prefix = 'Agente'}) =>
    [
      for (var i = from; i < from + count; i++)
        card(id: '$prefix-$i', name: '$prefix $i'),
    ];

void main() {
  late MockAuthRepository auth;
  late MockCatalogRepository catalog;

  setUpAll(registerCatalogFallbacks);

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasStoredSession()).thenAnswer((_) async => true);
    when(() => auth.refreshSession()).thenAnswer((_) async => consumerUser);
    catalog = MockCatalogRepository();
    when(catalog.listFavorites).thenAnswer((_) async => []);
  });

  void serve(CatalogPage Function(CatalogQuery, String?) answer) {
    when(() => catalog.browse(any(), cursor: any(named: 'cursor'))).thenAnswer(
      (i) async => answer(
        i.positionalArguments.first as CatalogQuery,
        i.namedArguments[#cursor] as String?,
      ),
    );
  }

  Future<void> open(WidgetTester tester) =>
      pumpApp(tester, auth, catalogRepository: catalog);

  Future<void> typeSearch(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(SearchBar), text);
    await tester.pump(debounce);
    await tester.pumpAndSettle();
  }

  testWidgets('CA-1, CA-2: muestra las tarjetas con el negocio', (
    tester,
  ) async {
    serve(
      (_, _) => CatalogPage(
        items: [
          card(),
          card(
            id: 'a2',
            name: 'Soporte SaaS',
            businessName: 'SaaS Ágil',
            description: 'Ayuda con tu suscripción',
            takesOrders: false,
          ),
        ],
      ),
    );
    await open(tester);

    expect(find.text('Jabones Sofía'), findsOneWidget);
    expect(find.text('de Tienda Natural'), findsOneWidget);
    expect(find.text('Jabones artesanales'), findsOneWidget);
    expect(find.text('Soporte SaaS'), findsOneWidget);
    expect(find.text('de SaaS Ágil'), findsOneWidget);
    expect(find.text('Toma pedidos'), findsOneWidget);
  });

  testWidgets('CA-4: sin agentes publicados muestra el mensaje', (
    tester,
  ) async {
    serve((_, _) => const CatalogPage(items: []));
    await open(tester);
    expect(find.text(emptyCatalogMessage), findsOneWidget);
  });

  testWidgets('CA-3: al bajar carga la página siguiente hasta el final', (
    tester,
  ) async {
    serve(
      (_, cursor) => switch (cursor) {
        null => CatalogPage(items: cards(20), nextCursor: 'c2'),
        'c2' => CatalogPage(items: cards(5, from: 20)),
        _ => throw StateError('cursor inesperado'),
      },
    );
    await open(tester);
    expect(find.text('Agente 0'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Agente 24'),
      500,
      scrollable: _list,
    );
    await tester.pumpAndSettle();

    expect(find.text('Agente 24'), findsOneWidget);
    verify(() => catalog.browse(const CatalogQuery(), cursor: 'c2')).called(1);
    verifyNever(
      () => catalog.browse(
        any(),
        cursor: any(named: 'cursor', that: isNot(anyOf(isNull, 'c2'))),
      ),
    );
  });

  testWidgets('CA-18: si falla la página siguiente se puede reintentar', (
    tester,
  ) async {
    var failNext = true;
    serve((_, cursor) {
      if (cursor == null) {
        return CatalogPage(items: cards(20), nextCursor: 'c2');
      }
      if (failNext) {
        failNext = false;
        throw const Failure.network();
      }
      return CatalogPage(items: cards(1, from: 20));
    });
    await open(tester);

    await tester.scrollUntilVisible(
      find.text('Reintentar'),
      500,
      scrollable: _list,
    );
    // Seguir desplazándose no vuelve a pedir la página: solo "Reintentar".
    await tester.drag(_list, const Offset(0, -300));
    await tester.pumpAndSettle();
    verify(() => catalog.browse(const CatalogQuery(), cursor: 'c2')).called(1);
    expect(find.textContaining('conexión'), findsOneWidget);

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Agente 20'),
      500,
      scrollable: _list,
    );
    expect(find.text('Agente 20'), findsOneWidget);
  });

  group('búsqueda y filtro (CA-6 a CA-8)', () {
    testWidgets('espera a que deje de escribir y busca una sola vez', (
      tester,
    ) async {
      serve((q, _) => CatalogPage(items: q.text == null ? cards(2) : [card()]));
      await open(tester);

      await tester.enterText(find.byType(SearchBar), 'ja');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(find.byType(SearchBar), 'jabon');
      await tester.pump(debounce);
      await tester.pumpAndSettle();

      verify(() => catalog.browse(const CatalogQuery(text: 'jabon'))).called(1);
      verifyNever(() => catalog.browse(const CatalogQuery(text: 'ja')));
      expect(find.text('Jabones Sofía'), findsOneWidget);
    });

    testWidgets('una respuesta vieja no pisa a la nueva', (tester) async {
      final slow = Completer<CatalogPage>();
      when(
        () => catalog.browse(any(), cursor: any(named: 'cursor')),
      ).thenAnswer((i) {
        final query = i.positionalArguments.first as CatalogQuery;
        return switch (query.text) {
          'jabon' => slow.future,
          'soporte' => Future.value(
            CatalogPage(
              items: [card(id: 's', name: 'Soporte SaaS')],
            ),
          ),
          _ => Future.value(CatalogPage(items: cards(2))),
        };
      });
      await open(tester);

      // Con la respuesta lenta pendiente, el indicador gira: se avanza el reloj a mano.
      await tester.enterText(find.byType(SearchBar), 'jabon');
      await tester.pump(debounce);
      await tester.pump();
      await tester.enterText(find.byType(SearchBar), 'soporte');
      await tester.pump(debounce);
      await tester.pump();
      slow.complete(CatalogPage(items: [card(name: 'Respuesta vieja')]));
      await tester.pumpAndSettle();

      expect(find.text('Soporte SaaS'), findsOneWidget);
      expect(find.text('Respuesta vieja'), findsNothing);
    });

    testWidgets('RN-5.3: un solo carácter no busca', (tester) async {
      serve((_, _) => CatalogPage(items: cards(2)));
      await open(tester);
      await typeSearch(tester, 'j');
      verify(
        () => catalog.browse(const CatalogQuery()),
      ).called(1); // solo el inicial
    });

    testWidgets(
      'CA-8: sin resultados muestra el texto y "Limpiar búsqueda" vuelve a todo',
      (tester) async {
        serve((q, _) => CatalogPage(items: q.isFiltered ? [] : cards(2)));
        await open(tester);

        await typeSearch(tester, 'xyz');
        expect(find.text('No encontramos agentes para «xyz»'), findsOneWidget);

        await tester.tap(find.text('Limpiar búsqueda'));
        await tester.pumpAndSettle();
        expect(find.text('Agente 0'), findsOneWidget);
        expect(
          tester.widget<SearchBar>(find.byType(SearchBar)).controller!.text,
          isEmpty,
        );
      },
    );

    testWidgets('CA-7: "Toman pedidos" filtra y se combina con la búsqueda', (
      tester,
    ) async {
      serve((_, _) => CatalogPage(items: [card()]));
      await open(tester);

      await tester.tap(find.widgetWithText(FilterChip, 'Toman pedidos'));
      await tester.pumpAndSettle();
      verify(
        () => catalog.browse(const CatalogQuery(takesOrders: true)),
      ).called(1);

      await typeSearch(tester, 'jabon');
      verify(
        () => catalog.browse(
          const CatalogQuery(text: 'jabon', takesOrders: true),
        ),
      ).called(1);
      expect(
        tester
            .widget<FilterChip>(
              find.widgetWithText(FilterChip, 'Toman pedidos'),
            )
            .selected,
        isTrue,
      );
    });

    testWidgets('solo el filtro sin resultados tiene su propio texto', (
      tester,
    ) async {
      serve((q, _) => CatalogPage(items: q.takesOrders ? [] : cards(1)));
      await open(tester);
      await tester.tap(find.widgetWithText(FilterChip, 'Toman pedidos'));
      await tester.pumpAndSettle();
      expect(
        find.text('No encontramos agentes que tomen pedidos'),
        findsOneWidget,
      );
    });
  });

  testWidgets('CA-5: deslizar hacia abajo actualiza', (tester) async {
    var round = 0;
    serve((_, _) {
      round++;
      return CatalogPage(items: [card(name: 'Versión $round')]);
    });
    await open(tester);
    expect(find.text('Versión 1'), findsOneWidget);

    await tester.fling(find.text('Versión 1'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Versión 2'), findsOneWidget);
  });

  testWidgets('CA-18: sin conexión muestra el error y "Reintentar"', (
    tester,
  ) async {
    var fail = true;
    serve((_, _) {
      if (fail) {
        fail = false;
        throw const Failure.network();
      }
      return CatalogPage(items: [card()]);
    });
    await open(tester);

    expect(find.textContaining('conexión'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Jabones Sofía'), findsOneWidget);
  });

  testWidgets('CA-9: tocar una tarjeta abre la ficha', (tester) async {
    serve((_, _) => CatalogPage(items: [card()]));
    await open(tester);
    await tester.tap(find.text('Jabones Sofía'));
    await tester.pumpAndSettle();
    expect(find.byType(CatalogAgentScreen), findsOneWidget);
  });

  testWidgets('no desborda en un teléfono angosto', (tester) async {
    serve(
      (_, _) => CatalogPage(
        items: [
          card(
            name: 'Nombre muy largo de agente ' * 3,
            businessName: 'Negocio larguísimo ' * 4,
            description: 'Descripción. ' * 20,
          ),
        ],
      ),
    );
    await pumpApp(
      tester,
      auth,
      catalogRepository: catalog,
      screenSize: const Size(320, 800),
    );
    expect(tester.takeException(), isNull);
  });
}
