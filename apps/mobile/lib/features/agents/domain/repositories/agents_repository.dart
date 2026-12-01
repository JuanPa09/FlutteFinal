import '../entities/agent.dart';
import '../entities/picked_file.dart';
import '../entities/source.dart';
import '../entities/upload_cancellation.dart';

/// Progreso de una subida, en bytes.
typedef UploadProgress = void Function(int sentBytes, int totalBytes);

/// Contrato de la gestión de agentes (spec 002). Todas las operaciones lanzan
/// `Failure` cuando fallan; un agente ajeno o inexistente → `NotFoundFailure` (CA-22).
abstract interface class AgentsRepository {
  /// CA-1, CA-2: ordenados por última modificación.
  Future<List<AgentSummary>> listAgents();

  Future<AgentDetail> getAgent(String id);

  /// CA-5 a CA-7, CA-10
  Future<AgentDetail> createAgent({required String name, String? description});

  /// CA-8. Una descripción vacía o `null` la borra.
  Future<AgentDetail> updateAgent(
    String id, {
    required String name,
    String? description,
  });

  /// CA-9
  Future<void> deleteAgent(String id);

  /// CA-16 a CA-18, CA-21
  Future<Source> addUrl(String agentId, String url);

  /// CA-11 a CA-15, CA-21
  Future<Source> uploadFile(
    String agentId,
    PickedFile file, {
    UploadProgress? onProgress,
    UploadCancellation? cancellation,
  });

  /// CA-20
  Future<void> deleteSource(String agentId, String sourceId);
}
