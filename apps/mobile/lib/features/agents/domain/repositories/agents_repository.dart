import '../entities/agent.dart';
import '../entities/agent_analysis.dart';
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

  // --- Spec 003: ingesta y análisis ---

  /// CA-11
  Future<Catalog> getCatalog(String agentId);

  /// CA-7: reintentar una fuente Con error.
  Future<void> retrySource(String agentId, String sourceId);

  /// CA-17: volver a procesar todas las fuentes.
  Future<void> reprocess(String agentId);

  /// CA-19
  Future<void> retryAnalysis(String agentId);

  /// CA-12 / CA-13
  Future<AgentAnalysis> setType(String agentId, AgentTypeChoice choice);

  /// CA-21
  Future<AgentAnalysis> setCurrency(String agentId, String currency);
}
