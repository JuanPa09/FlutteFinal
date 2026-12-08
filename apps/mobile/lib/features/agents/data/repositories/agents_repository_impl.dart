import 'dart:typed_data';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/agent.dart';
import '../../domain/entities/agent_analysis.dart';
import '../../domain/entities/agent_config.dart';
import '../../domain/entities/catalog.dart';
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

  // --- Spec 003 ---

  @override
  Future<Catalog> getCatalog(String agentId) =>
      _map(() async => (await _remote.getCatalog(agentId)).toDomain());

  @override
  Future<Catalog> updateCatalogItem(
    String agentId,
    String key,
    CatalogChange change,
  ) => _map(
    () async =>
        (await _remote.updateCatalogItem(agentId, key, change)).toDomain(),
  );

  @override
  Future<void> retrySource(String agentId, String sourceId) async =>
      _remote.retrySource(agentId, sourceId);

  @override
  Future<void> reprocess(String agentId) async => _remote.reprocess(agentId);

  @override
  Future<void> retryAnalysis(String agentId) async =>
      _remote.retryAnalysis(agentId);

  @override
  Future<AgentAnalysis> setType(String agentId, AgentTypeChoice choice) =>
      _map(() async => (await _remote.setType(agentId, choice)).toDomain());

  @override
  Future<AgentAnalysis> setCurrency(String agentId, String currency) => _map(
    () async => (await _remote.setCurrency(agentId, currency)).toDomain(),
  );

  // --- Spec 004 ---

  @override
  Future<AgentDetail> saveConfig(String agentId, AgentConfigInput config) =>
      _map(() async => (await _remote.saveConfig(agentId, config)).toDomain());

  @override
  Future<String> uploadAvatar(
    String agentId,
    Uint8List bytes, {
    required String fileName,
  }) => _remote.uploadAvatar(agentId, bytes, fileName: fileName);

  @override
  Future<void> deleteAvatar(String agentId) async =>
      _remote.deleteAvatar(agentId);

  @override
  Future<Uint8List> getAvatar(String agentId) => _remote.getAvatar(agentId);

  @override
  Future<AgentDetail> publish(String agentId) =>
      _map(() async => (await _remote.publish(agentId)).toDomain());

  @override
  Future<AgentDetail> unpublish(String agentId) =>
      _map(() async => (await _remote.unpublish(agentId)).toDomain());

  /// Un valor desconocido en la respuesta (p. ej. un estado nuevo) → `UnknownFailure`.
  Future<T> _map<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FormatException catch (e) {
      throw Failure.unknown(message: e.message);
    }
  }
}
