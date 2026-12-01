// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agent_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AgentConfig {

/// La que se usa si [welcomeMessage] es null (CA-2). La calcula el servidor con el nombre.
 String get defaultWelcomeMessage; String? get welcomeMessage; AgentTone get tone;/// Nunca se muestra a los consumidores (CA-21).
 String? get extraInstructions; List<String> get suggestedQuestions; String? get fallbackContact;
/// Create a copy of AgentConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentConfigCopyWith<AgentConfig> get copyWith => _$AgentConfigCopyWithImpl<AgentConfig>(this as AgentConfig, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentConfig&&(identical(other.defaultWelcomeMessage, defaultWelcomeMessage) || other.defaultWelcomeMessage == defaultWelcomeMessage)&&(identical(other.welcomeMessage, welcomeMessage) || other.welcomeMessage == welcomeMessage)&&(identical(other.tone, tone) || other.tone == tone)&&(identical(other.extraInstructions, extraInstructions) || other.extraInstructions == extraInstructions)&&const DeepCollectionEquality().equals(other.suggestedQuestions, suggestedQuestions)&&(identical(other.fallbackContact, fallbackContact) || other.fallbackContact == fallbackContact));
}


@override
int get hashCode => Object.hash(runtimeType,defaultWelcomeMessage,welcomeMessage,tone,extraInstructions,const DeepCollectionEquality().hash(suggestedQuestions),fallbackContact);

@override
String toString() {
  return 'AgentConfig(defaultWelcomeMessage: $defaultWelcomeMessage, welcomeMessage: $welcomeMessage, tone: $tone, extraInstructions: $extraInstructions, suggestedQuestions: $suggestedQuestions, fallbackContact: $fallbackContact)';
}


}

/// @nodoc
abstract mixin class $AgentConfigCopyWith<$Res>  {
  factory $AgentConfigCopyWith(AgentConfig value, $Res Function(AgentConfig) _then) = _$AgentConfigCopyWithImpl;
@useResult
$Res call({
 String defaultWelcomeMessage, String? welcomeMessage, AgentTone tone, String? extraInstructions, List<String> suggestedQuestions, String? fallbackContact
});




}
/// @nodoc
class _$AgentConfigCopyWithImpl<$Res>
    implements $AgentConfigCopyWith<$Res> {
  _$AgentConfigCopyWithImpl(this._self, this._then);

  final AgentConfig _self;
  final $Res Function(AgentConfig) _then;

/// Create a copy of AgentConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? defaultWelcomeMessage = null,Object? welcomeMessage = freezed,Object? tone = null,Object? extraInstructions = freezed,Object? suggestedQuestions = null,Object? fallbackContact = freezed,}) {
  return _then(_self.copyWith(
defaultWelcomeMessage: null == defaultWelcomeMessage ? _self.defaultWelcomeMessage : defaultWelcomeMessage // ignore: cast_nullable_to_non_nullable
as String,welcomeMessage: freezed == welcomeMessage ? _self.welcomeMessage : welcomeMessage // ignore: cast_nullable_to_non_nullable
as String?,tone: null == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as AgentTone,extraInstructions: freezed == extraInstructions ? _self.extraInstructions : extraInstructions // ignore: cast_nullable_to_non_nullable
as String?,suggestedQuestions: null == suggestedQuestions ? _self.suggestedQuestions : suggestedQuestions // ignore: cast_nullable_to_non_nullable
as List<String>,fallbackContact: freezed == fallbackContact ? _self.fallbackContact : fallbackContact // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AgentConfig].
extension AgentConfigPatterns on AgentConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgentConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgentConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgentConfig value)  $default,){
final _that = this;
switch (_that) {
case _AgentConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgentConfig value)?  $default,){
final _that = this;
switch (_that) {
case _AgentConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String defaultWelcomeMessage,  String? welcomeMessage,  AgentTone tone,  String? extraInstructions,  List<String> suggestedQuestions,  String? fallbackContact)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentConfig() when $default != null:
return $default(_that.defaultWelcomeMessage,_that.welcomeMessage,_that.tone,_that.extraInstructions,_that.suggestedQuestions,_that.fallbackContact);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String defaultWelcomeMessage,  String? welcomeMessage,  AgentTone tone,  String? extraInstructions,  List<String> suggestedQuestions,  String? fallbackContact)  $default,) {final _that = this;
switch (_that) {
case _AgentConfig():
return $default(_that.defaultWelcomeMessage,_that.welcomeMessage,_that.tone,_that.extraInstructions,_that.suggestedQuestions,_that.fallbackContact);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String defaultWelcomeMessage,  String? welcomeMessage,  AgentTone tone,  String? extraInstructions,  List<String> suggestedQuestions,  String? fallbackContact)?  $default,) {final _that = this;
switch (_that) {
case _AgentConfig() when $default != null:
return $default(_that.defaultWelcomeMessage,_that.welcomeMessage,_that.tone,_that.extraInstructions,_that.suggestedQuestions,_that.fallbackContact);case _:
  return null;

}
}

}

