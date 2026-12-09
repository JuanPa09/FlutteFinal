import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/orders/data/datasources/orders_remote_data_source.dart';
import 'package:docagents/features/orders/data/models/order_dtos.dart';
import 'package:docagents/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:docagents/features/orders/domain/entities/order_entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_http_adapter.dart';

const proposalJson = {
  'id': 'p1',
  'status': 'open',
  'items': [
    {
      'productKey': 'vela de lavanda',
      'name': 'Vela de lavanda',
      'quantity': 2,
      'unitPrice': '48.00',
      'subtotal': '96.00',
    },
  ],
  'currency': 'GTQ',
  'total': '96.00',
  'expiresAt': '2026-12-09T18:00:00.000Z',
  'changeNote': 'El precio de Vela de lavanda cambió de Q45,00 a Q48,00.',
  'orderId': null,
  'orderNumber': null,
  'test': false,
};

const summaryJson = {
  'id': 'o1',
  'number': 'P-000001',
  'agentId': 'a1',
  'agentName': 'Velas Aurora',
  'businessName': 'Velas del Lago',
  'createdAt': '2026-12-08T16:00:00.000Z',
  'total': '90.00',
  'currency': 'GTQ',
  'status': 'shipped',
};

const orderJson = {
  ...summaryJson,
  'items': [
    {
      'productKey': 'vela de lavanda',
      'name': 'Vela de lavanda',
      'quantity': 2,
      'unitPrice': '45.00',
      'subtotal': '90.00',
    },
  ],
  'customerName': 'Ana Pérez',
  'phone': '5555-1234',
  'address': 'Zona 1',
  'note': null,
  'fallbackContact': 'WhatsApp 5555-1234',
};

void main() {
  late FakeHttpAdapter adapter;
  late OrdersRepositoryImpl repository;

  setUp(() {
    adapter = FakeHttpAdapter((_) async => const FakeResponse(201, orderJson));
    repository = OrdersRepositoryImpl(OrdersRemoteDataSource(fakeDio(adapter)));
  });

  test('CA-6: confirmar envía la propuesta y los datos de entrega', () async {
    final result = await repository.confirm(
      'p1',
      const DeliveryDetails(phone: '5555-1234', address: 'Zona 1'),
    );
    final request = adapter.requests.single;
    expect('${request.method} ${request.path}', 'POST /orders');
    expect(request.data, {
      'proposalId': 'p1',
      'phone': '5555-1234',
      'address': 'Zona 1',
    });
    expect(result.summary.status, OrderStatus.shipped);
    expect(result.items.single.subtotal, '90.00');
    expect(result.fallbackContact, 'WhatsApp 5555-1234');
  });

  test(
    'CA-7: PROPOSAL_CHANGED llega como ProposalOutdated con la propuesta nueva',
    () async {
      adapter.handler = (_) async => const FakeResponse(409, {
        'code': 'PROPOSAL_CHANGED',
        'message': 'La propuesta cambió. Revísala y vuelve a confirmar.',
        'details': {'proposal': proposalJson},
      });
      await expectLater(
        repository.confirm(
          'p1',
          const DeliveryDetails(phone: '5555-1234', address: 'Zona 1'),
        ),
        throwsA(
          isA<ProposalOutdated>()
              .having((e) => e.code, 'code', 'PROPOSAL_CHANGED')
              .having((e) => e.proposal?.total, 'total', '96.00')
              .having(
                (e) => e.proposal?.changeNote,
                'nota',
                contains('Q48,00'),
              ),
        ),
      );
    },
  );

  test(
    'PENDING_LIMIT y AGENT_NOT_TAKING_ORDERS también, sin propuesta',
    () async {
      for (final code in ['PENDING_LIMIT', 'AGENT_NOT_TAKING_ORDERS']) {
        adapter.handler = (_) async =>
            FakeResponse(409, {'code': code, 'message': 'No'});
        await expectLater(
          repository.confirm(
            'p1',
            const DeliveryDetails(phone: '5555-1234', address: 'Zona 1'),
          ),
          throwsA(
            isA<ProposalOutdated>()
                .having((e) => e.code, 'code', code)
                .having((e) => e.proposal, 'propuesta', isNull),
          ),
        );
      }
    },
  );

  test('CA-6b: el error de un campo llega como ValidationFailure', () async {
    adapter.handler = (_) async => const FakeResponse(400, {
      'code': 'VALIDATION_ERROR',
      'message': 'Hay campos con errores',
      'details': {
        'fields': {
          'phone': ['Escribe un teléfono válido (de 7 a 20 dígitos)'],
        },
      },
    });
    await expectLater(
      repository.confirm(
        'p1',
        const DeliveryDetails(phone: '5555-1234', address: 'Zona 1'),
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('CA-13: lista con cursor', () async {
    adapter.handler = (_) async => const FakeResponse(200, {
      'orders': [summaryJson],
      'nextCursor': 'o1',
    });
    final page = await repository.listOrders(before: 'o9');
    expect(
      adapter.requests.single.uri.toString(),
      endsWith('/orders?before=o9'),
    );
    expect(page.orders.single.number, 'P-000001');
    expect(page.nextCursor, 'o1');
  });

  test('CA-14: detalle; 404 → NotFoundFailure', () async {
    adapter.handler = (_) async => const FakeResponse(200, orderJson);
    expect((await repository.getOrder('o1')).summary.agentName, 'Velas Aurora');
    adapter.handler = (_) async => const FakeResponse(404, {
      'code': 'NOT_FOUND',
      'message': 'No encontramos este pedido',
    });
    await expectLater(
      repository.getOrder('x'),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('CA-10: descartar; CA-6: datos previos', () async {
    adapter.handler = (_) async =>
        FakeResponse(200, Map.of(proposalJson)..['status'] = 'discarded');
    expect((await repository.discard('p1')).status, ProposalStatus.discarded);
    expect(adapter.requests.single.path, '/orders/proposals/p1/discard');
    adapter.handler = (_) async =>
        const FakeResponse(200, {'phone': '5555-1234', 'address': null});
    expect(
      await repository.deliveryDefaults(),
      const DeliveryDefaults(phone: '5555-1234'),
    );
  });

  test('un estado de propuesta desconocido se trata como cerrada', () {
    expect(
      OrderProposalDto.fromJson({
        ...proposalJson,
        'status': 'nuevo',
      }).toDomain().status,
      ProposalStatus.voided,
    );
  });
}
