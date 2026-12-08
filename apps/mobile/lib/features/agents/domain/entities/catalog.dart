import 'package:freezed_annotation/freezed_annotation.dart';

part 'catalog.freezed.dart';

/// Lo que el admin tiene que revisar de un producto (spec 011).
enum CatalogItemReview {
  none,

  /// CA-7: el mismo producto con precios distintos y sin resolver.
  duplicate,

  /// CA-13, CA-15: la documentación cambió el precio de un producto corregido.
  conflict,
}

/// Producto del catálogo vigente: lo que encontró el análisis con las correcciones del
/// admin (spec 011, plan §4). Los precios llegan como texto con 2 decimales.
@freezed
abstract class CatalogItem with _$CatalogItem {
  const factory CatalogItem({
    /// Reconoce el producto entre análisis (RN-11.2).
    required String key,
    required String name,

    /// Precio vigente; null = posible duplicado sin resolver.
    String? price,

    /// Lo que dice la documentación (CA-2, CA-7, CA-13).
    @Default([]) List<String> documentPrices,
    @Default(false) bool corrected,
    @Default(false) bool withdrawn,
    @Default(CatalogItemReview.none) CatalogItemReview review,
    String? currency,
    String? description,
    String? uses,
    String? precautions,
  }) = _CatalogItem;

  const CatalogItem._();

  /// Hay algo que el admin debería revisar (un retirado no cuenta).
  bool get needsReview => !withdrawn && review != CatalogItemReview.none;
}

/// CA-14: corrección de un producto que ya no aparece en la documentación.
@freezed
abstract class WaitingCorrection with _$WaitingCorrection {
  const factory WaitingCorrection({
    required String key,
    required String name,
    String? price,
    @Default(false) bool withdrawn,
  }) = _WaitingCorrection;
}

/// Lo pendiente del catálogo (CA-9, CA-13, CA-14).
@freezed
abstract class CatalogReview with _$CatalogReview {
  const factory CatalogReview({
    @Default(0) int duplicates,
    @Default(0) int conflicts,
    @Default(0) int waiting,
  }) = _CatalogReview;

  const CatalogReview._();

  static const empty = CatalogReview();

  bool get hasPending => duplicates > 0 || conflicts > 0 || waiting > 0;
}

/// Catálogo vigente completo (spec 003, CA-11; spec 011).
@freezed
abstract class Catalog with _$Catalog {
  const factory Catalog({
    String? currency,
    @Default([]) List<CatalogItem> items,
    @Default([]) List<WaitingCorrection> waiting,
    @Default(0) int offered,
    @Default(CatalogReview.empty) CatalogReview review,
  }) = _Catalog;
}

/// Un cambio sobre un producto (plan 011 §5). Sin enviar = queda como está.
@freezed
sealed class CatalogChange with _$CatalogChange {
  /// CA-3, CA-8, CA-13 ("Mantener mi precio"). [price] ya normalizado ("45.50").
  const factory CatalogChange.setPrice(String price) = SetPriceChange;

  /// CA-5, CA-13: "Usar el precio del documento".
  const factory CatalogChange.usePriceFromDocument() = UsePriceFromDocument;

  /// CA-10, CA-11
  const factory CatalogChange.setWithdrawn(bool withdrawn) = SetWithdrawnChange;

  /// CA-14
  const factory CatalogChange.discardWaiting() = DiscardWaitingChange;
}

/// CA-4, RN-11.4: valida y normaliza lo que escribe el admin. Acepta "45", "45.5" y "45,50" y
/// devuelve "45.50"; null si no es mayor que 0, tiene más de 2 decimales o llega a
/// 1.000.000.000.
String? parsePriceInput(String input) {
  final text = input.trim().replaceAll(' ', '');
  final match = RegExp(r'^(\d{1,9})(?:[.,](\d{1,2}))?$').firstMatch(text);
  if (match == null) return null;
  final whole = int.parse(match.group(1)!);
  final cents = (match.group(2) ?? '').padRight(2, '0');
  if (whole == 0 && cents == '00') return null;
  return '$whole.$cents';
}

/// Texto del error de CA-4 (el mismo del servidor).
const invalidPriceMessage =
    'El precio debe ser mayor que 0 y tener hasta 2 decimales';
