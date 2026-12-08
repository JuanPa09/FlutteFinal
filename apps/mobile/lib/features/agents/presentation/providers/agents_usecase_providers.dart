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

// --- Spec 003 ---

final getCatalogProvider = Provider(
  (ref) => GetCatalog(ref.watch(agentsRepositoryProvider)),
);

final updateCatalogItemProvider = Provider(
  (ref) => UpdateCatalogItem(ref.watch(agentsRepositoryProvider)),
);
final retrySourceProvider = Provider(
  (ref) => RetrySource(ref.watch(agentsRepositoryProvider)),
);
final reprocessAgentProvider = Provider(
  (ref) => ReprocessAgent(ref.watch(agentsRepositoryProvider)),
);
final retryAnalysisProvider = Provider(
  (ref) => RetryAnalysis(ref.watch(agentsRepositoryProvider)),
);
final setAgentTypeProvider = Provider(
  (ref) => SetAgentType(ref.watch(agentsRepositoryProvider)),
);
final setAgentCurrencyProvider = Provider(
  (ref) => SetAgentCurrency(ref.watch(agentsRepositoryProvider)),
);

// --- Spec 004 ---

final saveAgentConfigProvider = Provider(
  (ref) => SaveAgentConfig(ref.watch(agentsRepositoryProvider)),
);
final uploadAgentAvatarProvider = Provider(
  (ref) => UploadAgentAvatar(ref.watch(agentsRepositoryProvider)),
);
final removeAgentAvatarProvider = Provider(
  (ref) => RemoveAgentAvatar(ref.watch(agentsRepositoryProvider)),
);
final getAgentAvatarProvider = Provider(
  (ref) => GetAgentAvatar(ref.watch(agentsRepositoryProvider)),
);
final publishAgentProvider = Provider(
  (ref) => PublishAgent(ref.watch(agentsRepositoryProvider)),
);
final unpublishAgentProvider = Provider(
  (ref) => UnpublishAgent(ref.watch(agentsRepositoryProvider)),
);

/// Cada cuánto se consulta el detalle mientras hay algo en proceso (spec 003, CA-2).
final agentDetailPollIntervalProvider = Provider<Duration>(
  (ref) => const Duration(seconds: 3),
);

/// Cada cuánto se consulta "Mis agentes" mientras algún agente procesa.
final agentsListPollIntervalProvider = Provider<Duration>(
  (ref) => const Duration(seconds: 5),
);
