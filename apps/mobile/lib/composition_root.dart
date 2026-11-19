import 'package:flutter_riverpod/misc.dart';

import 'core/providers.dart';
import 'features/auth/data/auth_data_providers.dart';

/// Conecta las implementaciones concretas de las features con los contratos de `core`.
/// Se usa en `main.dart` y en los tests de integración de la app.
final List<Override> appProviderOverrides = [
  sessionRefresherProvider.overrideWith(
    (ref) =>
        () => ref.read(authRepositoryProvider).refreshSession(),
  ),
];
