// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'publication.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PublicationRequirement {

 RequirementKey get key; bool get met; RequirementReason? get reason;
/// Create a copy of PublicationRequirement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PublicationRequirementCopyWith<PublicationRequirement> get copyWith => _$PublicationRequirementCopyWithImpl<PublicationRequirement>(this as PublicationRequirement, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PublicationRequirement&&(identical(other.key, key) || other.key == key)&&(identical(other.met, met) || other.met == met)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode => Object.hash(runtimeType,key,met,reason);

@override
String toString() {
  return 'PublicationRequirement(key: $key, met: $met, reason: $reason)';
}


}

/// @nodoc
abstract mixin class $PublicationRequirementCopyWith<$Res>  {
  factory $PublicationRequirementCopyWith(PublicationRequirement value, $Res Function(PublicationRequirement) _then) = _$PublicationRequirementCopyWithImpl;
@useResult
$Res call({
 RequirementKey key, bool met, RequirementReason? reason
});




}
/// @nodoc
class _$PublicationRequirementCopyWithImpl<$Res>
    implements $PublicationRequirementCopyWith<$Res> {
  _$PublicationRequirementCopyWithImpl(this._self, this._then);

  final PublicationRequirement _self;
  final $Res Function(PublicationRequirement) _then;

/// Create a copy of PublicationRequirement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? met = null,Object? reason = freezed,}) {
  return _then(_self.copyWith(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as RequirementKey,met: null == met ? _self.met : met // ignore: cast_nullable_to_non_nullable
as bool,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as RequirementReason?,
  ));
}

}


