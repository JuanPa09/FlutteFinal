import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/no_retry.dart';
import '../../domain/entities/catalog_entities.dart';
import '../providers/catalog_usecase_providers.dart';

/// Ficha de un agente (spec 005, CA-9 a CA-11). Un 404 = no disponible.
final catalogAgentProvider = FutureProvider.autoDispose
    .family<CatalogAgent, String>(
      (ref, id) => ref.read(getCatalogAgentProvider)(id),
      retry: noRetry,
    );
