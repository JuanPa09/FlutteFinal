import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/no_retry.dart';
import '../../domain/entities/agent_analysis.dart';
import '../providers/agents_usecase_providers.dart';

/// Catálogo completo de un agente (spec 003, CA-11).
final catalogProvider = FutureProvider.autoDispose.family<Catalog, String>(
  (ref, agentId) => ref.read(getCatalogProvider)(agentId),
  retry: noRetry,
);