/// @nodoc


class _AgentConfig extends AgentConfig {
  const _AgentConfig({required this.defaultWelcomeMessage, this.welcomeMessage, this.tone = AgentTone.professional, this.extraInstructions, final  List<String> suggestedQuestions = const [], this.fallbackContact}): _suggestedQuestions = suggestedQuestions,super._();
  

/// La que se usa si [welcomeMessage] es null (CA-2). La calcula el servidor con el nombre.
@override final  String defaultWelcomeMessage;
@override final  String? welcomeMessage;
@override@JsonKey() final  AgentTone tone;
/// Nunca se muestra a los consumidores (CA-21).
@override final  String? extraInstructions;
 final  List<String> _suggestedQuestions;
@override@JsonKey() List<String> get suggestedQuestions {
  if (_suggestedQuestions is EqualUnmodifiableListView) return _suggestedQuestions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_suggestedQuestions);
}

@override final  String? fallbackContact;

/// Create a copy of AgentConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentConfigCopyWith<_AgentConfig> get copyWith => __$AgentConfigCopyWithImpl<_AgentConfig>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentConfig&&(identical(other.defaultWelcomeMessage, defaultWelcomeMessage) || other.defaultWelcomeMessage == defaultWelcomeMessage)&&(identical(other.welcomeMessage, welcomeMessage) || other.welcomeMessage == welcomeMessage)&&(identical(other.tone, tone) || other.tone == tone)&&(identical(other.extraInstructions, extraInstructions) || other.extraInstructions == extraInstructions)&&const DeepCollectionEquality().equals(other._suggestedQuestions, _suggestedQuestions)&&(identical(other.fallbackContact, fallbackContact) || other.fallbackContact == fallbackContact));
}


@override
int get hashCode => Object.hash(runtimeType,defaultWelcomeMessage,welcomeMessage,tone,extraInstructions,const DeepCollectionEquality().hash(_suggestedQuestions),fallbackContact);

@override
String toString() {
  return 'AgentConfig(defaultWelcomeMessage: $defaultWelcomeMessage, welcomeMessage: $welcomeMessage, tone: $tone, extraInstructions: $extraInstructions, suggestedQuestions: $suggestedQuestions, fallbackContact: $fallbackContact)';
}


}

