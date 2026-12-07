import 'dart:async';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/auth/presentation/controllers/current_user.dart';
import 'package:docagents/features/catalog/data/catalog_data_providers.dart';
import 'package:docagents/features/catalog/domain/entities/catalog_entities.dart';
import 'package:docagents/features/catalog/presentation/catalog_messages.dart';
import 'package:docagents/features/catalog/presentation/controllers/favorites_controller.dart';
import 'package:docagents/features/catalog/presentation/screens/catalog_agent_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/auth_fixtures.dart';
import '../../../helpers/catalog_fixtures.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late MockCatalogRepository catalog;

  setUpAll(registerCatalogFallbacks);
  setUp(() {
    catalog = MockCatalogRepository();
    when(
      () => catalog.browse(any(), cursor: any(named: 'cursor')),
    ).thenAnswer((_) async => CatalogPage(items: [card()]));
    when(catalog.listFavorites).thenAnswer((_) async => []);
  });

  void setFavoriteAnswers(Future<void> Function(String, bool) answer) {
    when(
      () => catalog.setFavorite(any(), favorite: any(named: 'favorite')),
    ).thenAnswer(
      (i) => answer(
        i.positionalArguments.first as String,
        i.namedArguments[#favorite] as bool,
      ),
    );
  }

  group('FavoriteToggleController (CA-12, CA-18)', () {
    late ProviderContainer container;

    /// true = hay sesión del consumidor; false = otra sesión (o ninguna).
    final signedIn = StateProvider<bool>((_) => true);

    setUp(() {
      container = ProviderContainer(
        overrides: [
          catalogRepositoryProvider.overrideWithValue(catalog),
          currentUserProvider.overrideWith(
            (ref) => ref.watch(signedIn) ? consumerUser : null,
          ),
        ],
      );
      addTearDown(container.dispose);
    });

    FavoriteToggleController controller() =>
        container.read(favoriteOverridesProvider.notifier);
    Map<String, bool> overrides() => container.read(favoriteOverridesProvider);

    test('cambia al instante y confirma con el servidor', () async {
      final sent = Completer<void>();
      setFavoriteAnswers((_, _) => sent.future);

      final done = controller().toggle('a1', current: false);
      expect(overrides(), {'a1': true}); // antes de que responda

      sent.complete();
      await done;
      verify(() => catalog.setFavorite('a1', favorite: true)).called(1);
      expect(controller().isFavorite('a1', fromServer: false), isTrue);
    });

    test('si falla, vuelve al estado anterior y propaga el error', () async {
      setFavoriteAnswers((_, _) async => throw const Failure.network());

      await expectLater(
        controller().toggle('a1', current: false),
        throwsA(isA<NetworkFailure>()),
      );
      expect(overrides(), {'a1': false});
    });

    test(
      'doble toque: los envíos van en orden y queda el último estado',
      () async {
        final calls = <bool>[];
        final first = Completer<void>();
        setFavoriteAnswers((_, value) {
          calls.add(value);
          return value ? first.future : Future.value();
        });

        final a = controller().toggle('a1', current: false); // marcar
        final b = controller().toggle('a1', current: true); // desmarcar
        await Future<void>.delayed(Duration.zero);
        expect(calls, [true]); // el segundo espera al primero

        first.complete();
        await Future.wait([a, b]);
        expect(calls, [true, false]);
        expect(overrides(), {'a1': false});
      },
    );

    test(
      'un envío fallido no bloquea al siguiente ni pisa lo elegido después',
      () async {
        final first = Completer<void>();
        setFavoriteAnswers(
          (_, value) => value ? first.future : Future<void>.value(),
        );

        final a = controller().toggle('a1', current: false);
        final b = controller().toggle('a1', current: true);
        first.completeError(const Failure.network());

        await expectLater(a, throwsA(isA<NetworkFailure>()));
        await b;
        expect(overrides(), {'a1': false}); // lo último elegido
      },
    );

    test('al confirmar se vuelve a pedir la lista de Favoritos', () async {
      setFavoriteAnswers((_, _) async {});
      container.listen(favoritesProvider, (_, _) {});
      await container.read(favoritesProvider.future);

      await controller().toggle('a1', current: false);
      await container.read(favoritesProvider.future);

      verify(catalog.listFavorites).called(2);
    });

    test('otra sesión empieza sin cambios pendientes', () async {
      setFavoriteAnswers((_, _) async {});
      await controller().toggle('a1', current: false);
      expect(overrides(), isNotEmpty);

      container.read(signedIn.notifier).state = false;
      expect(overrides(), isEmpty);
    });
  });

  group('pantallas', () {
    late MockAuthRepository auth;

    setUp(() {
      auth = MockAuthRepository();
      when(() => auth.hasStoredSession()).thenAnswer((_) async => true);
      when(() => auth.refreshSession()).thenAnswer((_) async => consumerUser);
    });

    Future<void> open(WidgetTester tester) =>
        pumpApp(tester, auth, catalogRepository: catalog);

    Future<void> openFavorites(WidgetTester tester) async {
      await open(tester);
      await tester.tap(find.text('Favoritos').last);
      await tester.pumpAndSettle();
    }

    final addHeart = find.byTooltip('Agregar a favoritos');
    final removeHeart = find.byTooltip('Quitar de favoritos');

    testWidgets('CA-12: el corazón de Explorar cambia al instante', (
      tester,
    ) async {
      setFavoriteAnswers((_, _) async {});
      await open(tester);

      await tester.tap(addHeart);
      await tester.pump();
      expect(removeHeart, findsOneWidget);
      await tester.pumpAndSettle();
      verify(() => catalog.setFavorite('a1', favorite: true)).called(1);
    });

    testWidgets('CA-18: si falla, el corazón vuelve atrás y avisa', (
      tester,
    ) async {
      setFavoriteAnswers((_, _) async => throw const Failure.network());
      await open(tester);

      await tester.tap(addHeart);
      await tester.pumpAndSettle();

      expect(addHeart, findsOneWidget);
      expect(
        find.text(
          'No pudimos guardar el favorito. Revisa tu conexión e inténtalo de nuevo',
        ),
        findsOneWidget,
      );
    });

    testWidgets('CA-15: sin favoritos muestra el mensaje', (tester) async {
      await openFavorites(tester);
      expect(find.text(emptyFavoritesMessage), findsOneWidget);
    });

    testWidgets('CA-12, CA-13: lo marcado en Explorar aparece en Favoritos', (
      tester,
    ) async {
      var favorites = <FavoriteItem>[];
      when(catalog.listFavorites).thenAnswer((_) async => favorites);
      setFavoriteAnswers((_, _) async => favorites = [favorite()]);
      await open(tester);

      await tester.tap(addHeart);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Favoritos').last);
      await tester.pumpAndSettle();

      expect(find.text('Jabones Sofía'), findsOneWidget);
      expect(removeHeart, findsOneWidget);
    });

    testWidgets(
      'CA-14: un favorito no disponible se ve atenuado y se puede quitar',
      (tester) async {
        var favorites = [
          favorite(),
          favorite(id: 'a2', name: 'Temporal', available: false),
        ];
        when(catalog.listFavorites).thenAnswer((_) async => favorites);
        setFavoriteAnswers((id, _) async {
          favorites = favorites.where((f) => f.id != id).toList();
        });
        await openFavorites(tester);

        expect(
          find.text('de Tienda Natural · $unavailableLabel'),
          findsOneWidget,
        );
        // No abre la ficha.
        await tester.tap(find.text('Temporal'));
        await tester.pumpAndSettle();
        expect(find.byType(CatalogAgentScreen), findsNothing);

        await tester.tap(find.text('Quitar'));
        await tester.pumpAndSettle();
        verify(() => catalog.setFavorite('a2', favorite: false)).called(1);
        expect(find.text('Temporal'), findsNothing);
        expect(find.text('Jabones Sofía'), findsOneWidget);
      },
    );

    testWidgets(
      'CA-12: desmarcar en Favoritos lo quita al instante; si falla, vuelve',
      (tester) async {
        final pending = Completer<void>();
        when(catalog.listFavorites).thenAnswer((_) async => [favorite()]);
        setFavoriteAnswers((_, _) => pending.future);
        await openFavorites(tester);

        await tester.tap(removeHeart);
        await tester.pump();
        expect(find.text('Jabones Sofía'), findsNothing);

        pending.completeError(const Failure.network());
        await tester.pumpAndSettle();
        expect(find.text('Jabones Sofía'), findsOneWidget);
      },
    );

    testWidgets('un favorito disponible abre su ficha', (tester) async {
      when(catalog.listFavorites).thenAnswer((_) async => [favorite()]);
      await openFavorites(tester);
      await tester.tap(find.text('Jabones Sofía'));
      await tester.pumpAndSettle();
      expect(find.byType(CatalogAgentScreen), findsOneWidget);
    });
  });
}
