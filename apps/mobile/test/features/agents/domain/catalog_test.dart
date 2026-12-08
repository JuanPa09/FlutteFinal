import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/agents/data/models/agent_dtos.dart';
import 'package:docagents/features/agents/domain/entities/catalog.dart';
import 'package:docagents/features/agents/domain/entities/publication.dart';
import 'package:docagents/features/agents/domain/usecases/agents_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/agents_fixtures.dart';

void main() {
  group('parsePriceInput (spec 011, CA-4, RN-11.4)', () {
    test('acepta y normaliza a 2 decimales', () {
      expect(parsePriceInput('45'), '45.00');
      expect(parsePriceInput('45.5'), '45.50');
      expect(parsePriceInput('45,50'), '45.50');
      expect(parsePriceInput(' 1 250,5 '), '1250.50');
      expect(parsePriceInput('0.01'), '0.01');
      expect(parsePriceInput('007'), '7.00');
      expect(parsePriceInput('999999999.99'), '999999999.99');
    });

    test(
      'rechaza vacío, cero, negativos, más de 2 decimales y desde 1.000.000.000',
      () {
        for (final input in [
          '',
          '   ',
          '0',
          '0,00',
          '-5',
          '4.555',
          '1000000000',
          'cuarenta',
          '1.250,50',
          '45.',
          r'Q45',
        ]) {
          expect(parsePriceInput(input), isNull, reason: input);
        }
      },
    );
  });

  group('UpdateCatalogItem', () {
    late MockAgentsRepository repository;
    late UpdateCatalogItem update;

    setUp(() {
      repository = MockAgentsRepository();
      update = UpdateCatalogItem(repository);
      registerFallbackValue(const CatalogChange.discardWaiting());
      when(
        () => repository.updateCatalogItem(any(), any(), any()),
      ).thenAnswer((_) async => const Catalog());
    });

    test('envía un precio ya normalizado', () async {
      await update('a1', 'miel', const CatalogChange.setPrice('45.50'));
      verify(
        () => repository.updateCatalogItem(
          'a1',
          'miel',
          const CatalogChange.setPrice('45.50'),
        ),
      ).called(1);
    });

    test(
      'CA-4: un precio sin normalizar o inválido no llega al servidor',
      () async {
        for (final price in ['45,5', '0', 'x']) {
          await expectLater(
            update('a1', 'miel', CatalogChange.setPrice(price)),
            throwsA(isA<ValidationFailure>()),
          );
        }
        verifyNever(() => repository.updateCatalogItem(any(), any(), any()));
      },
    );

    test('los demás cambios pasan tal cual', () async {
      await update('a1', 'miel', const CatalogChange.setWithdrawn(true));
      await update('a1', 'vela', const CatalogChange.discardWaiting());
      verify(() => repository.updateCatalogItem(any(), any(), any())).called(2);
    });
  });

  test('CatalogItem.needsReview: un retirado no queda pendiente', () {
    const duplicate = CatalogItem(
      key: 'miel',
      name: 'Miel',
      review: CatalogItemReview.duplicate,
    );
    expect(duplicate.needsReview, isTrue);
    expect(duplicate.copyWith(withdrawn: true).needsReview, isFalse);
    expect(const CatalogItem(key: 'x', name: 'X').needsReview, isFalse);
  });

  test('CatalogReview.hasPending', () {
    expect(CatalogReview.empty.hasPending, isFalse);
    expect(const CatalogReview(waiting: 1).hasPending, isTrue);
  });

  test('RN-11.7: motivos de atención nuevos', () {
    expect(
      attentionReasonFromApi('CATALOG_REVIEW'),
      AttentionReason.catalogReview,
    );
    expect(
      attentionReasonFromApi('NO_PRODUCTS_OFFERED'),
      AttentionReason.noProductsOffered,
    );
  });
}
