import 'dart:typed_data';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/catalog/data/datasources/catalog_remote_data_source.dart';
import 'package:docagents/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:docagents/features/catalog/domain/entities/catalog_entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_http_adapter.dart';

const cardJson = {
  'id': 'a1',
  'name': 'Jabones Sofía',
  'description': 'Jabones artesanales',
  'businessName': 'Tienda Natural',
  'takesOrders': true,
  'avatarVersion': 'v1',
  'isFavorite': true,
};

void main() {
  late FakeHttpAdapter adapter;
  late CatalogRepositoryImpl repository;

  setUp(() {
    adapter = FakeHttpAdapter(
      (_) async => const FakeResponse(200, {
        'items': [cardJson],
        'nextCursor': 'c2',
      }),
    );
    repository = CatalogRepositoryImpl(
      CatalogRemoteDataSource(fakeDio(adapter)),
    );
  });

  group('Explorar (CA-1 a CA-8)', () {
    test('convierte la página y su cursor', () async {
      final page = await repository.browse(const CatalogQuery());

      expect(page.nextCursor, 'c2');
      expect(
        page.items.single,
        const CatalogCard(
          id: 'a1',
          name: 'Jabones Sofía',
          businessName: 'Tienda Natural',
          takesOrders: true,
          isFavorite: true,
          description: 'Jabones artesanales',
          avatarVersion: 'v1',
        ),
      );
      expect(adapter.requests.single.path, '/catalog/agents');
      expect(adapter.requests.single.queryParameters, isEmpty);
    });

    test('envía búsqueda, filtro y cursor solo si hay', () async {
      await repository.browse(
        const CatalogQuery(text: 'jabon', takesOrders: true),
        cursor: 'c2',
      );
      expect(adapter.requests.single.queryParameters, {
        'q': 'jabon',
        'takesOrders': 'true',
        'cursor': 'c2',
      });
    });

    test('última página: nextCursor null', () async {
      adapter.handler = (_) async =>
          const FakeResponse(200, {'items': <Object>[], 'nextCursor': null});
      final page = await repository.browse(const CatalogQuery());
      expect(page.items, isEmpty);
      expect(page.nextCursor, isNull);
    });

    test('sin red → NetworkFailure', () async {
      adapter.handler = (_) async => throw connectionError();
      await expectLater(
        repository.browse(const CatalogQuery()),
        throwsA(isA<NetworkFailure>()),
      );
    });
  });

  group('Ficha (CA-9 a CA-11)', () {
    test('convierte la bienvenida y las preguntas', () async {
      adapter.handler = (_) async => const FakeResponse(200, {
        ...cardJson,
        'welcomeMessage': 'Bienvenido',
        'suggestedQuestions': ['¿Hacen envíos?'],
      });
      final agent = await repository.getAgent('a 1');
      expect(agent.welcomeMessage, 'Bienvenido');
      expect(agent.suggestedQuestions, ['¿Hacen envíos?']);
      expect(adapter.requests.single.uri.path, '/catalog/agents/a%201');
    });

    test('CA-11: no disponible → NotFoundFailure', () async {
      adapter.handler = (_) async => FakeResponse(404, errorBody('NOT_FOUND'));
      await expectLater(
        repository.getAgent('a1'),
        throwsA(isA<NotFoundFailure>()),
      );
    });
  });

  group('Favoritos (CA-12 a CA-14)', () {
    test('convierte la lista, incluidos los no disponibles', () async {
      adapter.handler = (_) async => const FakeResponse(200, [
        {
          'id': 'a1',
          'name': 'Jabones',
          'businessName': 'Tienda Natural',
          'available': true,
          'description': 'Algo',
          'takesOrders': true,
          'avatarVersion': null,
        },
        {
          'id': 'a2',
          'name': 'Temporal',
          'businessName': 'SaaS Ágil',
          'available': false,
          'description': null,
          'takesOrders': false,
          'avatarVersion': null,
        },
      ]);
      final items = await repository.listFavorites();
      expect(items.map((f) => (f.name, f.available)), [
        ('Jabones', true),
        ('Temporal', false),
      ]);
    });

    test('marcar es PUT y desmarcar es DELETE', () async {
      adapter.handler = (_) async => const FakeResponse(204);
      await repository.setFavorite('a1', favorite: true);
      await repository.setFavorite('a1', favorite: false);
      expect(adapter.requests.map((r) => '${r.method} ${r.path}'), [
        'PUT /catalog/favorites/a1',
        'DELETE /catalog/favorites/a1',
      ]);
    });
  });

  group('imagen (RN-5.5)', () {
    test('descarga los bytes del mismo endpoint de la 004', () async {
      final bytes = Uint8List.fromList([1, 2, 3]);
      adapter.handler = (_) async => FakeResponse.bytes(200, bytes);
      expect(await repository.getAvatar('a1'), bytes);
      expect(adapter.requests.single.path, '/agents/a1/avatar');
    });

    test('un Borrador o sin imagen → NotFoundFailure', () async {
      adapter.handler = (_) async => FakeResponse(404, errorBody('NOT_FOUND'));
      await expectLater(
        repository.getAvatar('a1'),
        throwsA(isA<NotFoundFailure>()),
      );
    });
  });
}
