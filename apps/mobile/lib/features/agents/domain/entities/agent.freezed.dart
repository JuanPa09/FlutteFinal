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

 String get id; String get name; AgentStatus get status; int get sourceCount; DateTime get updatedAt; String? get description;/// Spec 003: tipo efectivo (null hasta el primer análisis).
 AgentType? get effectiveType;/// Spec 003: fuentes o análisis en curso (la lista se consulta mientras sea true).
 bool get processing;/// Spec 004: versión de la imagen; null = iniciales (CA-10).
 String? get avatarVersion;/// Spec 004, RN-4.8: motivos de "Necesita atención".
 List<AttentionReason> get attention;
/// Create a copy of AgentSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentSummaryCopyWith<AgentSummary> get copyWith => _$AgentSummaryCopyWithImpl<AgentSummary>(this as AgentSummary, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.sourceCount, sourceCount) || other.sourceCount == sourceCount)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.description, description) || other.description == description)&&(identical(other.effectiveType, effectiveType) || other.effectiveType == effectiveType)&&(identical(other.processing, processing) || other.processing == processing)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion)&&const DeepCollectionEquality().equals(other.attention, attention));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,status,sourceCount,updatedAt,description,effectiveType,processing,avatarVersion,const DeepCollectionEquality().hash(attention));

@override
String toString() {
  return 'AgentSummary(id: $id, name: $name, status: $status, sourceCount: $sourceCount, updatedAt: $updatedAt, description: $description, effectiveType: $effectiveType, processing: $processing, avatarVersion: $avatarVersion, attention: $attention)';
}


}

/// @nodoc
abstract mixin class $AgentSummaryCopyWith<$Res>  {
  factory $AgentSummaryCopyWith(AgentSummary value, $Res Function(AgentSummary) _then) = _$AgentSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String name, AgentStatus status, int sourceCount, DateTime updatedAt, String? description, AgentType? effectiveType, bool processing, String? avatarVersion, List<AttentionReason> attention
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = null,Object? sourceCount = null,Object? updatedAt = null,Object? description = freezed,Object? effectiveType = freezed,Object? processing = null,Object? avatarVersion = freezed,Object? attention = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AgentStatus,sourceCount: null == sourceCount ? _self.sourceCount : sourceCount // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,effectiveType: freezed == effectiveType ? _self.effectiveType : effectiveType // ignore: cast_nullable_to_non_nullable
as AgentType?,processing: null == processing ? _self.processing : processing // ignore: cast_nullable_to_non_nullable
as bool,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,attention: null == attention ? _self.attention : attention // ignore: cast_nullable_to_non_nullable
as List<AttentionReason>,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  AgentStatus status,  int sourceCount,  DateTime updatedAt,  String? description,  AgentType? effectiveType,  bool processing,  String? avatarVersion,  List<AttentionReason> attention)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentSummary() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  AgentStatus status,  int sourceCount,  DateTime updatedAt,  String? description,  AgentType? effectiveType,  bool processing,  String? avatarVersion,  List<AttentionReason> attention)  $default,) {final _that = this;
switch (_that) {
case _AgentSummary():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  AgentStatus status,  int sourceCount,  DateTime updatedAt,  String? description,  AgentType? effectiveType,  bool processing,  String? avatarVersion,  List<AttentionReason> attention)?  $default,) {final _that = this;
switch (_that) {
case _AgentSummary() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.sourceCount,_that.updatedAt,_that.description,_that.effectiveType,_that.processing,_that.avatarVersion,_that.attention);case _:
  return null;

}
}

}

/// @nodoc


class _AgentSummary extends AgentSummary {
  const _AgentSummary({required this.id, required this.name, required this.status, required this.sourceCount, required this.updatedAt, this.description, this.effectiveType, this.processing = false, this.avatarVersion, final  List<AttentionReason> attention = const []}): _attention = attention,super._();
  

@override final  String id;
@override final  String name;
@override final  AgentStatus status;
@override final  int sourceCount;
@override final  DateTime updatedAt;
@override final  String? description;
/// Spec 003: tipo efectivo (null hasta el primer análisis).
@override final  AgentType? effectiveType;
/// Spec 003: fuentes o análisis en curso (la lista se consulta mientras sea true).
@override@JsonKey() final  bool processing;
/// Spec 004: versión de la imagen; null = iniciales (CA-10).
@override final  String? avatarVersion;
/// Spec 004, RN-4.8: motivos de "Necesita atención".
 final  List<AttentionReason> _attention;
/// Spec 004, RN-4.8: motivos de "Necesita atención".
@override@JsonKey() List<AttentionReason> get attention {
  if (_attention is EqualUnmodifiableListView) return _attention;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attention);
}


