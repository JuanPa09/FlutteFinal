import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/no_retry.dart';
import '../../domain/entities/catalog.dart';
import '../providers/agents_usecase_providers.dart';
import 'agent_detail_controller.dart';
import 'agents_list_controller.dart';

/// Catálogo vigente de un agente (spec 003, CA-11; spec 011).
final catalogProvider = AsyncNotifierProvider.autoDispose
    .family<CatalogController, Catalog, String>(
      CatalogController.new,
      retry: noRetry,
    );

/// Las acciones lanzan `Failure` para que la pantalla muestre el motivo. Si salen bien,
/// el catálogo se reemplaza con el que responde el servidor y se invalidan el detalle
/// (vista previa y atención) y la lista (atención).
class CatalogController extends AsyncNotifier<Catalog> {
  CatalogController(this.agentId);

  final String agentId;

  @override
  Future<Catalog> build() => ref.read(getCatalogProvider)(agentId);

  /// CA-3, CA-8 y "Mantener mi precio" (CA-13). [price] ya normalizado.
  Future<void> setPrice(String key, String price) =>
      _apply(key, CatalogChange.setPrice(price));

  /// CA-5, CA-13
  Future<void> usePriceFromDocument(String key) =>
      _apply(key, const CatalogChange.usePriceFromDocument());

  /// CA-10, CA-11
  Future<void> withdraw(String key) =>
      _apply(key, const CatalogChange.setWithdrawn(true));

  /// CA-10
  Future<void> offer(String key) =>
      _apply(key, const CatalogChange.setWithdrawn(false));

  /// CA-14
  Future<void> discardWaiting(String key) =>
      _apply(key, const CatalogChange.discardWaiting());

  Future<void> _apply(String key, CatalogChange change) async {
    final catalog = await ref.read(updateCatalogItemProvider)(
      agentId,
      key,
      change,
    );
    state = AsyncData(catalog);
    ref
      ..invalidate(agentDetailProvider(agentId))
      ..invalidate(agentsListProvider);
  }
}
