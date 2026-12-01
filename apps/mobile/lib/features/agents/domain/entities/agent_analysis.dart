import 'package:freezed_annotation/freezed_annotation.dart';

part 'agent_analysis.freezed.dart';

/// RN-0.1: Informativo o Ventas.
enum AgentType { informative, sales }

/// none = todavía no hay análisis; ready = al día.
enum AnalysisStatus { none, pending, running, ready, failed }

/// Monedas que acepta el sistema (CA-21). Mismo listado que el backend.
const supportedCurrencies = [
  'GTQ',
  'USD',
  'MXN',
  'EUR',
  'COP',
  'PEN',
  'CLP',
  'ARS',
  'HNL',
  'CRC',
  'NIO',
  'DOP',
  'BRL',
  'CAD',
  'GBP',
];

/// Producto del catálogo (CA-11). El precio llega como texto con 2 decimales.
@freezed
abstract class Product with _$Product {
  const factory Product({
    required String id,
    required String name,
    required String price,
    String? currency,
    String? description,
    String? uses,
    String? precautions,
    @Default(false) bool possibleDuplicate,
  }) = _Product;
}

/// Servidor MCP declarado en la documentación (CA-14).
@freezed
abstract class McpServer with _$McpServer {
  const factory McpServer({
    required String url,
    required String description,
    required bool allowed,
    String? rejectionReason,
  }) = _McpServer;
}

/// Lo que aprendió el agente (spec 003, plan §8).
@freezed
abstract class AgentAnalysis with _$AgentAnalysis {
  const factory AgentAnalysis({
    required AnalysisStatus status,
    @Default(false) bool updating,
    String? failureCode,
    String? summary,
    AgentType? suggestedType,
    AgentType? effectiveType,
    AgentType? typeOverride,
    String? typeReason,
    String? detectedCurrency,
    String? currency,
    @Default(false) bool currencyRequired,
    @Default(0) int productCount,
    @Default([]) List<Product> productsPreview,
    @Default([]) List<McpServer> mcpServers,
    DateTime? analyzedAt,
  }) = _AgentAnalysis;

  const AgentAnalysis._();

  static const empty = AgentAnalysis(status: AnalysisStatus.none);

  /// Pendiente o en curso: la app sigue consultando (CA-2).
  bool get isInProgress =>
      status == AnalysisStatus.pending || status == AnalysisStatus.running;

  /// Hay una instantánea para mostrar (aunque se esté actualizando).
  bool get hasResult => summary != null;
}

/// Catálogo completo (CA-11).
class Catalog {
  const Catalog({required this.products, this.currency});

  final String? currency;
  final List<Product> products;
}

/// CA-12 / CA-13: anular Ventas o volver a la sugerencia del sistema.
enum AgentTypeChoice { informative, suggested }
