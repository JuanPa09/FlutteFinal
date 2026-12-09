// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChatAgentDto {

 String get id; String get name; String get welcomeMessage; String get businessName; bool get takesOrders; bool get available; List<String> get suggestedQuestions; String? get description; String? get avatarVersion;
/// Create a copy of ChatAgentDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatAgentDtoCopyWith<ChatAgentDto> get copyWith => _$ChatAgentDtoCopyWithImpl<ChatAgentDto>(this as ChatAgentDto, _$identity);

  /// Serializes this ChatAgentDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatAgentDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.welcomeMessage, welcomeMessage) || other.welcomeMessage == welcomeMessage)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.takesOrders, takesOrders) || other.takesOrders == takesOrders)&&(identical(other.available, available) || other.available == available)&&const DeepCollectionEquality().equals(other.suggestedQuestions, suggestedQuestions)&&(identical(other.description, description) || other.description == description)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,welcomeMessage,businessName,takesOrders,available,const DeepCollectionEquality().hash(suggestedQuestions),description,avatarVersion);

@override
String toString() {
  return 'ChatAgentDto(id: $id, name: $name, welcomeMessage: $welcomeMessage, businessName: $businessName, takesOrders: $takesOrders, available: $available, suggestedQuestions: $suggestedQuestions, description: $description, avatarVersion: $avatarVersion)';
}


}

