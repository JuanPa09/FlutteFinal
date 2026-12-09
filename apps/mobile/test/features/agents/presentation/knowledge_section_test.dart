import 'dart:async';

import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/features/agents/domain/entities/agent.dart';
import 'package:docagents/features/agents/domain/entities/agent_analysis.dart';
import 'package:docagents/features/agents/domain/entities/catalog.dart';
import 'package:docagents/features/agents/domain/entities/source.dart';
import 'package:docagents/features/agents/presentation/screens/catalog_screen.dart';
import 'package:docagents/features/agents/presentation/widgets/knowledge_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/agents_fixtures.dart';
import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/pump_app.dart';

final _products = [
  const CatalogItem(key: 'p1', name: 'Jabón de avena', price: '25.00'),
  const CatalogItem(
    key: 'p2',
    name: 'Champú de romero',
    price: '48.50',
    review: CatalogItemReview.duplicate,
  ),
  const CatalogItem(key: 'p3', name: 'Crema de manos', price: '30.00'),
];

AgentAnalysis salesAnalysis({
  AgentType? override,
  String? currency = 'GTQ',
  String? detected = 'GTQ',
  bool currencyRequired = false,
  AnalysisStatus status = AnalysisStatus.ready,
  bool updating = false,
  String? failureCode,
}) => AgentAnalysis(
  status: status,
  updating: updating,
  failureCode: failureCode,
  summary: 'Tienda de productos naturales para el cuidado personal.',
  suggestedType: AgentType.sales,
  effectiveType: override ?? AgentType.sales,
  typeOverride: override,
  typeReason: 'Encontramos 4 productos con precio',
  detectedCurrency: detected,
  currency: currency,
  currencyRequired: currencyRequired,
  productCount: 4,
  productsPreview: _products,
  mcpServers: const [
    McpServer(
      url: 'https://mcp.tienda.com/mcp',
      description: 'Pedidos en línea',
      allowed: true,
    ),
    McpServer(
      url: 'http://interno.tienda.com/mcp',
      description: 'Inventario',
      allowed: false,
      rejectionReason: 'Debe usar una conexión segura (https)',
    ),
  ],
  analyzedAt: DateTime.now(),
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

  void serve(AgentDetail agent) =>
      when(() => agents.getAgent('a1')).thenAnswer((_) async => agent);

  /// Pantalla alta: la sección completa entra sin hacer scroll.
  Future<void> openDetail(WidgetTester tester, {bool settle = true}) async {
    tester.view.physicalSize = const Size(1170, 7200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpApp(tester, auth, agentsRepository: agents);
    unawaited(appRouter(tester).push(AppRoutes.agentDetail('a1')));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  AgentDetail withAnalysis(AgentAnalysis analysis, {List<Source>? sources}) =>
      detail(
        sources: sources ?? [fileSource],
      ).copyWith(analysis: analysis, effectiveType: analysis.effectiveType);

  /// Desde la spec 004 la app vuelve a pedir el detalle después de cambiar el tipo o
  /// la moneda: el servidor simulado ya debe devolver el estado nuevo.
  Future<AgentAnalysis> serveAfter(AgentAnalysis analysis) async {
    serve(withAnalysis(analysis));
    return analysis;
  }

  group('estados (CA-9, CA-16, CA-18, CA-19)', () {
    testWidgets('CA-18: sin fuentes legibles pide agregar una', (tester) async {
      serve(
        detail(
          sources: [
            fileSource.copyWith(
              status: SourceStatus.failed,
              failureCode: 'NO_CONTENT',
            ),
          ],
        ),
      );
      await openDetail(tester);
      expect(
        find.text('Agrega al menos una fuente que se pueda leer'),
        findsOneWidget,
      );
    });

    testWidgets('mientras se leen las fuentes lo indica', (tester) async {
      serve(
        detail(sources: [fileSource.copyWith(status: SourceStatus.processing)]),
      );
      await openDetail(tester, settle: false);
      expect(find.text('Leyendo tus fuentes…'), findsOneWidget);
    });

    testWidgets('analizando por primera vez', (tester) async {
      serve(withAnalysis(const AgentAnalysis(status: AnalysisStatus.running)));
      await openDetail(tester, settle: false);
      expect(find.text('Analizando la documentación…'), findsOneWidget);
    });

    testWidgets(
      'CA-16: con análisis previo muestra "Actualizando…" sin ocultar el contenido',
      (tester) async {
        serve(
          withAnalysis(
            salesAnalysis(status: AnalysisStatus.pending, updating: true),
          ),
        );
        await openDetail(tester, settle: false);
        expect(find.text('Actualizando…'), findsOneWidget);
        expect(
          find.text('Tienda de productos naturales para el cuidado personal.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'CA-19: un análisis fallido muestra el motivo y se puede reintentar',
      (tester) async {
        serve(
          withAnalysis(
            const AgentAnalysis(
              status: AnalysisStatus.failed,
              failureCode: 'AI_UNAVAILABLE',
            ),
          ),
        );
        when(() => agents.retryAnalysis('a1')).thenAnswer((_) async {});
        await openDetail(tester);

        expect(
          find.text('El servicio de inteligencia artificial no respondió'),
          findsOneWidget,
        );
        serve(withAnalysis(const AgentAnalysis(status: AnalysisStatus.ready)));
        await tester.tap(find.text('Reintentar análisis'));
        await tester.pumpAndSettle();

        verify(() => agents.retryAnalysis('a1')).called(1);
      },
    );

    testWidgets('CA-19: si falla un reanálisis se conserva lo aprendido', (
      tester,
    ) async {
      serve(
        withAnalysis(
          salesAnalysis(
            status: AnalysisStatus.failed,
            failureCode: 'ANALYSIS_REFUSED',
          ),
        ),
      );
      await openDetail(tester);
      expect(
        find.text('El servicio no pudo analizar esta documentación'),
        findsOneWidget,
      );
      expect(
        find.text('Tienda de productos naturales para el cuidado personal.'),
        findsOneWidget,
      );
    });
  });

  group('resultado (CA-9, CA-10, CA-11, CA-14)', () {
    testWidgets('muestra resumen, tipo con motivo, catálogo y MCP', (
      tester,
    ) async {
      serve(withAnalysis(salesAnalysis()));
      await openDetail(tester);

      expect(find.text('Lo que aprendió el agente'), findsOneWidget);
      expect(
        find.text('Tienda de productos naturales para el cuidado personal.'),
        findsOneWidget,
      );
      expect(find.text('Encontramos 4 productos con precio'), findsOneWidget);
      expect(find.text('Catálogo (4 productos)'), findsOneWidget);
      expect(find.text('Q 25,00'), findsOneWidget);
      expect(find.text('Q 48,50'), findsOneWidget);
      expect(find.text('Posible duplicado'), findsOneWidget);
      expect(find.text(mcpNotConnectedLabel), findsOneWidget);
      expect(
        find.text('No permitido: Debe usar una conexión segura (https)'),
        findsOneWidget,
      );
      expect(find.text('GTQ (detectada en la documentación)'), findsOneWidget);
    });

    testWidgets(
      'spec 011: la vista previa usa el catálogo vigente y avisa lo pendiente',
      (tester) async {
        serve(
          withAnalysis(
            salesAnalysis().copyWith(
              productsPreview: const [
                CatalogItem(
                  key: 'vela',
                  name: 'Vela',
                  price: '45.00',
                  corrected: true,
                ),
                CatalogItem(
                  key: 'polen',
                  name: 'Polen',
                  price: '45.00',
                  withdrawn: true,
                ),
                CatalogItem(
                  key: 'miel',
                  name: 'Miel',
                  review: CatalogItemReview.duplicate,
                ),
              ],
              catalogReview: const CatalogReview(duplicates: 1, waiting: 2),
            ),
          ),
        );
        await openDetail(tester);
        expect(find.text('Precio corregido'), findsOneWidget);
        expect(find.text('Retirado'), findsOneWidget);
        expect(find.text('Posible duplicado'), findsOneWidget);
        expect(find.text('Por confirmar'), findsOneWidget);
        expect(
          find.text(
            'Revisa tu catálogo: 1 producto con precios distintos, '
            '2 correcciones en espera.',
          ),
          findsOneWidget,
        );
        when(
          () => agents.getCatalog('a1'),
        ).thenAnswer((_) async => const Catalog(currency: 'GTQ'));
        await tester.tap(find.text('Revisar el catálogo'));
        await tester.pumpAndSettle();
        expect(find.byType(CatalogScreen), findsOneWidget);
      },
    );

    testWidgets('"Ver catálogo completo" abre el catálogo', (tester) async {
      serve(withAnalysis(salesAnalysis()));
      await openDetail(tester);
      await tester.tap(find.text('Ver catálogo completo (4)'));
      await tester.pumpAndSettle();
      expect(find.byType(CatalogScreen), findsOneWidget);
    });

    testWidgets(
      'CA-10/CA-12: si la sugerencia es Informativo no se puede elegir Ventas',
      (tester) async {
        serve(
          withAnalysis(
            const AgentAnalysis(
              status: AnalysisStatus.ready,
              summary: 'Centro de ayuda del software.',
              suggestedType: AgentType.informative,
              effectiveType: AgentType.informative,
              typeReason: 'No encontramos productos con precio',
            ),
          ),
        );
        await openDetail(tester);

        expect(
          find.text('No encontramos productos con precio'),
          findsOneWidget,
        );
        expect(find.byType(SegmentedButton<AgentType>), findsNothing);
        expect(
          find.textContaining('debe incluir productos con precio'),
          findsOneWidget,
        );
        expect(find.text('Moneda'), findsNothing);
      },
    );
  });

  group('tipo (CA-12, CA-13)', () {
    testWidgets('pasar a Informativo y volver a la sugerencia', (tester) async {
      serve(withAnalysis(salesAnalysis()));
      when(() => agents.setType('a1', AgentTypeChoice.informative)).thenAnswer(
        (_) => serveAfter(salesAnalysis(override: AgentType.informative)),
      );
      when(
        () => agents.setType('a1', AgentTypeChoice.suggested),
      ).thenAnswer((_) => serveAfter(salesAnalysis()));
      await openDetail(tester);

      await tester.tap(find.text('Informativo'));
      await tester.pumpAndSettle();
      verify(() => agents.setType('a1', AgentTypeChoice.informative)).called(1);
      expect(find.textContaining('no tomará pedidos'), findsOneWidget);

      await tester.tap(find.text('Usar la sugerencia (Ventas)'));
      await tester.pumpAndSettle();
      verify(() => agents.setType('a1', AgentTypeChoice.suggested)).called(1);
      expect(find.text('Usar la sugerencia (Ventas)'), findsNothing);
    });
  });

  group('moneda (CA-21)', () {
    testWidgets('si falta, la pide y se elige de la lista', (tester) async {
      serve(
        withAnalysis(
          salesAnalysis(currency: null, detected: null, currencyRequired: true),
        ),
      );
      when(() => agents.setCurrency('a1', 'USD')).thenAnswer(
        (_) => serveAfter(salesAnalysis(currency: 'USD', detected: null)),
      );
      await openDetail(tester);

      expect(find.textContaining('no indica la moneda'), findsOneWidget);
      await tester.tap(find.text('Elegir moneda'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dólar estadounidense'));
      await tester.pumpAndSettle();

      verify(() => agents.setCurrency('a1', 'USD')).called(1);
      expect(find.text('USD'), findsOneWidget);
      expect(find.text('\$ 25,00'), findsOneWidget);
    });

    testWidgets('permite corregir una moneda detectada', (tester) async {
      serve(withAnalysis(salesAnalysis()));
      when(
        () => agents.setCurrency('a1', 'MXN'),
      ).thenAnswer((_) => serveAfter(salesAnalysis(currency: 'MXN')));
      await openDetail(tester);

      await tester.tap(find.text('Cambiar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Peso mexicano'));
      await tester.pumpAndSettle();

      verify(() => agents.setCurrency('a1', 'MXN')).called(1);
      expect(find.text('MXN'), findsOneWidget);
    });
  });

  testWidgets('CA-17: "Volver a procesar todo" con confirmación', (
    tester,
  ) async {
    serve(withAnalysis(salesAnalysis()));
    when(() => agents.reprocess('a1')).thenAnswer((_) async {});
    await openDetail(tester);

    await tester.tap(find.byTooltip('Más opciones'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Volver a procesar todo'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('las páginas web se descargarán de nuevo'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Procesar'));
    await tester.pumpAndSettle();

    verify(() => agents.reprocess('a1')).called(1);
    expect(find.text('Procesando de nuevo todas las fuentes'), findsOneWidget);
  });
}
