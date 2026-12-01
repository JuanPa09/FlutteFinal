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

 String get id; String get name; String get status; int get sourceCount; DateTime get updatedAt; String? get description; String? get effectiveType; bool get processing;
/// Create a copy of AgentSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentSummaryDtoCopyWith<AgentSummaryDto> get copyWith => _$AgentSummaryDtoCopyWithImpl<AgentSummaryDto>(this as AgentSummaryDto, _$identity);

  /// Serializes this AgentSummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentSummaryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.sourceCount, sourceCount) || other.sourceCount == sourceCount)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.description, description) || other.description == description)&&(identical(other.effectiveType, effectiveType) || other.effectiveType == effectiveType)&&(identical(other.processing, processing) || other.processing == processing));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,status,sourceCount,updatedAt,description,effectiveType,processing);

@override
String toString() {
  return 'AgentSummaryDto(id: $id, name: $name, status: $status, sourceCount: $sourceCount, updatedAt: $updatedAt, description: $description, effectiveType: $effectiveType, processing: $processing)';
}


}

/// @nodoc
abstract mixin class $AgentSummaryDtoCopyWith<$Res>  {
  factory $AgentSummaryDtoCopyWith(AgentSummaryDto value, $Res Function(AgentSummaryDto) _then) = _$AgentSummaryDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String status, int sourceCount, DateTime updatedAt, String? description, String? effectiveType, bool processing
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = null,Object? sourceCount = null,Object? updatedAt = null,Object? description = freezed,Object? effectiveType = freezed,Object? processing = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,sourceCount: null == sourceCount ? _self.sourceCount : sourceCount // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,effectiveType: freezed == effectiveType ? _self.effectiveType : effectiveType // ignore: cast_nullable_to_non_nullable
as String?,processing: null == processing ? _self.processing : processing // ignore: cast_nullable_to_non_nullable
as bool,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String status,  int sourceCount,  DateTime updatedAt,  String? description,  String? effectiveType,  bool processing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentSummaryDto() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.sourceCount,_that.updatedAt,_that.description,_that.effectiveType,_that.processing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String status,  int sourceCount,  DateTime updatedAt,  String? description,  String? effectiveType,  bool processing)  $default,) {final _that = this;
switch (_that) {
case _AgentSummaryDto():
return $default(_that.id,_that.name,_that.status,_that.sourceCount,_that.updatedAt,_that.description,_that.effectiveType,_that.processing);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String status,  int sourceCount,  DateTime updatedAt,  String? description,  String? effectiveType,  bool processing)?  $default,) {final _that = this;
switch (_that) {
case _AgentSummaryDto() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.sourceCount,_that.updatedAt,_that.description,_that.effectiveType,_that.processing);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AgentSummaryDto extends AgentSummaryDto {
  const _AgentSummaryDto({required this.id, required this.name, required this.status, required this.sourceCount, required this.updatedAt, this.description, this.effectiveType, this.processing = false}): super._();
  factory _AgentSummaryDto.fromJson(Map<String, dynamic> json) => _$AgentSummaryDtoFromJson(json);

@override final  String id;
@override final  String name;
@override final  String status;
@override final  int sourceCount;
@override final  DateTime updatedAt;
@override final  String? description;
@override final  String? effectiveType;
@override@JsonKey() final  bool processing;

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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentSummaryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.sourceCount, sourceCount) || other.sourceCount == sourceCount)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.description, description) || other.description == description)&&(identical(other.effectiveType, effectiveType) || other.effectiveType == effectiveType)&&(identical(other.processing, processing) || other.processing == processing));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,status,sourceCount,updatedAt,description,effectiveType,processing);

@override
String toString() {
  return 'AgentSummaryDto(id: $id, name: $name, status: $status, sourceCount: $sourceCount, updatedAt: $updatedAt, description: $description, effectiveType: $effectiveType, processing: $processing)';
}


}

