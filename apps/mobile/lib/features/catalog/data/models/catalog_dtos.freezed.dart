// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CatalogCardDto {

 String get id; String get name; String get businessName; bool get takesOrders; bool get isFavorite; String? get description; String? get avatarVersion;
/// Create a copy of CatalogCardDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogCardDtoCopyWith<CatalogCardDto> get copyWith => _$CatalogCardDtoCopyWithImpl<CatalogCardDto>(this as CatalogCardDto, _$identity);

  /// Serializes this CatalogCardDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogCardDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.takesOrders, takesOrders) || other.takesOrders == takesOrders)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.description, description) || other.description == description)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,businessName,takesOrders,isFavorite,description,avatarVersion);

@override
String toString() {
  return 'CatalogCardDto(id: $id, name: $name, businessName: $businessName, takesOrders: $takesOrders, isFavorite: $isFavorite, description: $description, avatarVersion: $avatarVersion)';
}


}

/// @nodoc
abstract mixin class $CatalogCardDtoCopyWith<$Res>  {
  factory $CatalogCardDtoCopyWith(CatalogCardDto value, $Res Function(CatalogCardDto) _then) = _$CatalogCardDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String businessName, bool takesOrders, bool isFavorite, String? description, String? avatarVersion
});




}
/// @nodoc
class _$CatalogCardDtoCopyWithImpl<$Res>
    implements $CatalogCardDtoCopyWith<$Res> {
  _$CatalogCardDtoCopyWithImpl(this._self, this._then);

  final CatalogCardDto _self;
  final $Res Function(CatalogCardDto) _then;

/// Create a copy of CatalogCardDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? businessName = null,Object? takesOrders = null,Object? isFavorite = null,Object? description = freezed,Object? avatarVersion = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,takesOrders: null == takesOrders ? _self.takesOrders : takesOrders // ignore: cast_nullable_to_non_nullable
as bool,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogCardDto].
extension CatalogCardDtoPatterns on CatalogCardDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogCardDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogCardDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogCardDto value)  $default,){
final _that = this;
switch (_that) {
case _CatalogCardDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogCardDto value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogCardDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String businessName,  bool takesOrders,  bool isFavorite,  String? description,  String? avatarVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogCardDto() when $default != null:
return $default(_that.id,_that.name,_that.businessName,_that.takesOrders,_that.isFavorite,_that.description,_that.avatarVersion);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String businessName,  bool takesOrders,  bool isFavorite,  String? description,  String? avatarVersion)  $default,) {final _that = this;
switch (_that) {
case _CatalogCardDto():
return $default(_that.id,_that.name,_that.businessName,_that.takesOrders,_that.isFavorite,_that.description,_that.avatarVersion);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String businessName,  bool takesOrders,  bool isFavorite,  String? description,  String? avatarVersion)?  $default,) {final _that = this;
switch (_that) {
case _CatalogCardDto() when $default != null:
return $default(_that.id,_that.name,_that.businessName,_that.takesOrders,_that.isFavorite,_that.description,_that.avatarVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CatalogCardDto extends CatalogCardDto {
  const _CatalogCardDto({required this.id, required this.name, this.businessName = '', this.takesOrders = false, this.isFavorite = false, this.description, this.avatarVersion}): super._();
  factory _CatalogCardDto.fromJson(Map<String, dynamic> json) => _$CatalogCardDtoFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  String businessName;
@override@JsonKey() final  bool takesOrders;
@override@JsonKey() final  bool isFavorite;
@override final  String? description;
@override final  String? avatarVersion;

/// Create a copy of CatalogCardDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogCardDtoCopyWith<_CatalogCardDto> get copyWith => __$CatalogCardDtoCopyWithImpl<_CatalogCardDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CatalogCardDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogCardDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.takesOrders, takesOrders) || other.takesOrders == takesOrders)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.description, description) || other.description == description)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,businessName,takesOrders,isFavorite,description,avatarVersion);

@override
String toString() {
  return 'CatalogCardDto(id: $id, name: $name, businessName: $businessName, takesOrders: $takesOrders, isFavorite: $isFavorite, description: $description, avatarVersion: $avatarVersion)';
}


}

/// @nodoc
abstract mixin class _$CatalogCardDtoCopyWith<$Res> implements $CatalogCardDtoCopyWith<$Res> {
  factory _$CatalogCardDtoCopyWith(_CatalogCardDto value, $Res Function(_CatalogCardDto) _then) = __$CatalogCardDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String businessName, bool takesOrders, bool isFavorite, String? description, String? avatarVersion
});




}
/// @nodoc
class __$CatalogCardDtoCopyWithImpl<$Res>
    implements _$CatalogCardDtoCopyWith<$Res> {
  __$CatalogCardDtoCopyWithImpl(this._self, this._then);

  final _CatalogCardDto _self;
  final $Res Function(_CatalogCardDto) _then;

/// Create a copy of CatalogCardDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? businessName = null,Object? takesOrders = null,Object? isFavorite = null,Object? description = freezed,Object? avatarVersion = freezed,}) {
  return _then(_CatalogCardDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,takesOrders: null == takesOrders ? _self.takesOrders : takesOrders // ignore: cast_nullable_to_non_nullable
as bool,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$CatalogAgentDto {

 String get id; String get name; String get welcomeMessage; String get businessName; bool get takesOrders; bool get isFavorite; List<String> get suggestedQuestions; String? get description; String? get avatarVersion;
/// Create a copy of CatalogAgentDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogAgentDtoCopyWith<CatalogAgentDto> get copyWith => _$CatalogAgentDtoCopyWithImpl<CatalogAgentDto>(this as CatalogAgentDto, _$identity);

  /// Serializes this CatalogAgentDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogAgentDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.welcomeMessage, welcomeMessage) || other.welcomeMessage == welcomeMessage)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.takesOrders, takesOrders) || other.takesOrders == takesOrders)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&const DeepCollectionEquality().equals(other.suggestedQuestions, suggestedQuestions)&&(identical(other.description, description) || other.description == description)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,welcomeMessage,businessName,takesOrders,isFavorite,const DeepCollectionEquality().hash(suggestedQuestions),description,avatarVersion);

@override
String toString() {
  return 'CatalogAgentDto(id: $id, name: $name, welcomeMessage: $welcomeMessage, businessName: $businessName, takesOrders: $takesOrders, isFavorite: $isFavorite, suggestedQuestions: $suggestedQuestions, description: $description, avatarVersion: $avatarVersion)';
}


}

/// @nodoc
abstract mixin class $CatalogAgentDtoCopyWith<$Res>  {
  factory $CatalogAgentDtoCopyWith(CatalogAgentDto value, $Res Function(CatalogAgentDto) _then) = _$CatalogAgentDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String welcomeMessage, String businessName, bool takesOrders, bool isFavorite, List<String> suggestedQuestions, String? description, String? avatarVersion
});




}
/// @nodoc
class _$CatalogAgentDtoCopyWithImpl<$Res>
    implements $CatalogAgentDtoCopyWith<$Res> {
  _$CatalogAgentDtoCopyWithImpl(this._self, this._then);

  final CatalogAgentDto _self;
  final $Res Function(CatalogAgentDto) _then;

/// Create a copy of CatalogAgentDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? welcomeMessage = null,Object? businessName = null,Object? takesOrders = null,Object? isFavorite = null,Object? suggestedQuestions = null,Object? description = freezed,Object? avatarVersion = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,welcomeMessage: null == welcomeMessage ? _self.welcomeMessage : welcomeMessage // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,takesOrders: null == takesOrders ? _self.takesOrders : takesOrders // ignore: cast_nullable_to_non_nullable
as bool,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,suggestedQuestions: null == suggestedQuestions ? _self.suggestedQuestions : suggestedQuestions // ignore: cast_nullable_to_non_nullable
as List<String>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogAgentDto].
extension CatalogAgentDtoPatterns on CatalogAgentDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogAgentDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogAgentDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogAgentDto value)  $default,){
final _that = this;
switch (_that) {
case _CatalogAgentDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogAgentDto value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogAgentDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String welcomeMessage,  String businessName,  bool takesOrders,  bool isFavorite,  List<String> suggestedQuestions,  String? description,  String? avatarVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogAgentDto() when $default != null:
return $default(_that.id,_that.name,_that.welcomeMessage,_that.businessName,_that.takesOrders,_that.isFavorite,_that.suggestedQuestions,_that.description,_that.avatarVersion);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String welcomeMessage,  String businessName,  bool takesOrders,  bool isFavorite,  List<String> suggestedQuestions,  String? description,  String? avatarVersion)  $default,) {final _that = this;
switch (_that) {
case _CatalogAgentDto():
return $default(_that.id,_that.name,_that.welcomeMessage,_that.businessName,_that.takesOrders,_that.isFavorite,_that.suggestedQuestions,_that.description,_that.avatarVersion);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String welcomeMessage,  String businessName,  bool takesOrders,  bool isFavorite,  List<String> suggestedQuestions,  String? description,  String? avatarVersion)?  $default,) {final _that = this;
switch (_that) {
case _CatalogAgentDto() when $default != null:
return $default(_that.id,_that.name,_that.welcomeMessage,_that.businessName,_that.takesOrders,_that.isFavorite,_that.suggestedQuestions,_that.description,_that.avatarVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CatalogAgentDto extends CatalogAgentDto {
  const _CatalogAgentDto({required this.id, required this.name, required this.welcomeMessage, this.businessName = '', this.takesOrders = false, this.isFavorite = false, final  List<String> suggestedQuestions = const [], this.description, this.avatarVersion}): _suggestedQuestions = suggestedQuestions,super._();
  factory _CatalogAgentDto.fromJson(Map<String, dynamic> json) => _$CatalogAgentDtoFromJson(json);

@override final  String id;
@override final  String name;
@override final  String welcomeMessage;
@override@JsonKey() final  String businessName;
@override@JsonKey() final  bool takesOrders;
@override@JsonKey() final  bool isFavorite;
 final  List<String> _suggestedQuestions;
@override@JsonKey() List<String> get suggestedQuestions {
  if (_suggestedQuestions is EqualUnmodifiableListView) return _suggestedQuestions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_suggestedQuestions);
}

@override final  String? description;
@override final  String? avatarVersion;

/// Create a copy of CatalogAgentDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogAgentDtoCopyWith<_CatalogAgentDto> get copyWith => __$CatalogAgentDtoCopyWithImpl<_CatalogAgentDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CatalogAgentDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogAgentDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.welcomeMessage, welcomeMessage) || other.welcomeMessage == welcomeMessage)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.takesOrders, takesOrders) || other.takesOrders == takesOrders)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&const DeepCollectionEquality().equals(other._suggestedQuestions, _suggestedQuestions)&&(identical(other.description, description) || other.description == description)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,welcomeMessage,businessName,takesOrders,isFavorite,const DeepCollectionEquality().hash(_suggestedQuestions),description,avatarVersion);

@override
String toString() {
  return 'CatalogAgentDto(id: $id, name: $name, welcomeMessage: $welcomeMessage, businessName: $businessName, takesOrders: $takesOrders, isFavorite: $isFavorite, suggestedQuestions: $suggestedQuestions, description: $description, avatarVersion: $avatarVersion)';
}


}

/// @nodoc
abstract mixin class _$CatalogAgentDtoCopyWith<$Res> implements $CatalogAgentDtoCopyWith<$Res> {
  factory _$CatalogAgentDtoCopyWith(_CatalogAgentDto value, $Res Function(_CatalogAgentDto) _then) = __$CatalogAgentDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String welcomeMessage, String businessName, bool takesOrders, bool isFavorite, List<String> suggestedQuestions, String? description, String? avatarVersion
});




}
/// @nodoc
class __$CatalogAgentDtoCopyWithImpl<$Res>
    implements _$CatalogAgentDtoCopyWith<$Res> {
  __$CatalogAgentDtoCopyWithImpl(this._self, this._then);

  final _CatalogAgentDto _self;
  final $Res Function(_CatalogAgentDto) _then;

/// Create a copy of CatalogAgentDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? welcomeMessage = null,Object? businessName = null,Object? takesOrders = null,Object? isFavorite = null,Object? suggestedQuestions = null,Object? description = freezed,Object? avatarVersion = freezed,}) {
  return _then(_CatalogAgentDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,welcomeMessage: null == welcomeMessage ? _self.welcomeMessage : welcomeMessage // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,takesOrders: null == takesOrders ? _self.takesOrders : takesOrders // ignore: cast_nullable_to_non_nullable
as bool,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,suggestedQuestions: null == suggestedQuestions ? _self._suggestedQuestions : suggestedQuestions // ignore: cast_nullable_to_non_nullable
as List<String>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$FavoriteItemDto {

 String get id; String get name; bool get available; String get businessName; bool get takesOrders; String? get description; String? get avatarVersion;
/// Create a copy of FavoriteItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoriteItemDtoCopyWith<FavoriteItemDto> get copyWith => _$FavoriteItemDtoCopyWithImpl<FavoriteItemDto>(this as FavoriteItemDto, _$identity);

  /// Serializes this FavoriteItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoriteItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.available, available) || other.available == available)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.takesOrders, takesOrders) || other.takesOrders == takesOrders)&&(identical(other.description, description) || other.description == description)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,available,businessName,takesOrders,description,avatarVersion);

@override
String toString() {
  return 'FavoriteItemDto(id: $id, name: $name, available: $available, businessName: $businessName, takesOrders: $takesOrders, description: $description, avatarVersion: $avatarVersion)';
}


}

/// @nodoc
abstract mixin class $FavoriteItemDtoCopyWith<$Res>  {
  factory $FavoriteItemDtoCopyWith(FavoriteItemDto value, $Res Function(FavoriteItemDto) _then) = _$FavoriteItemDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, bool available, String businessName, bool takesOrders, String? description, String? avatarVersion
});




}
/// @nodoc
class _$FavoriteItemDtoCopyWithImpl<$Res>
    implements $FavoriteItemDtoCopyWith<$Res> {
  _$FavoriteItemDtoCopyWithImpl(this._self, this._then);

  final FavoriteItemDto _self;
  final $Res Function(FavoriteItemDto) _then;

/// Create a copy of FavoriteItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? available = null,Object? businessName = null,Object? takesOrders = null,Object? description = freezed,Object? avatarVersion = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,takesOrders: null == takesOrders ? _self.takesOrders : takesOrders // ignore: cast_nullable_to_non_nullable
as bool,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FavoriteItemDto].
extension FavoriteItemDtoPatterns on FavoriteItemDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FavoriteItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FavoriteItemDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FavoriteItemDto value)  $default,){
final _that = this;
switch (_that) {
case _FavoriteItemDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FavoriteItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _FavoriteItemDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  bool available,  String businessName,  bool takesOrders,  String? description,  String? avatarVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FavoriteItemDto() when $default != null:
return $default(_that.id,_that.name,_that.available,_that.businessName,_that.takesOrders,_that.description,_that.avatarVersion);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  bool available,  String businessName,  bool takesOrders,  String? description,  String? avatarVersion)  $default,) {final _that = this;
switch (_that) {
case _FavoriteItemDto():
return $default(_that.id,_that.name,_that.available,_that.businessName,_that.takesOrders,_that.description,_that.avatarVersion);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  bool available,  String businessName,  bool takesOrders,  String? description,  String? avatarVersion)?  $default,) {final _that = this;
switch (_that) {
case _FavoriteItemDto() when $default != null:
return $default(_that.id,_that.name,_that.available,_that.businessName,_that.takesOrders,_that.description,_that.avatarVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FavoriteItemDto extends FavoriteItemDto {
  const _FavoriteItemDto({required this.id, required this.name, required this.available, this.businessName = '', this.takesOrders = false, this.description, this.avatarVersion}): super._();
  factory _FavoriteItemDto.fromJson(Map<String, dynamic> json) => _$FavoriteItemDtoFromJson(json);

@override final  String id;
@override final  String name;
@override final  bool available;
@override@JsonKey() final  String businessName;
@override@JsonKey() final  bool takesOrders;
@override final  String? description;
@override final  String? avatarVersion;

/// Create a copy of FavoriteItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoriteItemDtoCopyWith<_FavoriteItemDto> get copyWith => __$FavoriteItemDtoCopyWithImpl<_FavoriteItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FavoriteItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoriteItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.available, available) || other.available == available)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.takesOrders, takesOrders) || other.takesOrders == takesOrders)&&(identical(other.description, description) || other.description == description)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,available,businessName,takesOrders,description,avatarVersion);

@override
String toString() {
  return 'FavoriteItemDto(id: $id, name: $name, available: $available, businessName: $businessName, takesOrders: $takesOrders, description: $description, avatarVersion: $avatarVersion)';
}


}

/// @nodoc
abstract mixin class _$FavoriteItemDtoCopyWith<$Res> implements $FavoriteItemDtoCopyWith<$Res> {
  factory _$FavoriteItemDtoCopyWith(_FavoriteItemDto value, $Res Function(_FavoriteItemDto) _then) = __$FavoriteItemDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, bool available, String businessName, bool takesOrders, String? description, String? avatarVersion
});




}
/// @nodoc
class __$FavoriteItemDtoCopyWithImpl<$Res>
    implements _$FavoriteItemDtoCopyWith<$Res> {
  __$FavoriteItemDtoCopyWithImpl(this._self, this._then);

  final _FavoriteItemDto _self;
  final $Res Function(_FavoriteItemDto) _then;

/// Create a copy of FavoriteItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? available = null,Object? businessName = null,Object? takesOrders = null,Object? description = freezed,Object? avatarVersion = freezed,}) {
  return _then(_FavoriteItemDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,takesOrders: null == takesOrders ? _self.takesOrders : takesOrders // ignore: cast_nullable_to_non_nullable
as bool,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$CatalogPageDto {

 List<CatalogCardDto> get items; String? get nextCursor;
/// Create a copy of CatalogPageDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogPageDtoCopyWith<CatalogPageDto> get copyWith => _$CatalogPageDtoCopyWithImpl<CatalogPageDto>(this as CatalogPageDto, _$identity);

  /// Serializes this CatalogPageDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogPageDto&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),nextCursor);

@override
String toString() {
  return 'CatalogPageDto(items: $items, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class $CatalogPageDtoCopyWith<$Res>  {
  factory $CatalogPageDtoCopyWith(CatalogPageDto value, $Res Function(CatalogPageDto) _then) = _$CatalogPageDtoCopyWithImpl;
@useResult
$Res call({
 List<CatalogCardDto> items, String? nextCursor
});




}
/// @nodoc
class _$CatalogPageDtoCopyWithImpl<$Res>
    implements $CatalogPageDtoCopyWith<$Res> {
  _$CatalogPageDtoCopyWithImpl(this._self, this._then);

  final CatalogPageDto _self;
  final $Res Function(CatalogPageDto) _then;

/// Create a copy of CatalogPageDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? nextCursor = freezed,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<CatalogCardDto>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogPageDto].
extension CatalogPageDtoPatterns on CatalogPageDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogPageDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogPageDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogPageDto value)  $default,){
final _that = this;
switch (_that) {
case _CatalogPageDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogPageDto value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogPageDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CatalogCardDto> items,  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogPageDto() when $default != null:
return $default(_that.items,_that.nextCursor);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CatalogCardDto> items,  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _CatalogPageDto():
return $default(_that.items,_that.nextCursor);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CatalogCardDto> items,  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _CatalogPageDto() when $default != null:
return $default(_that.items,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CatalogPageDto extends CatalogPageDto {
  const _CatalogPageDto({required final  List<CatalogCardDto> items, this.nextCursor}): _items = items,super._();
  factory _CatalogPageDto.fromJson(Map<String, dynamic> json) => _$CatalogPageDtoFromJson(json);

 final  List<CatalogCardDto> _items;
@override List<CatalogCardDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  String? nextCursor;

/// Create a copy of CatalogPageDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogPageDtoCopyWith<_CatalogPageDto> get copyWith => __$CatalogPageDtoCopyWithImpl<_CatalogPageDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CatalogPageDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogPageDto&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),nextCursor);

@override
String toString() {
  return 'CatalogPageDto(items: $items, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$CatalogPageDtoCopyWith<$Res> implements $CatalogPageDtoCopyWith<$Res> {
  factory _$CatalogPageDtoCopyWith(_CatalogPageDto value, $Res Function(_CatalogPageDto) _then) = __$CatalogPageDtoCopyWithImpl;
@override @useResult
$Res call({
 List<CatalogCardDto> items, String? nextCursor
});




}
/// @nodoc
class __$CatalogPageDtoCopyWithImpl<$Res>
    implements _$CatalogPageDtoCopyWith<$Res> {
  __$CatalogPageDtoCopyWithImpl(this._self, this._then);

  final _CatalogPageDto _self;
  final $Res Function(_CatalogPageDto) _then;

/// Create a copy of CatalogPageDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? nextCursor = freezed,}) {
  return _then(_CatalogPageDto(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CatalogCardDto>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