/// @nodoc
abstract mixin class $ChatAgentDtoCopyWith<$Res>  {
  factory $ChatAgentDtoCopyWith(ChatAgentDto value, $Res Function(ChatAgentDto) _then) = _$ChatAgentDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String welcomeMessage, String businessName, bool takesOrders, bool available, List<String> suggestedQuestions, String? description, String? avatarVersion
});




}
/// @nodoc
class _$ChatAgentDtoCopyWithImpl<$Res>
    implements $ChatAgentDtoCopyWith<$Res> {
  _$ChatAgentDtoCopyWithImpl(this._self, this._then);

  final ChatAgentDto _self;
  final $Res Function(ChatAgentDto) _then;

/// Create a copy of ChatAgentDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? welcomeMessage = null,Object? businessName = null,Object? takesOrders = null,Object? available = null,Object? suggestedQuestions = null,Object? description = freezed,Object? avatarVersion = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,welcomeMessage: null == welcomeMessage ? _self.welcomeMessage : welcomeMessage // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,takesOrders: null == takesOrders ? _self.takesOrders : takesOrders // ignore: cast_nullable_to_non_nullable
as bool,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,suggestedQuestions: null == suggestedQuestions ? _self.suggestedQuestions : suggestedQuestions // ignore: cast_nullable_to_non_nullable
as List<String>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatAgentDto].
extension ChatAgentDtoPatterns on ChatAgentDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatAgentDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatAgentDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatAgentDto value)  $default,){
final _that = this;
switch (_that) {
case _ChatAgentDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatAgentDto value)?  $default,){
final _that = this;
switch (_that) {
case _ChatAgentDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String welcomeMessage,  String businessName,  bool takesOrders,  bool available,  List<String> suggestedQuestions,  String? description,  String? avatarVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatAgentDto() when $default != null:
return $default(_that.id,_that.name,_that.welcomeMessage,_that.businessName,_that.takesOrders,_that.available,_that.suggestedQuestions,_that.description,_that.avatarVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String welcomeMessage,  String businessName,  bool takesOrders,  bool available,  List<String> suggestedQuestions,  String? description,  String? avatarVersion)  $default,) {final _that = this;
switch (_that) {
case _ChatAgentDto():
return $default(_that.id,_that.name,_that.welcomeMessage,_that.businessName,_that.takesOrders,_that.available,_that.suggestedQuestions,_that.description,_that.avatarVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String welcomeMessage,  String businessName,  bool takesOrders,  bool available,  List<String> suggestedQuestions,  String? description,  String? avatarVersion)?  $default,) {final _that = this;
switch (_that) {
case _ChatAgentDto() when $default != null:
return $default(_that.id,_that.name,_that.welcomeMessage,_that.businessName,_that.takesOrders,_that.available,_that.suggestedQuestions,_that.description,_that.avatarVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatAgentDto extends ChatAgentDto {
  const _ChatAgentDto({required this.id, required this.name, required this.welcomeMessage, this.businessName = '', this.takesOrders = false, this.available = false, final  List<String> suggestedQuestions = const [], this.description, this.avatarVersion}): _suggestedQuestions = suggestedQuestions,super._();
  factory _ChatAgentDto.fromJson(Map<String, dynamic> json) => _$ChatAgentDtoFromJson(json);

@override final  String id;
@override final  String name;
@override final  String welcomeMessage;
@override@JsonKey() final  String businessName;
@override@JsonKey() final  bool takesOrders;
@override@JsonKey() final  bool available;
 final  List<String> _suggestedQuestions;
@override@JsonKey() List<String> get suggestedQuestions {
  if (_suggestedQuestions is EqualUnmodifiableListView) return _suggestedQuestions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_suggestedQuestions);
}

@override final  String? description;
@override final  String? avatarVersion;

/// Create a copy of ChatAgentDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatAgentDtoCopyWith<_ChatAgentDto> get copyWith => __$ChatAgentDtoCopyWithImpl<_ChatAgentDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatAgentDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatAgentDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.welcomeMessage, welcomeMessage) || other.welcomeMessage == welcomeMessage)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.takesOrders, takesOrders) || other.takesOrders == takesOrders)&&(identical(other.available, available) || other.available == available)&&const DeepCollectionEquality().equals(other._suggestedQuestions, _suggestedQuestions)&&(identical(other.description, description) || other.description == description)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,welcomeMessage,businessName,takesOrders,available,const DeepCollectionEquality().hash(_suggestedQuestions),description,avatarVersion);

@override
String toString() {
  return 'ChatAgentDto(id: $id, name: $name, welcomeMessage: $welcomeMessage, businessName: $businessName, takesOrders: $takesOrders, available: $available, suggestedQuestions: $suggestedQuestions, description: $description, avatarVersion: $avatarVersion)';
}


}

/// @nodoc
abstract mixin class _$ChatAgentDtoCopyWith<$Res> implements $ChatAgentDtoCopyWith<$Res> {
  factory _$ChatAgentDtoCopyWith(_ChatAgentDto value, $Res Function(_ChatAgentDto) _then) = __$ChatAgentDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String welcomeMessage, String businessName, bool takesOrders, bool available, List<String> suggestedQuestions, String? description, String? avatarVersion
});




}
/// @nodoc
class __$ChatAgentDtoCopyWithImpl<$Res>
    implements _$ChatAgentDtoCopyWith<$Res> {
  __$ChatAgentDtoCopyWithImpl(this._self, this._then);

  final _ChatAgentDto _self;
  final $Res Function(_ChatAgentDto) _then;

/// Create a copy of ChatAgentDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? welcomeMessage = null,Object? businessName = null,Object? takesOrders = null,Object? available = null,Object? suggestedQuestions = null,Object? description = freezed,Object? avatarVersion = freezed,}) {
  return _then(_ChatAgentDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,welcomeMessage: null == welcomeMessage ? _self.welcomeMessage : welcomeMessage // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,takesOrders: null == takesOrders ? _self.takesOrders : takesOrders // ignore: cast_nullable_to_non_nullable
as bool,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,suggestedQuestions: null == suggestedQuestions ? _self._suggestedQuestions : suggestedQuestions // ignore: cast_nullable_to_non_nullable
as List<String>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$FailureInfoDto {

 String get code; String get message;
/// Create a copy of FailureInfoDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FailureInfoDtoCopyWith<FailureInfoDto> get copyWith => _$FailureInfoDtoCopyWithImpl<FailureInfoDto>(this as FailureInfoDto, _$identity);

  /// Serializes this FailureInfoDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FailureInfoDto&&(identical(other.code, code) || other.code == code)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,message);

@override
String toString() {
  return 'FailureInfoDto(code: $code, message: $message)';
}


}

/// @nodoc
abstract mixin class $FailureInfoDtoCopyWith<$Res>  {
  factory $FailureInfoDtoCopyWith(FailureInfoDto value, $Res Function(FailureInfoDto) _then) = _$FailureInfoDtoCopyWithImpl;
@useResult
$Res call({
 String code, String message
});




}
/// @nodoc
class _$FailureInfoDtoCopyWithImpl<$Res>
    implements $FailureInfoDtoCopyWith<$Res> {
  _$FailureInfoDtoCopyWithImpl(this._self, this._then);

  final FailureInfoDto _self;
  final $Res Function(FailureInfoDto) _then;

/// Create a copy of FailureInfoDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? message = null,}) {
  return _then(_self.copyWith(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FailureInfoDto].
extension FailureInfoDtoPatterns on FailureInfoDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FailureInfoDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FailureInfoDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FailureInfoDto value)  $default,){
final _that = this;
switch (_that) {
case _FailureInfoDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FailureInfoDto value)?  $default,){
final _that = this;
switch (_that) {
case _FailureInfoDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FailureInfoDto() when $default != null:
return $default(_that.code,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String message)  $default,) {final _that = this;
switch (_that) {
case _FailureInfoDto():
return $default(_that.code,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String message)?  $default,) {final _that = this;
switch (_that) {
case _FailureInfoDto() when $default != null:
return $default(_that.code,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FailureInfoDto implements FailureInfoDto {
  const _FailureInfoDto({required this.code, required this.message});
  factory _FailureInfoDto.fromJson(Map<String, dynamic> json) => _$FailureInfoDtoFromJson(json);

@override final  String code;
@override final  String message;

/// Create a copy of FailureInfoDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FailureInfoDtoCopyWith<_FailureInfoDto> get copyWith => __$FailureInfoDtoCopyWithImpl<_FailureInfoDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FailureInfoDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FailureInfoDto&&(identical(other.code, code) || other.code == code)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,message);

@override
String toString() {
  return 'FailureInfoDto(code: $code, message: $message)';
}


}

/// @nodoc
abstract mixin class _$FailureInfoDtoCopyWith<$Res> implements $FailureInfoDtoCopyWith<$Res> {
  factory _$FailureInfoDtoCopyWith(_FailureInfoDto value, $Res Function(_FailureInfoDto) _then) = __$FailureInfoDtoCopyWithImpl;
@override @useResult
$Res call({
 String code, String message
});




}
/// @nodoc
class __$FailureInfoDtoCopyWithImpl<$Res>
    implements _$FailureInfoDtoCopyWith<$Res> {
  __$FailureInfoDtoCopyWithImpl(this._self, this._then);

  final _FailureInfoDto _self;
  final $Res Function(_FailureInfoDto) _then;

/// Create a copy of FailureInfoDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? message = null,}) {
  return _then(_FailureInfoDto(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ChatMessageDto {

 String get id; String get role; String get status; DateTime get createdAt; String get text; String? get clientMessageId; FailureInfoDto? get failure; OrderProposalDto? get proposal;
/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageDtoCopyWith<ChatMessageDto> get copyWith => _$ChatMessageDtoCopyWithImpl<ChatMessageDto>(this as ChatMessageDto, _$identity);

  /// Serializes this ChatMessageDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessageDto&&(identical(other.id, id) || other.id == id)&&(identical(other.role, role) || other.role == role)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.text, text) || other.text == text)&&(identical(other.clientMessageId, clientMessageId) || other.clientMessageId == clientMessageId)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.proposal, proposal) || other.proposal == proposal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,role,status,createdAt,text,clientMessageId,failure,proposal);

@override
String toString() {
  return 'ChatMessageDto(id: $id, role: $role, status: $status, createdAt: $createdAt, text: $text, clientMessageId: $clientMessageId, failure: $failure, proposal: $proposal)';
}


}

/// @nodoc
abstract mixin class $ChatMessageDtoCopyWith<$Res>  {
  factory $ChatMessageDtoCopyWith(ChatMessageDto value, $Res Function(ChatMessageDto) _then) = _$ChatMessageDtoCopyWithImpl;
@useResult
$Res call({
 String id, String role, String status, DateTime createdAt, String text, String? clientMessageId, FailureInfoDto? failure, OrderProposalDto? proposal
});


$FailureInfoDtoCopyWith<$Res>? get failure;$OrderProposalDtoCopyWith<$Res>? get proposal;

}
/// @nodoc
class _$ChatMessageDtoCopyWithImpl<$Res>
    implements $ChatMessageDtoCopyWith<$Res> {
  _$ChatMessageDtoCopyWithImpl(this._self, this._then);

  final ChatMessageDto _self;
  final $Res Function(ChatMessageDto) _then;

/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? role = null,Object? status = null,Object? createdAt = null,Object? text = null,Object? clientMessageId = freezed,Object? failure = freezed,Object? proposal = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,clientMessageId: freezed == clientMessageId ? _self.clientMessageId : clientMessageId // ignore: cast_nullable_to_non_nullable
as String?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as FailureInfoDto?,proposal: freezed == proposal ? _self.proposal : proposal // ignore: cast_nullable_to_non_nullable
as OrderProposalDto?,
  ));
}
/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureInfoDtoCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $FailureInfoDtoCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderProposalDtoCopyWith<$Res>? get proposal {
    if (_self.proposal == null) {
    return null;
  }

  return $OrderProposalDtoCopyWith<$Res>(_self.proposal!, (value) {
    return _then(_self.copyWith(proposal: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChatMessageDto].
extension ChatMessageDtoPatterns on ChatMessageDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatMessageDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatMessageDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatMessageDto value)  $default,){
final _that = this;
switch (_that) {
case _ChatMessageDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatMessageDto value)?  $default,){
final _that = this;
switch (_that) {
case _ChatMessageDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String role,  String status,  DateTime createdAt,  String text,  String? clientMessageId,  FailureInfoDto? failure,  OrderProposalDto? proposal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMessageDto() when $default != null:
return $default(_that.id,_that.role,_that.status,_that.createdAt,_that.text,_that.clientMessageId,_that.failure,_that.proposal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String role,  String status,  DateTime createdAt,  String text,  String? clientMessageId,  FailureInfoDto? failure,  OrderProposalDto? proposal)  $default,) {final _that = this;
switch (_that) {
case _ChatMessageDto():
return $default(_that.id,_that.role,_that.status,_that.createdAt,_that.text,_that.clientMessageId,_that.failure,_that.proposal);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String role,  String status,  DateTime createdAt,  String text,  String? clientMessageId,  FailureInfoDto? failure,  OrderProposalDto? proposal)?  $default,) {final _that = this;
switch (_that) {
case _ChatMessageDto() when $default != null:
return $default(_that.id,_that.role,_that.status,_that.createdAt,_that.text,_that.clientMessageId,_that.failure,_that.proposal);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatMessageDto extends ChatMessageDto {
  const _ChatMessageDto({required this.id, required this.role, required this.status, required this.createdAt, this.text = '', this.clientMessageId, this.failure, this.proposal}): super._();
  factory _ChatMessageDto.fromJson(Map<String, dynamic> json) => _$ChatMessageDtoFromJson(json);

@override final  String id;
@override final  String role;
@override final  String status;
@override final  DateTime createdAt;
@override@JsonKey() final  String text;
@override final  String? clientMessageId;
@override final  FailureInfoDto? failure;
@override final  OrderProposalDto? proposal;

/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatMessageDtoCopyWith<_ChatMessageDto> get copyWith => __$ChatMessageDtoCopyWithImpl<_ChatMessageDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatMessageDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMessageDto&&(identical(other.id, id) || other.id == id)&&(identical(other.role, role) || other.role == role)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.text, text) || other.text == text)&&(identical(other.clientMessageId, clientMessageId) || other.clientMessageId == clientMessageId)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.proposal, proposal) || other.proposal == proposal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,role,status,createdAt,text,clientMessageId,failure,proposal);

@override
String toString() {
  return 'ChatMessageDto(id: $id, role: $role, status: $status, createdAt: $createdAt, text: $text, clientMessageId: $clientMessageId, failure: $failure, proposal: $proposal)';
}


}

/// @nodoc
abstract mixin class _$ChatMessageDtoCopyWith<$Res> implements $ChatMessageDtoCopyWith<$Res> {
  factory _$ChatMessageDtoCopyWith(_ChatMessageDto value, $Res Function(_ChatMessageDto) _then) = __$ChatMessageDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String role, String status, DateTime createdAt, String text, String? clientMessageId, FailureInfoDto? failure, OrderProposalDto? proposal
});


@override $FailureInfoDtoCopyWith<$Res>? get failure;@override $OrderProposalDtoCopyWith<$Res>? get proposal;

}
/// @nodoc
class __$ChatMessageDtoCopyWithImpl<$Res>
    implements _$ChatMessageDtoCopyWith<$Res> {
  __$ChatMessageDtoCopyWithImpl(this._self, this._then);

  final _ChatMessageDto _self;
  final $Res Function(_ChatMessageDto) _then;

/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? role = null,Object? status = null,Object? createdAt = null,Object? text = null,Object? clientMessageId = freezed,Object? failure = freezed,Object? proposal = freezed,}) {
  return _then(_ChatMessageDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,clientMessageId: freezed == clientMessageId ? _self.clientMessageId : clientMessageId // ignore: cast_nullable_to_non_nullable
as String?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as FailureInfoDto?,proposal: freezed == proposal ? _self.proposal : proposal // ignore: cast_nullable_to_non_nullable
as OrderProposalDto?,
  ));
}

/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureInfoDtoCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $FailureInfoDtoCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}/// Create a copy of ChatMessageDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderProposalDtoCopyWith<$Res>? get proposal {
    if (_self.proposal == null) {
    return null;
  }

  return $OrderProposalDtoCopyWith<$Res>(_self.proposal!, (value) {
    return _then(_self.copyWith(proposal: value));
  });
}
}


/// @nodoc
mixin _$ChatThreadDto {

 ChatAgentDto get agent; List<ChatMessageDto> get messages; String? get olderCursor;
/// Create a copy of ChatThreadDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatThreadDtoCopyWith<ChatThreadDto> get copyWith => _$ChatThreadDtoCopyWithImpl<ChatThreadDto>(this as ChatThreadDto, _$identity);

  /// Serializes this ChatThreadDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatThreadDto&&(identical(other.agent, agent) || other.agent == agent)&&const DeepCollectionEquality().equals(other.messages, messages)&&(identical(other.olderCursor, olderCursor) || other.olderCursor == olderCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,agent,const DeepCollectionEquality().hash(messages),olderCursor);

@override
String toString() {
  return 'ChatThreadDto(agent: $agent, messages: $messages, olderCursor: $olderCursor)';
}


}

/// @nodoc
abstract mixin class $ChatThreadDtoCopyWith<$Res>  {
  factory $ChatThreadDtoCopyWith(ChatThreadDto value, $Res Function(ChatThreadDto) _then) = _$ChatThreadDtoCopyWithImpl;
@useResult
$Res call({
 ChatAgentDto agent, List<ChatMessageDto> messages, String? olderCursor
});


$ChatAgentDtoCopyWith<$Res> get agent;

}
/// @nodoc
class _$ChatThreadDtoCopyWithImpl<$Res>
    implements $ChatThreadDtoCopyWith<$Res> {
  _$ChatThreadDtoCopyWithImpl(this._self, this._then);

  final ChatThreadDto _self;
  final $Res Function(ChatThreadDto) _then;

/// Create a copy of ChatThreadDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? agent = null,Object? messages = null,Object? olderCursor = freezed,}) {
  return _then(_self.copyWith(
agent: null == agent ? _self.agent : agent // ignore: cast_nullable_to_non_nullable
as ChatAgentDto,messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as List<ChatMessageDto>,olderCursor: freezed == olderCursor ? _self.olderCursor : olderCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of ChatThreadDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatAgentDtoCopyWith<$Res> get agent {
  
  return $ChatAgentDtoCopyWith<$Res>(_self.agent, (value) {
    return _then(_self.copyWith(agent: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChatThreadDto].
extension ChatThreadDtoPatterns on ChatThreadDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatThreadDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatThreadDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatThreadDto value)  $default,){
final _that = this;
switch (_that) {
case _ChatThreadDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatThreadDto value)?  $default,){
final _that = this;
switch (_that) {
case _ChatThreadDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ChatAgentDto agent,  List<ChatMessageDto> messages,  String? olderCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatThreadDto() when $default != null:
return $default(_that.agent,_that.messages,_that.olderCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ChatAgentDto agent,  List<ChatMessageDto> messages,  String? olderCursor)  $default,) {final _that = this;
switch (_that) {
case _ChatThreadDto():
return $default(_that.agent,_that.messages,_that.olderCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ChatAgentDto agent,  List<ChatMessageDto> messages,  String? olderCursor)?  $default,) {final _that = this;
switch (_that) {
case _ChatThreadDto() when $default != null:
return $default(_that.agent,_that.messages,_that.olderCursor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatThreadDto extends ChatThreadDto {
  const _ChatThreadDto({required this.agent, final  List<ChatMessageDto> messages = const [], this.olderCursor}): _messages = messages,super._();
  factory _ChatThreadDto.fromJson(Map<String, dynamic> json) => _$ChatThreadDtoFromJson(json);

@override final  ChatAgentDto agent;
 final  List<ChatMessageDto> _messages;
@override@JsonKey() List<ChatMessageDto> get messages {
  if (_messages is EqualUnmodifiableListView) return _messages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_messages);
}

@override final  String? olderCursor;

/// Create a copy of ChatThreadDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatThreadDtoCopyWith<_ChatThreadDto> get copyWith => __$ChatThreadDtoCopyWithImpl<_ChatThreadDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatThreadDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatThreadDto&&(identical(other.agent, agent) || other.agent == agent)&&const DeepCollectionEquality().equals(other._messages, _messages)&&(identical(other.olderCursor, olderCursor) || other.olderCursor == olderCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,agent,const DeepCollectionEquality().hash(_messages),olderCursor);

@override
String toString() {
  return 'ChatThreadDto(agent: $agent, messages: $messages, olderCursor: $olderCursor)';
}


}

/// @nodoc
abstract mixin class _$ChatThreadDtoCopyWith<$Res> implements $ChatThreadDtoCopyWith<$Res> {
  factory _$ChatThreadDtoCopyWith(_ChatThreadDto value, $Res Function(_ChatThreadDto) _then) = __$ChatThreadDtoCopyWithImpl;
@override @useResult
$Res call({
 ChatAgentDto agent, List<ChatMessageDto> messages, String? olderCursor
});


@override $ChatAgentDtoCopyWith<$Res> get agent;

}
/// @nodoc
class __$ChatThreadDtoCopyWithImpl<$Res>
    implements _$ChatThreadDtoCopyWith<$Res> {
  __$ChatThreadDtoCopyWithImpl(this._self, this._then);

  final _ChatThreadDto _self;
  final $Res Function(_ChatThreadDto) _then;

/// Create a copy of ChatThreadDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? agent = null,Object? messages = null,Object? olderCursor = freezed,}) {
  return _then(_ChatThreadDto(
agent: null == agent ? _self.agent : agent // ignore: cast_nullable_to_non_nullable
as ChatAgentDto,messages: null == messages ? _self._messages : messages // ignore: cast_nullable_to_non_nullable
as List<ChatMessageDto>,olderCursor: freezed == olderCursor ? _self.olderCursor : olderCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ChatThreadDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatAgentDtoCopyWith<$Res> get agent {
  
  return $ChatAgentDtoCopyWith<$Res>(_self.agent, (value) {
    return _then(_self.copyWith(agent: value));
  });
}
}


/// @nodoc
mixin _$SummaryAgentDto {

 String get id; String get name; String get businessName; bool get available; String? get avatarVersion;
/// Create a copy of SummaryAgentDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SummaryAgentDtoCopyWith<SummaryAgentDto> get copyWith => _$SummaryAgentDtoCopyWithImpl<SummaryAgentDto>(this as SummaryAgentDto, _$identity);

  /// Serializes this SummaryAgentDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SummaryAgentDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.available, available) || other.available == available)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,businessName,available,avatarVersion);

@override
String toString() {
  return 'SummaryAgentDto(id: $id, name: $name, businessName: $businessName, available: $available, avatarVersion: $avatarVersion)';
}


}

/// @nodoc
abstract mixin class $SummaryAgentDtoCopyWith<$Res>  {
  factory $SummaryAgentDtoCopyWith(SummaryAgentDto value, $Res Function(SummaryAgentDto) _then) = _$SummaryAgentDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String businessName, bool available, String? avatarVersion
});




}
/// @nodoc
class _$SummaryAgentDtoCopyWithImpl<$Res>
    implements $SummaryAgentDtoCopyWith<$Res> {
  _$SummaryAgentDtoCopyWithImpl(this._self, this._then);

  final SummaryAgentDto _self;
  final $Res Function(SummaryAgentDto) _then;

/// Create a copy of SummaryAgentDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? businessName = null,Object? available = null,Object? avatarVersion = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SummaryAgentDto].
extension SummaryAgentDtoPatterns on SummaryAgentDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SummaryAgentDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SummaryAgentDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SummaryAgentDto value)  $default,){
final _that = this;
switch (_that) {
case _SummaryAgentDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SummaryAgentDto value)?  $default,){
final _that = this;
switch (_that) {
case _SummaryAgentDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String businessName,  bool available,  String? avatarVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SummaryAgentDto() when $default != null:
return $default(_that.id,_that.name,_that.businessName,_that.available,_that.avatarVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String businessName,  bool available,  String? avatarVersion)  $default,) {final _that = this;
switch (_that) {
case _SummaryAgentDto():
return $default(_that.id,_that.name,_that.businessName,_that.available,_that.avatarVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String businessName,  bool available,  String? avatarVersion)?  $default,) {final _that = this;
switch (_that) {
case _SummaryAgentDto() when $default != null:
return $default(_that.id,_that.name,_that.businessName,_that.available,_that.avatarVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SummaryAgentDto implements SummaryAgentDto {
  const _SummaryAgentDto({required this.id, required this.name, this.businessName = '', this.available = false, this.avatarVersion});
  factory _SummaryAgentDto.fromJson(Map<String, dynamic> json) => _$SummaryAgentDtoFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  String businessName;
@override@JsonKey() final  bool available;
@override final  String? avatarVersion;

/// Create a copy of SummaryAgentDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SummaryAgentDtoCopyWith<_SummaryAgentDto> get copyWith => __$SummaryAgentDtoCopyWithImpl<_SummaryAgentDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SummaryAgentDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SummaryAgentDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.available, available) || other.available == available)&&(identical(other.avatarVersion, avatarVersion) || other.avatarVersion == avatarVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,businessName,available,avatarVersion);

@override
String toString() {
  return 'SummaryAgentDto(id: $id, name: $name, businessName: $businessName, available: $available, avatarVersion: $avatarVersion)';
}


}

/// @nodoc
abstract mixin class _$SummaryAgentDtoCopyWith<$Res> implements $SummaryAgentDtoCopyWith<$Res> {
  factory _$SummaryAgentDtoCopyWith(_SummaryAgentDto value, $Res Function(_SummaryAgentDto) _then) = __$SummaryAgentDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String businessName, bool available, String? avatarVersion
});




}
/// @nodoc
class __$SummaryAgentDtoCopyWithImpl<$Res>
    implements _$SummaryAgentDtoCopyWith<$Res> {
  __$SummaryAgentDtoCopyWithImpl(this._self, this._then);

  final _SummaryAgentDto _self;
  final $Res Function(_SummaryAgentDto) _then;

/// Create a copy of SummaryAgentDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? businessName = null,Object? available = null,Object? avatarVersion = freezed,}) {
  return _then(_SummaryAgentDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,avatarVersion: freezed == avatarVersion ? _self.avatarVersion : avatarVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$LastMessageDto {

 String get role; String get text; DateTime get createdAt;
/// Create a copy of LastMessageDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LastMessageDtoCopyWith<LastMessageDto> get copyWith => _$LastMessageDtoCopyWithImpl<LastMessageDto>(this as LastMessageDto, _$identity);

  /// Serializes this LastMessageDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LastMessageDto&&(identical(other.role, role) || other.role == role)&&(identical(other.text, text) || other.text == text)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,role,text,createdAt);

@override
String toString() {
  return 'LastMessageDto(role: $role, text: $text, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $LastMessageDtoCopyWith<$Res>  {
  factory $LastMessageDtoCopyWith(LastMessageDto value, $Res Function(LastMessageDto) _then) = _$LastMessageDtoCopyWithImpl;
@useResult
$Res call({
 String role, String text, DateTime createdAt
});




}
/// @nodoc
class _$LastMessageDtoCopyWithImpl<$Res>
    implements $LastMessageDtoCopyWith<$Res> {
  _$LastMessageDtoCopyWithImpl(this._self, this._then);

  final LastMessageDto _self;
  final $Res Function(LastMessageDto) _then;

/// Create a copy of LastMessageDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = null,Object? text = null,Object? createdAt = null,}) {
  return _then(_self.copyWith(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [LastMessageDto].
extension LastMessageDtoPatterns on LastMessageDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LastMessageDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LastMessageDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LastMessageDto value)  $default,){
final _that = this;
switch (_that) {
case _LastMessageDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LastMessageDto value)?  $default,){
final _that = this;
switch (_that) {
case _LastMessageDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String role,  String text,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LastMessageDto() when $default != null:
return $default(_that.role,_that.text,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String role,  String text,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _LastMessageDto():
return $default(_that.role,_that.text,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String role,  String text,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _LastMessageDto() when $default != null:
return $default(_that.role,_that.text,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LastMessageDto implements LastMessageDto {
  const _LastMessageDto({required this.role, required this.text, required this.createdAt});
  factory _LastMessageDto.fromJson(Map<String, dynamic> json) => _$LastMessageDtoFromJson(json);

@override final  String role;
@override final  String text;
@override final  DateTime createdAt;

/// Create a copy of LastMessageDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LastMessageDtoCopyWith<_LastMessageDto> get copyWith => __$LastMessageDtoCopyWithImpl<_LastMessageDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LastMessageDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LastMessageDto&&(identical(other.role, role) || other.role == role)&&(identical(other.text, text) || other.text == text)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,role,text,createdAt);

@override
String toString() {
  return 'LastMessageDto(role: $role, text: $text, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$LastMessageDtoCopyWith<$Res> implements $LastMessageDtoCopyWith<$Res> {
  factory _$LastMessageDtoCopyWith(_LastMessageDto value, $Res Function(_LastMessageDto) _then) = __$LastMessageDtoCopyWithImpl;
@override @useResult
$Res call({
 String role, String text, DateTime createdAt
});




}
/// @nodoc
class __$LastMessageDtoCopyWithImpl<$Res>
    implements _$LastMessageDtoCopyWith<$Res> {
  __$LastMessageDtoCopyWithImpl(this._self, this._then);

  final _LastMessageDto _self;
  final $Res Function(_LastMessageDto) _then;

/// Create a copy of LastMessageDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = null,Object? text = null,Object? createdAt = null,}) {
  return _then(_LastMessageDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$ConversationSummaryDto {

 SummaryAgentDto get agent; LastMessageDto? get lastMessage;
/// Create a copy of ConversationSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationSummaryDtoCopyWith<ConversationSummaryDto> get copyWith => _$ConversationSummaryDtoCopyWithImpl<ConversationSummaryDto>(this as ConversationSummaryDto, _$identity);

  /// Serializes this ConversationSummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationSummaryDto&&(identical(other.agent, agent) || other.agent == agent)&&(identical(other.lastMessage, lastMessage) || other.lastMessage == lastMessage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,agent,lastMessage);

@override
String toString() {
  return 'ConversationSummaryDto(agent: $agent, lastMessage: $lastMessage)';
}


}

/// @nodoc
abstract mixin class $ConversationSummaryDtoCopyWith<$Res>  {
  factory $ConversationSummaryDtoCopyWith(ConversationSummaryDto value, $Res Function(ConversationSummaryDto) _then) = _$ConversationSummaryDtoCopyWithImpl;
@useResult
$Res call({
 SummaryAgentDto agent, LastMessageDto? lastMessage
});


$SummaryAgentDtoCopyWith<$Res> get agent;$LastMessageDtoCopyWith<$Res>? get lastMessage;

}
/// @nodoc
class _$ConversationSummaryDtoCopyWithImpl<$Res>
    implements $ConversationSummaryDtoCopyWith<$Res> {
  _$ConversationSummaryDtoCopyWithImpl(this._self, this._then);

  final ConversationSummaryDto _self;
  final $Res Function(ConversationSummaryDto) _then;

/// Create a copy of ConversationSummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? agent = null,Object? lastMessage = freezed,}) {
  return _then(_self.copyWith(
agent: null == agent ? _self.agent : agent // ignore: cast_nullable_to_non_nullable
as SummaryAgentDto,lastMessage: freezed == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as LastMessageDto?,
  ));
}
/// Create a copy of ConversationSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SummaryAgentDtoCopyWith<$Res> get agent {
  
  return $SummaryAgentDtoCopyWith<$Res>(_self.agent, (value) {
    return _then(_self.copyWith(agent: value));
  });
}/// Create a copy of ConversationSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LastMessageDtoCopyWith<$Res>? get lastMessage {
    if (_self.lastMessage == null) {
    return null;
  }

  return $LastMessageDtoCopyWith<$Res>(_self.lastMessage!, (value) {
    return _then(_self.copyWith(lastMessage: value));
  });
}
}


/// Adds pattern-matching-related methods to [ConversationSummaryDto].
extension ConversationSummaryDtoPatterns on ConversationSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _ConversationSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SummaryAgentDto agent,  LastMessageDto? lastMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationSummaryDto() when $default != null:
return $default(_that.agent,_that.lastMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SummaryAgentDto agent,  LastMessageDto? lastMessage)  $default,) {final _that = this;
switch (_that) {
case _ConversationSummaryDto():
return $default(_that.agent,_that.lastMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SummaryAgentDto agent,  LastMessageDto? lastMessage)?  $default,) {final _that = this;
switch (_that) {
case _ConversationSummaryDto() when $default != null:
return $default(_that.agent,_that.lastMessage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ConversationSummaryDto extends ConversationSummaryDto {
  const _ConversationSummaryDto({required this.agent, this.lastMessage}): super._();
  factory _ConversationSummaryDto.fromJson(Map<String, dynamic> json) => _$ConversationSummaryDtoFromJson(json);

@override final  SummaryAgentDto agent;
@override final  LastMessageDto? lastMessage;

/// Create a copy of ConversationSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationSummaryDtoCopyWith<_ConversationSummaryDto> get copyWith => __$ConversationSummaryDtoCopyWithImpl<_ConversationSummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConversationSummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationSummaryDto&&(identical(other.agent, agent) || other.agent == agent)&&(identical(other.lastMessage, lastMessage) || other.lastMessage == lastMessage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,agent,lastMessage);

@override
String toString() {
  return 'ConversationSummaryDto(agent: $agent, lastMessage: $lastMessage)';
}


}

/// @nodoc
abstract mixin class _$ConversationSummaryDtoCopyWith<$Res> implements $ConversationSummaryDtoCopyWith<$Res> {
  factory _$ConversationSummaryDtoCopyWith(_ConversationSummaryDto value, $Res Function(_ConversationSummaryDto) _then) = __$ConversationSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 SummaryAgentDto agent, LastMessageDto? lastMessage
});


@override $SummaryAgentDtoCopyWith<$Res> get agent;@override $LastMessageDtoCopyWith<$Res>? get lastMessage;

}
/// @nodoc
class __$ConversationSummaryDtoCopyWithImpl<$Res>
    implements _$ConversationSummaryDtoCopyWith<$Res> {
  __$ConversationSummaryDtoCopyWithImpl(this._self, this._then);

  final _ConversationSummaryDto _self;
  final $Res Function(_ConversationSummaryDto) _then;

/// Create a copy of ConversationSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? agent = null,Object? lastMessage = freezed,}) {
  return _then(_ConversationSummaryDto(
agent: null == agent ? _self.agent : agent // ignore: cast_nullable_to_non_nullable
as SummaryAgentDto,lastMessage: freezed == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as LastMessageDto?,
  ));
}

/// Create a copy of ConversationSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SummaryAgentDtoCopyWith<$Res> get agent {
  
  return $SummaryAgentDtoCopyWith<$Res>(_self.agent, (value) {
    return _then(_self.copyWith(agent: value));
  });
}/// Create a copy of ConversationSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LastMessageDtoCopyWith<$Res>? get lastMessage {
    if (_self.lastMessage == null) {
    return null;
  }

  return $LastMessageDtoCopyWith<$Res>(_self.lastMessage!, (value) {
    return _then(_self.copyWith(lastMessage: value));
  });
}
}

// dart format on
