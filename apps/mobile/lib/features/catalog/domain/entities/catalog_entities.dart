import 'package:freezed_annotation/freezed_annotation.dart';

part 'catalog_entities.freezed.dart';

/// Agente en Explorar (spec 005, CA-2). Solo lo público (CA-19).
@freezed
abstract class CatalogCard with _$CatalogCard {
  const factory CatalogCard({
    required String id,
    required String name,
    required String businessName,
    required bool takesOrders,
    required bool isFavorite,
    String? description,
    String? avatarVersion,
  }) = _CatalogCard;
}

/// Ficha del agente (CA-9).
@freezed
abstract class CatalogAgent with _$CatalogAgent {
  const factory CatalogAgent({
    required String id,
    required String name,
    required String businessName,
    required bool takesOrders,
    required bool isFavorite,

    /// La efectiva: la del admin o la predeterminada.
    required String welcomeMessage,
    @Default([]) List<String> suggestedQuestions,
    String? description,
    String? avatarVersion,
  }) = _CatalogAgent;
}

/// Agente en "Favoritos" (CA-13, CA-14). Si no está disponible, solo nombre y negocio.
@freezed
abstract class FavoriteItem with _$FavoriteItem {
  const factory FavoriteItem({
    required String id,
    required String name,
    required String businessName,
    required bool available,
    @Default(false) bool takesOrders,
    String? description,
    String? avatarVersion,
  }) = _FavoriteItem;
}

/// Una página de Explorar (CA-3). `nextCursor` null = no hay más.
@freezed
abstract class CatalogPage with _$CatalogPage {
  const factory CatalogPage({
    required List<CatalogCard> items,
    String? nextCursor,
  }) = _CatalogPage;
}

/// Qué se está buscando en Explorar (CA-6, CA-7).
@freezed
abstract class CatalogQuery with _$CatalogQuery {
  const factory CatalogQuery({
    /// Ya normalizada; null = sin búsqueda.
    String? text,
    @Default(false) bool takesOrders,
  }) = _CatalogQuery;

  const CatalogQuery._();

  bool get isFiltered => text != null || takesOrders;
}
