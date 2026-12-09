import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/orders/domain/delivery_validators.dart';
import 'package:docagents/features/orders/domain/entities/order_entities.dart';
import 'package:docagents/features/orders/domain/usecases/business_orders_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/orders_fixtures.dart';

/// Spec 009: reglas de estado y casos de uso del admin.
void main() {
  late MockBusinessOrdersRepository repository;

  setUpAll(registerOrdersFallbacks);
  setUp(() => repository = MockBusinessOrdersRepository());

  group('estados (RN-9.1, RN-9.2)', () {
    test('solo se avanza al siguiente; Entregado y Cancelado son finales', () {
      expect(OrderStatus.pending.next, OrderStatus.confirmed);
      expect(OrderStatus.confirmed.next, OrderStatus.shipped);
      expect(OrderStatus.shipped.next, OrderStatus.delivered);
      expect(OrderStatus.delivered.next, isNull);
      expect(OrderStatus.cancelled.next, isNull);
    });

    test('se cancela solo desde Pendiente o Confirmado', () {
      expect(OrderStatus.values.where((s) => s.canCancel), [
        OrderStatus.pending,
        OrderStatus.confirmed,
      ]);
    });
  });

  test('CA-13: motivo de 1 a 300 caracteres sin contar los espacios', () {
    expect(validateCancelReason('   '), 'Escribe el motivo de la cancelación');
    expect(validateCancelReason('a' * 301), isNotNull);
    expect(validateCancelReason('  ${'a' * 300}  '), isNull);
  });

  group('casos de uso', () {
    test('CA-8: avanzar envía el estado que ve la app', () async {
      final pending = businessOrder();
      final confirmed = businessOrder(status: OrderStatus.confirmed);
      when(
        () => repository.advance('o1', OrderStatus.pending),
      ).thenAnswer((_) async => confirmed);
      expect(await AdvanceOrder(repository)(pending), confirmed);
    });

    test('RN-9.2: un pedido final no se avanza ni se cancela', () async {
      await expectLater(
        AdvanceOrder(repository)(businessOrder(status: OrderStatus.delivered)),
        throwsStateError,
      );
      await expectLater(
        CancelOrder(repository)(
          businessOrder(status: OrderStatus.shipped),
          'Agotado',
        ),
        throwsStateError,
      );
      verifyZeroInteractions(repository);
    });

    test('CA-13: cancelar valida y recorta el motivo', () async {
      final cancelled = businessOrder(
        status: OrderStatus.cancelled,
        cancelReason: 'Agotado',
      );
      when(
        () => repository.cancel('o1', OrderStatus.confirmed, 'Agotado'),
      ).thenAnswer((_) async => cancelled);
      final confirmed = businessOrder(status: OrderStatus.confirmed);
      expect(
        await CancelOrder(repository)(confirmed, '  Agotado  '),
        cancelled,
      );

      await expectLater(
        CancelOrder(repository)(confirmed, '  '),
        throwsA(
          isA<ValidationFailure>().having(
            (f) => f.fieldErrors['reason'],
            'reason',
            ['Escribe el motivo de la cancelación'],
          ),
        ),
      );
      verifyNever(() => repository.cancel(any(), any(), '  '));
    });

    test('CA-1, CA-2, CA-3: lista con filtros y conteo', () async {
      const filter = OrderFilter(status: OrderStatus.pending, agentId: 'a1');
      when(
        () => repository.listOrders(filter: filter, before: 'o9'),
      ).thenAnswer((_) async => const OrdersPage(orders: []));
      when(repository.pendingCount).thenAnswer((_) async => 3);
      expect(
        (await ListBusinessOrders(repository)(
          filter: filter,
          before: 'o9',
        )).orders,
        isEmpty,
      );
      expect(await CountPendingOrders(repository)(), 3);
    });
  });
}
