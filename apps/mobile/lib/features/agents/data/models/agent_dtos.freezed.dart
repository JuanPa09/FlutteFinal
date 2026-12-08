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

 String get id; String get type; String get status; DateTime get createdAt; String? get fileName; int? get sizeBytes; String? get url; String? get failureCode;
/// Create a copy of SourceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SourceDtoCopyWith<SourceDto> get copyWith => _$SourceDtoCopyWithImpl<SourceDto>(this as SourceDto, _$identity);

  /// Serializes this SourceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SourceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.url, url) || other.url == url)&&(identical(other.failureCode, failureCode) || other.failureCode == failureCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,type,status,createdAt,fileName,sizeBytes,url,failureCode);

@override
String toString() {
  return 'SourceDto(id: $id, type: $type, status: $status, createdAt: $createdAt, fileName: $fileName, sizeBytes: $sizeBytes, url: $url, failureCode: $failureCode)';
}


}

/// @nodoc
abstract mixin class $SourceDtoCopyWith<$Res>  {
  factory $SourceDtoCopyWith(SourceDto value, $Res Function(SourceDto) _then) = _$SourceDtoCopyWithImpl;
@useResult
$Res call({
 String id, String type, String status, DateTime createdAt, String? fileName, int? sizeBytes, String? url, String? failureCode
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? status = null,Object? createdAt = null,Object? fileName = freezed,Object? sizeBytes = freezed,Object? url = freezed,Object? failureCode = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,fileName: freezed == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String?,sizeBytes: freezed == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,failureCode: freezed == failureCode ? _self.failureCode : failureCode // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String type,  String status,  DateTime createdAt,  String? fileName,  int? sizeBytes,  String? url,  String? failureCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SourceDto() when $default != null:
return $default(_that.id,_that.type,_that.status,_that.createdAt,_that.fileName,_that.sizeBytes,_that.url,_that.failureCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String type,  String status,  DateTime createdAt,  String? fileName,  int? sizeBytes,  String? url,  String? failureCode)  $default,) {final _that = this;
switch (_that) {
case _SourceDto():
return $default(_that.id,_that.type,_that.status,_that.createdAt,_that.fileName,_that.sizeBytes,_that.url,_that.failureCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String type,  String status,  DateTime createdAt,  String? fileName,  int? sizeBytes,  String? url,  String? failureCode)?  $default,) {final _that = this;
switch (_that) {
case _SourceDto() when $default != null:
return $default(_that.id,_that.type,_that.status,_that.createdAt,_that.fileName,_that.sizeBytes,_that.url,_that.failureCode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SourceDto extends SourceDto {
  const _SourceDto({required this.id, required this.type, required this.status, required this.createdAt, this.fileName, this.sizeBytes, this.url, this.failureCode}): super._();
  factory _SourceDto.fromJson(Map<String, dynamic> json) => _$SourceDtoFromJson(json);

@override final  String id;
@override final  String type;
@override final  String status;
@override final  DateTime createdAt;
@override final  String? fileName;
@override final  int? sizeBytes;
@override final  String? url;
@override final  String? failureCode;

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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SourceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.url, url) || other.url == url)&&(identical(other.failureCode, failureCode) || other.failureCode == failureCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,type,status,createdAt,fileName,sizeBytes,url,failureCode);

@override
String toString() {
  return 'SourceDto(id: $id, type: $type, status: $status, createdAt: $createdAt, fileName: $fileName, sizeBytes: $sizeBytes, url: $url, failureCode: $failureCode)';
}


}

/// @nodoc
abstract mixin class _$SourceDtoCopyWith<$Res> implements $SourceDtoCopyWith<$Res> {
  factory _$SourceDtoCopyWith(_SourceDto value, $Res Function(_SourceDto) _then) = __$SourceDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String type, String status, DateTime createdAt, String? fileName, int? sizeBytes, String? url, String? failureCode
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? status = null,Object? createdAt = null,Object? fileName = freezed,Object? sizeBytes = freezed,Object? url = freezed,Object? failureCode = freezed,}) {
  return _then(_SourceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,fileName: freezed == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String?,sizeBytes: freezed == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,failureCode: freezed == failureCode ? _self.failureCode : failureCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AgentSummaryDto {

 String get id; String get name; String get status; int get sourceCount; DateTime get updatedAt; String? get description; String? get effectiveType; bool get processing; String? get avatarVersion; List<String> get attention;
/// Create a copy of AgentSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentSummaryDtoCopyWith<AgentSummaryDto> get copyWith => _$AgentSummaryDtoCopyWithImpl<AgentSummaryDto>(this as AgentSummaryDto, _$identity);

  /// Serializes this AgentSummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentSummaryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.sourceCount, sourceCount) || other.sourceCount == sourceCount)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.description, description) || other.description == description)&&(identical(other.effectiveType, effectiveType) || other.effectiveType == effectiveType)&&(identical(other.processing, processing) || other.processing == processing)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion)&&const DeepCollectionEquality().equals(other.attention, attention));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,status,sourceCount,updatedAt,description,effectiveType,processing,avatarVersion,const DeepCollectionEquality().hash(attention));

@override
String toString() {
  return 'AgentSummaryDto(id: $id, name: $name, status: $status, sourceCount: $sourceCount, updatedAt: $updatedAt, description: $description, effectiveType: $effectiveType, processing: $processing, avatarVersion: $avatarVersion, attention: $attention)';
}


}

/// @nodoc
abstract mixin class $AgentSummaryDtoCopyWith<$Res>  {
  factory $AgentSummaryDtoCopyWith(AgentSummaryDto value, $Res Function(AgentSummaryDto) _then) = _$AgentSummaryDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String status, int sourceCount, DateTime updatedAt, String? description, String? effectiveType, bool processing, String? avatarVersion, List<String> attention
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = null,Object? sourceCount = null,Object? updatedAt = null,Object? description = freezed,Object? effectiveType = freezed,Object? processing = null,Object? avatarVersion = freezed,Object? attention = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,sourceCount: null == sourceCount ? _self.sourceCount : sourceCount // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,effectiveType: freezed == effectiveType ? _self.effectiveType : effectiveType // ignore: cast_nullable_to_non_nullable
as String?,processing: null == processing ? _self.processing : processing // ignore: cast_nullable_to_non_nullable
as bool,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,attention: null == attention ? _self.attention : attention // ignore: cast_nullable_to_non_nullable
as List<String>,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String status,  int sourceCount,  DateTime updatedAt,  String? description,  String? effectiveType,  bool processing,  String? avatarVersion,  List<String> attention)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentSummaryDto() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.sourceCount,_that.updatedAt,_that.description,_that.effectiveType,_that.processing,_that.avatarVersion,_that.attention);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String status,  int sourceCount,  DateTime updatedAt,  String? description,  String? effectiveType,  bool processing,  String? avatarVersion,  List<String> attention)  $default,) {final _that = this;
switch (_that) {
case _AgentSummaryDto():
return $default(_that.id,_that.name,_that.status,_that.sourceCount,_that.updatedAt,_that.description,_that.effectiveType,_that.processing,_that.avatarVersion,_that.attention);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String status,  int sourceCount,  DateTime updatedAt,  String? description,  String? effectiveType,  bool processing,  String? avatarVersion,  List<String> attention)?  $default,) {final _that = this;
switch (_that) {
case _AgentSummaryDto() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.sourceCount,_that.updatedAt,_that.description,_that.effectiveType,_that.processing,_that.avatarVersion,_that.attention);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AgentSummaryDto extends AgentSummaryDto {
  const _AgentSummaryDto({required this.id, required this.name, required this.status, required this.sourceCount, required this.updatedAt, this.description, this.effectiveType, this.processing = false, this.avatarVersion, final  List<String> attention = const []}): _attention = attention,super._();
  factory _AgentSummaryDto.fromJson(Map<String, dynamic> json) => _$AgentSummaryDtoFromJson(json);

@override final  String id;
@override final  String name;
@override final  String status;
@override final  int sourceCount;
@override final  DateTime updatedAt;
@override final  String? description;
@override final  String? effectiveType;
@override@JsonKey() final  bool processing;
@override final  String? avatarVersion;
 final  List<String> _attention;
@override@JsonKey() List<String> get attention {
  if (_attention is EqualUnmodifiableListView) return _attention;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attention);
}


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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentSummaryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.sourceCount, sourceCount) || other.sourceCount == sourceCount)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.description, description) || other.description == description)&&(identical(other.effectiveType, effectiveType) || other.effectiveType == effectiveType)&&(identical(other.processing, processing) || other.processing == processing)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion)&&const DeepCollectionEquality().equals(other._attention, _attention));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,status,sourceCount,updatedAt,description,effectiveType,processing,avatarVersion,const DeepCollectionEquality().hash(_attention));

@override
String toString() {
  return 'AgentSummaryDto(id: $id, name: $name, status: $status, sourceCount: $sourceCount, updatedAt: $updatedAt, description: $description, effectiveType: $effectiveType, processing: $processing, avatarVersion: $avatarVersion, attention: $attention)';
}


}

/// @nodoc
abstract mixin class _$AgentSummaryDtoCopyWith<$Res> implements $AgentSummaryDtoCopyWith<$Res> {
  factory _$AgentSummaryDtoCopyWith(_AgentSummaryDto value, $Res Function(_AgentSummaryDto) _then) = __$AgentSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String status, int sourceCount, DateTime updatedAt, String? description, String? effectiveType, bool processing, String? avatarVersion, List<String> attention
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = null,Object? sourceCount = null,Object? updatedAt = null,Object? description = freezed,Object? effectiveType = freezed,Object? processing = null,Object? avatarVersion = freezed,Object? attention = null,}) {
  return _then(_AgentSummaryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,sourceCount: null == sourceCount ? _self.sourceCount : sourceCount // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,effectiveType: freezed == effectiveType ? _self.effectiveType : effectiveType // ignore: cast_nullable_to_non_nullable
as String?,processing: null == processing ? _self.processing : processing // ignore: cast_nullable_to_non_nullable
as bool,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,attention: null == attention ? _self._attention : attention // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$AgentDetailDto {

 String get id; String get name; String get status; DateTime get createdAt; DateTime get updatedAt; List<SourceDto> get sources; String? get description; String? get effectiveType; bool get processing; AnalysisDto? get analysis; String? get avatarVersion; List<String> get attention; AgentConfigDto? get config; PublicationDto? get publication;
/// Create a copy of AgentDetailDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentDetailDtoCopyWith<AgentDetailDto> get copyWith => _$AgentDetailDtoCopyWithImpl<AgentDetailDto>(this as AgentDetailDto, _$identity);

  /// Serializes this AgentDetailDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentDetailDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.sources, sources)&&(identical(other.description, description) || other.description == description)&&(identical(other.effectiveType, effectiveType) || other.effectiveType == effectiveType)&&(identical(other.processing, processing) || other.processing == processing)&&(identical(other.analysis, analysis) || other.analysis == analysis)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion)&&const DeepCollectionEquality().equals(other.attention, attention)&&(identical(other.config, config) || other.config == config)&&(identical(other.publication, publication) || other.publication == publication));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,status,createdAt,updatedAt,const DeepCollectionEquality().hash(sources),description,effectiveType,processing,analysis,avatarVersion,const DeepCollectionEquality().hash(attention),config,publication);

@override
String toString() {
  return 'AgentDetailDto(id: $id, name: $name, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, sources: $sources, description: $description, effectiveType: $effectiveType, processing: $processing, analysis: $analysis, avatarVersion: $avatarVersion, attention: $attention, config: $config, publication: $publication)';
}


}

/// @nodoc
abstract mixin class $AgentDetailDtoCopyWith<$Res>  {
  factory $AgentDetailDtoCopyWith(AgentDetailDto value, $Res Function(AgentDetailDto) _then) = _$AgentDetailDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String status, DateTime createdAt, DateTime updatedAt, List<SourceDto> sources, String? description, String? effectiveType, bool processing, AnalysisDto? analysis, String? avatarVersion, List<String> attention, AgentConfigDto? config, PublicationDto? publication
});


