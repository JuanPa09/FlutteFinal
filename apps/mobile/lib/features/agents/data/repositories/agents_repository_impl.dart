import '../../../../core/errors/failure.dart';
import '../../domain/entities/agent.dart';
import '../../domain/entities/picked_file.dart';
import '../../domain/entities/source.dart';
import '../../domain/entities/upload_cancellation.dart';
import '../../domain/repositories/agents_repository.dart';
import '../datasources/agents_remote_data_source.dart';

class AgentsRepositoryImpl implements AgentsRepository {
  AgentsRepositoryImpl(this._remote);

  final AgentsRemoteDataSource _remote;

  @override
  Future<List<AgentSummary>> listAgents() => _map(
    () async => (await _remote.listAgents()).map((a) => a.toDomain()).toList(),
  );

  @override
  Future<AgentDetail> getAgent(String id) =>
      _map(() async => (await _remote.getAgent(id)).toDomain());

  @override
  Future<AgentDetail> createAgent({
    required String name,
    String? description,
  }) => _map(
    () async => (await _remote.createAgent(
      name: name,
      description: description,
    )).toDomain(),
  );

  @override
  Future<AgentDetail> updateAgent(
    String id, {
    required String name,
    String? description,
  }) => _map(
    () async => (await _remote.updateAgent(
      id,
      name: name,
      description: description,
    )).toDomain(),
  );

  @override
  Future<void> deleteAgent(String id) async => _remote.deleteAgent(id);

  @override
  Future<Source> addUrl(String agentId, String url) =>
      _map(() async => (await _remote.addUrl(agentId, url)).toDomain());

  @override
  Future<Source> uploadFile(
    String agentId,
    PickedFile file, {
    UploadProgress? onProgress,
    UploadCancellation? cancellation,
  }) => _map(
    () async => (await _remote.uploadFile(
      agentId,
      file,
      onProgress: onProgress,
      cancellation: cancellation,
    )).toDomain(),
  );

  @override
  Future<void> deleteSource(String agentId, String sourceId) async =>
      _remote.deleteSource(agentId, sourceId);

  /// Un valor desconocido en la respuesta (p. ej. un estado nuevo) → `UnknownFailure`.
  Future<T> _map<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FormatException catch (e) {
      throw Failure.unknown(message: e.message);
    }
  }
}
