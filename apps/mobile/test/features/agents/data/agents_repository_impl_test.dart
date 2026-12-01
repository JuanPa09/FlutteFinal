import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/agents/data/datasources/agents_remote_data_source.dart';
import 'package:docagents/features/agents/data/models/agent_dtos.dart';
import 'package:docagents/features/agents/data/repositories/agents_repository_impl.dart';
import 'package:docagents/features/agents/domain/entities/agent.dart';
import 'package:docagents/features/agents/domain/entities/source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'agents_fixtures.dart';

class MockRemote extends Mock implements AgentsRemoteDataSource {}

void main() {
  late MockRemote remote;
  late AgentsRepositoryImpl repository;

  setUp(() {
    remote = MockRemote();
    repository = AgentsRepositoryImpl(remote);
  });

  test('convierte el detalle al dominio (CA-19)', () async {
    when(
      () => remote.getAgent('a1'),
    ).thenAnswer((_) async => AgentDetailDto.fromJson(agentDetailJson));

    final agent = await repository.getAgent('a1');

    expect(agent.status, AgentStatus.draft);
    expect(agent.sources, hasLength(2));
    expect(agent.sources.first.type, SourceType.file);
    expect(agent.sources.first.label, 'Catálogo.pdf');
    expect(agent.sources.last.label, 'https://docs.ejemplo.com/guia');
    expect(agent.sources.last.status, SourceStatus.pending);
  });

  test('convierte la lista al dominio', () async {
    when(
      () => remote.listAgents(),
    ).thenAnswer((_) async => [AgentSummaryDto.fromJson(agentSummaryJson)]);
    final agents = await repository.listAgents();
    expect(agents.single.sourceCount, 2);
  });

  test('un estado desconocido en la respuesta → UnknownFailure', () async {
    when(() => remote.getAgent('a1')).thenAnswer(
      (_) async =>
          AgentDetailDto.fromJson({...agentDetailJson, 'status': 'ARCHIVED'}),
    );
    await expectLater(
      repository.getAgent('a1'),
      throwsA(isA<UnknownFailure>()),
    );
  });

  test('propaga los Failure de la fuente remota', () async {
    when(() => remote.deleteAgent('a1')).thenThrow(const Failure.notFound());
    await expectLater(
      repository.deleteAgent('a1'),
      throwsA(const Failure.notFound()),
    );
  });
}
