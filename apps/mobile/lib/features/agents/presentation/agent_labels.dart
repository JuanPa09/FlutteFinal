import '../domain/entities/agent.dart';
import '../domain/entities/source.dart';

/// Textos de UI de la feature de agentes.
String agentStatusLabel(AgentStatus status) => switch (status) {
  AgentStatus.draft => 'Borrador',
  AgentStatus.published => 'Publicado',
};

/// CA-19 (spec 002) y RN-3.2 (spec 003).
String sourceStatusLabel(SourceStatus status) => switch (status) {
  SourceStatus.pending => 'Pendiente de procesar',
  SourceStatus.processing => 'Procesando…',
  SourceStatus.ready => 'Lista',
  SourceStatus.failed => 'Con error',
};
