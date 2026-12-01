import '../entities/agent.dart';
import '../entities/agent_analysis.dart';
import '../entities/picked_file.dart';
import '../entities/source.dart';
import '../entities/upload_cancellation.dart';
import '../repositories/agents_repository.dart';

// Casos de uso de la spec 002. Todos son `async`: así, aunque el repositorio lance
// un error de forma síncrona, siempre llega como error del Future (lección de la spec 001).

/// CA-1, CA-2
class ListAgents {
  const ListAgents(this._repository);
  final AgentsRepository _repository;

  Future<List<AgentSummary>> call() async => _repository.listAgents();
}

/// CA-19, CA-22
class GetAgent {
  const GetAgent(this._repository);
  final AgentsRepository _repository;

  Future<AgentDetail> call(String id) async => _repository.getAgent(id);
}

/// CA-5, CA-6: nombre sin espacios externos; una descripción vacía no se envía.
class CreateAgent {
  const CreateAgent(this._repository);
  final AgentsRepository _repository;

  Future<AgentDetail> call({required String name, String? description}) async =>
      _repository.createAgent(
        name: name.trim(),
        description: _blankToNull(description),
      );
}

/// CA-8: una descripción vacía la borra.
class UpdateAgent {
  const UpdateAgent(this._repository);
  final AgentsRepository _repository;

  Future<AgentDetail> call(
    String id, {
    required String name,
    String? description,
  }) async => _repository.updateAgent(
    id,
    name: name.trim(),
    description: _blankToNull(description),
  );
}

/// CA-9
class DeleteAgent {
  const DeleteAgent(this._repository);
  final AgentsRepository _repository;

  Future<void> call(String id) async => _repository.deleteAgent(id);
}

/// CA-16 a CA-18
class AddSourceUrl {
  const AddSourceUrl(this._repository);
  final AgentsRepository _repository;

  Future<Source> call(String agentId, String url) async =>
      _repository.addUrl(agentId, url.trim());
}

/// CA-11 a CA-15
class UploadSourceFile {
  const UploadSourceFile(this._repository);
  final AgentsRepository _repository;

  Future<Source> call(
    String agentId,
    PickedFile file, {
    UploadProgress? onProgress,
    UploadCancellation? cancellation,
  }) async => _repository.uploadFile(
    agentId,
    file,
    onProgress: onProgress,
    cancellation: cancellation,
  );
}

/// CA-20
class DeleteSource {
  const DeleteSource(this._repository);
  final AgentsRepository _repository;

  Future<void> call(String agentId, String sourceId) async =>
      _repository.deleteSource(agentId, sourceId);
}

String? _blankToNull(String? value) {
  final text = value?.trim();
  return text == null || text.isEmpty ? null : text;
}

// --- Spec 003 ---

/// CA-11
class GetCatalog {
  const GetCatalog(this._repository);
  final AgentsRepository _repository;

  Future<Catalog> call(String agentId) async => _repository.getCatalog(agentId);
}

/// CA-7
class RetrySource {
  const RetrySource(this._repository);
  final AgentsRepository _repository;

  Future<void> call(String agentId, String sourceId) async =>
      _repository.retrySource(agentId, sourceId);
}

/// CA-17
class ReprocessAgent {
  const ReprocessAgent(this._repository);
  final AgentsRepository _repository;

  Future<void> call(String agentId) async => _repository.reprocess(agentId);
}

/// CA-19
class RetryAnalysis {
  const RetryAnalysis(this._repository);
  final AgentsRepository _repository;

  Future<void> call(String agentId) async => _repository.retryAnalysis(agentId);
}

/// CA-12 / CA-13
class SetAgentType {
  const SetAgentType(this._repository);
  final AgentsRepository _repository;

  Future<AgentAnalysis> call(String agentId, AgentTypeChoice choice) async =>
      _repository.setType(agentId, choice);
}

/// CA-21
class SetAgentCurrency {
  const SetAgentCurrency(this._repository);
  final AgentsRepository _repository;

  Future<AgentAnalysis> call(String agentId, String currency) async =>
      _repository.setCurrency(agentId, currency);
}