/// Create a copy of AgentSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentSummaryCopyWith<_AgentSummary> get copyWith => __$AgentSummaryCopyWithImpl<_AgentSummary>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.sourceCount, sourceCount) || other.sourceCount == sourceCount)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.description, description) || other.description == description)&&(identical(other.effectiveType, effectiveType) || other.effectiveType == effectiveType)&&(identical(other.processing, processing) || other.processing == processing)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion)&&const DeepCollectionEquality().equals(other._attention, _attention));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,status,sourceCount,updatedAt,description,effectiveType,processing,avatarVersion,const DeepCollectionEquality().hash(_attention));

@override
String toString() {
  return 'AgentSummary(id: $id, name: $name, status: $status, sourceCount: $sourceCount, updatedAt: $updatedAt, description: $description, effectiveType: $effectiveType, processing: $processing, avatarVersion: $avatarVersion, attention: $attention)';
}


}

/// @nodoc
abstract mixin class _$AgentSummaryCopyWith<$Res> implements $AgentSummaryCopyWith<$Res> {
  factory _$AgentSummaryCopyWith(_AgentSummary value, $Res Function(_AgentSummary) _then) = __$AgentSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, AgentStatus status, int sourceCount, DateTime updatedAt, String? description, AgentType? effectiveType, bool processing, String? avatarVersion, List<AttentionReason> attention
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = null,Object? sourceCount = null,Object? updatedAt = null,Object? description = freezed,Object? effectiveType = freezed,Object? processing = null,Object? avatarVersion = freezed,Object? attention = null,}) {
  return _then(_AgentSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AgentStatus,sourceCount: null == sourceCount ? _self.sourceCount : sourceCount // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,effectiveType: freezed == effectiveType ? _self.effectiveType : effectiveType // ignore: cast_nullable_to_non_nullable
as AgentType?,processing: null == processing ? _self.processing : processing // ignore: cast_nullable_to_non_nullable
as bool,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,attention: null == attention ? _self._attention : attention // ignore: cast_nullable_to_non_nullable
as List<AttentionReason>,
  ));
}


}

/// @nodoc
mixin _$AgentDetail {

 String get id; String get name; AgentStatus get status; DateTime get createdAt; DateTime get updatedAt; List<Source> get sources; String? get description;/// Spec 003
 AgentType? get effectiveType; bool get processing; AgentAnalysis get analysis;/// Spec 004
 String? get avatarVersion; List<AttentionReason> get attention; AgentConfig get config; Publication get publication;/// Spec 009 (CA-14): pedidos Pendientes, Confirmados o Enviados.
 int get undeliveredOrders;
/// Create a copy of AgentDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentDetailCopyWith<AgentDetail> get copyWith => _$AgentDetailCopyWithImpl<AgentDetail>(this as AgentDetail, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentDetail&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.sources, sources)&&(identical(other.description, description) || other.description == description)&&(identical(other.effectiveType, effectiveType) || other.effectiveType == effectiveType)&&(identical(other.processing, processing) || other.processing == processing)&&(identical(other.analysis, analysis) || other.analysis == analysis)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion)&&const DeepCollectionEquality().equals(other.attention, attention)&&(identical(other.config, config) || other.config == config)&&(identical(other.publication, publication) || other.publication == publication)&&(identical(other.undeliveredOrders, undeliveredOrders) || other.undeliveredOrders == undeliveredOrders));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,status,createdAt,updatedAt,const DeepCollectionEquality().hash(sources),description,effectiveType,processing,analysis,avatarVersion,const DeepCollectionEquality().hash(attention),config,publication,undeliveredOrders);

@override
String toString() {
  return 'AgentDetail(id: $id, name: $name, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, sources: $sources, description: $description, effectiveType: $effectiveType, processing: $processing, analysis: $analysis, avatarVersion: $avatarVersion, attention: $attention, config: $config, publication: $publication, undeliveredOrders: $undeliveredOrders)';
}


}

