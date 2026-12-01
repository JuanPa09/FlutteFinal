// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agent_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SourceDto {

 String get id; String get type; String get status; DateTime get createdAt; String? get fileName; int? get sizeBytes; String? get url;
/// Create a copy of SourceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SourceDtoCopyWith<SourceDto> get copyWith => _$SourceDtoCopyWithImpl<SourceDto>(this as SourceDto, _$identity);

  /// Serializes this SourceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SourceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.url, url) || other.url == url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,type,status,createdAt,fileName,sizeBytes,url);

@override
String toString() {
  return 'SourceDto(id: $id, type: $type, status: $status, createdAt: $createdAt, fileName: $fileName, sizeBytes: $sizeBytes, url: $url)';
}


}

/// @nodoc
abstract mixin class $SourceDtoCopyWith<$Res>  {
  factory $SourceDtoCopyWith(SourceDto value, $Res Function(SourceDto) _then) = _$SourceDtoCopyWithImpl;
@useResult
$Res call({
 String id, String type, String status, DateTime createdAt, String? fileName, int? sizeBytes, String? url
});




}
/// @nodoc
class _$SourceDtoCopyWithImpl<$Res>
    implements $SourceDtoCopyWith<$Res> {
  _$SourceDtoCopyWithImpl(this._self, this._then);

  final SourceDto _self;
  final $Res Function(SourceDto) _then;

/// Create a copy of SourceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? status = null,Object? createdAt = null,Object? fileName = freezed,Object? sizeBytes = freezed,Object? url = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,fileName: freezed == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String?,sizeBytes: freezed == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SourceDto].
extension SourceDtoPatterns on SourceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SourceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SourceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SourceDto value)  $default,){
final _that = this;
switch (_that) {
case _SourceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SourceDto value)?  $default,){
final _that = this;
switch (_that) {
case _SourceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String type,  String status,  DateTime createdAt,  String? fileName,  int? sizeBytes,  String? url)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SourceDto() when $default != null:
return $default(_that.id,_that.type,_that.status,_that.createdAt,_that.fileName,_that.sizeBytes,_that.url);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String type,  String status,  DateTime createdAt,  String? fileName,  int? sizeBytes,  String? url)  $default,) {final _that = this;
switch (_that) {
case _SourceDto():
return $default(_that.id,_that.type,_that.status,_that.createdAt,_that.fileName,_that.sizeBytes,_that.url);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String type,  String status,  DateTime createdAt,  String? fileName,  int? sizeBytes,  String? url)?  $default,) {final _that = this;
switch (_that) {
case _SourceDto() when $default != null:
return $default(_that.id,_that.type,_that.status,_that.createdAt,_that.fileName,_that.sizeBytes,_that.url);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SourceDto extends SourceDto {
  const _SourceDto({required this.id, required this.type, required this.status, required this.createdAt, this.fileName, this.sizeBytes, this.url}): super._();
  factory _SourceDto.fromJson(Map<String, dynamic> json) => _$SourceDtoFromJson(json);

@override final  String id;
@override final  String type;
@override final  String status;
@override final  DateTime createdAt;
@override final  String? fileName;
@override final  int? sizeBytes;
@override final  String? url;

/// Create a copy of SourceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SourceDtoCopyWith<_SourceDto> get copyWith => __$SourceDtoCopyWithImpl<_SourceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SourceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SourceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.url, url) || other.url == url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,type,status,createdAt,fileName,sizeBytes,url);

@override
String toString() {
  return 'SourceDto(id: $id, type: $type, status: $status, createdAt: $createdAt, fileName: $fileName, sizeBytes: $sizeBytes, url: $url)';
}


}

/// @nodoc
abstract mixin class _$SourceDtoCopyWith<$Res> implements $SourceDtoCopyWith<$Res> {
  factory _$SourceDtoCopyWith(_SourceDto value, $Res Function(_SourceDto) _then) = __$SourceDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String type, String status, DateTime createdAt, String? fileName, int? sizeBytes, String? url
});




}
/// @nodoc
class __$SourceDtoCopyWithImpl<$Res>
    implements _$SourceDtoCopyWith<$Res> {
  __$SourceDtoCopyWithImpl(this._self, this._then);

  final _SourceDto _self;
  final $Res Function(_SourceDto) _then;

/// Create a copy of SourceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? status = null,Object? createdAt = null,Object? fileName = freezed,Object? sizeBytes = freezed,Object? url = freezed,}) {
  return _then(_SourceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,fileName: freezed == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String?,sizeBytes: freezed == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AgentSummaryDto {

 String get id; String get name; String get status; int get sourceCount; DateTime get updatedAt; String? get description;
/// Create a copy of AgentSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentSummaryDtoCopyWith<AgentSummaryDto> get copyWith => _$AgentSummaryDtoCopyWithImpl<AgentSummaryDto>(this as AgentSummaryDto, _$identity);

  /// Serializes this AgentSummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentSummaryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.sourceCount, sourceCount) || other.sourceCount == sourceCount)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,status,sourceCount,updatedAt,description);

@override
String toString() {
  return 'AgentSummaryDto(id: $id, name: $name, status: $status, sourceCount: $sourceCount, updatedAt: $updatedAt, description: $description)';
}


}

/// @nodoc
abstract mixin class $AgentSummaryDtoCopyWith<$Res>  {
  factory $AgentSummaryDtoCopyWith(AgentSummaryDto value, $Res Function(AgentSummaryDto) _then) = _$AgentSummaryDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String status, int sourceCount, DateTime updatedAt, String? description
});




}
/// @nodoc
class _$AgentSummaryDtoCopyWithImpl<$Res>
    implements $AgentSummaryDtoCopyWith<$Res> {
  _$AgentSummaryDtoCopyWithImpl(this._self, this._then);

  final AgentSummaryDto _self;
  final $Res Function(AgentSummaryDto) _then;

/// Create a copy of AgentSummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = null,Object? sourceCount = null,Object? updatedAt = null,Object? description = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,sourceCount: null == sourceCount ? _self.sourceCount : sourceCount // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AgentSummaryDto].
extension AgentSummaryDtoPatterns on AgentSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgentSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgentSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgentSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _AgentSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgentSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _AgentSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String status,  int sourceCount,  DateTime updatedAt,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentSummaryDto() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.sourceCount,_that.updatedAt,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String status,  int sourceCount,  DateTime updatedAt,  String? description)  $default,) {final _that = this;
switch (_that) {
case _AgentSummaryDto():
return $default(_that.id,_that.name,_that.status,_that.sourceCount,_that.updatedAt,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String status,  int sourceCount,  DateTime updatedAt,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _AgentSummaryDto() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.sourceCount,_that.updatedAt,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AgentSummaryDto extends AgentSummaryDto {
  const _AgentSummaryDto({required this.id, required this.name, required this.status, required this.sourceCount, required this.updatedAt, this.description}): super._();
  factory _AgentSummaryDto.fromJson(Map<String, dynamic> json) => _$AgentSummaryDtoFromJson(json);

@override final  String id;
@override final  String name;
@override final  String status;
@override final  int sourceCount;
@override final  DateTime updatedAt;
@override final  String? description;

/// Create a copy of AgentSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentSummaryDtoCopyWith<_AgentSummaryDto> get copyWith => __$AgentSummaryDtoCopyWithImpl<_AgentSummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentSummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentSummaryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.sourceCount, sourceCount) || other.sourceCount == sourceCount)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,status,sourceCount,updatedAt,description);

@override
String toString() {
  return 'AgentSummaryDto(id: $id, name: $name, status: $status, sourceCount: $sourceCount, updatedAt: $updatedAt, description: $description)';
}


}

/// @nodoc
abstract mixin class _$AgentSummaryDtoCopyWith<$Res> implements $AgentSummaryDtoCopyWith<$Res> {
  factory _$AgentSummaryDtoCopyWith(_AgentSummaryDto value, $Res Function(_AgentSummaryDto) _then) = __$AgentSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String status, int sourceCount, DateTime updatedAt, String? description
});




}
/// @nodoc
class __$AgentSummaryDtoCopyWithImpl<$Res>
    implements _$AgentSummaryDtoCopyWith<$Res> {
  __$AgentSummaryDtoCopyWithImpl(this._self, this._then);

  final _AgentSummaryDto _self;
  final $Res Function(_AgentSummaryDto) _then;

/// Create a copy of AgentSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = null,Object? sourceCount = null,Object? updatedAt = null,Object? description = freezed,}) {
  return _then(_AgentSummaryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,sourceCount: null == sourceCount ? _self.sourceCount : sourceCount // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AgentDetailDto {

 String get id; String get name; String get status; DateTime get createdAt; DateTime get updatedAt; List<SourceDto> get sources; String? get description;
/// Create a copy of AgentDetailDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentDetailDtoCopyWith<AgentDetailDto> get copyWith => _$AgentDetailDtoCopyWithImpl<AgentDetailDto>(this as AgentDetailDto, _$identity);

  /// Serializes this AgentDetailDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentDetailDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.sources, sources)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,status,createdAt,updatedAt,const DeepCollectionEquality().hash(sources),description);

@override
String toString() {
  return 'AgentDetailDto(id: $id, name: $name, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, sources: $sources, description: $description)';
}


}

/// @nodoc
abstract mixin class $AgentDetailDtoCopyWith<$Res>  {
  factory $AgentDetailDtoCopyWith(AgentDetailDto value, $Res Function(AgentDetailDto) _then) = _$AgentDetailDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String status, DateTime createdAt, DateTime updatedAt, List<SourceDto> sources, String? description
});




}
/// @nodoc
class _$AgentDetailDtoCopyWithImpl<$Res>
    implements $AgentDetailDtoCopyWith<$Res> {
  _$AgentDetailDtoCopyWithImpl(this._self, this._then);

  final AgentDetailDto _self;
  final $Res Function(AgentDetailDto) _then;

/// Create a copy of AgentDetailDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? sources = null,Object? description = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as List<SourceDto>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AgentDetailDto].
extension AgentDetailDtoPatterns on AgentDetailDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgentDetailDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgentDetailDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgentDetailDto value)  $default,){
final _that = this;
switch (_that) {
case _AgentDetailDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgentDetailDto value)?  $default,){
final _that = this;
switch (_that) {
case _AgentDetailDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String status,  DateTime createdAt,  DateTime updatedAt,  List<SourceDto> sources,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentDetailDto() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.createdAt,_that.updatedAt,_that.sources,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String status,  DateTime createdAt,  DateTime updatedAt,  List<SourceDto> sources,  String? description)  $default,) {final _that = this;
switch (_that) {
case _AgentDetailDto():
return $default(_that.id,_that.name,_that.status,_that.createdAt,_that.updatedAt,_that.sources,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String status,  DateTime createdAt,  DateTime updatedAt,  List<SourceDto> sources,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _AgentDetailDto() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.createdAt,_that.updatedAt,_that.sources,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AgentDetailDto extends AgentDetailDto {
  const _AgentDetailDto({required this.id, required this.name, required this.status, required this.createdAt, required this.updatedAt, required final  List<SourceDto> sources, this.description}): _sources = sources,super._();
  factory _AgentDetailDto.fromJson(Map<String, dynamic> json) => _$AgentDetailDtoFromJson(json);

@override final  String id;
@override final  String name;
@override final  String status;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
 final  List<SourceDto> _sources;
@override List<SourceDto> get sources {
  if (_sources is EqualUnmodifiableListView) return _sources;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sources);
}

@override final  String? description;

/// Create a copy of AgentDetailDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentDetailDtoCopyWith<_AgentDetailDto> get copyWith => __$AgentDetailDtoCopyWithImpl<_AgentDetailDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentDetailDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentDetailDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other._sources, _sources)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,status,createdAt,updatedAt,const DeepCollectionEquality().hash(_sources),description);

@override
String toString() {
  return 'AgentDetailDto(id: $id, name: $name, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, sources: $sources, description: $description)';
}


}

/// @nodoc
abstract mixin class _$AgentDetailDtoCopyWith<$Res> implements $AgentDetailDtoCopyWith<$Res> {
  factory _$AgentDetailDtoCopyWith(_AgentDetailDto value, $Res Function(_AgentDetailDto) _then) = __$AgentDetailDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String status, DateTime createdAt, DateTime updatedAt, List<SourceDto> sources, String? description
});




}
/// @nodoc
class __$AgentDetailDtoCopyWithImpl<$Res>
    implements _$AgentDetailDtoCopyWith<$Res> {
  __$AgentDetailDtoCopyWithImpl(this._self, this._then);

  final _AgentDetailDto _self;
  final $Res Function(_AgentDetailDto) _then;

/// Create a copy of AgentDetailDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? sources = null,Object? description = freezed,}) {
  return _then(_AgentDetailDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,sources: null == sources ? _self._sources : sources // ignore: cast_nullable_to_non_nullable
as List<SourceDto>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
