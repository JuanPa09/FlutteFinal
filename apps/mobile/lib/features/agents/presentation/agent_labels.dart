import '../domain/entities/agent.dart';

/// Textos de UI de la feature de agentes.
String agentStatusLabel(AgentStatus status) => switch (status) {
  AgentStatus.draft => 'Borrador',
  AgentStatus.published => 'Publicado',
};
