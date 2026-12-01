import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/catalog_data_providers.dart';
import '../../domain/usecases/catalog_usecases.dart';

// El dominio no depende de Riverpod (CLAUDE.md §4): los providers viven aquí.

final browseCatalogProvider = Provider(
  (ref) => BrowseCatalog(ref.watch(catalogRepositoryProvider)),
);
final getCatalogAgentProvider = Provider(
  (ref) => GetCatalogAgent(ref.watch(catalogRepositoryProvider)),
);
final listFavoritesProvider = Provider(
  (ref) => ListFavorites(ref.watch(catalogRepositoryProvider)),
);
final setFavoriteProvider = Provider(
  (ref) => SetFavorite(ref.watch(catalogRepositoryProvider)),
);
final getCatalogAvatarProvider = Provider(
  (ref) => GetCatalogAvatar(ref.watch(catalogRepositoryProvider)),
);

/// Cuánto se espera sin cambios en el buscador antes de pedir resultados (plan 005 §5.1).
final catalogSearchDebounceProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 300),
);