/// @nodoc
abstract mixin class _$AgentSummaryDtoCopyWith<$Res> implements $AgentSummaryDtoCopyWith<$Res> {
  factory _$AgentSummaryDtoCopyWith(_AgentSummaryDto value, $Res Function(_AgentSummaryDto) _then) = __$AgentSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String status, int sourceCount, DateTime updatedAt, String? description, String? effectiveType, bool processing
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = null,Object? sourceCount = null,Object? updatedAt = null,Object? description = freezed,Object? effectiveType = freezed,Object? processing = null,}) {
  return _then(_AgentSummaryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,sourceCount: null == sourceCount ? _self.sourceCount : sourceCount // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,effectiveType: freezed == effectiveType ? _self.effectiveType : effectiveType // ignore: cast_nullable_to_non_nullable
as String?,processing: null == processing ? _self.processing : processing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$AgentDetailDto {

 String get id; String get name; String get status; DateTime get createdAt; DateTime get updatedAt; List<SourceDto> get sources; String? get description; String? get effectiveType; bool get processing; AnalysisDto? get analysis;
/// Create a copy of AgentDetailDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentDetailDtoCopyWith<AgentDetailDto> get copyWith => _$AgentDetailDtoCopyWithImpl<AgentDetailDto>(this as AgentDetailDto, _$identity);

  /// Serializes this AgentDetailDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentDetailDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.sources, sources)&&(identical(other.description, description) || other.description == description)&&(identical(other.effectiveType, effectiveType) || other.effectiveType == effectiveType)&&(identical(other.processing, processing) || other.processing == processing)&&(identical(other.analysis, analysis) || other.analysis == analysis));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,status,createdAt,updatedAt,const DeepCollectionEquality().hash(sources),description,effectiveType,processing,analysis);

@override
String toString() {
  return 'AgentDetailDto(id: $id, name: $name, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, sources: $sources, description: $description, effectiveType: $effectiveType, processing: $processing, analysis: $analysis)';
}


}

/// @nodoc
abstract mixin class $AgentDetailDtoCopyWith<$Res>  {
  factory $AgentDetailDtoCopyWith(AgentDetailDto value, $Res Function(AgentDetailDto) _then) = _$AgentDetailDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String status, DateTime createdAt, DateTime updatedAt, List<SourceDto> sources, String? description, String? effectiveType, bool processing, AnalysisDto? analysis
});


$AnalysisDtoCopyWith<$Res>? get analysis;

}
/// @nodoc
class _$AgentDetailDtoCopyWithImpl<$Res>
    implements $AgentDetailDtoCopyWith<$Res> {
  _$AgentDetailDtoCopyWithImpl(this._self, this._then);

  final AgentDetailDto _self;
  final $Res Function(AgentDetailDto) _then;

/// Create a copy of AgentDetailDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? sources = null,Object? description = freezed,Object? effectiveType = freezed,Object? processing = null,Object? analysis = freezed,}) {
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
as AnalysisDto?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String status,  DateTime createdAt,  DateTime updatedAt,  List<SourceDto> sources,  String? description,  String? effectiveType,  bool processing,  AnalysisDto? analysis)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentDetailDto() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.createdAt,_that.updatedAt,_that.sources,_that.description,_that.effectiveType,_that.processing,_that.analysis);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String status,  DateTime createdAt,  DateTime updatedAt,  List<SourceDto> sources,  String? description,  String? effectiveType,  bool processing,  AnalysisDto? analysis)  $default,) {final _that = this;
switch (_that) {
case _AgentDetailDto():
return $default(_that.id,_that.name,_that.status,_that.createdAt,_that.updatedAt,_that.sources,_that.description,_that.effectiveType,_that.processing,_that.analysis);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String status,  DateTime createdAt,  DateTime updatedAt,  List<SourceDto> sources,  String? description,  String? effectiveType,  bool processing,  AnalysisDto? analysis)?  $default,) {final _that = this;
switch (_that) {
case _AgentDetailDto() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.createdAt,_that.updatedAt,_that.sources,_that.description,_that.effectiveType,_that.processing,_that.analysis);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AgentDetailDto extends AgentDetailDto {
  const _AgentDetailDto({required this.id, required this.name, required this.status, required this.createdAt, required this.updatedAt, required final  List<SourceDto> sources, this.description, this.effectiveType, this.processing = false, this.analysis}): _sources = sources,super._();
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentDetailDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other._sources, _sources)&&(identical(other.description, description) || other.description == description)&&(identical(other.effectiveType, effectiveType) || other.effectiveType == effectiveType)&&(identical(other.processing, processing) || other.processing == processing)&&(identical(other.analysis, analysis) || other.analysis == analysis));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,status,createdAt,updatedAt,const DeepCollectionEquality().hash(_sources),description,effectiveType,processing,analysis);