/// @nodoc
abstract mixin class $AgentDetailCopyWith<$Res>  {
  factory $AgentDetailCopyWith(AgentDetail value, $Res Function(AgentDetail) _then) = _$AgentDetailCopyWithImpl;
@useResult
$Res call({
 String id, String name, AgentStatus status, DateTime createdAt, DateTime updatedAt, List<Source> sources, String? description, AgentType? effectiveType, bool processing, AgentAnalysis analysis, String? avatarVersion, List<AttentionReason> attention, AgentConfig config, Publication publication, int undeliveredOrders
});


$AgentAnalysisCopyWith<$Res> get analysis;$AgentConfigCopyWith<$Res> get config;$PublicationCopyWith<$Res> get publication;

}
/// @nodoc
class _$AgentDetailCopyWithImpl<$Res>
    implements $AgentDetailCopyWith<$Res> {
  _$AgentDetailCopyWithImpl(this._self, this._then);

  final AgentDetail _self;
  final $Res Function(AgentDetail) _then;

/// Create a copy of AgentDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? sources = null,Object? description = freezed,Object? effectiveType = freezed,Object? processing = null,Object? analysis = null,Object? avatarVersion = freezed,Object? attention = null,Object? config = null,Object? publication = null,Object? undeliveredOrders = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AgentStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as List<Source>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,effectiveType: freezed == effectiveType ? _self.effectiveType : effectiveType // ignore: cast_nullable_to_non_nullable
as AgentType?,processing: null == processing ? _self.processing : processing // ignore: cast_nullable_to_non_nullable
as bool,analysis: null == analysis ? _self.analysis : analysis // ignore: cast_nullable_to_non_nullable
as AgentAnalysis,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,attention: null == attention ? _self.attention : attention // ignore: cast_nullable_to_non_nullable
as List<AttentionReason>,config: null == config ? _self.config : config // ignore: cast_nullable_to_non_nullable
as AgentConfig,publication: null == publication ? _self.publication : publication // ignore: cast_nullable_to_non_nullable
as Publication,undeliveredOrders: null == undeliveredOrders ? _self.undeliveredOrders : undeliveredOrders // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of AgentDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgentAnalysisCopyWith<$Res> get analysis {
  
  return $AgentAnalysisCopyWith<$Res>(_self.analysis, (value) {
    return _then(_self.copyWith(analysis: value));
  });
}/// Create a copy of AgentDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgentConfigCopyWith<$Res> get config {
  
  return $AgentConfigCopyWith<$Res>(_self.config, (value) {
    return _then(_self.copyWith(config: value));
  });
}/// Create a copy of AgentDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PublicationCopyWith<$Res> get publication {
  
  return $PublicationCopyWith<$Res>(_self.publication, (value) {
    return _then(_self.copyWith(publication: value));
  });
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  AgentStatus status,  DateTime createdAt,  DateTime updatedAt,  List<Source> sources,  String? description,  AgentType? effectiveType,  bool processing,  AgentAnalysis analysis,  String? avatarVersion,  List<AttentionReason> attention,  AgentConfig config,  Publication publication,  int undeliveredOrders)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentDetail() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.createdAt,_that.updatedAt,_that.sources,_that.description,_that.effectiveType,_that.processing,_that.analysis,_that.avatarVersion,_that.attention,_that.config,_that.publication,_that.undeliveredOrders);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  AgentStatus status,  DateTime createdAt,  DateTime updatedAt,  List<Source> sources,  String? description,  AgentType? effectiveType,  bool processing,  AgentAnalysis analysis,  String? avatarVersion,  List<AttentionReason> attention,  AgentConfig config,  Publication publication,  int undeliveredOrders)  $default,) {final _that = this;
switch (_that) {
case _AgentDetail():
return $default(_that.id,_that.name,_that.status,_that.createdAt,_that.updatedAt,_that.sources,_that.description,_that.effectiveType,_that.processing,_that.analysis,_that.avatarVersion,_that.attention,_that.config,_that.publication,_that.undeliveredOrders);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  AgentStatus status,  DateTime createdAt,  DateTime updatedAt,  List<Source> sources,  String? description,  AgentType? effectiveType,  bool processing,  AgentAnalysis analysis,  String? avatarVersion,  List<AttentionReason> attention,  AgentConfig config,  Publication publication,  int undeliveredOrders)?  $default,) {final _that = this;
switch (_that) {
case _AgentDetail() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.createdAt,_that.updatedAt,_that.sources,_that.description,_that.effectiveType,_that.processing,_that.analysis,_that.avatarVersion,_that.attention,_that.config,_that.publication,_that.undeliveredOrders);case _:
  return null;

}
}

}

/// @nodoc


class _AgentDetail extends AgentDetail {
  const _AgentDetail({required this.id, required this.name, required this.status, required this.createdAt, required this.updatedAt, required final  List<Source> sources, this.description, this.effectiveType, this.processing = false, this.analysis = AgentAnalysis.empty, this.avatarVersion, final  List<AttentionReason> attention = const [], this.config = AgentConfig.empty, this.publication = Publication.empty, this.undeliveredOrders = 0}): _sources = sources,_attention = attention,super._();
  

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
/// Spec 003
@override final  AgentType? effectiveType;
@override@JsonKey() final  bool processing;
@override@JsonKey() final  AgentAnalysis analysis;
/// Spec 004
@override final  String? avatarVersion;
 final  List<AttentionReason> _attention;
@override@JsonKey() List<AttentionReason> get attention {
  if (_attention is EqualUnmodifiableListView) return _attention;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attention);
}

