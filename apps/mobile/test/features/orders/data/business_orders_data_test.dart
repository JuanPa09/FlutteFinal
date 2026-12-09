import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/orders/data/datasources/business_orders_remote_data_source.dart';
import 'package:docagents/features/orders/data/repositories/business_orders_repository_impl.dart';
import 'package:docagents/features/orders/domain/entities/order_entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_http_adapter.dart';

const _summary = {
  'id': 'o1',
  'number': 'P-000001',
  'agentId': null,
  'agentName': 'Velas Aurora',
  'businessName': 'Velas del Lago',
  'createdAt': '2026-12-08T16:00:00.000Z',
  'total': '90.00',
  'currency': 'GTQ',
  'status': 'pending',
  'customerName': 'Ana Pérez',
};

Map<String, dynamic> _order(String status, {String? cancelReason}) => {
  ..._summary,
  'status': status,
  'items': [
    {
      'productKey': 'vela de lavanda',
      'name': 'Vela de lavanda',
      'quantity': 2,
      'unitPrice': '45.00',
      'subtotal': '90.00',
    },
  ],
  'phone': '5555-1234',
  'address': 'Zona 1',
  'note': null,
  'history': [
    {'status': 'pending', 'at': '2026-12-08T16:00:00.000Z'},
    {'status': status, 'at': '2026-12-08T17:00:00.000Z'},
  ],
  'cancelReason': cancelReason,
};

/// Spec 009, plan §5.1: `/business/orders/*`.
void main() {
  late FakeHttpAdapter adapter;
  late BusinessOrdersRepositoryImpl repository;

  setUp(() {
    adapter = FakeHttpAdapter(
      (_) async => FakeResponse(200, _order('confirmed')),
    );
    repository = BusinessOrdersRepositoryImpl(
      BusinessOrdersRemoteDataSource(fakeDio(adapter)),
    );
  });

  test('CA-1, CA-2: lista con filtros y cursor; trae el consumidor', () async {
    adapter.handler = (_) async => const FakeResponse(200, {
      'orders': [_summary],
      'nextCursor': null,
    });
    final page = await repository.listOrders(
      filter: const OrderFilter(status: OrderStatus.cancelled, agentId: 'a1'),
      before: 'o9',
    );
    expect(
      adapter.requests.single.uri.toString(),
      endsWith('/business/orders?status=cancelled&agentId=a1&before=o9'),
    );
    expect(page.orders.single.customerName, 'Ana Pérez');
    expect(page.orders.single.agentId, isNull);
  });

  test('sin filtros no manda parámetros', () async {
    adapter.handler = (_) async =>
        const FakeResponse(200, {'orders': <Object>[], 'nextCursor': null});
    await repository.listOrders();
    expect(
      adapter.requests.single.uri.toString(),
      endsWith('/business/orders'),
    );
  });

  test('CA-3: conteo de pendientes', () async {
    adapter.handler = (_) async => const FakeResponse(200, {'pending': 4});
    expect(await repository.pendingCount(), 4);
    expect(adapter.requests.single.path, '/business/orders/pending-count');
  });

  test('CA-5, CA-7: detalle con historial', () async {
    final order = await repository.getOrder('o1');
    expect(adapter.requests.single.path, '/business/orders/o1');
    expect(order.summary.status, OrderStatus.confirmed);
    expect(order.history.map((h) => h.status), [
      OrderStatus.pending,
      OrderStatus.confirmed,
    ]);
    expect(order.fallbackContact, isNull);
  });

  test('CA-8: avanzar envía el estado que ve la app', () async {
    await repository.advance('o1', OrderStatus.pending);
    final request = adapter.requests.single;
    expect(
      '${request.method} ${request.path}',
      'POST /business/orders/o1/advance',
    );
    expect(request.data, {'from': 'pending'});
  });

  test(
    'CA-13: cancelar envía el estado y el motivo; llega el motivo',
    () async {
      adapter.handler = (_) async =>
          FakeResponse(200, _order('cancelled', cancelReason: 'Agotado'));
      final order = await repository.cancel(
        'o1',
        OrderStatus.confirmed,
        'Agotado',
      );
      expect(adapter.requests.single.data, {
        'from': 'confirmed',
        'reason': 'Agotado',
      });
      expect(order.summary.status, OrderStatus.cancelled);
      expect(order.cancelReason, 'Agotado');
    },
  );

  test(
    'CA-10: ORDER_STATUS_CHANGED llega como OrderStatusChanged con el pedido actual',
    () async {
      adapter.handler = (_) async => FakeResponse(409, {
        'code': 'ORDER_STATUS_CHANGED',
        'message': 'Este pedido ya está Enviado.',
        'details': {'order': _order('shipped')},
      });
      await expectLater(
        repository.advance('o1', OrderStatus.pending),
        throwsA(
          isA<OrderStatusChanged>()
              .having(
                (e) => e.message,
                'message',
                'Este pedido ya está Enviado.',
              )
              .having(
                (e) => e.order.summary.status,
                'estado',
                OrderStatus.shipped,
              ),
        ),
      );
    },
  );

  test('CA-15: el pedido ajeno es NotFoundFailure', () async {
    adapter.handler = (_) async => const FakeResponse(404, {
      'code': 'NOT_FOUND',
      'message': 'No encontramos este pedido',
    });
    await expectLater(
      repository.getOrder('x'),
      throwsA(isA<NotFoundFailure>()),
    );
  });
}