$AnalysisDtoCopyWith<$Res>? get analysis;$AgentConfigDtoCopyWith<$Res>? get config;$PublicationDtoCopyWith<$Res>? get publication;

}
/// @nodoc
class _$AgentDetailDtoCopyWithImpl<$Res>
    implements $AgentDetailDtoCopyWith<$Res> {
  _$AgentDetailDtoCopyWithImpl(this._self, this._then);

  final AgentDetailDto _self;
  final $Res Function(AgentDetailDto) _then;

/// Create a copy of AgentDetailDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? sources = null,Object? description = freezed,Object? effectiveType = freezed,Object? processing = null,Object? analysis = freezed,Object? avatarVersion = freezed,Object? attention = null,Object? config = freezed,Object? publication = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as List<SourceDto>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,effectiveType: freezed == effectiveType ? _self.effectiveType : effectiveType // ignore: cast_nullable_to_non_nullable
as String?,processing: null == processing ? _self.processing : processing // ignore: cast_nullable_to_non_nullable
as bool,analysis: freezed == analysis ? _self.analysis : analysis // ignore: cast_nullable_to_non_nullable
as AnalysisDto?,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,attention: null == attention ? _self.attention : attention // ignore: cast_nullable_to_non_nullable
as List<String>,config: freezed == config ? _self.config : config // ignore: cast_nullable_to_non_nullable
as AgentConfigDto?,publication: freezed == publication ? _self.publication : publication // ignore: cast_nullable_to_non_nullable
as PublicationDto?,
  ));
}
/// Create a copy of AgentDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AnalysisDtoCopyWith<$Res>? get analysis {
    if (_self.analysis == null) {
    return null;
  }

  return $AnalysisDtoCopyWith<$Res>(_self.analysis!, (value) {
    return _then(_self.copyWith(analysis: value));
  });
}/// Create a copy of AgentDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgentConfigDtoCopyWith<$Res>? get config {
    if (_self.config == null) {
    return null;
  }

  return $AgentConfigDtoCopyWith<$Res>(_self.config!, (value) {
    return _then(_self.copyWith(config: value));
  });
}/// Create a copy of AgentDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PublicationDtoCopyWith<$Res>? get publication {
    if (_self.publication == null) {
    return null;
  }

  return $PublicationDtoCopyWith<$Res>(_self.publication!, (value) {
    return _then(_self.copyWith(publication: value));
  });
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String status,  DateTime createdAt,  DateTime updatedAt,  List<SourceDto> sources,  String? description,  String? effectiveType,  bool processing,  AnalysisDto? analysis,  String? avatarVersion,  List<String> attention,  AgentConfigDto? config,  PublicationDto? publication)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentDetailDto() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.createdAt,_that.updatedAt,_that.sources,_that.description,_that.effectiveType,_that.processing,_that.analysis,_that.avatarVersion,_that.attention,_that.config,_that.publication);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String status,  DateTime createdAt,  DateTime updatedAt,  List<SourceDto> sources,  String? description,  String? effectiveType,  bool processing,  AnalysisDto? analysis,  String? avatarVersion,  List<String> attention,  AgentConfigDto? config,  PublicationDto? publication)  $default,) {final _that = this;
switch (_that) {
case _AgentDetailDto():
return $default(_that.id,_that.name,_that.status,_that.createdAt,_that.updatedAt,_that.sources,_that.description,_that.effectiveType,_that.processing,_that.analysis,_that.avatarVersion,_that.attention,_that.config,_that.publication);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String status,  DateTime createdAt,  DateTime updatedAt,  List<SourceDto> sources,  String? description,  String? effectiveType,  bool processing,  AnalysisDto? analysis,  String? avatarVersion,  List<String> attention,  AgentConfigDto? config,  PublicationDto? publication)?  $default,) {final _that = this;
switch (_that) {
case _AgentDetailDto() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.createdAt,_that.updatedAt,_that.sources,_that.description,_that.effectiveType,_that.processing,_that.analysis,_that.avatarVersion,_that.attention,_that.config,_that.publication);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AgentDetailDto extends AgentDetailDto {
  const _AgentDetailDto({required this.id, required this.name, required this.status, required this.createdAt, required this.updatedAt, required final  List<SourceDto> sources, this.description, this.effectiveType, this.processing = false, this.analysis, this.avatarVersion, final  List<String> attention = const [], this.config, this.publication}): _sources = sources,_attention = attention,super._();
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
@override final  String? effectiveType;
@override@JsonKey() final  bool processing;
@override final  AnalysisDto? analysis;
@override final  String? avatarVersion;
 final  List<String> _attention;
@override@JsonKey() List<String> get attention {
  if (_attention is EqualUnmodifiableListView) return _attention;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attention);
}

@override final  AgentConfigDto? config;
@override final  PublicationDto? publication;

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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentDetailDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other._sources, _sources)&&(identical(other.description, description) || other.description == description)&&(identical(other.effectiveType, effectiveType) || other.effectiveType == effectiveType)&&(identical(other.processing, processing) || other.processing == processing)&&(identical(other.analysis, analysis) || other.analysis == analysis)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion)&&const DeepCollectionEquality().equals(other._attention, _attention)&&(identical(other.config, config) || other.config == config)&&(identical(other.publication, publication) || other.publication == publication));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,status,createdAt,updatedAt,const DeepCollectionEquality().hash(_sources),description,effectiveType,processing,analysis,avatarVersion,const DeepCollectionEquality().hash(_attention),config,publication);

@override
String toString() {
  return 'AgentDetailDto(id: $id, name: $name, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, sources: $sources, description: $description, effectiveType: $effectiveType, processing: $processing, analysis: $analysis, avatarVersion: $avatarVersion, attention: $attention, config: $config, publication: $publication)';
}


}

/// @nodoc
abstract mixin class _$AgentDetailDtoCopyWith<$Res> implements $AgentDetailDtoCopyWith<$Res> {
  factory _$AgentDetailDtoCopyWith(_AgentDetailDto value, $Res Function(_AgentDetailDto) _then) = __$AgentDetailDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String status, DateTime createdAt, DateTime updatedAt, List<SourceDto> sources, String? description, String? effectiveType, bool processing, AnalysisDto? analysis, String? avatarVersion, List<String> attention, AgentConfigDto? config, PublicationDto? publication
});


@override $AnalysisDtoCopyWith<$Res>? get analysis;@override $AgentConfigDtoCopyWith<$Res>? get config;@override $PublicationDtoCopyWith<$Res>? get publication;

}
/// @nodoc
class __$AgentDetailDtoCopyWithImpl<$Res>
    implements _$AgentDetailDtoCopyWith<$Res> {
  __$AgentDetailDtoCopyWithImpl(this._self, this._then);

  final _AgentDetailDto _self;
  final $Res Function(_AgentDetailDto) _then;

/// Create a copy of AgentDetailDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? sources = null,Object? description = freezed,Object? effectiveType = freezed,Object? processing = null,Object? analysis = freezed,Object? avatarVersion = freezed,Object? attention = null,Object? config = freezed,Object? publication = freezed,}) {
  return _then(_AgentDetailDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,sources: null == sources ? _self._sources : sources // ignore: cast_nullable_to_non_nullable
as List<SourceDto>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,effectiveType: freezed == effectiveType ? _self.effectiveType : effectiveType // ignore: cast_nullable_to_non_nullable
as String?,processing: null == processing ? _self.processing : processing // ignore: cast_nullable_to_non_nullable
as bool,analysis: freezed == analysis ? _self.analysis : analysis // ignore: cast_nullable_to_non_nullable
as AnalysisDto?,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,attention: null == attention ? _self._attention : attention // ignore: cast_nullable_to_non_nullable
as List<String>,config: freezed == config ? _self.config : config // ignore: cast_nullable_to_non_nullable
as AgentConfigDto?,publication: freezed == publication ? _self.publication : publication // ignore: cast_nullable_to_non_nullable
as PublicationDto?,
  ));
}

/// Create a copy of AgentDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AnalysisDtoCopyWith<$Res>? get analysis {
    if (_self.analysis == null) {
    return null;
  }

  return $AnalysisDtoCopyWith<$Res>(_self.analysis!, (value) {
    return _then(_self.copyWith(analysis: value));
  });
}/// Create a copy of AgentDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgentConfigDtoCopyWith<$Res>? get config {
    if (_self.config == null) {
    return null;
  }

  return $AgentConfigDtoCopyWith<$Res>(_self.config!, (value) {
    return _then(_self.copyWith(config: value));
  });
}/// Create a copy of AgentDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PublicationDtoCopyWith<$Res>? get publication {
    if (_self.publication == null) {
    return null;
  }

  return $PublicationDtoCopyWith<$Res>(_self.publication!, (value) {
    return _then(_self.copyWith(publication: value));
  });
}
}


/// @nodoc
mixin _$CatalogItemDto {

 String get key; String get name; String? get price; List<String> get documentPrices; bool get corrected; bool get withdrawn; String get review; String? get currency; String? get description; String? get uses; String? get precautions;
/// Create a copy of CatalogItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogItemDtoCopyWith<CatalogItemDto> get copyWith => _$CatalogItemDtoCopyWithImpl<CatalogItemDto>(this as CatalogItemDto, _$identity);

  /// Serializes this CatalogItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogItemDto&&(identical(other.key, key) || other.key == key)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&const DeepCollectionEquality().equals(other.documentPrices, documentPrices)&&(identical(other.corrected, corrected) || other.corrected == corrected)&&(identical(other.withdrawn, withdrawn) || other.withdrawn == withdrawn)&&(identical(other.review, review) || other.review == review)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.description, description) || other.description == description)&&(identical(other.uses, uses) || other.uses == uses)&&(identical(other.precautions, precautions) || other.precautions == precautions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,name,price,const DeepCollectionEquality().hash(documentPrices),corrected,withdrawn,review,currency,description,uses,precautions);

@override
String toString() {
  return 'CatalogItemDto(key: $key, name: $name, price: $price, documentPrices: $documentPrices, corrected: $corrected, withdrawn: $withdrawn, review: $review, currency: $currency, description: $description, uses: $uses, precautions: $precautions)';
}


}