@override@JsonKey() final  AgentConfig config;
@override@JsonKey() final  Publication publication;
/// Spec 009 (CA-14): pedidos Pendientes, Confirmados o Enviados.
@override@JsonKey() final  int undeliveredOrders;

/// Create a copy of AgentDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentDetailCopyWith<_AgentDetail> get copyWith => __$AgentDetailCopyWithImpl<_AgentDetail>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentDetail&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other._sources, _sources)&&(identical(other.description, description) || other.description == description)&&(identical(other.effectiveType, effectiveType) || other.effectiveType == effectiveType)&&(identical(other.processing, processing) || other.processing == processing)&&(identical(other.analysis, analysis) || other.analysis == analysis)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion)&&const DeepCollectionEquality().equals(other._attention, _attention)&&(identical(other.config, config) || other.config == config)&&(identical(other.publication, publication) || other.publication == publication)&&(identical(other.undeliveredOrders, undeliveredOrders) || other.undeliveredOrders == undeliveredOrders));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,status,createdAt,updatedAt,const DeepCollectionEquality().hash(_sources),description,effectiveType,processing,analysis,avatarVersion,const DeepCollectionEquality().hash(_attention),config,publication,undeliveredOrders);

@override
String toString() {
  return 'AgentDetail(id: $id, name: $name, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, sources: $sources, description: $description, effectiveType: $effectiveType, processing: $processing, analysis: $analysis, avatarVersion: $avatarVersion, attention: $attention, config: $config, publication: $publication, undeliveredOrders: $undeliveredOrders)';
}


}

/// @nodoc
abstract mixin class _$AgentDetailCopyWith<$Res> implements $AgentDetailCopyWith<$Res> {
  factory _$AgentDetailCopyWith(_AgentDetail value, $Res Function(_AgentDetail) _then) = __$AgentDetailCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, AgentStatus status, DateTime createdAt, DateTime updatedAt, List<Source> sources, String? description, AgentType? effectiveType, bool processing, AgentAnalysis analysis, String? avatarVersion, List<AttentionReason> attention, AgentConfig config, Publication publication, int undeliveredOrders
});


@override $AgentAnalysisCopyWith<$Res> get analysis;@override $AgentConfigCopyWith<$Res> get config;@override $PublicationCopyWith<$Res> get publication;

}
/// @nodoc
class __$AgentDetailCopyWithImpl<$Res>
    implements _$AgentDetailCopyWith<$Res> {
  __$AgentDetailCopyWithImpl(this._self, this._then);

  final _AgentDetail _self;
  final $Res Function(_AgentDetail) _then;

/// Create a copy of AgentDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? sources = null,Object? description = freezed,Object? effectiveType = freezed,Object? processing = null,Object? analysis = null,Object? avatarVersion = freezed,Object? attention = null,Object? config = null,Object? publication = null,Object? undeliveredOrders = null,}) {
  return _then(_AgentDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AgentStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,sources: null == sources ? _self._sources : sources // ignore: cast_nullable_to_non_nullable
as List<Source>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,effectiveType: freezed == effectiveType ? _self.effectiveType : effectiveType // ignore: cast_nullable_to_non_nullable
as AgentType?,processing: null == processing ? _self.processing : processing // ignore: cast_nullable_to_non_nullable
as bool,analysis: null == analysis ? _self.analysis : analysis // ignore: cast_nullable_to_non_nullable
as AgentAnalysis,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,attention: null == attention ? _self._attention : attention // ignore: cast_nullable_to_non_nullable
as List<AttentionReason>,config: null == config ? _self.config : config // ignore: cast_nullable_to_non_nullable
as AgentConfig,publication: null == publication ? _self.publication : publication // ignore: cast_nullable_to_non_nullable
as Publication,undeliveredOrders: null == undeliveredOrders ? _self.undeliveredOrders : undeliveredOrders // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of AgentDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgentAnalysisCopyWith<$Res> get analysis {
  
  return $AgentAnalysisCopyWith<$Res>(_self.analysis, (value) {
    return _then(_self.copyWith(analysis: value));
  });
}/// Create a copy of AgentDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgentConfigCopyWith<$Res> get config {
  
  return $AgentConfigCopyWith<$Res>(_self.config, (value) {
    return _then(_self.copyWith(config: value));
  });
}/// Create a copy of AgentDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PublicationCopyWith<$Res> get publication {
  
  return $PublicationCopyWith<$Res>(_self.publication, (value) {
    return _then(_self.copyWith(publication: value));
  });
}
}

// dart format on
