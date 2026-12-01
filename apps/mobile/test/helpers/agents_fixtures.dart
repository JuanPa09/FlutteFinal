import 'dart:typed_data';

import 'package:docagents/features/agents/domain/entities/agent.dart';
import 'package:docagents/features/agents/domain/entities/agent_config.dart';
import 'package:docagents/features/agents/domain/entities/picked_file.dart';
import 'package:docagents/features/agents/domain/entities/source.dart';
import 'package:docagents/features/agents/domain/repositories/agents_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockAgentsRepository extends Mock implements AgentsRepository {}

final created = DateTime.utc(2026, 11, 30, 9);

/// Desde la spec 003 una fuente normalmente ya está Lista (los tests que necesitan
/// otro estado lo indican con `copyWith(status: …)`).
final urlSource = Source(
  id: 's1',
  type: SourceType.url,
  status: SourceStatus.ready,
  createdAt: created,
  url: 'https://docs.ejemplo.com/guia',
);

final fileSource = Source(
  id: 's2',
  type: SourceType.file,
  status: SourceStatus.ready,
  createdAt: created,
  fileName: 'catalogo.pdf',
  sizeBytes: 2048,
);

AgentSummary summary({
  String id = 'a1',
  String name = 'Tienda Natural',
  int sourceCount = 0,
  AgentStatus status = AgentStatus.draft,
}) => AgentSummary(
  id: id,
  name: name,
  status: status,
  sourceCount: sourceCount,
  updatedAt: created,
  description: 'Catálogo 2026',
);

AgentDetail detail({
  String id = 'a1',
  String name = 'Tienda Natural',
  String? description = 'Catálogo 2026',
  List<Source> sources = const [],
}) => AgentDetail(
  id: id,
  name: name,
  status: AgentStatus.draft,
  createdAt: created,
  updatedAt: created,
  sources: sources,
  description: description,
);

const pickedPdf = PickedFile(
  name: 'catalogo.pdf',
  path: '/tmp/catalogo.pdf',
  sizeBytes: 2048,
);

void registerAgentsFallbacks() {
  registerFallbackValue(pickedPdf);
  registerFallbackValue(const AgentConfigInput());
  registerFallbackValue(Uint8List(0));
}
