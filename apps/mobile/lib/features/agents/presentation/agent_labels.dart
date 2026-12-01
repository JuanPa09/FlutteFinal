import '../domain/entities/agent.dart';
import '../domain/entities/source.dart';

/// Textos de UI de la feature de agentes.
String agentStatusLabel(AgentStatus status) => switch (status) {
  AgentStatus.draft => 'Borrador',
  AgentStatus.published => 'Publicado',
};

/// CA-19. La spec 003 agrega procesando, lista y con error.
String sourceStatusLabel(SourceStatus status) => switch (status) {
  SourceStatus.pending => 'Pendiente de procesar',
};