/// @nodoc
abstract mixin class _$AgentConfigCopyWith<$Res> implements $AgentConfigCopyWith<$Res> {
  factory _$AgentConfigCopyWith(_AgentConfig value, $Res Function(_AgentConfig) _then) = __$AgentConfigCopyWithImpl;
@override @useResult
$Res call({
 String defaultWelcomeMessage, String? welcomeMessage, AgentTone tone, String? extraInstructions, List<String> suggestedQuestions, String? fallbackContact
});




}
/// @nodoc
class __$AgentConfigCopyWithImpl<$Res>
    implements _$AgentConfigCopyWith<$Res> {
  __$AgentConfigCopyWithImpl(this._self, this._then);

  final _AgentConfig _self;
  final $Res Function(_AgentConfig) _then;

/// Create a copy of AgentConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? defaultWelcomeMessage = null,Object? welcomeMessage = freezed,Object? tone = null,Object? extraInstructions = freezed,Object? suggestedQuestions = null,Object? fallbackContact = freezed,}) {
  return _then(_AgentConfig(
defaultWelcomeMessage: null == defaultWelcomeMessage ? _self.defaultWelcomeMessage : defaultWelcomeMessage // ignore: cast_nullable_to_non_nullable
as String,welcomeMessage: freezed == welcomeMessage ? _self.welcomeMessage : welcomeMessage // ignore: cast_nullable_to_non_nullable
as String?,tone: null == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as AgentTone,extraInstructions: freezed == extraInstructions ? _self.extraInstructions : extraInstructions // ignore: cast_nullable_to_non_nullable
as String?,suggestedQuestions: null == suggestedQuestions ? _self._suggestedQuestions : suggestedQuestions // ignore: cast_nullable_to_non_nullable
as List<String>,fallbackContact: freezed == fallbackContact ? _self.fallbackContact : fallbackContact // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$AgentConfigInput {

 String? get welcomeMessage; AgentTone get tone; String? get extraInstructions; List<String> get suggestedQuestions; String? get fallbackContact;
/// Create a copy of AgentConfigInput
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentConfigInputCopyWith<AgentConfigInput> get copyWith => _$AgentConfigInputCopyWithImpl<AgentConfigInput>(this as AgentConfigInput, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentConfigInput&&(identical(other.welcomeMessage, welcomeMessage) || other.welcomeMessage == welcomeMessage)&&(identical(other.tone, tone) || other.tone == tone)&&(identical(other.extraInstructions, extraInstructions) || other.extraInstructions == extraInstructions)&&const DeepCollectionEquality().equals(other.suggestedQuestions, suggestedQuestions)&&(identical(other.fallbackContact, fallbackContact) || other.fallbackContact == fallbackContact));
}


@override
int get hashCode => Object.hash(runtimeType,welcomeMessage,tone,extraInstructions,const DeepCollectionEquality().hash(suggestedQuestions),fallbackContact);

@override
String toString() {
  return 'AgentConfigInput(welcomeMessage: $welcomeMessage, tone: $tone, extraInstructions: $extraInstructions, suggestedQuestions: $suggestedQuestions, fallbackContact: $fallbackContact)';
}


}

/// @nodoc
abstract mixin class $AgentConfigInputCopyWith<$Res>  {
  factory $AgentConfigInputCopyWith(AgentConfigInput value, $Res Function(AgentConfigInput) _then) = _$AgentConfigInputCopyWithImpl;
@useResult
$Res call({
 String? welcomeMessage, AgentTone tone, String? extraInstructions, List<String> suggestedQuestions, String? fallbackContact
});




}
/// @nodoc
class _$AgentConfigInputCopyWithImpl<$Res>
    implements $AgentConfigInputCopyWith<$Res> {
  _$AgentConfigInputCopyWithImpl(this._self, this._then);

  final AgentConfigInput _self;
  final $Res Function(AgentConfigInput) _then;

/// Create a copy of AgentConfigInput
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? welcomeMessage = freezed,Object? tone = null,Object? extraInstructions = freezed,Object? suggestedQuestions = null,Object? fallbackContact = freezed,}) {
  return _then(_self.copyWith(
welcomeMessage: freezed == welcomeMessage ? _self.welcomeMessage : welcomeMessage // ignore: cast_nullable_to_non_nullable
as String?,tone: null == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as AgentTone,extraInstructions: freezed == extraInstructions ? _self.extraInstructions : extraInstructions // ignore: cast_nullable_to_non_nullable
as String?,suggestedQuestions: null == suggestedQuestions ? _self.suggestedQuestions : suggestedQuestions // ignore: cast_nullable_to_non_nullable
as List<String>,fallbackContact: freezed == fallbackContact ? _self.fallbackContact : fallbackContact // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AgentConfigInput].
extension AgentConfigInputPatterns on AgentConfigInput {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgentConfigInput value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgentConfigInput() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgentConfigInput value)  $default,){
final _that = this;
switch (_that) {
case _AgentConfigInput():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgentConfigInput value)?  $default,){
final _that = this;
switch (_that) {
case _AgentConfigInput() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? welcomeMessage,  AgentTone tone,  String? extraInstructions,  List<String> suggestedQuestions,  String? fallbackContact)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentConfigInput() when $default != null:
return $default(_that.welcomeMessage,_that.tone,_that.extraInstructions,_that.suggestedQuestions,_that.fallbackContact);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? welcomeMessage,  AgentTone tone,  String? extraInstructions,  List<String> suggestedQuestions,  String? fallbackContact)  $default,) {final _that = this;
switch (_that) {
case _AgentConfigInput():
return $default(_that.welcomeMessage,_that.tone,_that.extraInstructions,_that.suggestedQuestions,_that.fallbackContact);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? welcomeMessage,  AgentTone tone,  String? extraInstructions,  List<String> suggestedQuestions,  String? fallbackContact)?  $default,) {final _that = this;
switch (_that) {
case _AgentConfigInput() when $default != null:
return $default(_that.welcomeMessage,_that.tone,_that.extraInstructions,_that.suggestedQuestions,_that.fallbackContact);case _:
  return null;

}
}

}

