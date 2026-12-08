import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/agents/data/datasources/agents_remote_data_source.dart';
import 'package:docagents/features/agents/data/models/agent_dtos.dart';
import 'package:docagents/features/agents/data/repositories/agents_repository_impl.dart';
import 'package:docagents/features/agents/domain/entities/agent_analysis.dart';
import 'package:docagents/features/agents/domain/entities/catalog.dart';
import 'package:docagents/features/agents/domain/entities/source.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_http_adapter.dart';
import 'agents_fixtures.dart';

void main() {
  late FakeHttpAdapter adapter;
  late AgentsRepositoryImpl repository;

  setUp(() {
    adapter = FakeHttpAdapter(
      (_) async => FakeResponse(200, agentDetailWithAnalysisJson),
    );
    repository = AgentsRepositoryImpl(AgentsRemoteDataSource(fakeDio(adapter)));
  });

  group('detalle con estado de fuentes y análisis', () {
    test('convierte estados, motivos y el análisis', () async {
      final agent = await repository.getAgent('a1');

      expect(agent.sources.map((s) => s.status), [
        SourceStatus.ready,
        SourceStatus.failed,
      ]);
      expect(agent.sources.last.failureCode, 'NOT_FOUND');
      expect(agent.effectiveType, AgentType.sales);

      final analysis = agent.analysis;
      expect(analysis.status, AnalysisStatus.ready);
      expect(analysis.hasResult, isTrue);
      expect(analysis.typeReason, 'Encontramos 4 productos con precio');
      expect(analysis.currency, 'GTQ');
      expect(analysis.productsPreview.single.price, '25.00');
      expect(analysis.productsPreview.single.key, 'jabon de avena');
      expect(
        analysis.catalogReview,
        const CatalogReview(conflicts: 1, waiting: 2),
      );
      expect(analysis.mcpServers.single.allowed, isTrue);
      expect(agent.needsPolling, isFalse);
    });

    test(
      'CA-2: con fuentes o análisis en curso hay que seguir consultando',
      () async {
        adapter.handler = (_) async => FakeResponse(200, {
          ...agentDetailWithAnalysisJson,
          'analysis': {
            ...analysisReadyJson,
            'status': 'RUNNING',
            'updating': true,
          },
        });
        expect((await repository.getAgent('a1')).needsPolling, isTrue);
      },
    );

    test(
      'sin campo analysis (respuesta antigua) usa el análisis vacío',
      () async {
        adapter.handler = (_) async => const FakeResponse(200, agentDetailJson);
        final agent = await repository.getAgent('a1');
        expect(agent.analysis, AgentAnalysis.empty);
        expect(agent.processing, isFalse);
      },
    );

    test('un estado desconocido → UnknownFailure', () async {
      adapter.handler = (_) async => FakeResponse(200, {
        ...agentDetailWithAnalysisJson,
        'analysis': {...analysisReadyJson, 'status': 'ARCHIVED'},
      });
      await expectLater(
        repository.getAgent('a1'),
        throwsA(isA<UnknownFailure>()),
      );
    });
  });

  test('la lista trae el tipo y si hay procesamiento', () async {
    adapter.handler = (_) async => const FakeResponse(200, [
      {...agentSummaryJson, 'effectiveType': 'INFORMATIVE', 'processing': true},
    ]);
    final [agent] = await repository.listAgents();
    expect(agent.effectiveType, AgentType.informative);
    expect(agent.processing, isTrue);
  });

  test('CA-11, spec 011: catálogo vigente', () async {
    adapter.handler = (_) async => const FakeResponse(200, {
      'currency': 'GTQ',
      'items': [
        {
          'key': 'miel',
          'name': 'Miel',
          'price': null,
          'documentPrices': ['60.00', '65.00'],
          'corrected': false,
          'withdrawn': false,
          'review': 'DUPLICATE',
          'currency': null,
          'description': null,
          'uses': null,
          'precautions': null,
        },
        {
          'key': 'polen',
          'name': 'Polen',
          'price': '42.00',
          'documentPrices': ['45.00'],
          'corrected': true,
          'withdrawn': true,
          'review': 'CONFLICT',
        },
        {'key': 'x', 'name': 'X', 'price': '1.00', 'review': 'ALGO_NUEVO'},
      ],
      'waiting': [
        {'key': 'vela', 'name': 'Vela', 'price': '45.00', 'withdrawn': false},
      ],
      'summary': {'offered': 2, 'duplicates': 1, 'conflicts': 0, 'waiting': 1},
    });
    final catalog = await repository.getCatalog('a1');
    expect(adapter.requests.single.path, '/agents/a1/catalog');
    expect(catalog.currency, 'GTQ');
    expect(catalog.items[0].review, CatalogItemReview.duplicate);
    expect(catalog.items[0].price, isNull);
    expect(catalog.items[0].documentPrices, ['60.00', '65.00']);
    expect(catalog.items[1].corrected, isTrue);
    expect(catalog.items[1].withdrawn, isTrue);
    expect(catalog.items[1].review, CatalogItemReview.conflict);
    // Un estado nuevo del servidor se muestra como algo a revisar.
    expect(catalog.items[2].review, CatalogItemReview.conflict);
    expect(catalog.waiting.single.name, 'Vela');
    expect(catalog.offered, 2);
    expect(catalog.review, const CatalogReview(duplicates: 1, waiting: 1));
  });

  group('spec 011: cambios del catálogo', () {
    setUp(() {
      adapter.handler = (_) async =>
          const FakeResponse(200, {'currency': 'GTQ', 'items': <Object>[]});
    });

    test('cada cambio envía el cuerpo del plan §5', () async {
      await repository.updateCatalogItem(
        'a1',
        'miel de abeja',
        const CatalogChange.setPrice('45.50'),
      );
      await repository.updateCatalogItem(
        'a1',
        'miel',
        const CatalogChange.usePriceFromDocument(),
      );
      await repository.updateCatalogItem(
        'a1',
        'miel',
        const CatalogChange.setWithdrawn(true),
      );
      await repository.updateCatalogItem(
        'a1',
        'vela',
        const CatalogChange.discardWaiting(),
      );
      expect(adapter.requests.map((r) => '${r.method} ${r.uri.path}').toSet(), {
        'PATCH /agents/a1/catalog/items',
      });
      expect(adapter.requests.map((r) => r.data), [
        {'key': 'miel de abeja', 'price': '45.50'},
        {'key': 'miel', 'price': null},
        {'key': 'miel', 'withdrawn': true},
        {'key': 'vela', 'price': null, 'withdrawn': false},
      ]);
    });

    test(
      'CA-11: el último producto llega como rechazo con su código',
      () async {
        adapter.handler = (_) async => const FakeResponse(409, {
          'code': 'LAST_PRODUCT',
          'message': 'No puedes retirar el último producto.',
        });
        await expectLater(
          repository.updateCatalogItem(
            'a1',
            'miel',
            const CatalogChange.setWithdrawn(true),
          ),
          throwsA(
            isA<RejectedFailure>().having(
              (f) => f.code,
              'code',
              'LAST_PRODUCT',
            ),
          ),
        );
      },
    );

    test('CA-4: el precio inválido llega como error del campo', () async {
      adapter.handler = (_) async => const FakeResponse(400, {
        'code': 'VALIDATION_ERROR',
        'message': 'Hay campos con errores',
        'details': {
          'fields': {
            'price': [
              'El precio debe ser mayor que 0 y tener hasta 2 decimales',
            ],
          },
        },
      });
      await expectLater(
        repository.updateCatalogItem(
          'a1',
          'miel',
          const CatalogChange.setPrice('45.00'),
        ),
        throwsA(
          isA<ValidationFailure>().having(
            (f) => f.fieldErrors['price'],
            'price',
            ['El precio debe ser mayor que 0 y tener hasta 2 decimales'],
          ),
        ),
      );
    });
  });

  group('acciones (CA-7, CA-12, CA-13, CA-17, CA-19, CA-21)', () {
    setUp(() {
      adapter.handler = (_) async => const FakeResponse(202);
    });

    test('reintentar fuente, reprocesar y reintentar análisis', () async {
      await repository.retrySource('a1', 's 2');
      await repository.reprocess('a1');
      await repository.retryAnalysis('a1');

      expect(adapter.requests.map((r) => '${r.method} ${r.uri.path}'), [
        'POST /agents/a1/sources/s%202/retry',
        'POST /agents/a1/reprocess',
        'POST /agents/a1/analysis/retry',
      ]);
    });

    test('elegir tipo y moneda devuelve el análisis actualizado', () async {
      // Mapa no constante: sobrescribe claves del spread.
      final informative = Map<String, Object?>.of(analysisReadyJson)
        ..['effectiveType'] = 'INFORMATIVE'
        ..['typeOverride'] = 'INFORMATIVE';
      adapter.handler = (_) async => FakeResponse(200, informative);
      final analysis = await repository.setType(
        'a1',
        AgentTypeChoice.informative,
      );
      expect(analysis.effectiveType, AgentType.informative);
      expect(adapter.requests.last.method, 'PUT');
      expect(adapter.requests.last.data, {'type': 'INFORMATIVE'});

      await repository.setType('a1', AgentTypeChoice.suggested);
      expect(adapter.requests.last.data, {'type': 'SUGGESTED'});

      await repository.setCurrency('a1', 'USD');
      expect(adapter.requests.last.path, '/agents/a1/currency');
      expect(adapter.requests.last.data, {'currency': 'USD'});
    });

    test('las reglas del servidor llegan como RejectedFailure', () async {
      adapter.handler = (_) async =>
          FakeResponse(409, errorBody('SOURCE_NOT_FAILED'));
      await expectLater(
        repository.retrySource('a1', 's1'),
        throwsA(
          isA<RejectedFailure>().having(
            (f) => f.code,
            'code',
            'SOURCE_NOT_FAILED',
          ),
        ),
      );
    });
  });

  test('AnalysisDto mapea todos los estados', () {
    for (final (api, status) in [
      ('NONE', AnalysisStatus.none),
      ('PENDING', AnalysisStatus.pending),
      ('RUNNING', AnalysisStatus.running),
      ('READY', AnalysisStatus.ready),
      ('FAILED', AnalysisStatus.failed),
    ]) {
      expect(AnalysisDto.fromJson({'status': api}).toDomain().status, status);
    }
  });
}