/// Adds pattern-matching-related methods to [PublicationRequirement].
extension PublicationRequirementPatterns on PublicationRequirement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PublicationRequirement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PublicationRequirement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PublicationRequirement value)  $default,){
final _that = this;
switch (_that) {
case _PublicationRequirement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PublicationRequirement value)?  $default,){
final _that = this;
switch (_that) {
case _PublicationRequirement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RequirementKey key,  bool met,  RequirementReason? reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PublicationRequirement() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RequirementKey key,  bool met,  RequirementReason? reason)  $default,) {final _that = this;
switch (_that) {
case _PublicationRequirement():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RequirementKey key,  bool met,  RequirementReason? reason)?  $default,) {final _that = this;
switch (_that) {
case _PublicationRequirement() when $default != null:
return $default(_that.key,_that.met,_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class _PublicationRequirement implements PublicationRequirement {
  const _PublicationRequirement({required this.key, required this.met, this.reason});
  

@override final  RequirementKey key;
@override final  bool met;
@override final  RequirementReason? reason;

/// Create a copy of PublicationRequirement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PublicationRequirementCopyWith<_PublicationRequirement> get copyWith => __$PublicationRequirementCopyWithImpl<_PublicationRequirement>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PublicationRequirement&&(identical(other.key, key) || other.key == key)&&(identical(other.met, met) || other.met == met)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode => Object.hash(runtimeType,key,met,reason);

@override
String toString() {
  return 'PublicationRequirement(key: $key, met: $met, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$PublicationRequirementCopyWith<$Res> implements $PublicationRequirementCopyWith<$Res> {
  factory _$PublicationRequirementCopyWith(_PublicationRequirement value, $Res Function(_PublicationRequirement) _then) = __$PublicationRequirementCopyWithImpl;
@override @useResult
$Res call({
 RequirementKey key, bool met, RequirementReason? reason
});




}
/// @nodoc
class __$PublicationRequirementCopyWithImpl<$Res>
    implements _$PublicationRequirementCopyWith<$Res> {
  __$PublicationRequirementCopyWithImpl(this._self, this._then);

  final _PublicationRequirement _self;
  final $Res Function(_PublicationRequirement) _then;

/// Create a copy of PublicationRequirement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? met = null,Object? reason = freezed,}) {
  return _then(_PublicationRequirement(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as RequirementKey,met: null == met ? _self.met : met // ignore: cast_nullable_to_non_nullable
as bool,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as RequirementReason?,
  ));
}


}

/// @nodoc
mixin _$Publication {

 bool get canPublish; List<PublicationRequirement> get requirements;/// CA-15: avisos que no bloquean.
 int get failedSources; int get pendingMcpServers;/// Spec 011 (P5): duplicados y conflictos del catálogo sin resolver; no bloquean.
 int get catalogReview;/// CA-16: fecha de la última publicación (se conserva al despublicar).
 DateTime? get publishedAt; List<AttentionReason> get attention;
/// Create a copy of Publication
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PublicationCopyWith<Publication> get copyWith => _$PublicationCopyWithImpl<Publication>(this as Publication, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Publication&&(identical(other.canPublish, canPublish) || other.canPublish == canPublish)&&const DeepCollectionEquality().equals(other.requirements, requirements)&&(identical(other.failedSources, failedSources) || other.failedSources == failedSources)&&(identical(other.pendingMcpServers, pendingMcpServers) || other.pendingMcpServers == pendingMcpServers)&&(identical(other.catalogReview, catalogReview) || other.catalogReview == catalogReview)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&const DeepCollectionEquality().equals(other.attention, attention));
}


@override
int get hashCode => Object.hash(runtimeType,canPublish,const DeepCollectionEquality().hash(requirements),failedSources,pendingMcpServers,catalogReview,publishedAt,const DeepCollectionEquality().hash(attention));

@override
String toString() {
  return 'Publication(canPublish: $canPublish, requirements: $requirements, failedSources: $failedSources, pendingMcpServers: $pendingMcpServers, catalogReview: $catalogReview, publishedAt: $publishedAt, attention: $attention)';
}


}

/// @nodoc
abstract mixin class $PublicationCopyWith<$Res>  {
  factory $PublicationCopyWith(Publication value, $Res Function(Publication) _then) = _$PublicationCopyWithImpl;
@useResult
$Res call({
 bool canPublish, List<PublicationRequirement> requirements, int failedSources, int pendingMcpServers, int catalogReview, DateTime? publishedAt, List<AttentionReason> attention
});




}
/// @nodoc
class _$PublicationCopyWithImpl<$Res>
    implements $PublicationCopyWith<$Res> {
  _$PublicationCopyWithImpl(this._self, this._then);

  final Publication _self;
  final $Res Function(Publication) _then;

/// Create a copy of Publication
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? canPublish = null,Object? requirements = null,Object? failedSources = null,Object? pendingMcpServers = null,Object? catalogReview = null,Object? publishedAt = freezed,Object? attention = null,}) {
  return _then(_self.copyWith(
canPublish: null == canPublish ? _self.canPublish : canPublish // ignore: cast_nullable_to_non_nullable
as bool,requirements: null == requirements ? _self.requirements : requirements // ignore: cast_nullable_to_non_nullable
as List<PublicationRequirement>,failedSources: null == failedSources ? _self.failedSources : failedSources // ignore: cast_nullable_to_non_nullable
as int,pendingMcpServers: null == pendingMcpServers ? _self.pendingMcpServers : pendingMcpServers // ignore: cast_nullable_to_non_nullable
as int,catalogReview: null == catalogReview ? _self.catalogReview : catalogReview // ignore: cast_nullable_to_non_nullable
as int,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,attention: null == attention ? _self.attention : attention // ignore: cast_nullable_to_non_nullable
as List<AttentionReason>,
  ));
}

}


/// Adds pattern-matching-related methods to [Publication].
extension PublicationPatterns on Publication {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Publication value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Publication() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Publication value)  $default,){
final _that = this;
switch (_that) {
case _Publication():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Publication value)?  $default,){
final _that = this;
switch (_that) {
case _Publication() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool canPublish,  List<PublicationRequirement> requirements,  int failedSources,  int pendingMcpServers,  int catalogReview,  DateTime? publishedAt,  List<AttentionReason> attention)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Publication() when $default != null:
return $default(_that.canPublish,_that.requirements,_that.failedSources,_that.pendingMcpServers,_that.catalogReview,_that.publishedAt,_that.attention);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool canPublish,  List<PublicationRequirement> requirements,  int failedSources,  int pendingMcpServers,  int catalogReview,  DateTime? publishedAt,  List<AttentionReason> attention)  $default,) {final _that = this;
switch (_that) {
case _Publication():
return $default(_that.canPublish,_that.requirements,_that.failedSources,_that.pendingMcpServers,_that.catalogReview,_that.publishedAt,_that.attention);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool canPublish,  List<PublicationRequirement> requirements,  int failedSources,  int pendingMcpServers,  int catalogReview,  DateTime? publishedAt,  List<AttentionReason> attention)?  $default,) {final _that = this;
switch (_that) {
case _Publication() when $default != null:
return $default(_that.canPublish,_that.requirements,_that.failedSources,_that.pendingMcpServers,_that.catalogReview,_that.publishedAt,_that.attention);case _:
  return null;

}
}

}

