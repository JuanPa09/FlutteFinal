// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agent.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AgentSummary {

 String get id; String get name; AgentStatus get status; int get sourceCount; DateTime get updatedAt; String? get description;
/// Create a copy of AgentSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentSummaryCopyWith<AgentSummary> get copyWith => _$AgentSummaryCopyWithImpl<AgentSummary>(this as AgentSummary, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.sourceCount, sourceCount) || other.sourceCount == sourceCount)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.description, description) || other.description == description));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,status,sourceCount,updatedAt,description);

@override
String toString() {
  return 'AgentSummary(id: $id, name: $name, status: $status, sourceCount: $sourceCount, updatedAt: $updatedAt, description: $description)';
}


}

/// @nodoc
abstract mixin class $AgentSummaryCopyWith<$Res>  {
  factory $AgentSummaryCopyWith(AgentSummary value, $Res Function(AgentSummary) _then) = _$AgentSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String name, AgentStatus status, int sourceCount, DateTime updatedAt, String? description
});




}
/// @nodoc
class _$AgentSummaryCopyWithImpl<$Res>
    implements $AgentSummaryCopyWith<$Res> {
  _$AgentSummaryCopyWithImpl(this._self, this._then);

  final AgentSummary _self;
  final $Res Function(AgentSummary) _then;

/// Create a copy of AgentSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = null,Object? sourceCount = null,Object? updatedAt = null,Object? description = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AgentStatus,sourceCount: null == sourceCount ? _self.sourceCount : sourceCount // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AgentSummary].
extension AgentSummaryPatterns on AgentSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgentSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgentSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgentSummary value)  $default,){
final _that = this;
switch (_that) {
case _AgentSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgentSummary value)?  $default,){
final _that = this;
switch (_that) {
case _AgentSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  AgentStatus status,  int sourceCount,  DateTime updatedAt,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentSummary() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  AgentStatus status,  int sourceCount,  DateTime updatedAt,  String? description)  $default,) {final _that = this;
switch (_that) {
case _AgentSummary():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  AgentStatus status,  int sourceCount,  DateTime updatedAt,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _AgentSummary() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.sourceCount,_that.updatedAt,_that.description);case _:
  return null;

}
}

}

/// @nodoc


class _AgentSummary implements AgentSummary {
  const _AgentSummary({required this.id, required this.name, required this.status, required this.sourceCount, required this.updatedAt, this.description});
  

@override final  String id;
@override final  String name;
@override final  AgentStatus status;
@override final  int sourceCount;
@override final  DateTime updatedAt;
@override final  String? description;

/// Create a copy of AgentSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentSummaryCopyWith<_AgentSummary> get copyWith => __$AgentSummaryCopyWithImpl<_AgentSummary>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.sourceCount, sourceCount) || other.sourceCount == sourceCount)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.description, description) || other.description == description));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,status,sourceCount,updatedAt,description);

@override
String toString() {
  return 'AgentSummary(id: $id, name: $name, status: $status, sourceCount: $sourceCount, updatedAt: $updatedAt, description: $description)';
}


}

