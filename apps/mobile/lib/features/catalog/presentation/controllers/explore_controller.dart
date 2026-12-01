import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/no_retry.dart';
import '../../domain/entities/catalog_entities.dart';
import '../../domain/usecases/catalog_usecases.dart';
import '../providers/catalog_usecase_providers.dart';

part 'explore_controller.freezed.dart';

/// Lo que muestra Explorar (spec 005, CA-1 a CA-8).
@freezed
abstract class ExploreState with _$ExploreState {
  const factory ExploreState({
    required List<CatalogCard> items,
    required CatalogQuery query,
    String? nextCursor,
    @Default(false) bool loadingMore,

    /// CA-18: falló cargar la página siguiente (la lista ya cargada se conserva).
    Failure? loadMoreError,
  }) = _ExploreState;

  const ExploreState._();

  bool get hasMore => nextCursor != null;
}

final exploreControllerProvider =
    AsyncNotifierProvider.autoDispose<ExploreController, ExploreState>(
      ExploreController.new,
      retry: noRetry,
    );

/// Explorar: búsqueda con espera, filtro "Toman pedidos" y carga progresiva.
///
/// Cada búsqueda nueva invalida las respuestas en vuelo de la anterior: una respuesta
/// vieja nunca pisa una nueva (plan 005 §5.1).
class ExploreController extends AsyncNotifier<ExploreState> {
  CatalogQuery _query = const CatalogQuery();
  int _generation = 0;
  Timer? _debounce;

  @override
  Future<ExploreState> build() async {
    ref.onDispose(() => _debounce?.cancel());
    return _firstPage(_query, ++_generation);
  }

  /// CA-6: espera a que el consumidor deje de escribir.
  void setSearch(String text) {
    _debounce?.cancel();
    _debounce = Timer(ref.read(catalogSearchDebounceProvider), () {
      _apply(_query.copyWith(text: normalizeSearch(text)));
    });
  }

  /// CA-7
  void setTakesOrders(bool value) {
    _debounce?.cancel();
    _apply(_query.copyWith(takesOrders: value));
  }

  /// CA-8: "Limpiar búsqueda" quita el texto y el filtro.
  void clear() {
    _debounce?.cancel();
    _apply(const CatalogQuery());
  }

  /// CA-5: vuelve a pedir la primera página con la misma búsqueda.
  Future<void> refresh() => _reload(_query);

  /// CA-3: la página siguiente, si hay y no se está pidiendo ya.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    final generation = _generation;
    state = AsyncData(current.copyWith(loadingMore: true, loadMoreError: null));
    try {
      final page = await ref.read(browseCatalogProvider)(
        current.query,
        cursor: current.nextCursor,
      );
      if (!ref.mounted || generation != _generation) return;
      final latest = state.value ?? current;
      state = AsyncData(
        latest.copyWith(
          items: [...latest.items, ...page.items],
          nextCursor: page.nextCursor,
          loadingMore: false,
        ),
      );
    } on Failure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      final latest = state.value ?? current;
      state = AsyncData(
        latest.copyWith(loadingMore: false, loadMoreError: failure),
      );
    }
  }

  void _apply(CatalogQuery query) {
    if (query == _query) return;
    unawaited(_reload(query).catchError((Object _) {}));
  }

  Future<void> _reload(CatalogQuery query) async {
    _query = query;
    final generation = ++_generation;
    state = const AsyncLoading<ExploreState>();
    try {
      final next = await _firstPage(query, generation);
      if (ref.mounted && generation == _generation) state = AsyncData(next);
    } on Failure catch (failure, stack) {
      if (ref.mounted && generation == _generation) {
        state = AsyncError<ExploreState>(failure, stack);
      }
    }
  }

  Future<ExploreState> _firstPage(CatalogQuery query, int generation) async {
    final page = await ref.read(browseCatalogProvider)(query);
    return ExploreState(
      items: page.items,
      nextCursor: page.nextCursor,
      query: query,
    );
  }
}
