import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/orders/domain/delivery_validators.dart';
import 'package:docagents/features/orders/domain/entities/order_entities.dart';
import 'package:docagents/features/orders/domain/usecases/orders_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/orders_fixtures.dart';

void main() {
  setUpAll(registerOrdersFallbacks);

  group('validadores (spec 008, CA-6b)', () {
    test('teléfono: de 7 a 20 dígitos con separadores comunes', () {
      for (final ok in ['5555-1234', '+502 5555 1234', '(502) 5555-1234']) {
        expect(validatePhone(ok), isNull, reason: ok);
      }
      for (final bad in ['', '12345', '5555-abcd', '1' * 21, '++5555 1234']) {
        expect(validatePhone(bad), isNotNull, reason: bad);
      }
    });

    test('dirección obligatoria, hasta 300; nota hasta 300', () {
      expect(validateAddress('   '), 'Escribe la dirección de entrega');
      expect(validateAddress('a' * 301), isNotNull);
      expect(validateAddress('Zona 1'), isNull);
      expect(validateNote('a' * 301), isNotNull);
      expect(validateNote(''), isNull);
    });
  });

  group('ConfirmProposal', () {
    late MockOrdersRepository repository;

    setUp(() {
      repository = MockOrdersRepository();
      when(
        () => repository.confirm(any(), any()),
      ).thenAnswer((_) async => order());
    });

    test('normaliza: sin espacios alrededor y sin nota vacía', () async {
      await ConfirmProposal(repository)(
        'p1',
        const DeliveryDetails(
          phone: ' 5555-1234 ',
          address: '  Zona 1  ',
          note: '   ',
        ),
      );
      verify(
        () => repository.confirm(
          'p1',
          const DeliveryDetails(phone: '5555-1234', address: 'Zona 1'),
        ),
      ).called(1);
    });

    test('CA-6b: datos inválidos no llegan al servidor', () async {
      await expectLater(
        ConfirmProposal(repository)(
          'p1',
          const DeliveryDetails(phone: '12', address: ''),
        ),
        throwsA(
          isA<ValidationFailure>().having((f) => f.fieldErrors.keys, 'campos', [
            'phone',
            'address',
          ]),
        ),
      );
      verifyNever(() => repository.confirm(any(), any()));
    });
  });

  test('OrderProposal.canConfirm: abierta y que no sea de prueba', () {
    expect(proposal().canConfirm, isTrue);
    expect(proposal(test: true).canConfirm, isFalse);
    expect(proposal(status: ProposalStatus.expired).canConfirm, isFalse);
  });
}