@override
String toString() {
  return 'AgentDetailDto(id: $id, name: $name, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, sources: $sources, description: $description, effectiveType: $effectiveType, processing: $processing, analysis: $analysis)';
}


}

/// @nodoc
abstract mixin class _$AgentDetailDtoCopyWith<$Res> implements $AgentDetailDtoCopyWith<$Res> {
  factory _$AgentDetailDtoCopyWith(_AgentDetailDto value, $Res Function(_AgentDetailDto) _then) = __$AgentDetailDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String status, DateTime createdAt, DateTime updatedAt, List<SourceDto> sources, String? description, String? effectiveType, bool processing, AnalysisDto? analysis
});


@override $AnalysisDtoCopyWith<$Res>? get analysis;

}
/// @nodoc
class __$AgentDetailDtoCopyWithImpl<$Res>
    implements _$AgentDetailDtoCopyWith<$Res> {
  __$AgentDetailDtoCopyWithImpl(this._self, this._then);

  final _AgentDetailDto _self;
  final $Res Function(_AgentDetailDto) _then;

/// Create a copy of AgentDetailDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? sources = null,Object? description = freezed,Object? effectiveType = freezed,Object? processing = null,Object? analysis = freezed,}) {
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
as AnalysisDto?,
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
}
}


/// @nodoc
mixin _$ProductDto {

 String get id; String get name; String get price; String? get currency; String? get description; String? get uses; String? get precautions; bool get possibleDuplicate;
/// Create a copy of ProductDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductDtoCopyWith<ProductDto> get copyWith => _$ProductDtoCopyWithImpl<ProductDto>(this as ProductDto, _$identity);

  /// Serializes this ProductDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.description, description) || other.description == description)&&(identical(other.uses, uses) || other.uses == uses)&&(identical(other.precautions, precautions) || other.precautions == precautions)&&(identical(other.possibleDuplicate, possibleDuplicate) || other.possibleDuplicate == possibleDuplicate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,price,currency,description,uses,precautions,possibleDuplicate);

@override
String toString() {
  return 'ProductDto(id: $id, name: $name, price: $price, currency: $currency, description: $description, uses: $uses, precautions: $precautions, possibleDuplicate: $possibleDuplicate)';
}


}

