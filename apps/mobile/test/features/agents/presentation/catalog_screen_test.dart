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

const _soap = CatalogItem(
  key: 'jabon de avena y miel',
  name: 'Jabón de avena y miel',
  price: '25.00',
  documentPrices: ['25.00'],
  description: 'Jabón artesanal para piel sensible.',
  uses: 'Rostro y cuerpo',
  precautions: 'No usar si hay alergia a la miel',
);
const _honey = CatalogItem(
  key: 'miel de abeja 500 g',
  name: 'Miel de abeja 500 g',
  documentPrices: ['60.00', '65.00'],
  review: CatalogItemReview.duplicate,
);
const _diffuser = CatalogItem(
  key: 'difusor de bambu',
  name: 'Difusor de bambú',
  price: '1250.50',
  documentPrices: ['1250.50'],
  currency: 'USD',
);

const _fullCatalog = Catalog(
  currency: 'GTQ',
  offered: 3,
  review: CatalogReview(duplicates: 1),
  items: [_soap, _honey, _diffuser],
);

void main() {
  late MockAuthRepository auth;
  late MockAgentsRepository agents;

  setUpAll(() => registerFallbackValue(const CatalogChange.discardWaiting()));

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasStoredSession()).thenAnswer((_) async => true);
    when(() => auth.refreshSession()).thenAnswer((_) async => adminUser);
    agents = MockAgentsRepository();
    when(() => agents.listAgents()).thenAnswer((_) async => [summary()]);
  });

  Future<void> openCatalog(
    WidgetTester tester, [
    Catalog catalog = _fullCatalog,
  ]) async {
    tester.view.physicalSize = const Size(1170, 4000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    when(() => agents.getCatalog('a1')).thenAnswer((_) async => catalog);
    await pumpApp(tester, auth, agentsRepository: agents);
    unawaited(appRouter(tester).push(AppRoutes.agentCatalog('a1')));
    await tester.pumpAndSettle();
  }

  /// El servidor responde [after] al cambio.
  void answerUpdate(Catalog after) => when(
    () => agents.updateCatalogItem(any(), any(), any()),
  ).thenAnswer((_) async => after);

  Future<void> openMenu(WidgetTester tester, String name) async {
    await tester.tap(find.byTooltip('Opciones de $name'));
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  group('ver el catálogo (003, CA-11; 011, CA-1, CA-2)', () {
    testWidgets('cada producto con precio, descripción, usos y precauciones', (
      tester,
    ) async {
      await openCatalog(tester);
      expect(find.text('3 productos · GTQ'), findsOneWidget);
      expect(find.text('Jabón de avena y miel'), findsOneWidget);
      expect(find.text('Q 25,00'), findsOneWidget);
      expect(find.text('Jabón artesanal para piel sensible.'), findsOneWidget);
      expect(find.textContaining('Rostro y cuerpo'), findsOneWidget);
      expect(
        find.textContaining('No usar si hay alergia a la miel'),
        findsOneWidget,
      );
    });

    testWidgets('un producto con su propia moneda usa esa moneda', (
      tester,
    ) async {
      await openCatalog(tester);
      expect(find.text('\$ 1.250,50'), findsOneWidget);
    });

    testWidgets('CA-1, CA-2: corregido muestra la etiqueta y el precio del '
        'documento; retirado, su etiqueta', (tester) async {
      await openCatalog(
        tester,
        const Catalog(
          currency: 'GTQ',
          offered: 1,
          items: [
            CatalogItem(
              key: 'vela',
              name: 'Vela',
              price: '45.00',
              documentPrices: ['50.00'],
              corrected: true,
            ),
            CatalogItem(
              key: 'polen',
              name: 'Polen',
              price: '45.00',
              documentPrices: ['45.00'],
              withdrawn: true,
            ),
          ],
        ),
      );
      expect(find.text('Precio corregido'), findsOneWidget);
      expect(find.text('Documento: Q 50,00'), findsOneWidget);
      expect(find.text('Retirado'), findsOneWidget);
    });

    testWidgets('CA-21: sin moneda lo indica y muestra solo el número', (
      tester,
    ) async {
      await openCatalog(
        tester,
        const Catalog(
          items: [
            CatalogItem(
              key: 'vela',
              name: 'Vela',
              price: '12.50',
              documentPrices: ['12.50'],
            ),
          ],
        ),
      );
      expect(find.textContaining('no indica la moneda'), findsOneWidget);
      expect(find.text('12,50'), findsOneWidget);
      expect(find.text('1 producto'), findsOneWidget);
    });

    testWidgets('sin productos muestra un estado vacío', (tester) async {
      await openCatalog(tester, const Catalog());
      expect(
        find.text('Este agente no tiene productos con precio'),
        findsOneWidget,
      );
    });

    testWidgets('003, CA-20: un agente ajeno o borrado', (tester) async {
      tester.view.physicalSize = const Size(1170, 4000);
      addTearDown(tester.view.reset);
      when(() => agents.getCatalog('a1')).thenThrow(const Failure.notFound());
      await pumpApp(tester, auth, agentsRepository: agents);
      unawaited(appRouter(tester).push(AppRoutes.agentCatalog('a1')));
      await tester.pumpAndSettle();
      expect(find.text('Este agente ya no existe'), findsOneWidget);
    });

    testWidgets('un error de red se puede reintentar', (tester) async {
      tester.view.physicalSize = const Size(1170, 4000);
      addTearDown(tester.view.reset);
      var calls = 0;
      when(() => agents.getCatalog('a1')).thenAnswer((_) async {
        if (calls++ == 0) throw const Failure.network();
        return _fullCatalog;
      });
      await pumpApp(tester, auth, agentsRepository: agents);
      unawaited(appRouter(tester).push(AppRoutes.agentCatalog('a1')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('Jabón de avena y miel'), findsOneWidget);
    });
  });

  group('corregir un precio (CA-3 a CA-6)', () {
    testWidgets('CA-3: "Corregir precio" guarda el precio normalizado', (
      tester,
    ) async {
      await openCatalog(tester);
      answerUpdate(
        _fullCatalog.copyWith(
          items: [
            _soap.copyWith(price: '22.50', corrected: true),
            _honey,
            _diffuser,
          ],
        ),
      );
      await openMenu(tester, 'Jabón de avena y miel');
      await choose(tester, 'Corregir precio');
      expect(find.text('Precio en tu documentación'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '22,5');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      verify(
        () => agents.updateCatalogItem(
          'a1',
          'jabon de avena y miel',
          const CatalogChange.setPrice('22.50'),
        ),
      ).called(1);
      expect(find.text('Guardar'), findsNothing);
      expect(find.text('Precio guardado'), findsOneWidget);
      expect(find.text('Q 22,50'), findsOneWidget);
      expect(find.text('Documento: Q 25,00'), findsOneWidget);
    });

    testWidgets('CA-4: un precio inválido no se envía y se explica', (
      tester,
    ) async {
      await openCatalog(tester);
      await openMenu(tester, 'Jabón de avena y miel');
      await choose(tester, 'Corregir precio');

      for (final input in ['0', '4.555', '-3', '']) {
        await tester.enterText(find.byType(TextField), input);
        await tester.tap(find.text('Guardar'));
        await tester.pumpAndSettle();
        expect(
          find.text('El precio debe ser mayor que 0 y tener hasta 2 decimales'),
          findsOneWidget,
          reason: input,
        );
      }
      verifyNever(() => agents.updateCatalogItem(any(), any(), any()));
    });

    testWidgets('CA-4: el error del servidor aparece junto al campo', (
      tester,
    ) async {
      await openCatalog(tester);
      when(() => agents.updateCatalogItem(any(), any(), any())).thenThrow(
        const Failure.validation(
          fieldErrors: {
            'price': ['Precio no permitido'],
          },
        ),
      );
      await openMenu(tester, 'Jabón de avena y miel');
      await choose(tester, 'Corregir precio');
      await tester.enterText(find.byType(TextField), '30');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      expect(find.text('Precio no permitido'), findsOneWidget);
      expect(find.text('Guardar'), findsOneWidget);
    });

    testWidgets('CA-5: "Usar el precio del documento" en un corregido', (
      tester,
    ) async {
      const corrected = CatalogItem(
        key: 'vela',
        name: 'Vela',
        price: '45.00',
        documentPrices: ['50.00'],
        corrected: true,
      );
      await openCatalog(
        tester,
        const Catalog(currency: 'GTQ', offered: 1, items: [corrected]),
      );
      answerUpdate(
        const Catalog(
          currency: 'GTQ',
          offered: 1,
          items: [
            CatalogItem(
              key: 'vela',
              name: 'Vela',
              price: '50.00',
              documentPrices: ['50.00'],
            ),
          ],
        ),
      );
      await openMenu(tester, 'Vela');
      await choose(tester, 'Usar el precio del documento');
      verify(
        () => agents.updateCatalogItem(
          'a1',
          'vela',
          const CatalogChange.usePriceFromDocument(),
        ),
      ).called(1);
      expect(find.text('Q 50,00'), findsOneWidget);
      expect(find.text('Precio corregido'), findsNothing);
    });

    testWidgets('un producto sin corregir no ofrece "Usar el precio del '
        'documento"', (tester) async {
      await openCatalog(tester);
      await openMenu(tester, 'Jabón de avena y miel');
      expect(find.text('Usar el precio del documento'), findsNothing);
    });

    testWidgets('CA-6: salir con un cambio sin guardar pide confirmación', (
      tester,
    ) async {
      await openCatalog(tester);
      await openMenu(tester, 'Jabón de avena y miel');
      await choose(tester, 'Corregir precio');
      await tester.enterText(find.byType(TextField), '30');

      // "Cancelar" de la hoja.
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('¿Descartar el cambio?'), findsOneWidget);
      // "Cancelar" del diálogo: sigue editando.
      await tester.tap(find.text('Cancelar').last);
      await tester.pumpAndSettle();
      expect(find.text('Guardar'), findsOneWidget);

      // Tocar fuera no la cierra.
      await tester.tapAt(const Offset(20, 40));
      await tester.pumpAndSettle();
      expect(find.text('Guardar'), findsOneWidget);

      // El botón atrás del sistema también pregunta.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('¿Descartar el cambio?'), findsOneWidget);
      await tester.tap(find.text('Descartar'));
      await tester.pumpAndSettle();
      expect(find.text('Guardar'), findsNothing);
      verifyNever(() => agents.updateCatalogItem(any(), any(), any()));
    });

    testWidgets('CA-6: sin cambios se cierra sin preguntar', (tester) async {
      await openCatalog(tester);
      await openMenu(tester, 'Jabón de avena y miel');
      await choose(tester, 'Corregir precio');
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('¿Descartar el cambio?'), findsNothing);
      expect(find.text('Guardar'), findsNothing);
    });
  });

  group('posibles duplicados (CA-7 a CA-9)', () {
    testWidgets('CA-7, CA-9: agrupados con sus precios y un aviso', (
      tester,
    ) async {
      await openCatalog(tester);
      expect(
        find.textContaining('1 producto aparece con precios distintos'),
        findsOneWidget,
      );
      expect(
        find.text('Posible duplicado. Precios encontrados: Q 60,00 · Q 65,00'),
        findsOneWidget,
      );
      expect(find.text('Por confirmar'), findsOneWidget);
    });

    testWidgets('CA-8: elegir uno de los precios encontrados', (tester) async {
      await openCatalog(tester);
      answerUpdate(
        _fullCatalog.copyWith(
          review: const CatalogReview(),
          items: [
            _soap,
            _honey.copyWith(
              price: '65.00',
              corrected: true,
              review: CatalogItemReview.none,
            ),
            _diffuser,
          ],
        ),
      );
      await tester.tap(find.text('Elegir el precio').first);
      await tester.pumpAndSettle();
      expect(find.text('Precios en tu documentación'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Q 65,00'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      verify(
        () => agents.updateCatalogItem(
          'a1',
          'miel de abeja 500 g',
          const CatalogChange.setPrice('65.00'),
        ),
      ).called(1);
      expect(find.textContaining('Posible duplicado'), findsNothing);
      expect(find.textContaining('precios distintos'), findsNothing);
    });

    testWidgets('CA-8: o escribir otro', (tester) async {
      await openCatalog(tester);
      answerUpdate(_fullCatalog);
      await tester.tap(find.text('Elegir el precio').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '62');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      verify(
        () => agents.updateCatalogItem(
          'a1',
          'miel de abeja 500 g',
          const CatalogChange.setPrice('62.00'),
        ),
      ).called(1);
    });
  });

  group('retirar (CA-10, CA-11)', () {
    testWidgets('CA-10: retirar y volver a ofrecer', (tester) async {
      await openCatalog(tester);
      answerUpdate(
        _fullCatalog.copyWith(
          offered: 2,
          items: [_soap.copyWith(withdrawn: true), _honey, _diffuser],
        ),
      );
      await openMenu(tester, 'Jabón de avena y miel');
      await choose(tester, 'Retirar');
      verify(
        () => agents.updateCatalogItem(
          'a1',
          'jabon de avena y miel',
          const CatalogChange.setWithdrawn(true),
        ),
      ).called(1);
      expect(find.text('Retirado'), findsOneWidget);
      expect(
        find.text('Retiraste «Jabón de avena y miel» del catálogo'),
        findsOneWidget,
      );

      answerUpdate(_fullCatalog);
      await openMenu(tester, 'Jabón de avena y miel');
      await choose(tester, 'Volver a ofrecer');
      verify(
        () => agents.updateCatalogItem(
          'a1',
          'jabon de avena y miel',
          const CatalogChange.setWithdrawn(false),
        ),
      ).called(1);
      expect(find.text('Retirado'), findsNothing);
    });

    testWidgets('CA-11: el último producto no se puede retirar', (
      tester,
    ) async {
      await openCatalog(tester);
      when(
        () => agents.updateCatalogItem(any(), any(), any()),
      ).thenThrow(const Failure.rejected(code: 'LAST_PRODUCT'));
      await openMenu(tester, 'Jabón de avena y miel');
      await choose(tester, 'Retirar');
      expect(
        find.text(
          'No puedes retirar el último producto. Si ya no quieres vender, '
          'cambia el agente a Informativo.',
        ),
        findsOneWidget,
      );
      expect(find.text('Retirado'), findsNothing);
    });
  });

  group('después de un nuevo análisis (CA-13, CA-14)', () {
    const conflict = CatalogItem(
      key: 'vela',
      name: 'Vela',
      price: '45.00',
      documentPrices: ['55.00'],
      corrected: true,
      review: CatalogItemReview.conflict,
    );

    testWidgets('CA-13: avisa y "Mantener mi precio"', (tester) async {
      await openCatalog(
        tester,
        const Catalog(
          currency: 'GTQ',
          offered: 1,
          review: CatalogReview(conflicts: 1),
          items: [conflict],
        ),
      );
      expect(
        find.textContaining('Cambió en tu documentación el precio de 1'),
        findsOneWidget,
      );
      expect(
        find.text('Tu documento ahora dice Q 55,00. Tu precio: Q 45,00.'),
        findsOneWidget,
      );
      answerUpdate(
        Catalog(
          currency: 'GTQ',
          offered: 1,
          items: [
            conflict.copyWith(
              documentPrices: ['55.00'],
              review: CatalogItemReview.none,
            ),
          ],
        ),
      );
      await tester.tap(find.text('Mantener mi precio'));
      await tester.pumpAndSettle();
      verify(
        () => agents.updateCatalogItem(
          'a1',
          'vela',
          const CatalogChange.setPrice('45.00'),
        ),
      ).called(1);
      expect(find.textContaining('Tu documento ahora dice'), findsNothing);
    });

    testWidgets('CA-13: "Usar el del documento"', (tester) async {
      await openCatalog(
        tester,
        const Catalog(currency: 'GTQ', offered: 1, items: [conflict]),
      );
      answerUpdate(const Catalog(currency: 'GTQ', offered: 1));
      await tester.tap(find.text('Usar el del documento'));
      await tester.pumpAndSettle();
      verify(
        () => agents.updateCatalogItem(
          'a1',
          'vela',
          const CatalogChange.usePriceFromDocument(),
        ),
      ).called(1);
    });

    testWidgets('CA-15: con varios precios nuevos, elegir otro', (
      tester,
    ) async {
      await openCatalog(
        tester,
        Catalog(
          currency: 'GTQ',
          offered: 1,
          items: [
            conflict.copyWith(documentPrices: ['60.00', '70.00']),
          ],
        ),
      );
      expect(
        find.text(
          'Tu documento ahora tiene varios precios: Q 60,00 · Q 70,00. Tu '
          'precio: Q 45,00.',
        ),
        findsOneWidget,
      );
      expect(find.text('Usar el del documento'), findsNothing);
      await tester.tap(find.text('Elegir otro precio'));
      await tester.pumpAndSettle();
      expect(find.text('Elegir el precio'), findsOneWidget);
    });

    testWidgets('CA-14: correcciones en espera y "Descartar corrección"', (
      tester,
    ) async {
      await openCatalog(
        tester,
        const Catalog(
          currency: 'GTQ',
          offered: 1,
          review: CatalogReview(waiting: 1),
          items: [_soap],
          waiting: [
            WaitingCorrection(key: 'miel', name: 'Miel', price: '58.00'),
          ],
        ),
      );
      expect(find.text('Correcciones en espera'), findsOneWidget);
      expect(find.textContaining('Ya no encontramos «Miel»'), findsOneWidget);
      expect(find.text('Tu precio: Q 58,00'), findsOneWidget);
      expect(
        find.textContaining('1 corrección es de un producto que ya no está'),
        findsOneWidget,
      );

      answerUpdate(const Catalog(currency: 'GTQ', offered: 1, items: [_soap]));
      await tester.tap(find.text('Descartar corrección'));
      await tester.pumpAndSettle();
      verify(
        () => agents.updateCatalogItem(
          'a1',
          'miel',
          const CatalogChange.discardWaiting(),
        ),
      ).called(1);
      expect(find.text('Correcciones en espera'), findsNothing);
      expect(find.text('Corrección descartada'), findsOneWidget);
    });
  });

  testWidgets('no desborda en un teléfono angosto', (tester) async {
    tester.view.physicalSize = const Size(320 * 3, 2400 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    when(() => agents.getCatalog('a1')).thenAnswer(
      (_) async => const Catalog(
        currency: 'GTQ',
        offered: 2,
        review: CatalogReview(duplicates: 1, conflicts: 1, waiting: 1),
        items: [
          CatalogItem(
            key: 'vela',
            name: 'Vela aromática de lavanda y eucalipto en frasco de vidrio',
            price: '999999999.99',
            documentPrices: ['1.00', '2.00', '3.00'],
            corrected: true,
            review: CatalogItemReview.conflict,
          ),
          _honey,
        ],
        waiting: [
          WaitingCorrection(
            key: 'x',
            name: 'Producto con un nombre bastante largo',
            price: '45.00',
            withdrawn: true,
          ),
        ],
      ),
    );
    await pumpApp(tester, auth, agentsRepository: agents);
    unawaited(appRouter(tester).push(AppRoutes.agentCatalog('a1')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
