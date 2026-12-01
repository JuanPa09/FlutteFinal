// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog_entities.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CatalogCard {

 String get id; String get name; String get businessName; bool get takesOrders; bool get isFavorite; String? get description; String? get avatarVersion;
/// Create a copy of CatalogCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogCardCopyWith<CatalogCard> get copyWith => _$CatalogCardCopyWithImpl<CatalogCard>(this as CatalogCard, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogCard&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.takesOrders, takesOrders) || other.takesOrders == takesOrders)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.description, description) || other.description == description)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,businessName,takesOrders,isFavorite,description,avatarVersion);

@override
String toString() {
  return 'CatalogCard(id: $id, name: $name, businessName: $businessName, takesOrders: $takesOrders, isFavorite: $isFavorite, description: $description, avatarVersion: $avatarVersion)';
}


}

/// @nodoc
abstract mixin class $CatalogCardCopyWith<$Res>  {
  factory $CatalogCardCopyWith(CatalogCard value, $Res Function(CatalogCard) _then) = _$CatalogCardCopyWithImpl;
@useResult
$Res call({
 String id, String name, String businessName, bool takesOrders, bool isFavorite, String? description, String? avatarVersion
});




}
/// @nodoc
class _$CatalogCardCopyWithImpl<$Res>
    implements $CatalogCardCopyWith<$Res> {
  _$CatalogCardCopyWithImpl(this._self, this._then);

  final CatalogCard _self;
  final $Res Function(CatalogCard) _then;

/// Create a copy of CatalogCard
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


/// Adds pattern-matching-related methods to [CatalogCard].
extension CatalogCardPatterns on CatalogCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogCard value)  $default,){
final _that = this;
switch (_that) {
case _CatalogCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogCard value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogCard() when $default != null:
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
case _CatalogCard() when $default != null:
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
case _CatalogCard():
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
case _CatalogCard() when $default != null:
return $default(_that.id,_that.name,_that.businessName,_that.takesOrders,_that.isFavorite,_that.description,_that.avatarVersion);case _:
  return null;

}
}

}

/// @nodoc


class _CatalogCard implements CatalogCard {
  const _CatalogCard({required this.id, required this.name, required this.businessName, required this.takesOrders, required this.isFavorite, this.description, this.avatarVersion});
  

@override final  String id;
@override final  String name;
@override final  String businessName;
@override final  bool takesOrders;
@override final  bool isFavorite;
@override final  String? description;
@override final  String? avatarVersion;

/// Create a copy of CatalogCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogCardCopyWith<_CatalogCard> get copyWith => __$CatalogCardCopyWithImpl<_CatalogCard>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogCard&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.takesOrders, takesOrders) || other.takesOrders == takesOrders)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.description, description) || other.description == description)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,businessName,takesOrders,isFavorite,description,avatarVersion);

@override
String toString() {
  return 'CatalogCard(id: $id, name: $name, businessName: $businessName, takesOrders: $takesOrders, isFavorite: $isFavorite, description: $description, avatarVersion: $avatarVersion)';
}


}

