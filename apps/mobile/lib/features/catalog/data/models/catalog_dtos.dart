import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/catalog_entities.dart';

part 'catalog_dtos.freezed.dart';
part 'catalog_dtos.g.dart';

/// Formas JSON de `/catalog/*` (plan 005 §4).

@freezed
abstract class CatalogCardDto with _$CatalogCardDto {
  const factory CatalogCardDto({
    required String id,
    required String name,
    @Default('') String businessName,
    @Default(false) bool takesOrders,
    @Default(false) bool isFavorite,
    String? description,
    String? avatarVersion,
  }) = _CatalogCardDto;

  const CatalogCardDto._();

  factory CatalogCardDto.fromJson(Map<String, dynamic> json) =>
      _$CatalogCardDtoFromJson(json);

  CatalogCard toDomain() => CatalogCard(
    id: id,
    name: name,
    businessName: businessName,
    takesOrders: takesOrders,
    isFavorite: isFavorite,
    description: description,
    avatarVersion: avatarVersion,
  );
}

@freezed
abstract class CatalogAgentDto with _$CatalogAgentDto {
  const factory CatalogAgentDto({
    required String id,
    required String name,
    required String welcomeMessage,
    @Default('') String businessName,
    @Default(false) bool takesOrders,
    @Default(false) bool isFavorite,
    @Default([]) List<String> suggestedQuestions,
    String? description,
    String? avatarVersion,
  }) = _CatalogAgentDto;

  const CatalogAgentDto._();

  factory CatalogAgentDto.fromJson(Map<String, dynamic> json) =>
      _$CatalogAgentDtoFromJson(json);

  CatalogAgent toDomain() => CatalogAgent(
    id: id,
    name: name,
    businessName: businessName,
    takesOrders: takesOrders,
    isFavorite: isFavorite,
    welcomeMessage: welcomeMessage,
    suggestedQuestions: suggestedQuestions,
    description: description,
    avatarVersion: avatarVersion,
  );
}

@freezed
abstract class FavoriteItemDto with _$FavoriteItemDto {
  const factory FavoriteItemDto({
    required String id,
    required String name,
    required bool available,
    @Default('') String businessName,
    @Default(false) bool takesOrders,
    String? description,
    String? avatarVersion,
  }) = _FavoriteItemDto;

  const FavoriteItemDto._();

  factory FavoriteItemDto.fromJson(Map<String, dynamic> json) =>
      _$FavoriteItemDtoFromJson(json);

  FavoriteItem toDomain() => FavoriteItem(
    id: id,
    name: name,
    businessName: businessName,
    available: available,
    takesOrders: takesOrders,
    description: description,
    avatarVersion: avatarVersion,
  );
}

@freezed
abstract class CatalogPageDto with _$CatalogPageDto {
  const factory CatalogPageDto({
    required List<CatalogCardDto> items,
    String? nextCursor,
  }) = _CatalogPageDto;

  const CatalogPageDto._();

  factory CatalogPageDto.fromJson(Map<String, dynamic> json) =>
      _$CatalogPageDtoFromJson(json);

  CatalogPage toDomain() => CatalogPage(
    items: items.map((i) => i.toDomain()).toList(),
    nextCursor: nextCursor,
  );
}