/// @nodoc
abstract mixin class $ProductDtoCopyWith<$Res>  {
  factory $ProductDtoCopyWith(ProductDto value, $Res Function(ProductDto) _then) = _$ProductDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String price, String? currency, String? description, String? uses, String? precautions, bool possibleDuplicate
});




}
/// @nodoc
class _$ProductDtoCopyWithImpl<$Res>
    implements $ProductDtoCopyWith<$Res> {
  _$ProductDtoCopyWithImpl(this._self, this._then);

  final ProductDto _self;
  final $Res Function(ProductDto) _then;

/// Create a copy of ProductDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? price = null,Object? currency = freezed,Object? description = freezed,Object? uses = freezed,Object? precautions = freezed,Object? possibleDuplicate = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,uses: freezed == uses ? _self.uses : uses // ignore: cast_nullable_to_non_nullable
as String?,precautions: freezed == precautions ? _self.precautions : precautions // ignore: cast_nullable_to_non_nullable
as String?,possibleDuplicate: null == possibleDuplicate ? _self.possibleDuplicate : possibleDuplicate // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductDto].
extension ProductDtoPatterns on ProductDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductDto value)  $default,){
final _that = this;
switch (_that) {
case _ProductDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProductDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String price,  String? currency,  String? description,  String? uses,  String? precautions,  bool possibleDuplicate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductDto() when $default != null:
return $default(_that.id,_that.name,_that.price,_that.currency,_that.description,_that.uses,_that.precautions,_that.possibleDuplicate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String price,  String? currency,  String? description,  String? uses,  String? precautions,  bool possibleDuplicate)  $default,) {final _that = this;
switch (_that) {
case _ProductDto():
return $default(_that.id,_that.name,_that.price,_that.currency,_that.description,_that.uses,_that.precautions,_that.possibleDuplicate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String price,  String? currency,  String? description,  String? uses,  String? precautions,  bool possibleDuplicate)?  $default,) {final _that = this;
switch (_that) {
case _ProductDto() when $default != null:
return $default(_that.id,_that.name,_that.price,_that.currency,_that.description,_that.uses,_that.precautions,_that.possibleDuplicate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProductDto extends ProductDto {
  const _ProductDto({required this.id, required this.name, required this.price, this.currency, this.description, this.uses, this.precautions, this.possibleDuplicate = false}): super._();
  factory _ProductDto.fromJson(Map<String, dynamic> json) => _$ProductDtoFromJson(json);

@override final  String id;
@override final  String name;
@override final  String price;
@override final  String? currency;
@override final  String? description;
@override final  String? uses;
@override final  String? precautions;
@override@JsonKey() final  bool possibleDuplicate;

/// Create a copy of ProductDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductDtoCopyWith<_ProductDto> get copyWith => __$ProductDtoCopyWithImpl<_ProductDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.description, description) || other.description == description)&&(identical(other.uses, uses) || other.uses == uses)&&(identical(other.precautions, precautions) || other.precautions == precautions)&&(identical(other.possibleDuplicate, possibleDuplicate) || other.possibleDuplicate == possibleDuplicate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,price,currency,description,uses,precautions,possibleDuplicate);

@override
String toString() {
  return 'ProductDto(id: $id, name: $name, price: $price, currency: $currency, description: $description, uses: $uses, precautions: $precautions, possibleDuplicate: $possibleDuplicate)';
}


}

/// @nodoc
abstract mixin class _$ProductDtoCopyWith<$Res> implements $ProductDtoCopyWith<$Res> {
  factory _$ProductDtoCopyWith(_ProductDto value, $Res Function(_ProductDto) _then) = __$ProductDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String price, String? currency, String? description, String? uses, String? precautions, bool possibleDuplicate
});




}
/// @nodoc
class __$ProductDtoCopyWithImpl<$Res>
    implements _$ProductDtoCopyWith<$Res> {
  __$ProductDtoCopyWithImpl(this._self, this._then);

  final _ProductDto _self;
  final $Res Function(_ProductDto) _then;

/// Create a copy of ProductDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? price = null,Object? currency = freezed,Object? description = freezed,Object? uses = freezed,Object? precautions = freezed,Object? possibleDuplicate = null,}) {
  return _then(_ProductDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,uses: freezed == uses ? _self.uses : uses // ignore: cast_nullable_to_non_nullable
as String?,precautions: freezed == precautions ? _self.precautions : precautions // ignore: cast_nullable_to_non_nullable
as String?,possibleDuplicate: null == possibleDuplicate ? _self.possibleDuplicate : possibleDuplicate // ignore: cast_nullable_to_non_nullable
as bool,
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

 String get status; bool get updating; String? get failureCode; String? get summary; String? get suggestedType; String? get effectiveType; String? get typeOverride; String? get typeReason; String? get detectedCurrency; String? get currency; bool get currencyRequired; int get productCount; List<ProductDto> get productsPreview; List<McpServerDto> get mcpServers; DateTime? get analyzedAt;
/// Create a copy of AnalysisDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnalysisDtoCopyWith<AnalysisDto> get copyWith => _$AnalysisDtoCopyWithImpl<AnalysisDto>(this as AnalysisDto, _$identity);

  /// Serializes this AnalysisDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnalysisDto&&(identical(other.status, status) || other.status == status)&&(identical(other.updating, updating) || other.updating == updating)&&(identical(other.failureCode, failureCode) || other.failureCode == failureCode)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.suggestedType, suggestedType) || other.suggestedType == suggestedType)&&(identical(other.effectiveType, effectiveType) || other.effectiveType == effectiveType)&&(identical(other.typeOverride, typeOverride) || other.typeOverride == typeOverride)&&(identical(other.typeReason, typeReason) || other.typeReason == typeReason)&&(identical(other.detectedCurrency, detectedCurrency) || other.detectedCurrency == detectedCurrency)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.currencyRequired, currencyRequired) || other.currencyRequired == currencyRequired)&&(identical(other.productCount, productCount) || other.productCount == productCount)&&const DeepCollectionEquality().equals(other.productsPreview, productsPreview)&&const DeepCollectionEquality().equals(other.mcpServers, mcpServers)&&(identical(other.analyzedAt, analyzedAt) || other.analyzedAt == analyzedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,updating,failureCode,summary,suggestedType,effectiveType,typeOverride,typeReason,detectedCurrency,currency,currencyRequired,productCount,const DeepCollectionEquality().hash(productsPreview),const DeepCollectionEquality().hash(mcpServers),analyzedAt);

@override
String toString() {
  return 'AnalysisDto(status: $status, updating: $updating, failureCode: $failureCode, summary: $summary, suggestedType: $suggestedType, effectiveType: $effectiveType, typeOverride: $typeOverride, typeReason: $typeReason, detectedCurrency: $detectedCurrency, currency: $currency, currencyRequired: $currencyRequired, productCount: $productCount, productsPreview: $productsPreview, mcpServers: $mcpServers, analyzedAt: $analyzedAt)';
}


}

/// @nodoc
abstract mixin class $AnalysisDtoCopyWith<$Res>  {
  factory $AnalysisDtoCopyWith(AnalysisDto value, $Res Function(AnalysisDto) _then) = _$AnalysisDtoCopyWithImpl;
@useResult
$Res call({
 String status, bool updating, String? failureCode, String? summary, String? suggestedType, String? effectiveType, String? typeOverride, String? typeReason, String? detectedCurrency, String? currency, bool currencyRequired, int productCount, List<ProductDto> productsPreview, List<McpServerDto> mcpServers, DateTime? analyzedAt
});




}
/// @nodoc
class _$AnalysisDtoCopyWithImpl<$Res>
    implements $AnalysisDtoCopyWith<$Res> {
  _$AnalysisDtoCopyWithImpl(this._self, this._then);

  final AnalysisDto _self;
  final $Res Function(AnalysisDto) _then;

/// Create a copy of AnalysisDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? updating = null,Object? failureCode = freezed,Object? summary = freezed,Object? suggestedType = freezed,Object? effectiveType = freezed,Object? typeOverride = freezed,Object? typeReason = freezed,Object? detectedCurrency = freezed,Object? currency = freezed,Object? currencyRequired = null,Object? productCount = null,Object? productsPreview = null,Object? mcpServers = null,Object? analyzedAt = freezed,}) {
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
as List<ProductDto>,mcpServers: null == mcpServers ? _self.mcpServers : mcpServers // ignore: cast_nullable_to_non_nullable
as List<McpServerDto>,analyzedAt: freezed == analyzedAt ? _self.analyzedAt : analyzedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String status,  bool updating,  String? failureCode,  String? summary,  String? suggestedType,  String? effectiveType,  String? typeOverride,  String? typeReason,  String? detectedCurrency,  String? currency,  bool currencyRequired,  int productCount,  List<ProductDto> productsPreview,  List<McpServerDto> mcpServers,  DateTime? analyzedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AnalysisDto() when $default != null:
return $default(_that.status,_that.updating,_that.failureCode,_that.summary,_that.suggestedType,_that.effectiveType,_that.typeOverride,_that.typeReason,_that.detectedCurrency,_that.currency,_that.currencyRequired,_that.productCount,_that.productsPreview,_that.mcpServers,_that.analyzedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String status,  bool updating,  String? failureCode,  String? summary,  String? suggestedType,  String? effectiveType,  String? typeOverride,  String? typeReason,  String? detectedCurrency,  String? currency,  bool currencyRequired,  int productCount,  List<ProductDto> productsPreview,  List<McpServerDto> mcpServers,  DateTime? analyzedAt)  $default,) {final _that = this;
switch (_that) {
case _AnalysisDto():
return $default(_that.status,_that.updating,_that.failureCode,_that.summary,_that.suggestedType,_that.effectiveType,_that.typeOverride,_that.typeReason,_that.detectedCurrency,_that.currency,_that.currencyRequired,_that.productCount,_that.productsPreview,_that.mcpServers,_that.analyzedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String status,  bool updating,  String? failureCode,  String? summary,  String? suggestedType,  String? effectiveType,  String? typeOverride,  String? typeReason,  String? detectedCurrency,  String? currency,  bool currencyRequired,  int productCount,  List<ProductDto> productsPreview,  List<McpServerDto> mcpServers,  DateTime? analyzedAt)?  $default,) {final _that = this;
switch (_that) {
case _AnalysisDto() when $default != null:
return $default(_that.status,_that.updating,_that.failureCode,_that.summary,_that.suggestedType,_that.effectiveType,_that.typeOverride,_that.typeReason,_that.detectedCurrency,_that.currency,_that.currencyRequired,_that.productCount,_that.productsPreview,_that.mcpServers,_that.analyzedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AnalysisDto extends AnalysisDto {
  const _AnalysisDto({required this.status, this.updating = false, this.failureCode, this.summary, this.suggestedType, this.effectiveType, this.typeOverride, this.typeReason, this.detectedCurrency, this.currency, this.currencyRequired = false, this.productCount = 0, final  List<ProductDto> productsPreview = const [], final  List<McpServerDto> mcpServers = const [], this.analyzedAt}): _productsPreview = productsPreview,_mcpServers = mcpServers,super._();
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
 final  List<ProductDto> _productsPreview;
@override@JsonKey() List<ProductDto> get productsPreview {
  if (_productsPreview is EqualUnmodifiableListView) return _productsPreview;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_productsPreview);
}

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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AnalysisDto&&(identical(other.status, status) || other.status == status)&&(identical(other.updating, updating) || other.updating == updating)&&(identical(other.failureCode, failureCode) || other.failureCode == failureCode)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.suggestedType, suggestedType) || other.suggestedType == suggestedType)&&(identical(other.effectiveType, effectiveType) || other.effectiveType == effectiveType)&&(identical(other.typeOverride, typeOverride) || other.typeOverride == typeOverride)&&(identical(other.typeReason, typeReason) || other.typeReason == typeReason)&&(identical(other.detectedCurrency, detectedCurrency) || other.detectedCurrency == detectedCurrency)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.currencyRequired, currencyRequired) || other.currencyRequired == currencyRequired)&&(identical(other.productCount, productCount) || other.productCount == productCount)&&const DeepCollectionEquality().equals(other._productsPreview, _productsPreview)&&const DeepCollectionEquality().equals(other._mcpServers, _mcpServers)&&(identical(other.analyzedAt, analyzedAt) || other.analyzedAt == analyzedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,updating,failureCode,summary,suggestedType,effectiveType,typeOverride,typeReason,detectedCurrency,currency,currencyRequired,productCount,const DeepCollectionEquality().hash(_productsPreview),const DeepCollectionEquality().hash(_mcpServers),analyzedAt);

@override
String toString() {
  return 'AnalysisDto(status: $status, updating: $updating, failureCode: $failureCode, summary: $summary, suggestedType: $suggestedType, effectiveType: $effectiveType, typeOverride: $typeOverride, typeReason: $typeReason, detectedCurrency: $detectedCurrency, currency: $currency, currencyRequired: $currencyRequired, productCount: $productCount, productsPreview: $productsPreview, mcpServers: $mcpServers, analyzedAt: $analyzedAt)';
}


}

/// @nodoc
abstract mixin class _$AnalysisDtoCopyWith<$Res> implements $AnalysisDtoCopyWith<$Res> {
  factory _$AnalysisDtoCopyWith(_AnalysisDto value, $Res Function(_AnalysisDto) _then) = __$AnalysisDtoCopyWithImpl;
@override @useResult
$Res call({
 String status, bool updating, String? failureCode, String? summary, String? suggestedType, String? effectiveType, String? typeOverride, String? typeReason, String? detectedCurrency, String? currency, bool currencyRequired, int productCount, List<ProductDto> productsPreview, List<McpServerDto> mcpServers, DateTime? analyzedAt
});




}
/// @nodoc
class __$AnalysisDtoCopyWithImpl<$Res>
    implements _$AnalysisDtoCopyWith<$Res> {
  __$AnalysisDtoCopyWithImpl(this._self, this._then);

  final _AnalysisDto _self;
  final $Res Function(_AnalysisDto) _then;

/// Create a copy of AnalysisDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? updating = null,Object? failureCode = freezed,Object? summary = freezed,Object? suggestedType = freezed,Object? effectiveType = freezed,Object? typeOverride = freezed,Object? typeReason = freezed,Object? detectedCurrency = freezed,Object? currency = freezed,Object? currencyRequired = null,Object? productCount = null,Object? productsPreview = null,Object? mcpServers = null,Object? analyzedAt = freezed,}) {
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
as List<ProductDto>,mcpServers: null == mcpServers ? _self._mcpServers : mcpServers // ignore: cast_nullable_to_non_nullable
as List<McpServerDto>,analyzedAt: freezed == analyzedAt ? _self.analyzedAt : analyzedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$CatalogDto {

 List<ProductDto> get products; String? get currency;
/// Create a copy of CatalogDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogDtoCopyWith<CatalogDto> get copyWith => _$CatalogDtoCopyWithImpl<CatalogDto>(this as CatalogDto, _$identity);

  /// Serializes this CatalogDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogDto&&const DeepCollectionEquality().equals(other.products, products)&&(identical(other.currency, currency) || other.currency == currency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(products),currency);

@override
String toString() {
  return 'CatalogDto(products: $products, currency: $currency)';
}


}

/// @nodoc
abstract mixin class $CatalogDtoCopyWith<$Res>  {
  factory $CatalogDtoCopyWith(CatalogDto value, $Res Function(CatalogDto) _then) = _$CatalogDtoCopyWithImpl;
@useResult
$Res call({
 List<ProductDto> products, String? currency
});




}
/// @nodoc
class _$CatalogDtoCopyWithImpl<$Res>
    implements $CatalogDtoCopyWith<$Res> {
  _$CatalogDtoCopyWithImpl(this._self, this._then);

  final CatalogDto _self;
  final $Res Function(CatalogDto) _then;

/// Create a copy of CatalogDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? products = null,Object? currency = freezed,}) {
  return _then(_self.copyWith(
products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as List<ProductDto>,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,
  ));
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ProductDto> products,  String? currency)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogDto() when $default != null:
return $default(_that.products,_that.currency);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ProductDto> products,  String? currency)  $default,) {final _that = this;
switch (_that) {
case _CatalogDto():
return $default(_that.products,_that.currency);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ProductDto> products,  String? currency)?  $default,) {final _that = this;
switch (_that) {
case _CatalogDto() when $default != null:
return $default(_that.products,_that.currency);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CatalogDto extends CatalogDto {
  const _CatalogDto({required final  List<ProductDto> products, this.currency}): _products = products,super._();
  factory _CatalogDto.fromJson(Map<String, dynamic> json) => _$CatalogDtoFromJson(json);

 final  List<ProductDto> _products;
@override List<ProductDto> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}

@override final  String? currency;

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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogDto&&const DeepCollectionEquality().equals(other._products, _products)&&(identical(other.currency, currency) || other.currency == currency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_products),currency);

@override
String toString() {
  return 'CatalogDto(products: $products, currency: $currency)';
}


}

/// @nodoc
abstract mixin class _$CatalogDtoCopyWith<$Res> implements $CatalogDtoCopyWith<$Res> {
  factory _$CatalogDtoCopyWith(_CatalogDto value, $Res Function(_CatalogDto) _then) = __$CatalogDtoCopyWithImpl;
@override @useResult
$Res call({
 List<ProductDto> products, String? currency
});




}
/// @nodoc
class __$CatalogDtoCopyWithImpl<$Res>
    implements _$CatalogDtoCopyWith<$Res> {
  __$CatalogDtoCopyWithImpl(this._self, this._then);

  final _CatalogDto _self;
  final $Res Function(_CatalogDto) _then;

/// Create a copy of CatalogDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? products = null,Object? currency = freezed,}) {
  return _then(_CatalogDto(
products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<ProductDto>,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