/// @nodoc
abstract mixin class _$CatalogCardCopyWith<$Res> implements $CatalogCardCopyWith<$Res> {
  factory _$CatalogCardCopyWith(_CatalogCard value, $Res Function(_CatalogCard) _then) = __$CatalogCardCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String businessName, bool takesOrders, bool isFavorite, String? description, String? avatarVersion
});




}
/// @nodoc
class __$CatalogCardCopyWithImpl<$Res>
    implements _$CatalogCardCopyWith<$Res> {
  __$CatalogCardCopyWithImpl(this._self, this._then);

  final _CatalogCard _self;
  final $Res Function(_CatalogCard) _then;

/// Create a copy of CatalogCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? businessName = null,Object? takesOrders = null,Object? isFavorite = null,Object? description = freezed,Object? avatarVersion = freezed,}) {
  return _then(_CatalogCard(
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
mixin _$CatalogAgent {

 String get id; String get name; String get businessName; bool get takesOrders; bool get isFavorite;/// La efectiva: la del admin o la predeterminada.
 String get welcomeMessage; List<String> get suggestedQuestions; String? get description; String? get avatarVersion;
/// Create a copy of CatalogAgent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogAgentCopyWith<CatalogAgent> get copyWith => _$CatalogAgentCopyWithImpl<CatalogAgent>(this as CatalogAgent, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogAgent&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.takesOrders, takesOrders) || other.takesOrders == takesOrders)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.welcomeMessage, welcomeMessage) || other.welcomeMessage == welcomeMessage)&&const DeepCollectionEquality().equals(other.suggestedQuestions, suggestedQuestions)&&(identical(other.description, description) || other.description == description)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,businessName,takesOrders,isFavorite,welcomeMessage,const DeepCollectionEquality().hash(suggestedQuestions),description,avatarVersion);

@override
String toString() {
  return 'CatalogAgent(id: $id, name: $name, businessName: $businessName, takesOrders: $takesOrders, isFavorite: $isFavorite, welcomeMessage: $welcomeMessage, suggestedQuestions: $suggestedQuestions, description: $description, avatarVersion: $avatarVersion)';
}


}

/// @nodoc
abstract mixin class $CatalogAgentCopyWith<$Res>  {
  factory $CatalogAgentCopyWith(CatalogAgent value, $Res Function(CatalogAgent) _then) = _$CatalogAgentCopyWithImpl;
@useResult
$Res call({
 String id, String name, String businessName, bool takesOrders, bool isFavorite, String welcomeMessage, List<String> suggestedQuestions, String? description, String? avatarVersion
});




}
/// @nodoc
class _$CatalogAgentCopyWithImpl<$Res>
    implements $CatalogAgentCopyWith<$Res> {
  _$CatalogAgentCopyWithImpl(this._self, this._then);

  final CatalogAgent _self;
  final $Res Function(CatalogAgent) _then;

/// Create a copy of CatalogAgent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? businessName = null,Object? takesOrders = null,Object? isFavorite = null,Object? welcomeMessage = null,Object? suggestedQuestions = null,Object? description = freezed,Object? avatarVersion = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,takesOrders: null == takesOrders ? _self.takesOrders : takesOrders // ignore: cast_nullable_to_non_nullable
as bool,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,welcomeMessage: null == welcomeMessage ? _self.welcomeMessage : welcomeMessage // ignore: cast_nullable_to_non_nullable
as String,suggestedQuestions: null == suggestedQuestions ? _self.suggestedQuestions : suggestedQuestions // ignore: cast_nullable_to_non_nullable
as List<String>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogAgent].
extension CatalogAgentPatterns on CatalogAgent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogAgent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogAgent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogAgent value)  $default,){
final _that = this;
switch (_that) {
case _CatalogAgent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogAgent value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogAgent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String businessName,  bool takesOrders,  bool isFavorite,  String welcomeMessage,  List<String> suggestedQuestions,  String? description,  String? avatarVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogAgent() when $default != null:
return $default(_that.id,_that.name,_that.businessName,_that.takesOrders,_that.isFavorite,_that.welcomeMessage,_that.suggestedQuestions,_that.description,_that.avatarVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String businessName,  bool takesOrders,  bool isFavorite,  String welcomeMessage,  List<String> suggestedQuestions,  String? description,  String? avatarVersion)  $default,) {final _that = this;
switch (_that) {
case _CatalogAgent():
return $default(_that.id,_that.name,_that.businessName,_that.takesOrders,_that.isFavorite,_that.welcomeMessage,_that.suggestedQuestions,_that.description,_that.avatarVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String businessName,  bool takesOrders,  bool isFavorite,  String welcomeMessage,  List<String> suggestedQuestions,  String? description,  String? avatarVersion)?  $default,) {final _that = this;
switch (_that) {
case _CatalogAgent() when $default != null:
return $default(_that.id,_that.name,_that.businessName,_that.takesOrders,_that.isFavorite,_that.welcomeMessage,_that.suggestedQuestions,_that.description,_that.avatarVersion);case _:
  return null;

}
}

}

/// @nodoc


class _CatalogAgent implements CatalogAgent {
  const _CatalogAgent({required this.id, required this.name, required this.businessName, required this.takesOrders, required this.isFavorite, required this.welcomeMessage, final  List<String> suggestedQuestions = const [], this.description, this.avatarVersion}): _suggestedQuestions = suggestedQuestions;
  

@override final  String id;
@override final  String name;
@override final  String businessName;
@override final  bool takesOrders;
@override final  bool isFavorite;
/// La efectiva: la del admin o la predeterminada.
@override final  String welcomeMessage;
 final  List<String> _suggestedQuestions;
@override@JsonKey() List<String> get suggestedQuestions {
  if (_suggestedQuestions is EqualUnmodifiableListView) return _suggestedQuestions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_suggestedQuestions);
}

@override final  String? description;
@override final  String? avatarVersion;

/// Create a copy of CatalogAgent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogAgentCopyWith<_CatalogAgent> get copyWith => __$CatalogAgentCopyWithImpl<_CatalogAgent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogAgent&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.takesOrders, takesOrders) || other.takesOrders == takesOrders)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.welcomeMessage, welcomeMessage) || other.welcomeMessage == welcomeMessage)&&const DeepCollectionEquality().equals(other._suggestedQuestions, _suggestedQuestions)&&(identical(other.description, description) || other.description == description)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,businessName,takesOrders,isFavorite,welcomeMessage,const DeepCollectionEquality().hash(_suggestedQuestions),description,avatarVersion);

@override
String toString() {
  return 'CatalogAgent(id: $id, name: $name, businessName: $businessName, takesOrders: $takesOrders, isFavorite: $isFavorite, welcomeMessage: $welcomeMessage, suggestedQuestions: $suggestedQuestions, description: $description, avatarVersion: $avatarVersion)';
}


}

/// @nodoc
abstract mixin class _$CatalogAgentCopyWith<$Res> implements $CatalogAgentCopyWith<$Res> {
  factory _$CatalogAgentCopyWith(_CatalogAgent value, $Res Function(_CatalogAgent) _then) = __$CatalogAgentCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String businessName, bool takesOrders, bool isFavorite, String welcomeMessage, List<String> suggestedQuestions, String? description, String? avatarVersion
});




}
/// @nodoc
class __$CatalogAgentCopyWithImpl<$Res>
    implements _$CatalogAgentCopyWith<$Res> {
  __$CatalogAgentCopyWithImpl(this._self, this._then);

  final _CatalogAgent _self;
  final $Res Function(_CatalogAgent) _then;

/// Create a copy of CatalogAgent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? businessName = null,Object? takesOrders = null,Object? isFavorite = null,Object? welcomeMessage = null,Object? suggestedQuestions = null,Object? description = freezed,Object? avatarVersion = freezed,}) {
  return _then(_CatalogAgent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,takesOrders: null == takesOrders ? _self.takesOrders : takesOrders // ignore: cast_nullable_to_non_nullable
as bool,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,welcomeMessage: null == welcomeMessage ? _self.welcomeMessage : welcomeMessage // ignore: cast_nullable_to_non_nullable
as String,suggestedQuestions: null == suggestedQuestions ? _self._suggestedQuestions : suggestedQuestions // ignore: cast_nullable_to_non_nullable
as List<String>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$FavoriteItem {

 String get id; String get name; String get businessName; bool get available; bool get takesOrders; String? get description; String? get avatarVersion;
/// Create a copy of FavoriteItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoriteItemCopyWith<FavoriteItem> get copyWith => _$FavoriteItemCopyWithImpl<FavoriteItem>(this as FavoriteItem, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoriteItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.available, available) || other.available == available)&&(identical(other.takesOrders, takesOrders) || other.takesOrders == takesOrders)&&(identical(other.description, description) || other.description == description)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,businessName,available,takesOrders,description,avatarVersion);

@override
String toString() {
  return 'FavoriteItem(id: $id, name: $name, businessName: $businessName, available: $available, takesOrders: $takesOrders, description: $description, avatarVersion: $avatarVersion)';
}


}

/// @nodoc
abstract mixin class $FavoriteItemCopyWith<$Res>  {
  factory $FavoriteItemCopyWith(FavoriteItem value, $Res Function(FavoriteItem) _then) = _$FavoriteItemCopyWithImpl;
@useResult
$Res call({
 String id, String name, String businessName, bool available, bool takesOrders, String? description, String? avatarVersion
});




}
/// @nodoc
class _$FavoriteItemCopyWithImpl<$Res>
    implements $FavoriteItemCopyWith<$Res> {
  _$FavoriteItemCopyWithImpl(this._self, this._then);

  final FavoriteItem _self;
  final $Res Function(FavoriteItem) _then;

/// Create a copy of FavoriteItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? businessName = null,Object? available = null,Object? takesOrders = null,Object? description = freezed,Object? avatarVersion = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,takesOrders: null == takesOrders ? _self.takesOrders : takesOrders // ignore: cast_nullable_to_non_nullable
as bool,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FavoriteItem].
extension FavoriteItemPatterns on FavoriteItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FavoriteItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FavoriteItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FavoriteItem value)  $default,){
final _that = this;
switch (_that) {
case _FavoriteItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FavoriteItem value)?  $default,){
final _that = this;
switch (_that) {
case _FavoriteItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String businessName,  bool available,  bool takesOrders,  String? description,  String? avatarVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FavoriteItem() when $default != null:
return $default(_that.id,_that.name,_that.businessName,_that.available,_that.takesOrders,_that.description,_that.avatarVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String businessName,  bool available,  bool takesOrders,  String? description,  String? avatarVersion)  $default,) {final _that = this;
switch (_that) {
case _FavoriteItem():
return $default(_that.id,_that.name,_that.businessName,_that.available,_that.takesOrders,_that.description,_that.avatarVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String businessName,  bool available,  bool takesOrders,  String? description,  String? avatarVersion)?  $default,) {final _that = this;
switch (_that) {
case _FavoriteItem() when $default != null:
return $default(_that.id,_that.name,_that.businessName,_that.available,_that.takesOrders,_that.description,_that.avatarVersion);case _:
  return null;

}
}

}

/// @nodoc


class _FavoriteItem implements FavoriteItem {
  const _FavoriteItem({required this.id, required this.name, required this.businessName, required this.available, this.takesOrders = false, this.description, this.avatarVersion});
  

@override final  String id;
@override final  String name;
@override final  String businessName;
@override final  bool available;
@override@JsonKey() final  bool takesOrders;
@override final  String? description;
@override final  String? avatarVersion;

/// Create a copy of FavoriteItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoriteItemCopyWith<_FavoriteItem> get copyWith => __$FavoriteItemCopyWithImpl<_FavoriteItem>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoriteItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.available, available) || other.available == available)&&(identical(other.takesOrders, takesOrders) || other.takesOrders == takesOrders)&&(identical(other.description, description) || other.description == description)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,businessName,available,takesOrders,description,avatarVersion);

@override
String toString() {
  return 'FavoriteItem(id: $id, name: $name, businessName: $businessName, available: $available, takesOrders: $takesOrders, description: $description, avatarVersion: $avatarVersion)';
}


}

/// @nodoc
abstract mixin class _$FavoriteItemCopyWith<$Res> implements $FavoriteItemCopyWith<$Res> {
  factory _$FavoriteItemCopyWith(_FavoriteItem value, $Res Function(_FavoriteItem) _then) = __$FavoriteItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String businessName, bool available, bool takesOrders, String? description, String? avatarVersion
});




}
/// @nodoc
class __$FavoriteItemCopyWithImpl<$Res>
    implements _$FavoriteItemCopyWith<$Res> {
  __$FavoriteItemCopyWithImpl(this._self, this._then);

  final _FavoriteItem _self;
  final $Res Function(_FavoriteItem) _then;

/// Create a copy of FavoriteItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? businessName = null,Object? available = null,Object? takesOrders = null,Object? description = freezed,Object? avatarVersion = freezed,}) {
  return _then(_FavoriteItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,takesOrders: null == takesOrders ? _self.takesOrders : takesOrders // ignore: cast_nullable_to_non_nullable
as bool,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$CatalogPage {

 List<CatalogCard> get items; String? get nextCursor;
/// Create a copy of CatalogPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogPageCopyWith<CatalogPage> get copyWith => _$CatalogPageCopyWithImpl<CatalogPage>(this as CatalogPage, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogPage&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),nextCursor);

@override
String toString() {
  return 'CatalogPage(items: $items, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class $CatalogPageCopyWith<$Res>  {
  factory $CatalogPageCopyWith(CatalogPage value, $Res Function(CatalogPage) _then) = _$CatalogPageCopyWithImpl;
@useResult
$Res call({
 List<CatalogCard> items, String? nextCursor
});




}
/// @nodoc
class _$CatalogPageCopyWithImpl<$Res>
    implements $CatalogPageCopyWith<$Res> {
  _$CatalogPageCopyWithImpl(this._self, this._then);

  final CatalogPage _self;
  final $Res Function(CatalogPage) _then;

/// Create a copy of CatalogPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? nextCursor = freezed,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<CatalogCard>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogPage].
extension CatalogPagePatterns on CatalogPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogPage value)  $default,){
final _that = this;
switch (_that) {
case _CatalogPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogPage value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CatalogCard> items,  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogPage() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CatalogCard> items,  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _CatalogPage():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CatalogCard> items,  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _CatalogPage() when $default != null:
return $default(_that.items,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc


class _CatalogPage implements CatalogPage {
  const _CatalogPage({required final  List<CatalogCard> items, this.nextCursor}): _items = items;
  

 final  List<CatalogCard> _items;
@override List<CatalogCard> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  String? nextCursor;

/// Create a copy of CatalogPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogPageCopyWith<_CatalogPage> get copyWith => __$CatalogPageCopyWithImpl<_CatalogPage>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogPage&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),nextCursor);

@override
String toString() {
  return 'CatalogPage(items: $items, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$CatalogPageCopyWith<$Res> implements $CatalogPageCopyWith<$Res> {
  factory _$CatalogPageCopyWith(_CatalogPage value, $Res Function(_CatalogPage) _then) = __$CatalogPageCopyWithImpl;
@override @useResult
$Res call({
 List<CatalogCard> items, String? nextCursor
});




}
/// @nodoc
class __$CatalogPageCopyWithImpl<$Res>
    implements _$CatalogPageCopyWith<$Res> {
  __$CatalogPageCopyWithImpl(this._self, this._then);

  final _CatalogPage _self;
  final $Res Function(_CatalogPage) _then;

/// Create a copy of CatalogPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? nextCursor = freezed,}) {
  return _then(_CatalogPage(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CatalogCard>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$CatalogQuery {

/// Ya normalizada; null = sin búsqueda.
 String? get text; bool get takesOrders;
/// Create a copy of CatalogQuery
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogQueryCopyWith<CatalogQuery> get copyWith => _$CatalogQueryCopyWithImpl<CatalogQuery>(this as CatalogQuery, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogQuery&&(identical(other.text, text) || other.text == text)&&(identical(other.takesOrders, takesOrders) || other.takesOrders == takesOrders));
}


@override
int get hashCode => Object.hash(runtimeType,text,takesOrders);

@override
String toString() {
  return 'CatalogQuery(text: $text, takesOrders: $takesOrders)';
}


}

/// @nodoc
abstract mixin class $CatalogQueryCopyWith<$Res>  {
  factory $CatalogQueryCopyWith(CatalogQuery value, $Res Function(CatalogQuery) _then) = _$CatalogQueryCopyWithImpl;
@useResult
$Res call({
 String? text, bool takesOrders
});




}
/// @nodoc
class _$CatalogQueryCopyWithImpl<$Res>
    implements $CatalogQueryCopyWith<$Res> {
  _$CatalogQueryCopyWithImpl(this._self, this._then);

  final CatalogQuery _self;
  final $Res Function(CatalogQuery) _then;

/// Create a copy of CatalogQuery
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = freezed,Object? takesOrders = null,}) {
  return _then(_self.copyWith(
text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,takesOrders: null == takesOrders ? _self.takesOrders : takesOrders // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogQuery].
extension CatalogQueryPatterns on CatalogQuery {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogQuery value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogQuery() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogQuery value)  $default,){
final _that = this;
switch (_that) {
case _CatalogQuery():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogQuery value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogQuery() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? text,  bool takesOrders)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogQuery() when $default != null:
return $default(_that.text,_that.takesOrders);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? text,  bool takesOrders)  $default,) {final _that = this;
switch (_that) {
case _CatalogQuery():
return $default(_that.text,_that.takesOrders);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? text,  bool takesOrders)?  $default,) {final _that = this;
switch (_that) {
case _CatalogQuery() when $default != null:
return $default(_that.text,_that.takesOrders);case _:
  return null;

}
}

}

/// @nodoc


class _CatalogQuery extends CatalogQuery {
  const _CatalogQuery({this.text, this.takesOrders = false}): super._();
  

/// Ya normalizada; null = sin búsqueda.
@override final  String? text;
@override@JsonKey() final  bool takesOrders;

/// Create a copy of CatalogQuery
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogQueryCopyWith<_CatalogQuery> get copyWith => __$CatalogQueryCopyWithImpl<_CatalogQuery>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogQuery&&(identical(other.text, text) || other.text == text)&&(identical(other.takesOrders, takesOrders) || other.takesOrders == takesOrders));
}


@override
int get hashCode => Object.hash(runtimeType,text,takesOrders);

@override
String toString() {
  return 'CatalogQuery(text: $text, takesOrders: $takesOrders)';
}


}

/// @nodoc
abstract mixin class _$CatalogQueryCopyWith<$Res> implements $CatalogQueryCopyWith<$Res> {
  factory _$CatalogQueryCopyWith(_CatalogQuery value, $Res Function(_CatalogQuery) _then) = __$CatalogQueryCopyWithImpl;
@override @useResult
$Res call({
 String? text, bool takesOrders
});




}
/// @nodoc
class __$CatalogQueryCopyWithImpl<$Res>
    implements _$CatalogQueryCopyWith<$Res> {
  __$CatalogQueryCopyWithImpl(this._self, this._then);

  final _CatalogQuery _self;
  final $Res Function(_CatalogQuery) _then;

/// Create a copy of CatalogQuery
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = freezed,Object? takesOrders = null,}) {
  return _then(_CatalogQuery(
text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,takesOrders: null == takesOrders ? _self.takesOrders : takesOrders // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
