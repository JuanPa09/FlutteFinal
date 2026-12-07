// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CatalogCardDto _$CatalogCardDtoFromJson(Map<String, dynamic> json) =>
    _CatalogCardDto(
      id: json['id'] as String,
      name: json['name'] as String,
      businessName: json['businessName'] as String? ?? '',
      takesOrders: json['takesOrders'] as bool? ?? false,
      isFavorite: json['isFavorite'] as bool? ?? false,
      description: json['description'] as String?,
      avatarVersion: json['avatarVersion'] as String?,
    );

Map<String, dynamic> _$CatalogCardDtoToJson(_CatalogCardDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'businessName': instance.businessName,
      'takesOrders': instance.takesOrders,
      'isFavorite': instance.isFavorite,
      'description': instance.description,
      'avatarVersion': instance.avatarVersion,
    };

_CatalogAgentDto _$CatalogAgentDtoFromJson(Map<String, dynamic> json) =>
    _CatalogAgentDto(
      id: json['id'] as String,
      name: json['name'] as String,
      welcomeMessage: json['welcomeMessage'] as String,
      businessName: json['businessName'] as String? ?? '',
      takesOrders: json['takesOrders'] as bool? ?? false,
      isFavorite: json['isFavorite'] as bool? ?? false,
      suggestedQuestions:
          (json['suggestedQuestions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      description: json['description'] as String?,
      avatarVersion: json['avatarVersion'] as String?,
    );

Map<String, dynamic> _$CatalogAgentDtoToJson(_CatalogAgentDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'welcomeMessage': instance.welcomeMessage,
      'businessName': instance.businessName,
      'takesOrders': instance.takesOrders,
      'isFavorite': instance.isFavorite,
      'suggestedQuestions': instance.suggestedQuestions,
      'description': instance.description,
      'avatarVersion': instance.avatarVersion,
    };

_FavoriteItemDto _$FavoriteItemDtoFromJson(Map<String, dynamic> json) =>
    _FavoriteItemDto(
      id: json['id'] as String,
      name: json['name'] as String,
      available: json['available'] as bool,
      businessName: json['businessName'] as String? ?? '',
      takesOrders: json['takesOrders'] as bool? ?? false,
      description: json['description'] as String?,
      avatarVersion: json['avatarVersion'] as String?,
    );

Map<String, dynamic> _$FavoriteItemDtoToJson(_FavoriteItemDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'available': instance.available,
      'businessName': instance.businessName,
      'takesOrders': instance.takesOrders,
      'description': instance.description,
      'avatarVersion': instance.avatarVersion,
    };

_CatalogPageDto _$CatalogPageDtoFromJson(Map<String, dynamic> json) =>
    _CatalogPageDto(
      items: (json['items'] as List<dynamic>)
          .map((e) => CatalogCardDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextCursor: json['nextCursor'] as String?,
    );

Map<String, dynamic> _$CatalogPageDtoToJson(_CatalogPageDto instance) =>
    <String, dynamic>{
      'items': instance.items,
      'nextCursor': instance.nextCursor,
    };