/// @nodoc
abstract mixin class $CatalogItemDtoCopyWith<$Res>  {
  factory $CatalogItemDtoCopyWith(CatalogItemDto value, $Res Function(CatalogItemDto) _then) = _$CatalogItemDtoCopyWithImpl;
@useResult
$Res call({
 String key, String name, String? price, List<String> documentPrices, bool corrected, bool withdrawn, String review, String? currency, String? description, String? uses, String? precautions
});




}
/// @nodoc
class _$CatalogItemDtoCopyWithImpl<$Res>
    implements $CatalogItemDtoCopyWith<$Res> {
  _$CatalogItemDtoCopyWithImpl(this._self, this._then);

  final CatalogItemDto _self;
  final $Res Function(CatalogItemDto) _then;

/// Create a copy of CatalogItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? name = null,Object? price = freezed,Object? documentPrices = null,Object? corrected = null,Object? withdrawn = null,Object? review = null,Object? currency = freezed,Object? description = freezed,Object? uses = freezed,Object? precautions = freezed,}) {
  return _then(_self.copyWith(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String?,documentPrices: null == documentPrices ? _self.documentPrices : documentPrices // ignore: cast_nullable_to_non_nullable
as List<String>,corrected: null == corrected ? _self.corrected : corrected // ignore: cast_nullable_to_non_nullable
as bool,withdrawn: null == withdrawn ? _self.withdrawn : withdrawn // ignore: cast_nullable_to_non_nullable
as bool,review: null == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as String,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,uses: freezed == uses ? _self.uses : uses // ignore: cast_nullable_to_non_nullable
as String?,precautions: freezed == precautions ? _self.precautions : precautions // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogItemDto].
extension CatalogItemDtoPatterns on CatalogItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogItemDto value)  $default,){
final _that = this;
switch (_that) {
case _CatalogItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  String name,  String? price,  List<String> documentPrices,  bool corrected,  bool withdrawn,  String review,  String? currency,  String? description,  String? uses,  String? precautions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogItemDto() when $default != null:
return $default(_that.key,_that.name,_that.price,_that.documentPrices,_that.corrected,_that.withdrawn,_that.review,_that.currency,_that.description,_that.uses,_that.precautions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  String name,  String? price,  List<String> documentPrices,  bool corrected,  bool withdrawn,  String review,  String? currency,  String? description,  String? uses,  String? precautions)  $default,) {final _that = this;
switch (_that) {
case _CatalogItemDto():
return $default(_that.key,_that.name,_that.price,_that.documentPrices,_that.corrected,_that.withdrawn,_that.review,_that.currency,_that.description,_that.uses,_that.precautions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  String name,  String? price,  List<String> documentPrices,  bool corrected,  bool withdrawn,  String review,  String? currency,  String? description,  String? uses,  String? precautions)?  $default,) {final _that = this;
switch (_that) {
case _CatalogItemDto() when $default != null:
return $default(_that.key,_that.name,_that.price,_that.documentPrices,_that.corrected,_that.withdrawn,_that.review,_that.currency,_that.description,_that.uses,_that.precautions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CatalogItemDto extends CatalogItemDto {
  const _CatalogItemDto({required this.key, required this.name, this.price, final  List<String> documentPrices = const [], this.corrected = false, this.withdrawn = false, this.review = 'NONE', this.currency, this.description, this.uses, this.precautions}): _documentPrices = documentPrices,super._();
  factory _CatalogItemDto.fromJson(Map<String, dynamic> json) => _$CatalogItemDtoFromJson(json);

@override final  String key;
@override final  String name;
@override final  String? price;
 final  List<String> _documentPrices;
@override@JsonKey() List<String> get documentPrices {
  if (_documentPrices is EqualUnmodifiableListView) return _documentPrices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_documentPrices);
}

@override@JsonKey() final  bool corrected;
@override@JsonKey() final  bool withdrawn;
@override@JsonKey() final  String review;
@override final  String? currency;
@override final  String? description;
@override final  String? uses;
@override final  String? precautions;

/// Create a copy of CatalogItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogItemDtoCopyWith<_CatalogItemDto> get copyWith => __$CatalogItemDtoCopyWithImpl<_CatalogItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CatalogItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogItemDto&&(identical(other.key, key) || other.key == key)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&const DeepCollectionEquality().equals(other._documentPrices, _documentPrices)&&(identical(other.corrected, corrected) || other.corrected == corrected)&&(identical(other.withdrawn, withdrawn) || other.withdrawn == withdrawn)&&(identical(other.review, review) || other.review == review)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.description, description) || other.description == description)&&(identical(other.uses, uses) || other.uses == uses)&&(identical(other.precautions, precautions) || other.precautions == precautions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,name,price,const DeepCollectionEquality().hash(_documentPrices),corrected,withdrawn,review,currency,description,uses,precautions);

@override
String toString() {
  return 'CatalogItemDto(key: $key, name: $name, price: $price, documentPrices: $documentPrices, corrected: $corrected, withdrawn: $withdrawn, review: $review, currency: $currency, description: $description, uses: $uses, precautions: $precautions)';
}


}

/// @nodoc
abstract mixin class _$CatalogItemDtoCopyWith<$Res> implements $CatalogItemDtoCopyWith<$Res> {
  factory _$CatalogItemDtoCopyWith(_CatalogItemDto value, $Res Function(_CatalogItemDto) _then) = __$CatalogItemDtoCopyWithImpl;
@override @useResult
$Res call({
 String key, String name, String? price, List<String> documentPrices, bool corrected, bool withdrawn, String review, String? currency, String? description, String? uses, String? precautions
});




}
/// @nodoc
class __$CatalogItemDtoCopyWithImpl<$Res>
    implements _$CatalogItemDtoCopyWith<$Res> {
  __$CatalogItemDtoCopyWithImpl(this._self, this._then);

  final _CatalogItemDto _self;
  final $Res Function(_CatalogItemDto) _then;

/// Create a copy of CatalogItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? name = null,Object? price = freezed,Object? documentPrices = null,Object? corrected = null,Object? withdrawn = null,Object? review = null,Object? currency = freezed,Object? description = freezed,Object? uses = freezed,Object? precautions = freezed,}) {
  return _then(_CatalogItemDto(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String?,documentPrices: null == documentPrices ? _self._documentPrices : documentPrices // ignore: cast_nullable_to_non_nullable
as List<String>,corrected: null == corrected ? _self.corrected : corrected // ignore: cast_nullable_to_non_nullable
as bool,withdrawn: null == withdrawn ? _self.withdrawn : withdrawn // ignore: cast_nullable_to_non_nullable
as bool,review: null == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as String,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,uses: freezed == uses ? _self.uses : uses // ignore: cast_nullable_to_non_nullable
as String?,precautions: freezed == precautions ? _self.precautions : precautions // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$CatalogReviewDto {

 int get duplicates; int get conflicts; int get waiting;
/// Create a copy of CatalogReviewDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogReviewDtoCopyWith<CatalogReviewDto> get copyWith => _$CatalogReviewDtoCopyWithImpl<CatalogReviewDto>(this as CatalogReviewDto, _$identity);

  /// Serializes this CatalogReviewDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogReviewDto&&(identical(other.duplicates, duplicates) || other.duplicates == duplicates)&&(identical(other.conflicts, conflicts) || other.conflicts == conflicts)&&(identical(other.waiting, waiting) || other.waiting == waiting));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,duplicates,conflicts,waiting);

@override
String toString() {
  return 'CatalogReviewDto(duplicates: $duplicates, conflicts: $conflicts, waiting: $waiting)';
}


}

/// @nodoc
abstract mixin class $CatalogReviewDtoCopyWith<$Res>  {
  factory $CatalogReviewDtoCopyWith(CatalogReviewDto value, $Res Function(CatalogReviewDto) _then) = _$CatalogReviewDtoCopyWithImpl;
@useResult
$Res call({
 int duplicates, int conflicts, int waiting
});




}
/// @nodoc
class _$CatalogReviewDtoCopyWithImpl<$Res>
    implements $CatalogReviewDtoCopyWith<$Res> {
  _$CatalogReviewDtoCopyWithImpl(this._self, this._then);

  final CatalogReviewDto _self;
  final $Res Function(CatalogReviewDto) _then;

/// Create a copy of CatalogReviewDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? duplicates = null,Object? conflicts = null,Object? waiting = null,}) {
  return _then(_self.copyWith(
duplicates: null == duplicates ? _self.duplicates : duplicates // ignore: cast_nullable_to_non_nullable
as int,conflicts: null == conflicts ? _self.conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as int,waiting: null == waiting ? _self.waiting : waiting // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogReviewDto].
extension CatalogReviewDtoPatterns on CatalogReviewDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogReviewDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogReviewDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogReviewDto value)  $default,){
final _that = this;
switch (_that) {
case _CatalogReviewDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogReviewDto value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogReviewDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int duplicates,  int conflicts,  int waiting)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogReviewDto() when $default != null:
return $default(_that.duplicates,_that.conflicts,_that.waiting);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int duplicates,  int conflicts,  int waiting)  $default,) {final _that = this;
switch (_that) {
case _CatalogReviewDto():
return $default(_that.duplicates,_that.conflicts,_that.waiting);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int duplicates,  int conflicts,  int waiting)?  $default,) {final _that = this;
switch (_that) {
case _CatalogReviewDto() when $default != null:
return $default(_that.duplicates,_that.conflicts,_that.waiting);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CatalogReviewDto extends CatalogReviewDto {
  const _CatalogReviewDto({this.duplicates = 0, this.conflicts = 0, this.waiting = 0}): super._();
  factory _CatalogReviewDto.fromJson(Map<String, dynamic> json) => _$CatalogReviewDtoFromJson(json);

@override@JsonKey() final  int duplicates;
@override@JsonKey() final  int conflicts;
@override@JsonKey() final  int waiting;

/// Create a copy of CatalogReviewDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogReviewDtoCopyWith<_CatalogReviewDto> get copyWith => __$CatalogReviewDtoCopyWithImpl<_CatalogReviewDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CatalogReviewDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogReviewDto&&(identical(other.duplicates, duplicates) || other.duplicates == duplicates)&&(identical(other.conflicts, conflicts) || other.conflicts == conflicts)&&(identical(other.waiting, waiting) || other.waiting == waiting));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,duplicates,conflicts,waiting);

@override
String toString() {
  return 'CatalogReviewDto(duplicates: $duplicates, conflicts: $conflicts, waiting: $waiting)';
}


}

/// @nodoc
abstract mixin class _$CatalogReviewDtoCopyWith<$Res> implements $CatalogReviewDtoCopyWith<$Res> {
  factory _$CatalogReviewDtoCopyWith(_CatalogReviewDto value, $Res Function(_CatalogReviewDto) _then) = __$CatalogReviewDtoCopyWithImpl;
@override @useResult
$Res call({
 int duplicates, int conflicts, int waiting
});




}
/// @nodoc
class __$CatalogReviewDtoCopyWithImpl<$Res>
    implements _$CatalogReviewDtoCopyWith<$Res> {
  __$CatalogReviewDtoCopyWithImpl(this._self, this._then);

  final _CatalogReviewDto _self;
  final $Res Function(_CatalogReviewDto) _then;

/// Create a copy of CatalogReviewDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? duplicates = null,Object? conflicts = null,Object? waiting = null,}) {
  return _then(_CatalogReviewDto(
duplicates: null == duplicates ? _self.duplicates : duplicates // ignore: cast_nullable_to_non_nullable
as int,conflicts: null == conflicts ? _self.conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as int,waiting: null == waiting ? _self.waiting : waiting // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$WaitingCorrectionDto {

 String get key; String get name; String? get price; bool get withdrawn;
/// Create a copy of WaitingCorrectionDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WaitingCorrectionDtoCopyWith<WaitingCorrectionDto> get copyWith => _$WaitingCorrectionDtoCopyWithImpl<WaitingCorrectionDto>(this as WaitingCorrectionDto, _$identity);

  /// Serializes this WaitingCorrectionDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WaitingCorrectionDto&&(identical(other.key, key) || other.key == key)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.withdrawn, withdrawn) || other.withdrawn == withdrawn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,name,price,withdrawn);

@override
String toString() {
  return 'WaitingCorrectionDto(key: $key, name: $name, price: $price, withdrawn: $withdrawn)';
}


}

/// @nodoc
abstract mixin class $WaitingCorrectionDtoCopyWith<$Res>  {
  factory $WaitingCorrectionDtoCopyWith(WaitingCorrectionDto value, $Res Function(WaitingCorrectionDto) _then) = _$WaitingCorrectionDtoCopyWithImpl;
@useResult
$Res call({
 String key, String name, String? price, bool withdrawn
});




}
/// @nodoc
class _$WaitingCorrectionDtoCopyWithImpl<$Res>
    implements $WaitingCorrectionDtoCopyWith<$Res> {
  _$WaitingCorrectionDtoCopyWithImpl(this._self, this._then);

  final WaitingCorrectionDto _self;
  final $Res Function(WaitingCorrectionDto) _then;

/// Create a copy of WaitingCorrectionDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? name = null,Object? price = freezed,Object? withdrawn = null,}) {
  return _then(_self.copyWith(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String?,withdrawn: null == withdrawn ? _self.withdrawn : withdrawn // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [WaitingCorrectionDto].
extension WaitingCorrectionDtoPatterns on WaitingCorrectionDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WaitingCorrectionDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WaitingCorrectionDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WaitingCorrectionDto value)  $default,){
final _that = this;
switch (_that) {
case _WaitingCorrectionDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WaitingCorrectionDto value)?  $default,){
final _that = this;
switch (_that) {
case _WaitingCorrectionDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  String name,  String? price,  bool withdrawn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WaitingCorrectionDto() when $default != null:
return $default(_that.key,_that.name,_that.price,_that.withdrawn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  String name,  String? price,  bool withdrawn)  $default,) {final _that = this;
switch (_that) {
case _WaitingCorrectionDto():
return $default(_that.key,_that.name,_that.price,_that.withdrawn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  String name,  String? price,  bool withdrawn)?  $default,) {final _that = this;
switch (_that) {
case _WaitingCorrectionDto() when $default != null:
return $default(_that.key,_that.name,_that.price,_that.withdrawn);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WaitingCorrectionDto extends WaitingCorrectionDto {
  const _WaitingCorrectionDto({required this.key, required this.name, this.price, this.withdrawn = false}): super._();
  factory _WaitingCorrectionDto.fromJson(Map<String, dynamic> json) => _$WaitingCorrectionDtoFromJson(json);

@override final  String key;
@override final  String name;
@override final  String? price;
@override@JsonKey() final  bool withdrawn;

/// Create a copy of WaitingCorrectionDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WaitingCorrectionDtoCopyWith<_WaitingCorrectionDto> get copyWith => __$WaitingCorrectionDtoCopyWithImpl<_WaitingCorrectionDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WaitingCorrectionDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WaitingCorrectionDto&&(identical(other.key, key) || other.key == key)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.withdrawn, withdrawn) || other.withdrawn == withdrawn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,name,price,withdrawn);

@override
String toString() {
  return 'WaitingCorrectionDto(key: $key, name: $name, price: $price, withdrawn: $withdrawn)';
}


}

/// @nodoc
abstract mixin class _$WaitingCorrectionDtoCopyWith<$Res> implements $WaitingCorrectionDtoCopyWith<$Res> {
  factory _$WaitingCorrectionDtoCopyWith(_WaitingCorrectionDto value, $Res Function(_WaitingCorrectionDto) _then) = __$WaitingCorrectionDtoCopyWithImpl;
@override @useResult
$Res call({
 String key, String name, String? price, bool withdrawn
});




}
/// @nodoc
class __$WaitingCorrectionDtoCopyWithImpl<$Res>
    implements _$WaitingCorrectionDtoCopyWith<$Res> {
  __$WaitingCorrectionDtoCopyWithImpl(this._self, this._then);

  final _WaitingCorrectionDto _self;
  final $Res Function(_WaitingCorrectionDto) _then;

/// Create a copy of WaitingCorrectionDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? name = null,Object? price = freezed,Object? withdrawn = null,}) {
  return _then(_WaitingCorrectionDto(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String?,withdrawn: null == withdrawn ? _self.withdrawn : withdrawn // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$CatalogSummaryDto {

 int get offered; int get duplicates; int get conflicts; int get waiting;
/// Create a copy of CatalogSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogSummaryDtoCopyWith<CatalogSummaryDto> get copyWith => _$CatalogSummaryDtoCopyWithImpl<CatalogSummaryDto>(this as CatalogSummaryDto, _$identity);

  /// Serializes this CatalogSummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogSummaryDto&&(identical(other.offered, offered) || other.offered == offered)&&(identical(other.duplicates, duplicates) || other.duplicates == duplicates)&&(identical(other.conflicts, conflicts) || other.conflicts == conflicts)&&(identical(other.waiting, waiting) || other.waiting == waiting));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,offered,duplicates,conflicts,waiting);

@override
String toString() {
  return 'CatalogSummaryDto(offered: $offered, duplicates: $duplicates, conflicts: $conflicts, waiting: $waiting)';
}


}

/// @nodoc
abstract mixin class $CatalogSummaryDtoCopyWith<$Res>  {
  factory $CatalogSummaryDtoCopyWith(CatalogSummaryDto value, $Res Function(CatalogSummaryDto) _then) = _$CatalogSummaryDtoCopyWithImpl;
@useResult
$Res call({
 int offered, int duplicates, int conflicts, int waiting
});




}
/// @nodoc
class _$CatalogSummaryDtoCopyWithImpl<$Res>
    implements $CatalogSummaryDtoCopyWith<$Res> {
  _$CatalogSummaryDtoCopyWithImpl(this._self, this._then);

  final CatalogSummaryDto _self;
  final $Res Function(CatalogSummaryDto) _then;

/// Create a copy of CatalogSummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? offered = null,Object? duplicates = null,Object? conflicts = null,Object? waiting = null,}) {
  return _then(_self.copyWith(
offered: null == offered ? _self.offered : offered // ignore: cast_nullable_to_non_nullable
as int,duplicates: null == duplicates ? _self.duplicates : duplicates // ignore: cast_nullable_to_non_nullable
as int,conflicts: null == conflicts ? _self.conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as int,waiting: null == waiting ? _self.waiting : waiting // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogSummaryDto].
extension CatalogSummaryDtoPatterns on CatalogSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _CatalogSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int offered,  int duplicates,  int conflicts,  int waiting)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogSummaryDto() when $default != null:
return $default(_that.offered,_that.duplicates,_that.conflicts,_that.waiting);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int offered,  int duplicates,  int conflicts,  int waiting)  $default,) {final _that = this;
switch (_that) {
case _CatalogSummaryDto():
return $default(_that.offered,_that.duplicates,_that.conflicts,_that.waiting);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int offered,  int duplicates,  int conflicts,  int waiting)?  $default,) {final _that = this;
switch (_that) {
case _CatalogSummaryDto() when $default != null:
return $default(_that.offered,_that.duplicates,_that.conflicts,_that.waiting);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CatalogSummaryDto implements CatalogSummaryDto {
  const _CatalogSummaryDto({this.offered = 0, this.duplicates = 0, this.conflicts = 0, this.waiting = 0});
  factory _CatalogSummaryDto.fromJson(Map<String, dynamic> json) => _$CatalogSummaryDtoFromJson(json);

@override@JsonKey() final  int offered;
@override@JsonKey() final  int duplicates;
@override@JsonKey() final  int conflicts;
@override@JsonKey() final  int waiting;

/// Create a copy of CatalogSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogSummaryDtoCopyWith<_CatalogSummaryDto> get copyWith => __$CatalogSummaryDtoCopyWithImpl<_CatalogSummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CatalogSummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogSummaryDto&&(identical(other.offered, offered) || other.offered == offered)&&(identical(other.duplicates, duplicates) || other.duplicates == duplicates)&&(identical(other.conflicts, conflicts) || other.conflicts == conflicts)&&(identical(other.waiting, waiting) || other.waiting == waiting));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,offered,duplicates,conflicts,waiting);

@override
String toString() {
  return 'CatalogSummaryDto(offered: $offered, duplicates: $duplicates, conflicts: $conflicts, waiting: $waiting)';
}


}

/// @nodoc
abstract mixin class _$CatalogSummaryDtoCopyWith<$Res> implements $CatalogSummaryDtoCopyWith<$Res> {
  factory _$CatalogSummaryDtoCopyWith(_CatalogSummaryDto value, $Res Function(_CatalogSummaryDto) _then) = __$CatalogSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 int offered, int duplicates, int conflicts, int waiting
});




}
/// @nodoc
class __$CatalogSummaryDtoCopyWithImpl<$Res>
    implements _$CatalogSummaryDtoCopyWith<$Res> {
  __$CatalogSummaryDtoCopyWithImpl(this._self, this._then);

  final _CatalogSummaryDto _self;
  final $Res Function(_CatalogSummaryDto) _then;

/// Create a copy of CatalogSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? offered = null,Object? duplicates = null,Object? conflicts = null,Object? waiting = null,}) {
  return _then(_CatalogSummaryDto(
offered: null == offered ? _self.offered : offered // ignore: cast_nullable_to_non_nullable
as int,duplicates: null == duplicates ? _self.duplicates : duplicates // ignore: cast_nullable_to_non_nullable
as int,conflicts: null == conflicts ? _self.conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as int,waiting: null == waiting ? _self.waiting : waiting // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$McpServerDto {

 String get url; String get description; bool get allowed; String? get rejectionReason;
/// Create a copy of McpServerDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$McpServerDtoCopyWith<McpServerDto> get copyWith => _$McpServerDtoCopyWithImpl<McpServerDto>(this as McpServerDto, _$identity);

  /// Serializes this McpServerDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is McpServerDto&&(identical(other.url, url) || other.url == url)&&(identical(other.description, description) || other.description == description)&&(identical(other.allowed, allowed) || other.allowed == allowed)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,url,description,allowed,rejectionReason);

@override
String toString() {
  return 'McpServerDto(url: $url, description: $description, allowed: $allowed, rejectionReason: $rejectionReason)';
}


}

/// @nodoc
abstract mixin class $McpServerDtoCopyWith<$Res>  {
  factory $McpServerDtoCopyWith(McpServerDto value, $Res Function(McpServerDto) _then) = _$McpServerDtoCopyWithImpl;
@useResult
$Res call({
 String url, String description, bool allowed, String? rejectionReason
});




}
/// @nodoc
class _$McpServerDtoCopyWithImpl<$Res>
    implements $McpServerDtoCopyWith<$Res> {
  _$McpServerDtoCopyWithImpl(this._self, this._then);

  final McpServerDto _self;
  final $Res Function(McpServerDto) _then;

/// Create a copy of McpServerDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? description = null,Object? allowed = null,Object? rejectionReason = freezed,}) {
  return _then(_self.copyWith(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,allowed: null == allowed ? _self.allowed : allowed // ignore: cast_nullable_to_non_nullable
as bool,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [McpServerDto].
extension McpServerDtoPatterns on McpServerDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _McpServerDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _McpServerDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _McpServerDto value)  $default,){
final _that = this;
switch (_that) {
case _McpServerDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _McpServerDto value)?  $default,){
final _that = this;
switch (_that) {
case _McpServerDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String url,  String description,  bool allowed,  String? rejectionReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _McpServerDto() when $default != null:
return $default(_that.url,_that.description,_that.allowed,_that.rejectionReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String url,  String description,  bool allowed,  String? rejectionReason)  $default,) {final _that = this;
switch (_that) {
case _McpServerDto():
return $default(_that.url,_that.description,_that.allowed,_that.rejectionReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String url,  String description,  bool allowed,  String? rejectionReason)?  $default,) {final _that = this;
switch (_that) {
case _McpServerDto() when $default != null:
return $default(_that.url,_that.description,_that.allowed,_that.rejectionReason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _McpServerDto extends McpServerDto {
  const _McpServerDto({required this.url, required this.description, required this.allowed, this.rejectionReason}): super._();
  factory _McpServerDto.fromJson(Map<String, dynamic> json) => _$McpServerDtoFromJson(json);

@override final  String url;
@override final  String description;
@override final  bool allowed;
@override final  String? rejectionReason;

/// Create a copy of McpServerDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$McpServerDtoCopyWith<_McpServerDto> get copyWith => __$McpServerDtoCopyWithImpl<_McpServerDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$McpServerDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _McpServerDto&&(identical(other.url, url) || other.url == url)&&(identical(other.description, description) || other.description == description)&&(identical(other.allowed, allowed) || other.allowed == allowed)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,url,description,allowed,rejectionReason);

@override
String toString() {
  return 'McpServerDto(url: $url, description: $description, allowed: $allowed, rejectionReason: $rejectionReason)';
}


}

/// @nodoc
abstract mixin class _$McpServerDtoCopyWith<$Res> implements $McpServerDtoCopyWith<$Res> {
  factory _$McpServerDtoCopyWith(_McpServerDto value, $Res Function(_McpServerDto) _then) = __$McpServerDtoCopyWithImpl;
@override @useResult
$Res call({
 String url, String description, bool allowed, String? rejectionReason
});




}
/// @nodoc
class __$McpServerDtoCopyWithImpl<$Res>
    implements _$McpServerDtoCopyWith<$Res> {
  __$McpServerDtoCopyWithImpl(this._self, this._then);

  final _McpServerDto _self;
  final $Res Function(_McpServerDto) _then;

/// Create a copy of McpServerDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? description = null,Object? allowed = null,Object? rejectionReason = freezed,}) {
  return _then(_McpServerDto(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,allowed: null == allowed ? _self.allowed : allowed // ignore: cast_nullable_to_non_nullable
as bool,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AnalysisDto {

 String get status; bool get updating; String? get failureCode; String? get summary; String? get suggestedType; String? get effectiveType; String? get typeOverride; String? get typeReason; String? get detectedCurrency; String? get currency; bool get currencyRequired; int get productCount; List<CatalogItemDto> get productsPreview; CatalogReviewDto get catalogReview; List<McpServerDto> get mcpServers; DateTime? get analyzedAt;
/// Create a copy of AnalysisDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnalysisDtoCopyWith<AnalysisDto> get copyWith => _$AnalysisDtoCopyWithImpl<AnalysisDto>(this as AnalysisDto, _$identity);

  /// Serializes this AnalysisDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnalysisDto&&(identical(other.status, status) || other.status == status)&&(identical(other.updating, updating) || other.updating == updating)&&(identical(other.failureCode, failureCode) || other.failureCode == failureCode)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.suggestedType, suggestedType) || other.suggestedType == suggestedType)&&(identical(other.effectiveType, effectiveType) || other.effectiveType == effectiveType)&&(identical(other.typeOverride, typeOverride) || other.typeOverride == typeOverride)&&(identical(other.typeReason, typeReason) || other.typeReason == typeReason)&&(identical(other.detectedCurrency, detectedCurrency) || other.detectedCurrency == detectedCurrency)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.currencyRequired, currencyRequired) || other.currencyRequired == currencyRequired)&&(identical(other.productCount, productCount) || other.productCount == productCount)&&const DeepCollectionEquality().equals(other.productsPreview, productsPreview)&&(identical(other.catalogReview, catalogReview) || other.catalogReview == catalogReview)&&const DeepCollectionEquality().equals(other.mcpServers, mcpServers)&&(identical(other.analyzedAt, analyzedAt) || other.analyzedAt == analyzedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,updating,failureCode,summary,suggestedType,effectiveType,typeOverride,typeReason,detectedCurrency,currency,currencyRequired,productCount,const DeepCollectionEquality().hash(productsPreview),catalogReview,const DeepCollectionEquality().hash(mcpServers),analyzedAt);

@override
String toString() {
  return 'AnalysisDto(status: $status, updating: $updating, failureCode: $failureCode, summary: $summary, suggestedType: $suggestedType, effectiveType: $effectiveType, typeOverride: $typeOverride, typeReason: $typeReason, detectedCurrency: $detectedCurrency, currency: $currency, currencyRequired: $currencyRequired, productCount: $productCount, productsPreview: $productsPreview, catalogReview: $catalogReview, mcpServers: $mcpServers, analyzedAt: $analyzedAt)';
}


}

/// @nodoc
abstract mixin class $AnalysisDtoCopyWith<$Res>  {
  factory $AnalysisDtoCopyWith(AnalysisDto value, $Res Function(AnalysisDto) _then) = _$AnalysisDtoCopyWithImpl;
@useResult
$Res call({
 String status, bool updating, String? failureCode, String? summary, String? suggestedType, String? effectiveType, String? typeOverride, String? typeReason, String? detectedCurrency, String? currency, bool currencyRequired, int productCount, List<CatalogItemDto> productsPreview, CatalogReviewDto catalogReview, List<McpServerDto> mcpServers, DateTime? analyzedAt
});


$CatalogReviewDtoCopyWith<$Res> get catalogReview;

}
/// @nodoc
class _$AnalysisDtoCopyWithImpl<$Res>
    implements $AnalysisDtoCopyWith<$Res> {
  _$AnalysisDtoCopyWithImpl(this._self, this._then);

  final AnalysisDto _self;
  final $Res Function(AnalysisDto) _then;

/// Create a copy of AnalysisDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? updating = null,Object? failureCode = freezed,Object? summary = freezed,Object? suggestedType = freezed,Object? effectiveType = freezed,Object? typeOverride = freezed,Object? typeReason = freezed,Object? detectedCurrency = freezed,Object? currency = freezed,Object? currencyRequired = null,Object? productCount = null,Object? productsPreview = null,Object? catalogReview = null,Object? mcpServers = null,Object? analyzedAt = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,updating: null == updating ? _self.updating : updating // ignore: cast_nullable_to_non_nullable
as bool,failureCode: freezed == failureCode ? _self.failureCode : failureCode // ignore: cast_nullable_to_non_nullable
as String?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,suggestedType: freezed == suggestedType ? _self.suggestedType : suggestedType // ignore: cast_nullable_to_non_nullable
as String?,effectiveType: freezed == effectiveType ? _self.effectiveType : effectiveType // ignore: cast_nullable_to_non_nullable
as String?,typeOverride: freezed == typeOverride ? _self.typeOverride : typeOverride // ignore: cast_nullable_to_non_nullable
as String?,typeReason: freezed == typeReason ? _self.typeReason : typeReason // ignore: cast_nullable_to_non_nullable
as String?,detectedCurrency: freezed == detectedCurrency ? _self.detectedCurrency : detectedCurrency // ignore: cast_nullable_to_non_nullable
as String?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,currencyRequired: null == currencyRequired ? _self.currencyRequired : currencyRequired // ignore: cast_nullable_to_non_nullable
as bool,productCount: null == productCount ? _self.productCount : productCount // ignore: cast_nullable_to_non_nullable
as int,productsPreview: null == productsPreview ? _self.productsPreview : productsPreview // ignore: cast_nullable_to_non_nullable
as List<CatalogItemDto>,catalogReview: null == catalogReview ? _self.catalogReview : catalogReview // ignore: cast_nullable_to_non_nullable
as CatalogReviewDto,mcpServers: null == mcpServers ? _self.mcpServers : mcpServers // ignore: cast_nullable_to_non_nullable
as List<McpServerDto>,analyzedAt: freezed == analyzedAt ? _self.analyzedAt : analyzedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of AnalysisDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogReviewDtoCopyWith<$Res> get catalogReview {
  
  return $CatalogReviewDtoCopyWith<$Res>(_self.catalogReview, (value) {
    return _then(_self.copyWith(catalogReview: value));
  });
}
}


/// Adds pattern-matching-related methods to [AnalysisDto].
extension AnalysisDtoPatterns on AnalysisDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AnalysisDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AnalysisDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AnalysisDto value)  $default,){
final _that = this;
switch (_that) {
case _AnalysisDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AnalysisDto value)?  $default,){
final _that = this;
switch (_that) {
case _AnalysisDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String status,  bool updating,  String? failureCode,  String? summary,  String? suggestedType,  String? effectiveType,  String? typeOverride,  String? typeReason,  String? detectedCurrency,  String? currency,  bool currencyRequired,  int productCount,  List<CatalogItemDto> productsPreview,  CatalogReviewDto catalogReview,  List<McpServerDto> mcpServers,  DateTime? analyzedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AnalysisDto() when $default != null:
return $default(_that.status,_that.updating,_that.failureCode,_that.summary,_that.suggestedType,_that.effectiveType,_that.typeOverride,_that.typeReason,_that.detectedCurrency,_that.currency,_that.currencyRequired,_that.productCount,_that.productsPreview,_that.catalogReview,_that.mcpServers,_that.analyzedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String status,  bool updating,  String? failureCode,  String? summary,  String? suggestedType,  String? effectiveType,  String? typeOverride,  String? typeReason,  String? detectedCurrency,  String? currency,  bool currencyRequired,  int productCount,  List<CatalogItemDto> productsPreview,  CatalogReviewDto catalogReview,  List<McpServerDto> mcpServers,  DateTime? analyzedAt)  $default,) {final _that = this;
switch (_that) {
case _AnalysisDto():
return $default(_that.status,_that.updating,_that.failureCode,_that.summary,_that.suggestedType,_that.effectiveType,_that.typeOverride,_that.typeReason,_that.detectedCurrency,_that.currency,_that.currencyRequired,_that.productCount,_that.productsPreview,_that.catalogReview,_that.mcpServers,_that.analyzedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String status,  bool updating,  String? failureCode,  String? summary,  String? suggestedType,  String? effectiveType,  String? typeOverride,  String? typeReason,  String? detectedCurrency,  String? currency,  bool currencyRequired,  int productCount,  List<CatalogItemDto> productsPreview,  CatalogReviewDto catalogReview,  List<McpServerDto> mcpServers,  DateTime? analyzedAt)?  $default,) {final _that = this;
switch (_that) {
case _AnalysisDto() when $default != null:
return $default(_that.status,_that.updating,_that.failureCode,_that.summary,_that.suggestedType,_that.effectiveType,_that.typeOverride,_that.typeReason,_that.detectedCurrency,_that.currency,_that.currencyRequired,_that.productCount,_that.productsPreview,_that.catalogReview,_that.mcpServers,_that.analyzedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AnalysisDto extends AnalysisDto {
  const _AnalysisDto({required this.status, this.updating = false, this.failureCode, this.summary, this.suggestedType, this.effectiveType, this.typeOverride, this.typeReason, this.detectedCurrency, this.currency, this.currencyRequired = false, this.productCount = 0, final  List<CatalogItemDto> productsPreview = const [], this.catalogReview = const CatalogReviewDto(), final  List<McpServerDto> mcpServers = const [], this.analyzedAt}): _productsPreview = productsPreview,_mcpServers = mcpServers,super._();
  factory _AnalysisDto.fromJson(Map<String, dynamic> json) => _$AnalysisDtoFromJson(json);

@override final  String status;
@override@JsonKey() final  bool updating;
@override final  String? failureCode;
@override final  String? summary;
@override final  String? suggestedType;
@override final  String? effectiveType;
@override final  String? typeOverride;
@override final  String? typeReason;
@override final  String? detectedCurrency;
@override final  String? currency;
@override@JsonKey() final  bool currencyRequired;
@override@JsonKey() final  int productCount;
 final  List<CatalogItemDto> _productsPreview;
@override@JsonKey() List<CatalogItemDto> get productsPreview {
  if (_productsPreview is EqualUnmodifiableListView) return _productsPreview;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_productsPreview);
}

@override@JsonKey() final  CatalogReviewDto catalogReview;
 final  List<McpServerDto> _mcpServers;
@override@JsonKey() List<McpServerDto> get mcpServers {
  if (_mcpServers is EqualUnmodifiableListView) return _mcpServers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mcpServers);
}

@override final  DateTime? analyzedAt;

/// Create a copy of AnalysisDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AnalysisDtoCopyWith<_AnalysisDto> get copyWith => __$AnalysisDtoCopyWithImpl<_AnalysisDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AnalysisDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AnalysisDto&&(identical(other.status, status) || other.status == status)&&(identical(other.updating, updating) || other.updating == updating)&&(identical(other.failureCode, failureCode) || other.failureCode == failureCode)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.suggestedType, suggestedType) || other.suggestedType == suggestedType)&&(identical(other.effectiveType, effectiveType) || other.effectiveType == effectiveType)&&(identical(other.typeOverride, typeOverride) || other.typeOverride == typeOverride)&&(identical(other.typeReason, typeReason) || other.typeReason == typeReason)&&(identical(other.detectedCurrency, detectedCurrency) || other.detectedCurrency == detectedCurrency)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.currencyRequired, currencyRequired) || other.currencyRequired == currencyRequired)&&(identical(other.productCount, productCount) || other.productCount == productCount)&&const DeepCollectionEquality().equals(other._productsPreview, _productsPreview)&&(identical(other.catalogReview, catalogReview) || other.catalogReview == catalogReview)&&const DeepCollectionEquality().equals(other._mcpServers, _mcpServers)&&(identical(other.analyzedAt, analyzedAt) || other.analyzedAt == analyzedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,updating,failureCode,summary,suggestedType,effectiveType,typeOverride,typeReason,detectedCurrency,currency,currencyRequired,productCount,const DeepCollectionEquality().hash(_productsPreview),catalogReview,const DeepCollectionEquality().hash(_mcpServers),analyzedAt);

@override
String toString() {
  return 'AnalysisDto(status: $status, updating: $updating, failureCode: $failureCode, summary: $summary, suggestedType: $suggestedType, effectiveType: $effectiveType, typeOverride: $typeOverride, typeReason: $typeReason, detectedCurrency: $detectedCurrency, currency: $currency, currencyRequired: $currencyRequired, productCount: $productCount, productsPreview: $productsPreview, catalogReview: $catalogReview, mcpServers: $mcpServers, analyzedAt: $analyzedAt)';
}


}

/// @nodoc
abstract mixin class _$AnalysisDtoCopyWith<$Res> implements $AnalysisDtoCopyWith<$Res> {
  factory _$AnalysisDtoCopyWith(_AnalysisDto value, $Res Function(_AnalysisDto) _then) = __$AnalysisDtoCopyWithImpl;
@override @useResult
$Res call({
 String status, bool updating, String? failureCode, String? summary, String? suggestedType, String? effectiveType, String? typeOverride, String? typeReason, String? detectedCurrency, String? currency, bool currencyRequired, int productCount, List<CatalogItemDto> productsPreview, CatalogReviewDto catalogReview, List<McpServerDto> mcpServers, DateTime? analyzedAt
});


@override $CatalogReviewDtoCopyWith<$Res> get catalogReview;

}
/// @nodoc
class __$AnalysisDtoCopyWithImpl<$Res>
    implements _$AnalysisDtoCopyWith<$Res> {
  __$AnalysisDtoCopyWithImpl(this._self, this._then);

  final _AnalysisDto _self;
  final $Res Function(_AnalysisDto) _then;

/// Create a copy of AnalysisDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? updating = null,Object? failureCode = freezed,Object? summary = freezed,Object? suggestedType = freezed,Object? effectiveType = freezed,Object? typeOverride = freezed,Object? typeReason = freezed,Object? detectedCurrency = freezed,Object? currency = freezed,Object? currencyRequired = null,Object? productCount = null,Object? productsPreview = null,Object? catalogReview = null,Object? mcpServers = null,Object? analyzedAt = freezed,}) {
  return _then(_AnalysisDto(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,updating: null == updating ? _self.updating : updating // ignore: cast_nullable_to_non_nullable
as bool,failureCode: freezed == failureCode ? _self.failureCode : failureCode // ignore: cast_nullable_to_non_nullable
as String?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,suggestedType: freezed == suggestedType ? _self.suggestedType : suggestedType // ignore: cast_nullable_to_non_nullable
as String?,effectiveType: freezed == effectiveType ? _self.effectiveType : effectiveType // ignore: cast_nullable_to_non_nullable
as String?,typeOverride: freezed == typeOverride ? _self.typeOverride : typeOverride // ignore: cast_nullable_to_non_nullable
as String?,typeReason: freezed == typeReason ? _self.typeReason : typeReason // ignore: cast_nullable_to_non_nullable
as String?,detectedCurrency: freezed == detectedCurrency ? _self.detectedCurrency : detectedCurrency // ignore: cast_nullable_to_non_nullable
as String?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,currencyRequired: null == currencyRequired ? _self.currencyRequired : currencyRequired // ignore: cast_nullable_to_non_nullable
as bool,productCount: null == productCount ? _self.productCount : productCount // ignore: cast_nullable_to_non_nullable
as int,productsPreview: null == productsPreview ? _self._productsPreview : productsPreview // ignore: cast_nullable_to_non_nullable
as List<CatalogItemDto>,catalogReview: null == catalogReview ? _self.catalogReview : catalogReview // ignore: cast_nullable_to_non_nullable
as CatalogReviewDto,mcpServers: null == mcpServers ? _self._mcpServers : mcpServers // ignore: cast_nullable_to_non_nullable
as List<McpServerDto>,analyzedAt: freezed == analyzedAt ? _self.analyzedAt : analyzedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of AnalysisDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogReviewDtoCopyWith<$Res> get catalogReview {
  
  return $CatalogReviewDtoCopyWith<$Res>(_self.catalogReview, (value) {
    return _then(_self.copyWith(catalogReview: value));
  });
}
}


/// @nodoc
mixin _$CatalogDto {

 String? get currency; List<CatalogItemDto> get items; List<WaitingCorrectionDto> get waiting; CatalogSummaryDto get summary;
/// Create a copy of CatalogDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogDtoCopyWith<CatalogDto> get copyWith => _$CatalogDtoCopyWithImpl<CatalogDto>(this as CatalogDto, _$identity);

  /// Serializes this CatalogDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogDto&&(identical(other.currency, currency) || other.currency == currency)&&const DeepCollectionEquality().equals(other.items, items)&&const DeepCollectionEquality().equals(other.waiting, waiting)&&(identical(other.summary, summary) || other.summary == summary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,currency,const DeepCollectionEquality().hash(items),const DeepCollectionEquality().hash(waiting),summary);

@override
String toString() {
  return 'CatalogDto(currency: $currency, items: $items, waiting: $waiting, summary: $summary)';
}


}

/// @nodoc
abstract mixin class $CatalogDtoCopyWith<$Res>  {
  factory $CatalogDtoCopyWith(CatalogDto value, $Res Function(CatalogDto) _then) = _$CatalogDtoCopyWithImpl;
@useResult
$Res call({
 String? currency, List<CatalogItemDto> items, List<WaitingCorrectionDto> waiting, CatalogSummaryDto summary
});


$CatalogSummaryDtoCopyWith<$Res> get summary;

}
/// @nodoc
class _$CatalogDtoCopyWithImpl<$Res>
    implements $CatalogDtoCopyWith<$Res> {
  _$CatalogDtoCopyWithImpl(this._self, this._then);

  final CatalogDto _self;
  final $Res Function(CatalogDto) _then;

/// Create a copy of CatalogDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currency = freezed,Object? items = null,Object? waiting = null,Object? summary = null,}) {
  return _then(_self.copyWith(
currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<CatalogItemDto>,waiting: null == waiting ? _self.waiting : waiting // ignore: cast_nullable_to_non_nullable
as List<WaitingCorrectionDto>,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as CatalogSummaryDto,
  ));
}
/// Create a copy of CatalogDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogSummaryDtoCopyWith<$Res> get summary {
  
  return $CatalogSummaryDtoCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [CatalogDto].
extension CatalogDtoPatterns on CatalogDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogDto value)  $default,){
final _that = this;
switch (_that) {
case _CatalogDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogDto value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? currency,  List<CatalogItemDto> items,  List<WaitingCorrectionDto> waiting,  CatalogSummaryDto summary)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogDto() when $default != null:
return $default(_that.currency,_that.items,_that.waiting,_that.summary);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? currency,  List<CatalogItemDto> items,  List<WaitingCorrectionDto> waiting,  CatalogSummaryDto summary)  $default,) {final _that = this;
switch (_that) {
case _CatalogDto():
return $default(_that.currency,_that.items,_that.waiting,_that.summary);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? currency,  List<CatalogItemDto> items,  List<WaitingCorrectionDto> waiting,  CatalogSummaryDto summary)?  $default,) {final _that = this;
switch (_that) {
case _CatalogDto() when $default != null:
return $default(_that.currency,_that.items,_that.waiting,_that.summary);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CatalogDto extends CatalogDto {
  const _CatalogDto({this.currency, final  List<CatalogItemDto> items = const [], final  List<WaitingCorrectionDto> waiting = const [], this.summary = const CatalogSummaryDto()}): _items = items,_waiting = waiting,super._();
  factory _CatalogDto.fromJson(Map<String, dynamic> json) => _$CatalogDtoFromJson(json);

@override final  String? currency;
 final  List<CatalogItemDto> _items;
@override@JsonKey() List<CatalogItemDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  List<WaitingCorrectionDto> _waiting;
@override@JsonKey() List<WaitingCorrectionDto> get waiting {
  if (_waiting is EqualUnmodifiableListView) return _waiting;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_waiting);
}

@override@JsonKey() final  CatalogSummaryDto summary;

/// Create a copy of CatalogDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogDtoCopyWith<_CatalogDto> get copyWith => __$CatalogDtoCopyWithImpl<_CatalogDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CatalogDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogDto&&(identical(other.currency, currency) || other.currency == currency)&&const DeepCollectionEquality().equals(other._items, _items)&&const DeepCollectionEquality().equals(other._waiting, _waiting)&&(identical(other.summary, summary) || other.summary == summary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,currency,const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_waiting),summary);

@override
String toString() {
  return 'CatalogDto(currency: $currency, items: $items, waiting: $waiting, summary: $summary)';
}


}

/// @nodoc
abstract mixin class _$CatalogDtoCopyWith<$Res> implements $CatalogDtoCopyWith<$Res> {
  factory _$CatalogDtoCopyWith(_CatalogDto value, $Res Function(_CatalogDto) _then) = __$CatalogDtoCopyWithImpl;
@override @useResult
$Res call({
 String? currency, List<CatalogItemDto> items, List<WaitingCorrectionDto> waiting, CatalogSummaryDto summary
});


@override $CatalogSummaryDtoCopyWith<$Res> get summary;

}
/// @nodoc
class __$CatalogDtoCopyWithImpl<$Res>
    implements _$CatalogDtoCopyWith<$Res> {
  __$CatalogDtoCopyWithImpl(this._self, this._then);

  final _CatalogDto _self;
  final $Res Function(_CatalogDto) _then;

/// Create a copy of CatalogDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currency = freezed,Object? items = null,Object? waiting = null,Object? summary = null,}) {
  return _then(_CatalogDto(
currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CatalogItemDto>,waiting: null == waiting ? _self._waiting : waiting // ignore: cast_nullable_to_non_nullable
as List<WaitingCorrectionDto>,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as CatalogSummaryDto,
  ));
}

/// Create a copy of CatalogDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogSummaryDtoCopyWith<$Res> get summary {
  
  return $CatalogSummaryDtoCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// @nodoc
mixin _$AgentConfigDto {

 String get defaultWelcomeMessage; String get tone; String? get welcomeMessage; String? get extraInstructions; List<String> get suggestedQuestions; String? get fallbackContact;
/// Create a copy of AgentConfigDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentConfigDtoCopyWith<AgentConfigDto> get copyWith => _$AgentConfigDtoCopyWithImpl<AgentConfigDto>(this as AgentConfigDto, _$identity);

  /// Serializes this AgentConfigDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentConfigDto&&(identical(other.defaultWelcomeMessage, defaultWelcomeMessage) || other.defaultWelcomeMessage == defaultWelcomeMessage)&&(identical(other.tone, tone) || other.tone == tone)&&(identical(other.welcomeMessage, welcomeMessage) || other.welcomeMessage == welcomeMessage)&&(identical(other.extraInstructions, extraInstructions) || other.extraInstructions == extraInstructions)&&const DeepCollectionEquality().equals(other.suggestedQuestions, suggestedQuestions)&&(identical(other.fallbackContact, fallbackContact) || other.fallbackContact == fallbackContact));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,defaultWelcomeMessage,tone,welcomeMessage,extraInstructions,const DeepCollectionEquality().hash(suggestedQuestions),fallbackContact);

@override
String toString() {
  return 'AgentConfigDto(defaultWelcomeMessage: $defaultWelcomeMessage, tone: $tone, welcomeMessage: $welcomeMessage, extraInstructions: $extraInstructions, suggestedQuestions: $suggestedQuestions, fallbackContact: $fallbackContact)';
}


}

/// @nodoc
abstract mixin class $AgentConfigDtoCopyWith<$Res>  {
  factory $AgentConfigDtoCopyWith(AgentConfigDto value, $Res Function(AgentConfigDto) _then) = _$AgentConfigDtoCopyWithImpl;
@useResult
$Res call({
 String defaultWelcomeMessage, String tone, String? welcomeMessage, String? extraInstructions, List<String> suggestedQuestions, String? fallbackContact
});




}
/// @nodoc
class _$AgentConfigDtoCopyWithImpl<$Res>
    implements $AgentConfigDtoCopyWith<$Res> {
  _$AgentConfigDtoCopyWithImpl(this._self, this._then);

  final AgentConfigDto _self;
  final $Res Function(AgentConfigDto) _then;

/// Create a copy of AgentConfigDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? defaultWelcomeMessage = null,Object? tone = null,Object? welcomeMessage = freezed,Object? extraInstructions = freezed,Object? suggestedQuestions = null,Object? fallbackContact = freezed,}) {
  return _then(_self.copyWith(
defaultWelcomeMessage: null == defaultWelcomeMessage ? _self.defaultWelcomeMessage : defaultWelcomeMessage // ignore: cast_nullable_to_non_nullable
as String,tone: null == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as String,welcomeMessage: freezed == welcomeMessage ? _self.welcomeMessage : welcomeMessage // ignore: cast_nullable_to_non_nullable
as String?,extraInstructions: freezed == extraInstructions ? _self.extraInstructions : extraInstructions // ignore: cast_nullable_to_non_nullable
as String?,suggestedQuestions: null == suggestedQuestions ? _self.suggestedQuestions : suggestedQuestions // ignore: cast_nullable_to_non_nullable
as List<String>,fallbackContact: freezed == fallbackContact ? _self.fallbackContact : fallbackContact // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AgentConfigDto].
extension AgentConfigDtoPatterns on AgentConfigDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgentConfigDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgentConfigDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgentConfigDto value)  $default,){
final _that = this;
switch (_that) {
case _AgentConfigDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgentConfigDto value)?  $default,){
final _that = this;
switch (_that) {
case _AgentConfigDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String defaultWelcomeMessage,  String tone,  String? welcomeMessage,  String? extraInstructions,  List<String> suggestedQuestions,  String? fallbackContact)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentConfigDto() when $default != null:
return $default(_that.defaultWelcomeMessage,_that.tone,_that.welcomeMessage,_that.extraInstructions,_that.suggestedQuestions,_that.fallbackContact);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String defaultWelcomeMessage,  String tone,  String? welcomeMessage,  String? extraInstructions,  List<String> suggestedQuestions,  String? fallbackContact)  $default,) {final _that = this;
switch (_that) {
case _AgentConfigDto():
return $default(_that.defaultWelcomeMessage,_that.tone,_that.welcomeMessage,_that.extraInstructions,_that.suggestedQuestions,_that.fallbackContact);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String defaultWelcomeMessage,  String tone,  String? welcomeMessage,  String? extraInstructions,  List<String> suggestedQuestions,  String? fallbackContact)?  $default,) {final _that = this;
switch (_that) {
case _AgentConfigDto() when $default != null:
return $default(_that.defaultWelcomeMessage,_that.tone,_that.welcomeMessage,_that.extraInstructions,_that.suggestedQuestions,_that.fallbackContact);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AgentConfigDto extends AgentConfigDto {
  const _AgentConfigDto({required this.defaultWelcomeMessage, required this.tone, this.welcomeMessage, this.extraInstructions, final  List<String> suggestedQuestions = const [], this.fallbackContact}): _suggestedQuestions = suggestedQuestions,super._();
  factory _AgentConfigDto.fromJson(Map<String, dynamic> json) => _$AgentConfigDtoFromJson(json);

@override final  String defaultWelcomeMessage;
@override final  String tone;
@override final  String? welcomeMessage;
@override final  String? extraInstructions;
 final  List<String> _suggestedQuestions;
@override@JsonKey() List<String> get suggestedQuestions {
  if (_suggestedQuestions is EqualUnmodifiableListView) return _suggestedQuestions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_suggestedQuestions);
}

@override final  String? fallbackContact;

/// Create a copy of AgentConfigDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentConfigDtoCopyWith<_AgentConfigDto> get copyWith => __$AgentConfigDtoCopyWithImpl<_AgentConfigDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgentConfigDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentConfigDto&&(identical(other.defaultWelcomeMessage, defaultWelcomeMessage) || other.defaultWelcomeMessage == defaultWelcomeMessage)&&(identical(other.tone, tone) || other.tone == tone)&&(identical(other.welcomeMessage, welcomeMessage) || other.welcomeMessage == welcomeMessage)&&(identical(other.extraInstructions, extraInstructions) || other.extraInstructions == extraInstructions)&&const DeepCollectionEquality().equals(other._suggestedQuestions, _suggestedQuestions)&&(identical(other.fallbackContact, fallbackContact) || other.fallbackContact == fallbackContact));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,defaultWelcomeMessage,tone,welcomeMessage,extraInstructions,const DeepCollectionEquality().hash(_suggestedQuestions),fallbackContact);

@override
String toString() {
  return 'AgentConfigDto(defaultWelcomeMessage: $defaultWelcomeMessage, tone: $tone, welcomeMessage: $welcomeMessage, extraInstructions: $extraInstructions, suggestedQuestions: $suggestedQuestions, fallbackContact: $fallbackContact)';
}


}

/// @nodoc
abstract mixin class _$AgentConfigDtoCopyWith<$Res> implements $AgentConfigDtoCopyWith<$Res> {
  factory _$AgentConfigDtoCopyWith(_AgentConfigDto value, $Res Function(_AgentConfigDto) _then) = __$AgentConfigDtoCopyWithImpl;
@override @useResult
$Res call({
 String defaultWelcomeMessage, String tone, String? welcomeMessage, String? extraInstructions, List<String> suggestedQuestions, String? fallbackContact
});




}
/// @nodoc
class __$AgentConfigDtoCopyWithImpl<$Res>
    implements _$AgentConfigDtoCopyWith<$Res> {
  __$AgentConfigDtoCopyWithImpl(this._self, this._then);

  final _AgentConfigDto _self;
  final $Res Function(_AgentConfigDto) _then;

/// Create a copy of AgentConfigDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? defaultWelcomeMessage = null,Object? tone = null,Object? welcomeMessage = freezed,Object? extraInstructions = freezed,Object? suggestedQuestions = null,Object? fallbackContact = freezed,}) {
  return _then(_AgentConfigDto(
defaultWelcomeMessage: null == defaultWelcomeMessage ? _self.defaultWelcomeMessage : defaultWelcomeMessage // ignore: cast_nullable_to_non_nullable
as String,tone: null == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as String,welcomeMessage: freezed == welcomeMessage ? _self.welcomeMessage : welcomeMessage // ignore: cast_nullable_to_non_nullable
as String?,extraInstructions: freezed == extraInstructions ? _self.extraInstructions : extraInstructions // ignore: cast_nullable_to_non_nullable
as String?,suggestedQuestions: null == suggestedQuestions ? _self._suggestedQuestions : suggestedQuestions // ignore: cast_nullable_to_non_nullable
as List<String>,fallbackContact: freezed == fallbackContact ? _self.fallbackContact : fallbackContact // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$RequirementDto {

 String get key; bool get met; String? get reason;
/// Create a copy of RequirementDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequirementDtoCopyWith<RequirementDto> get copyWith => _$RequirementDtoCopyWithImpl<RequirementDto>(this as RequirementDto, _$identity);

  /// Serializes this RequirementDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequirementDto&&(identical(other.key, key) || other.key == key)&&(identical(other.met, met) || other.met == met)&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,met,reason);

@override
String toString() {
  return 'RequirementDto(key: $key, met: $met, reason: $reason)';
}


}

/// @nodoc
abstract mixin class $RequirementDtoCopyWith<$Res>  {
  factory $RequirementDtoCopyWith(RequirementDto value, $Res Function(RequirementDto) _then) = _$RequirementDtoCopyWithImpl;
@useResult
$Res call({
 String key, bool met, String? reason
});




}
/// @nodoc
class _$RequirementDtoCopyWithImpl<$Res>
    implements $RequirementDtoCopyWith<$Res> {
  _$RequirementDtoCopyWithImpl(this._self, this._then);

  final RequirementDto _self;
  final $Res Function(RequirementDto) _then;

/// Create a copy of RequirementDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? met = null,Object? reason = freezed,}) {
  return _then(_self.copyWith(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,met: null == met ? _self.met : met // ignore: cast_nullable_to_non_nullable
as bool,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RequirementDto].
extension RequirementDtoPatterns on RequirementDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RequirementDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RequirementDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RequirementDto value)  $default,){
final _that = this;
switch (_that) {
case _RequirementDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RequirementDto value)?  $default,){
final _that = this;
switch (_that) {
case _RequirementDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  bool met,  String? reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RequirementDto() when $default != null:
return $default(_that.key,_that.met,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  bool met,  String? reason)  $default,) {final _that = this;
switch (_that) {
case _RequirementDto():
return $default(_that.key,_that.met,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  bool met,  String? reason)?  $default,) {final _that = this;
switch (_that) {
case _RequirementDto() when $default != null:
return $default(_that.key,_that.met,_that.reason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RequirementDto extends RequirementDto {
  const _RequirementDto({required this.key, required this.met, this.reason}): super._();
  factory _RequirementDto.fromJson(Map<String, dynamic> json) => _$RequirementDtoFromJson(json);

@override final  String key;
@override final  bool met;
@override final  String? reason;

/// Create a copy of RequirementDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequirementDtoCopyWith<_RequirementDto> get copyWith => __$RequirementDtoCopyWithImpl<_RequirementDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RequirementDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequirementDto&&(identical(other.key, key) || other.key == key)&&(identical(other.met, met) || other.met == met)&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,met,reason);

@override
String toString() {
  return 'RequirementDto(key: $key, met: $met, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$RequirementDtoCopyWith<$Res> implements $RequirementDtoCopyWith<$Res> {
  factory _$RequirementDtoCopyWith(_RequirementDto value, $Res Function(_RequirementDto) _then) = __$RequirementDtoCopyWithImpl;
@override @useResult
$Res call({
 String key, bool met, String? reason
});




}
/// @nodoc
class __$RequirementDtoCopyWithImpl<$Res>
    implements _$RequirementDtoCopyWith<$Res> {
  __$RequirementDtoCopyWithImpl(this._self, this._then);

  final _RequirementDto _self;
  final $Res Function(_RequirementDto) _then;

/// Create a copy of RequirementDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? met = null,Object? reason = freezed,}) {
  return _then(_RequirementDto(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,met: null == met ? _self.met : met // ignore: cast_nullable_to_non_nullable
as bool,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PublicationWarningsDto {

 int get failedSources; int get pendingMcpServers; int get catalogReview;
/// Create a copy of PublicationWarningsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PublicationWarningsDtoCopyWith<PublicationWarningsDto> get copyWith => _$PublicationWarningsDtoCopyWithImpl<PublicationWarningsDto>(this as PublicationWarningsDto, _$identity);

  /// Serializes this PublicationWarningsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PublicationWarningsDto&&(identical(other.failedSources, failedSources) || other.failedSources == failedSources)&&(identical(other.pendingMcpServers, pendingMcpServers) || other.pendingMcpServers == pendingMcpServers)&&(identical(other.catalogReview, catalogReview) || other.catalogReview == catalogReview));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,failedSources,pendingMcpServers,catalogReview);

@override
String toString() {
  return 'PublicationWarningsDto(failedSources: $failedSources, pendingMcpServers: $pendingMcpServers, catalogReview: $catalogReview)';
}


}

/// @nodoc
abstract mixin class $PublicationWarningsDtoCopyWith<$Res>  {
  factory $PublicationWarningsDtoCopyWith(PublicationWarningsDto value, $Res Function(PublicationWarningsDto) _then) = _$PublicationWarningsDtoCopyWithImpl;
@useResult
$Res call({
 int failedSources, int pendingMcpServers, int catalogReview
});




}
/// @nodoc
class _$PublicationWarningsDtoCopyWithImpl<$Res>
    implements $PublicationWarningsDtoCopyWith<$Res> {
  _$PublicationWarningsDtoCopyWithImpl(this._self, this._then);

  final PublicationWarningsDto _self;
  final $Res Function(PublicationWarningsDto) _then;

/// Create a copy of PublicationWarningsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? failedSources = null,Object? pendingMcpServers = null,Object? catalogReview = null,}) {
  return _then(_self.copyWith(
failedSources: null == failedSources ? _self.failedSources : failedSources // ignore: cast_nullable_to_non_nullable
as int,pendingMcpServers: null == pendingMcpServers ? _self.pendingMcpServers : pendingMcpServers // ignore: cast_nullable_to_non_nullable
as int,catalogReview: null == catalogReview ? _self.catalogReview : catalogReview // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PublicationWarningsDto].
extension PublicationWarningsDtoPatterns on PublicationWarningsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PublicationWarningsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PublicationWarningsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PublicationWarningsDto value)  $default,){
final _that = this;
switch (_that) {
case _PublicationWarningsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PublicationWarningsDto value)?  $default,){
final _that = this;
switch (_that) {
case _PublicationWarningsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int failedSources,  int pendingMcpServers,  int catalogReview)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PublicationWarningsDto() when $default != null:
return $default(_that.failedSources,_that.pendingMcpServers,_that.catalogReview);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int failedSources,  int pendingMcpServers,  int catalogReview)  $default,) {final _that = this;
switch (_that) {
case _PublicationWarningsDto():
return $default(_that.failedSources,_that.pendingMcpServers,_that.catalogReview);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int failedSources,  int pendingMcpServers,  int catalogReview)?  $default,) {final _that = this;
switch (_that) {
case _PublicationWarningsDto() when $default != null:
return $default(_that.failedSources,_that.pendingMcpServers,_that.catalogReview);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PublicationWarningsDto implements PublicationWarningsDto {
  const _PublicationWarningsDto({this.failedSources = 0, this.pendingMcpServers = 0, this.catalogReview = 0});
  factory _PublicationWarningsDto.fromJson(Map<String, dynamic> json) => _$PublicationWarningsDtoFromJson(json);

@override@JsonKey() final  int failedSources;
@override@JsonKey() final  int pendingMcpServers;
@override@JsonKey() final  int catalogReview;

/// Create a copy of PublicationWarningsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PublicationWarningsDtoCopyWith<_PublicationWarningsDto> get copyWith => __$PublicationWarningsDtoCopyWithImpl<_PublicationWarningsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PublicationWarningsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PublicationWarningsDto&&(identical(other.failedSources, failedSources) || other.failedSources == failedSources)&&(identical(other.pendingMcpServers, pendingMcpServers) || other.pendingMcpServers == pendingMcpServers)&&(identical(other.catalogReview, catalogReview) || other.catalogReview == catalogReview));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,failedSources,pendingMcpServers,catalogReview);

@override
String toString() {
  return 'PublicationWarningsDto(failedSources: $failedSources, pendingMcpServers: $pendingMcpServers, catalogReview: $catalogReview)';
}


}

/// @nodoc
abstract mixin class _$PublicationWarningsDtoCopyWith<$Res> implements $PublicationWarningsDtoCopyWith<$Res> {
  factory _$PublicationWarningsDtoCopyWith(_PublicationWarningsDto value, $Res Function(_PublicationWarningsDto) _then) = __$PublicationWarningsDtoCopyWithImpl;
@override @useResult
$Res call({
 int failedSources, int pendingMcpServers, int catalogReview
});




}
/// @nodoc
class __$PublicationWarningsDtoCopyWithImpl<$Res>
    implements _$PublicationWarningsDtoCopyWith<$Res> {
  __$PublicationWarningsDtoCopyWithImpl(this._self, this._then);

  final _PublicationWarningsDto _self;
  final $Res Function(_PublicationWarningsDto) _then;

/// Create a copy of PublicationWarningsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? failedSources = null,Object? pendingMcpServers = null,Object? catalogReview = null,}) {
  return _then(_PublicationWarningsDto(
failedSources: null == failedSources ? _self.failedSources : failedSources // ignore: cast_nullable_to_non_nullable
as int,pendingMcpServers: null == pendingMcpServers ? _self.pendingMcpServers : pendingMcpServers // ignore: cast_nullable_to_non_nullable
as int,catalogReview: null == catalogReview ? _self.catalogReview : catalogReview // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PublicationDto {

 bool get canPublish; List<RequirementDto> get requirements; PublicationWarningsDto get warnings; DateTime? get publishedAt; List<String> get attention;
/// Create a copy of PublicationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PublicationDtoCopyWith<PublicationDto> get copyWith => _$PublicationDtoCopyWithImpl<PublicationDto>(this as PublicationDto, _$identity);

  /// Serializes this PublicationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PublicationDto&&(identical(other.canPublish, canPublish) || other.canPublish == canPublish)&&const DeepCollectionEquality().equals(other.requirements, requirements)&&(identical(other.warnings, warnings) || other.warnings == warnings)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&const DeepCollectionEquality().equals(other.attention, attention));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,canPublish,const DeepCollectionEquality().hash(requirements),warnings,publishedAt,const DeepCollectionEquality().hash(attention));

@override
String toString() {
  return 'PublicationDto(canPublish: $canPublish, requirements: $requirements, warnings: $warnings, publishedAt: $publishedAt, attention: $attention)';
}


}

/// @nodoc
abstract mixin class $PublicationDtoCopyWith<$Res>  {
  factory $PublicationDtoCopyWith(PublicationDto value, $Res Function(PublicationDto) _then) = _$PublicationDtoCopyWithImpl;
@useResult
$Res call({
 bool canPublish, List<RequirementDto> requirements, PublicationWarningsDto warnings, DateTime? publishedAt, List<String> attention
});


$PublicationWarningsDtoCopyWith<$Res> get warnings;

}
/// @nodoc
class _$PublicationDtoCopyWithImpl<$Res>
    implements $PublicationDtoCopyWith<$Res> {
  _$PublicationDtoCopyWithImpl(this._self, this._then);

  final PublicationDto _self;
  final $Res Function(PublicationDto) _then;

/// Create a copy of PublicationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? canPublish = null,Object? requirements = null,Object? warnings = null,Object? publishedAt = freezed,Object? attention = null,}) {
  return _then(_self.copyWith(
canPublish: null == canPublish ? _self.canPublish : canPublish // ignore: cast_nullable_to_non_nullable
as bool,requirements: null == requirements ? _self.requirements : requirements // ignore: cast_nullable_to_non_nullable
as List<RequirementDto>,warnings: null == warnings ? _self.warnings : warnings // ignore: cast_nullable_to_non_nullable
as PublicationWarningsDto,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,attention: null == attention ? _self.attention : attention // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of PublicationDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PublicationWarningsDtoCopyWith<$Res> get warnings {
  
  return $PublicationWarningsDtoCopyWith<$Res>(_self.warnings, (value) {
    return _then(_self.copyWith(warnings: value));
  });
}
}


/// Adds pattern-matching-related methods to [PublicationDto].
extension PublicationDtoPatterns on PublicationDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PublicationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PublicationDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PublicationDto value)  $default,){
final _that = this;
switch (_that) {
case _PublicationDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PublicationDto value)?  $default,){
final _that = this;
switch (_that) {
case _PublicationDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool canPublish,  List<RequirementDto> requirements,  PublicationWarningsDto warnings,  DateTime? publishedAt,  List<String> attention)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PublicationDto() when $default != null:
return $default(_that.canPublish,_that.requirements,_that.warnings,_that.publishedAt,_that.attention);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool canPublish,  List<RequirementDto> requirements,  PublicationWarningsDto warnings,  DateTime? publishedAt,  List<String> attention)  $default,) {final _that = this;
switch (_that) {
case _PublicationDto():
return $default(_that.canPublish,_that.requirements,_that.warnings,_that.publishedAt,_that.attention);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool canPublish,  List<RequirementDto> requirements,  PublicationWarningsDto warnings,  DateTime? publishedAt,  List<String> attention)?  $default,) {final _that = this;
switch (_that) {
case _PublicationDto() when $default != null:
return $default(_that.canPublish,_that.requirements,_that.warnings,_that.publishedAt,_that.attention);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PublicationDto extends PublicationDto {
  const _PublicationDto({required this.canPublish, final  List<RequirementDto> requirements = const [], this.warnings = const PublicationWarningsDto(), this.publishedAt, final  List<String> attention = const []}): _requirements = requirements,_attention = attention,super._();
  factory _PublicationDto.fromJson(Map<String, dynamic> json) => _$PublicationDtoFromJson(json);

@override final  bool canPublish;
 final  List<RequirementDto> _requirements;
@override@JsonKey() List<RequirementDto> get requirements {
  if (_requirements is EqualUnmodifiableListView) return _requirements;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_requirements);
}

@override@JsonKey() final  PublicationWarningsDto warnings;
@override final  DateTime? publishedAt;
 final  List<String> _attention;
@override@JsonKey() List<String> get attention {
  if (_attention is EqualUnmodifiableListView) return _attention;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attention);
}


/// Create a copy of PublicationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PublicationDtoCopyWith<_PublicationDto> get copyWith => __$PublicationDtoCopyWithImpl<_PublicationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PublicationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PublicationDto&&(identical(other.canPublish, canPublish) || other.canPublish == canPublish)&&const DeepCollectionEquality().equals(other._requirements, _requirements)&&(identical(other.warnings, warnings) || other.warnings == warnings)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&const DeepCollectionEquality().equals(other._attention, _attention));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,canPublish,const DeepCollectionEquality().hash(_requirements),warnings,publishedAt,const DeepCollectionEquality().hash(_attention));

@override
String toString() {
  return 'PublicationDto(canPublish: $canPublish, requirements: $requirements, warnings: $warnings, publishedAt: $publishedAt, attention: $attention)';
}


}

/// @nodoc
abstract mixin class _$PublicationDtoCopyWith<$Res> implements $PublicationDtoCopyWith<$Res> {
  factory _$PublicationDtoCopyWith(_PublicationDto value, $Res Function(_PublicationDto) _then) = __$PublicationDtoCopyWithImpl;
@override @useResult
$Res call({
 bool canPublish, List<RequirementDto> requirements, PublicationWarningsDto warnings, DateTime? publishedAt, List<String> attention
});


@override $PublicationWarningsDtoCopyWith<$Res> get warnings;

}
/// @nodoc
class __$PublicationDtoCopyWithImpl<$Res>
    implements _$PublicationDtoCopyWith<$Res> {
  __$PublicationDtoCopyWithImpl(this._self, this._then);

  final _PublicationDto _self;
  final $Res Function(_PublicationDto) _then;

/// Create a copy of PublicationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? canPublish = null,Object? requirements = null,Object? warnings = null,Object? publishedAt = freezed,Object? attention = null,}) {
  return _then(_PublicationDto(
canPublish: null == canPublish ? _self.canPublish : canPublish // ignore: cast_nullable_to_non_nullable
as bool,requirements: null == requirements ? _self._requirements : requirements // ignore: cast_nullable_to_non_nullable
as List<RequirementDto>,warnings: null == warnings ? _self.warnings : warnings // ignore: cast_nullable_to_non_nullable
as PublicationWarningsDto,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,attention: null == attention ? _self._attention : attention // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of PublicationDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PublicationWarningsDtoCopyWith<$Res> get warnings {
  
  return $PublicationWarningsDtoCopyWith<$Res>(_self.warnings, (value) {
    return _then(_self.copyWith(warnings: value));
  });
}
}

// dart format on
