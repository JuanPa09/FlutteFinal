import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/agents_data_providers.dart';
import '../../domain/usecases/agents_usecases.dart';

// El dominio no depende de Riverpod (CLAUDE.md §4): los providers viven aquí.

final listAgentsProvider = Provider(
  (ref) => ListAgents(ref.watch(agentsRepositoryProvider)),
);
final getAgentProvider = Provider(
  (ref) => GetAgent(ref.watch(agentsRepositoryProvider)),
);
final createAgentProvider = Provider(
  (ref) => CreateAgent(ref.watch(agentsRepositoryProvider)),
);
final updateAgentProvider = Provider(
  (ref) => UpdateAgent(ref.watch(agentsRepositoryProvider)),
);
final deleteAgentProvider = Provider(
  (ref) => DeleteAgent(ref.watch(agentsRepositoryProvider)),
);
final addSourceUrlProvider = Provider(
  (ref) => AddSourceUrl(ref.watch(agentsRepositoryProvider)),
);
final uploadSourceFileProvider = Provider(
  (ref) => UploadSourceFile(ref.watch(agentsRepositoryProvider)),
);
final deleteSourceProvider = Provider(
  (ref) => DeleteSource(ref.watch(agentsRepositoryProvider)),
);