/// @nodoc


class _AgentConfigInput implements AgentConfigInput {
  const _AgentConfigInput({this.welcomeMessage, this.tone = AgentTone.professional, this.extraInstructions, final  List<String> suggestedQuestions = const [], this.fallbackContact}): _suggestedQuestions = suggestedQuestions;
  

@override final  String? welcomeMessage;
@override@JsonKey() final  AgentTone tone;
@override final  String? extraInstructions;
 final  List<String> _suggestedQuestions;
@override@JsonKey() List<String> get suggestedQuestions {
  if (_suggestedQuestions is EqualUnmodifiableListView) return _suggestedQuestions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_suggestedQuestions);
}

@override final  String? fallbackContact;

/// Create a copy of AgentConfigInput
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentConfigInputCopyWith<_AgentConfigInput> get copyWith => __$AgentConfigInputCopyWithImpl<_AgentConfigInput>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentConfigInput&&(identical(other.welcomeMessage, welcomeMessage) || other.welcomeMessage == welcomeMessage)&&(identical(other.tone, tone) || other.tone == tone)&&(identical(other.extraInstructions, extraInstructions) || other.extraInstructions == extraInstructions)&&const DeepCollectionEquality().equals(other._suggestedQuestions, _suggestedQuestions)&&(identical(other.fallbackContact, fallbackContact) || other.fallbackContact == fallbackContact));
}


@override
int get hashCode => Object.hash(runtimeType,welcomeMessage,tone,extraInstructions,const DeepCollectionEquality().hash(_suggestedQuestions),fallbackContact);

@override
String toString() {
  return 'AgentConfigInput(welcomeMessage: $welcomeMessage, tone: $tone, extraInstructions: $extraInstructions, suggestedQuestions: $suggestedQuestions, fallbackContact: $fallbackContact)';
}


}

/// @nodoc
abstract mixin class _$AgentConfigInputCopyWith<$Res> implements $AgentConfigInputCopyWith<$Res> {
  factory _$AgentConfigInputCopyWith(_AgentConfigInput value, $Res Function(_AgentConfigInput) _then) = __$AgentConfigInputCopyWithImpl;
@override @useResult
$Res call({
 String? welcomeMessage, AgentTone tone, String? extraInstructions, List<String> suggestedQuestions, String? fallbackContact
});




}
/// @nodoc
class __$AgentConfigInputCopyWithImpl<$Res>
    implements _$AgentConfigInputCopyWith<$Res> {
  __$AgentConfigInputCopyWithImpl(this._self, this._then);

  final _AgentConfigInput _self;
  final $Res Function(_AgentConfigInput) _then;

/// Create a copy of AgentConfigInput
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? welcomeMessage = freezed,Object? tone = null,Object? extraInstructions = freezed,Object? suggestedQuestions = null,Object? fallbackContact = freezed,}) {
  return _then(_AgentConfigInput(
welcomeMessage: freezed == welcomeMessage ? _self.welcomeMessage : welcomeMessage // ignore: cast_nullable_to_non_nullable
as String?,tone: null == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as AgentTone,extraInstructions: freezed == extraInstructions ? _self.extraInstructions : extraInstructions // ignore: cast_nullable_to_non_nullable
as String?,suggestedQuestions: null == suggestedQuestions ? _self._suggestedQuestions : suggestedQuestions // ignore: cast_nullable_to_non_nullable
as List<String>,fallbackContact: freezed == fallbackContact ? _self.fallbackContact : fallbackContact // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
