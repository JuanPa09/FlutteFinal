import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/catalog/domain/entities/catalog_entities.dart';
import 'package:docagents/features/catalog/domain/usecases/catalog_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/catalog_fixtures.dart';

void main() {
  late MockCatalogRepository repository;

  setUpAll(registerCatalogFallbacks);
  setUp(() => repository = MockCatalogRepository());

  group('normalizeSearch (RN-5.3)', () {
    test('recorta y colapsa espacios', () {
      expect(normalizeSearch('  jabón   de  avena '), 'jabón de avena');
    });

    test('menos de 2 caracteres o vacío → sin búsqueda', () {
      expect(normalizeSearch('j'), isNull);
      expect(normalizeSearch('  j  '), isNull);
      expect(normalizeSearch('   '), isNull);
      expect(normalizeSearch(null), isNull);
      expect(normalizeSearch('ja'), 'ja');
    });
  });

  test('BrowseCatalog normaliza la búsqueda y pasa filtro y cursor', () async {
    when(
      () => repository.browse(any(), cursor: any(named: 'cursor')),
    ).thenAnswer((_) async => const CatalogPage(items: []));

    await BrowseCatalog(repository)(
      const CatalogQuery(text: '  jabon  ', takesOrders: true),
      cursor: 'c1',
    );
    await BrowseCatalog(repository)(const CatalogQuery(text: 'j'));

    verify(
      () => repository.browse(
        const CatalogQuery(text: 'jabon', takesOrders: true),
        cursor: 'c1',
      ),
    ).called(1);
    verify(() => repository.browse(const CatalogQuery())).called(1);
  });

  test('CatalogQuery.isFiltered', () {
    expect(const CatalogQuery().isFiltered, isFalse);
    expect(const CatalogQuery(text: 'ja').isFiltered, isTrue);
    expect(const CatalogQuery(takesOrders: true).isFiltered, isTrue);
  });

  test(
    'SetFavorite y los demás delegan; un error síncrono llega en el Future',
    () async {
      when(
        () => repository.setFavorite('a1', favorite: true),
      ).thenAnswer((_) async {});
      when(() => repository.listFavorites()).thenAnswer((_) async => []);
      when(() => repository.getAgent('a1')).thenThrow(const Failure.notFound());

      await SetFavorite(repository)('a1', favorite: true);
      expect(await ListFavorites(repository)(), isEmpty);
      expect(
        GetCatalogAgent(repository)('a1'),
        throwsA(isA<NotFoundFailure>()),
      );
      verify(() => repository.setFavorite('a1', favorite: true)).called(1);
    },
  );
}