/// @nodoc


class _Publication extends Publication {
  const _Publication({required this.canPublish, final  List<PublicationRequirement> requirements = const [], this.failedSources = 0, this.pendingMcpServers = 0, this.catalogReview = 0, this.publishedAt, final  List<AttentionReason> attention = const []}): _requirements = requirements,_attention = attention,super._();
  

@override final  bool canPublish;
 final  List<PublicationRequirement> _requirements;
@override@JsonKey() List<PublicationRequirement> get requirements {
  if (_requirements is EqualUnmodifiableListView) return _requirements;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_requirements);
}

/// CA-15: avisos que no bloquean.
@override@JsonKey() final  int failedSources;
@override@JsonKey() final  int pendingMcpServers;
/// Spec 011 (P5): duplicados y conflictos del catálogo sin resolver; no bloquean.
@override@JsonKey() final  int catalogReview;
/// CA-16: fecha de la última publicación (se conserva al despublicar).
@override final  DateTime? publishedAt;
 final  List<AttentionReason> _attention;
@override@JsonKey() List<AttentionReason> get attention {
  if (_attention is EqualUnmodifiableListView) return _attention;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attention);
}


/// Create a copy of Publication
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PublicationCopyWith<_Publication> get copyWith => __$PublicationCopyWithImpl<_Publication>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Publication&&(identical(other.canPublish, canPublish) || other.canPublish == canPublish)&&const DeepCollectionEquality().equals(other._requirements, _requirements)&&(identical(other.failedSources, failedSources) || other.failedSources == failedSources)&&(identical(other.pendingMcpServers, pendingMcpServers) || other.pendingMcpServers == pendingMcpServers)&&(identical(other.catalogReview, catalogReview) || other.catalogReview == catalogReview)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&const DeepCollectionEquality().equals(other._attention, _attention));
}


@override
int get hashCode => Object.hash(runtimeType,canPublish,const DeepCollectionEquality().hash(_requirements),failedSources,pendingMcpServers,catalogReview,publishedAt,const DeepCollectionEquality().hash(_attention));

@override
String toString() {
  return 'Publication(canPublish: $canPublish, requirements: $requirements, failedSources: $failedSources, pendingMcpServers: $pendingMcpServers, catalogReview: $catalogReview, publishedAt: $publishedAt, attention: $attention)';
}


}

/// @nodoc
abstract mixin class _$PublicationCopyWith<$Res> implements $PublicationCopyWith<$Res> {
  factory _$PublicationCopyWith(_Publication value, $Res Function(_Publication) _then) = __$PublicationCopyWithImpl;
@override @useResult
$Res call({
 bool canPublish, List<PublicationRequirement> requirements, int failedSources, int pendingMcpServers, int catalogReview, DateTime? publishedAt, List<AttentionReason> attention
});




}
/// @nodoc
class __$PublicationCopyWithImpl<$Res>
    implements _$PublicationCopyWith<$Res> {
  __$PublicationCopyWithImpl(this._self, this._then);

  final _Publication _self;
  final $Res Function(_Publication) _then;

/// Create a copy of Publication
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? canPublish = null,Object? requirements = null,Object? failedSources = null,Object? pendingMcpServers = null,Object? catalogReview = null,Object? publishedAt = freezed,Object? attention = null,}) {
  return _then(_Publication(
canPublish: null == canPublish ? _self.canPublish : canPublish // ignore: cast_nullable_to_non_nullable
as bool,requirements: null == requirements ? _self._requirements : requirements // ignore: cast_nullable_to_non_nullable
as List<PublicationRequirement>,failedSources: null == failedSources ? _self.failedSources : failedSources // ignore: cast_nullable_to_non_nullable
as int,pendingMcpServers: null == pendingMcpServers ? _self.pendingMcpServers : pendingMcpServers // ignore: cast_nullable_to_non_nullable
as int,catalogReview: null == catalogReview ? _self.catalogReview : catalogReview // ignore: cast_nullable_to_non_nullable
as int,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,attention: null == attention ? _self._attention : attention // ignore: cast_nullable_to_non_nullable
as List<AttentionReason>,
  ));
}


}

// dart format on