/// @nodoc
abstract mixin class _$AgentSummaryCopyWith<$Res> implements $AgentSummaryCopyWith<$Res> {
  factory _$AgentSummaryCopyWith(_AgentSummary value, $Res Function(_AgentSummary) _then) = __$AgentSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, AgentStatus status, int sourceCount, DateTime updatedAt, String? description
});




}
/// @nodoc
class __$AgentSummaryCopyWithImpl<$Res>
    implements _$AgentSummaryCopyWith<$Res> {
  __$AgentSummaryCopyWithImpl(this._self, this._then);

  final _AgentSummary _self;
  final $Res Function(_AgentSummary) _then;

/// Create a copy of AgentSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = null,Object? sourceCount = null,Object? updatedAt = null,Object? description = freezed,}) {
  return _then(_AgentSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AgentStatus,sourceCount: null == sourceCount ? _self.sourceCount : sourceCount // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$AgentDetail {

 String get id; String get name; AgentStatus get status; DateTime get createdAt; DateTime get updatedAt; List<Source> get sources; String? get description;
/// Create a copy of AgentDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentDetailCopyWith<AgentDetail> get copyWith => _$AgentDetailCopyWithImpl<AgentDetail>(this as AgentDetail, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentDetail&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.sources, sources)&&(identical(other.description, description) || other.description == description));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,status,createdAt,updatedAt,const DeepCollectionEquality().hash(sources),description);

@override
String toString() {
  return 'AgentDetail(id: $id, name: $name, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, sources: $sources, description: $description)';
}


}

/// @nodoc
abstract mixin class $AgentDetailCopyWith<$Res>  {
  factory $AgentDetailCopyWith(AgentDetail value, $Res Function(AgentDetail) _then) = _$AgentDetailCopyWithImpl;
@useResult
$Res call({
 String id, String name, AgentStatus status, DateTime createdAt, DateTime updatedAt, List<Source> sources, String? description
});




}
/// @nodoc
class _$AgentDetailCopyWithImpl<$Res>
    implements $AgentDetailCopyWith<$Res> {
  _$AgentDetailCopyWithImpl(this._self, this._then);

  final AgentDetail _self;
  final $Res Function(AgentDetail) _then;

/// Create a copy of AgentDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? sources = null,Object? description = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AgentStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as List<Source>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AgentDetail].
extension AgentDetailPatterns on AgentDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgentDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgentDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgentDetail value)  $default,){
final _that = this;
switch (_that) {
case _AgentDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgentDetail value)?  $default,){
final _that = this;
switch (_that) {
case _AgentDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  AgentStatus status,  DateTime createdAt,  DateTime updatedAt,  List<Source> sources,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentDetail() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  AgentStatus status,  DateTime createdAt,  DateTime updatedAt,  List<Source> sources,  String? description)  $default,) {final _that = this;
switch (_that) {
case _AgentDetail():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  AgentStatus status,  DateTime createdAt,  DateTime updatedAt,  List<Source> sources,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _AgentDetail() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.createdAt,_that.updatedAt,_that.sources,_that.description);case _:
  return null;

}
}

}

/// @nodoc


class _AgentDetail implements AgentDetail {
  const _AgentDetail({required this.id, required this.name, required this.status, required this.createdAt, required this.updatedAt, required final  List<Source> sources, this.description}): _sources = sources;
  

@override final  String id;
@override final  String name;
@override final  AgentStatus status;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
 final  List<Source> _sources;
@override List<Source> get sources {
  if (_sources is EqualUnmodifiableListView) return _sources;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sources);
}

@override final  String? description;

/// Create a copy of AgentDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentDetailCopyWith<_AgentDetail> get copyWith => __$AgentDetailCopyWithImpl<_AgentDetail>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentDetail&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other._sources, _sources)&&(identical(other.description, description) || other.description == description));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,status,createdAt,updatedAt,const DeepCollectionEquality().hash(_sources),description);

@override
String toString() {
  return 'AgentDetail(id: $id, name: $name, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, sources: $sources, description: $description)';
}


}

/// @nodoc
abstract mixin class _$AgentDetailCopyWith<$Res> implements $AgentDetailCopyWith<$Res> {
  factory _$AgentDetailCopyWith(_AgentDetail value, $Res Function(_AgentDetail) _then) = __$AgentDetailCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, AgentStatus status, DateTime createdAt, DateTime updatedAt, List<Source> sources, String? description
});




}
/// @nodoc
class __$AgentDetailCopyWithImpl<$Res>
    implements _$AgentDetailCopyWith<$Res> {
  __$AgentDetailCopyWithImpl(this._self, this._then);

  final _AgentDetail _self;
  final $Res Function(_AgentDetail) _then;

/// Create a copy of AgentDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? sources = null,Object? description = freezed,}) {
  return _then(_AgentDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AgentStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,sources: null == sources ? _self._sources : sources // ignore: cast_nullable_to_non_nullable
as List<Source>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
