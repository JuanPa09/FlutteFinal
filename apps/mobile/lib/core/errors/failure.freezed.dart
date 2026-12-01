// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Failure {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Failure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'Failure()';
}


}

/// @nodoc
class $FailureCopyWith<$Res>  {
$FailureCopyWith(Failure _, $Res Function(Failure) __);
}


/// Adds pattern-matching-related methods to [Failure].
extension FailurePatterns on Failure {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NetworkFailure value)?  network,TResult Function( InvalidCredentialsFailure value)?  invalidCredentials,TResult Function( EmailTakenFailure value)?  emailTaken,TResult Function( AccountLockedFailure value)?  accountLocked,TResult Function( SessionExpiredFailure value)?  sessionExpired,TResult Function( ValidationFailure value)?  validation,TResult Function( NotFoundFailure value)?  notFound,TResult Function( RejectedFailure value)?  rejected,TResult Function( UnknownFailure value)?  unknown,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NetworkFailure() when network != null:
return network(_that);case InvalidCredentialsFailure() when invalidCredentials != null:
return invalidCredentials(_that);case EmailTakenFailure() when emailTaken != null:
return emailTaken(_that);case AccountLockedFailure() when accountLocked != null:
return accountLocked(_that);case SessionExpiredFailure() when sessionExpired != null:
return sessionExpired(_that);case ValidationFailure() when validation != null:
return validation(_that);case NotFoundFailure() when notFound != null:
return notFound(_that);case RejectedFailure() when rejected != null:
return rejected(_that);case UnknownFailure() when unknown != null:
return unknown(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NetworkFailure value)  network,required TResult Function( InvalidCredentialsFailure value)  invalidCredentials,required TResult Function( EmailTakenFailure value)  emailTaken,required TResult Function( AccountLockedFailure value)  accountLocked,required TResult Function( SessionExpiredFailure value)  sessionExpired,required TResult Function( ValidationFailure value)  validation,required TResult Function( NotFoundFailure value)  notFound,required TResult Function( RejectedFailure value)  rejected,required TResult Function( UnknownFailure value)  unknown,}){
final _that = this;
switch (_that) {
case NetworkFailure():
return network(_that);case InvalidCredentialsFailure():
return invalidCredentials(_that);case EmailTakenFailure():
return emailTaken(_that);case AccountLockedFailure():
return accountLocked(_that);case SessionExpiredFailure():
return sessionExpired(_that);case ValidationFailure():
return validation(_that);case NotFoundFailure():
return notFound(_that);case RejectedFailure():
return rejected(_that);case UnknownFailure():
return unknown(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NetworkFailure value)?  network,TResult? Function( InvalidCredentialsFailure value)?  invalidCredentials,TResult? Function( EmailTakenFailure value)?  emailTaken,TResult? Function( AccountLockedFailure value)?  accountLocked,TResult? Function( SessionExpiredFailure value)?  sessionExpired,TResult? Function( ValidationFailure value)?  validation,TResult? Function( NotFoundFailure value)?  notFound,TResult? Function( RejectedFailure value)?  rejected,TResult? Function( UnknownFailure value)?  unknown,}){
final _that = this;
switch (_that) {
case NetworkFailure() when network != null:
return network(_that);case InvalidCredentialsFailure() when invalidCredentials != null:
return invalidCredentials(_that);case EmailTakenFailure() when emailTaken != null:
return emailTaken(_that);case AccountLockedFailure() when accountLocked != null:
return accountLocked(_that);case SessionExpiredFailure() when sessionExpired != null:
return sessionExpired(_that);case ValidationFailure() when validation != null:
return validation(_that);case NotFoundFailure() when notFound != null:
return notFound(_that);case RejectedFailure() when rejected != null:
return rejected(_that);case UnknownFailure() when unknown != null:
return unknown(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  network,TResult Function()?  invalidCredentials,TResult Function()?  emailTaken,TResult Function( Duration retryAfter)?  accountLocked,TResult Function()?  sessionExpired,TResult Function( Map<String, List<String>> fieldErrors)?  validation,TResult Function()?  notFound,TResult Function( String code,  String? message,  Map<String, Object?> details)?  rejected,TResult Function( String? message)?  unknown,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NetworkFailure() when network != null:
return network();case InvalidCredentialsFailure() when invalidCredentials != null:
return invalidCredentials();case EmailTakenFailure() when emailTaken != null:
return emailTaken();case AccountLockedFailure() when accountLocked != null:
return accountLocked(_that.retryAfter);case SessionExpiredFailure() when sessionExpired != null:
return sessionExpired();case ValidationFailure() when validation != null:
return validation(_that.fieldErrors);case NotFoundFailure() when notFound != null:
return notFound();case RejectedFailure() when rejected != null:
return rejected(_that.code,_that.message,_that.details);case UnknownFailure() when unknown != null:
return unknown(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  network,required TResult Function()  invalidCredentials,required TResult Function()  emailTaken,required TResult Function( Duration retryAfter)  accountLocked,required TResult Function()  sessionExpired,required TResult Function( Map<String, List<String>> fieldErrors)  validation,required TResult Function()  notFound,required TResult Function( String code,  String? message,  Map<String, Object?> details)  rejected,required TResult Function( String? message)  unknown,}) {final _that = this;
switch (_that) {
case NetworkFailure():
return network();case InvalidCredentialsFailure():
return invalidCredentials();case EmailTakenFailure():
return emailTaken();case AccountLockedFailure():
return accountLocked(_that.retryAfter);case SessionExpiredFailure():
return sessionExpired();case ValidationFailure():
return validation(_that.fieldErrors);case NotFoundFailure():
return notFound();case RejectedFailure():
return rejected(_that.code,_that.message,_that.details);case UnknownFailure():
return unknown(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  network,TResult? Function()?  invalidCredentials,TResult? Function()?  emailTaken,TResult? Function( Duration retryAfter)?  accountLocked,TResult? Function()?  sessionExpired,TResult? Function( Map<String, List<String>> fieldErrors)?  validation,TResult? Function()?  notFound,TResult? Function( String code,  String? message,  Map<String, Object?> details)?  rejected,TResult? Function( String? message)?  unknown,}) {final _that = this;
switch (_that) {
case NetworkFailure() when network != null:
return network();case InvalidCredentialsFailure() when invalidCredentials != null:
return invalidCredentials();case EmailTakenFailure() when emailTaken != null:
return emailTaken();case AccountLockedFailure() when accountLocked != null:
return accountLocked(_that.retryAfter);case SessionExpiredFailure() when sessionExpired != null:
return sessionExpired();case ValidationFailure() when validation != null:
return validation(_that.fieldErrors);case NotFoundFailure() when notFound != null:
return notFound();case RejectedFailure() when rejected != null:
return rejected(_that.code,_that.message,_that.details);case UnknownFailure() when unknown != null:
return unknown(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class NetworkFailure implements Failure {
  const NetworkFailure();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NetworkFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'Failure.network()';
}


}




/// @nodoc


class InvalidCredentialsFailure implements Failure {
  const InvalidCredentialsFailure();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvalidCredentialsFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'Failure.invalidCredentials()';
}


}




/// @nodoc


class EmailTakenFailure implements Failure {
  const EmailTakenFailure();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EmailTakenFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'Failure.emailTaken()';
}


}




/// @nodoc


class AccountLockedFailure implements Failure {
  const AccountLockedFailure({required this.retryAfter});
  

 final  Duration retryAfter;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountLockedFailureCopyWith<AccountLockedFailure> get copyWith => _$AccountLockedFailureCopyWithImpl<AccountLockedFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountLockedFailure&&(identical(other.retryAfter, retryAfter) || other.retryAfter == retryAfter));
}


@override
int get hashCode => Object.hash(runtimeType,retryAfter);

@override
String toString() {
  return 'Failure.accountLocked(retryAfter: $retryAfter)';
}


}

/// @nodoc
abstract mixin class $AccountLockedFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $AccountLockedFailureCopyWith(AccountLockedFailure value, $Res Function(AccountLockedFailure) _then) = _$AccountLockedFailureCopyWithImpl;
@useResult
$Res call({
 Duration retryAfter
});




}
/// @nodoc
class _$AccountLockedFailureCopyWithImpl<$Res>
    implements $AccountLockedFailureCopyWith<$Res> {
  _$AccountLockedFailureCopyWithImpl(this._self, this._then);

  final AccountLockedFailure _self;
  final $Res Function(AccountLockedFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? retryAfter = null,}) {
  return _then(AccountLockedFailure(
retryAfter: null == retryAfter ? _self.retryAfter : retryAfter // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

/// @nodoc


class SessionExpiredFailure implements Failure {
  const SessionExpiredFailure();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionExpiredFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'Failure.sessionExpired()';
}


}




/// @nodoc


class ValidationFailure implements Failure {
  const ValidationFailure({final  Map<String, List<String>> fieldErrors = const {}}): _fieldErrors = fieldErrors;
  

 final  Map<String, List<String>> _fieldErrors;
@JsonKey() Map<String, List<String>> get fieldErrors {
  if (_fieldErrors is EqualUnmodifiableMapView) return _fieldErrors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_fieldErrors);
}


/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ValidationFailureCopyWith<ValidationFailure> get copyWith => _$ValidationFailureCopyWithImpl<ValidationFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ValidationFailure&&const DeepCollectionEquality().equals(other._fieldErrors, _fieldErrors));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_fieldErrors));

@override
String toString() {
  return 'Failure.validation(fieldErrors: $fieldErrors)';
}


}

/// @nodoc
abstract mixin class $ValidationFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $ValidationFailureCopyWith(ValidationFailure value, $Res Function(ValidationFailure) _then) = _$ValidationFailureCopyWithImpl;
@useResult
$Res call({
 Map<String, List<String>> fieldErrors
});




}
/// @nodoc
class _$ValidationFailureCopyWithImpl<$Res>
    implements $ValidationFailureCopyWith<$Res> {
  _$ValidationFailureCopyWithImpl(this._self, this._then);

  final ValidationFailure _self;
  final $Res Function(ValidationFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? fieldErrors = null,}) {
  return _then(ValidationFailure(
fieldErrors: null == fieldErrors ? _self._fieldErrors : fieldErrors // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>,
  ));
}


}

/// @nodoc


class NotFoundFailure implements Failure {
  const NotFoundFailure();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotFoundFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'Failure.notFound()';
}


}




/// @nodoc


class RejectedFailure implements Failure {
  const RejectedFailure({required this.code, this.message, final  Map<String, Object?> details = const {}}): _details = details;
  

 final  String code;
 final  String? message;
 final  Map<String, Object?> _details;
@JsonKey() Map<String, Object?> get details {
  if (_details is EqualUnmodifiableMapView) return _details;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_details);
}


/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RejectedFailureCopyWith<RejectedFailure> get copyWith => _$RejectedFailureCopyWithImpl<RejectedFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RejectedFailure&&(identical(other.code, code) || other.code == code)&&(identical(other.message, message) || other.message == message)&&const DeepCollectionEquality().equals(other._details, _details));
}


@override
int get hashCode => Object.hash(runtimeType,code,message,const DeepCollectionEquality().hash(_details));

@override
String toString() {
  return 'Failure.rejected(code: $code, message: $message, details: $details)';
}


}

/// @nodoc
abstract mixin class $RejectedFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $RejectedFailureCopyWith(RejectedFailure value, $Res Function(RejectedFailure) _then) = _$RejectedFailureCopyWithImpl;
@useResult
$Res call({
 String code, String? message, Map<String, Object?> details
});




}
/// @nodoc
class _$RejectedFailureCopyWithImpl<$Res>
    implements $RejectedFailureCopyWith<$Res> {
  _$RejectedFailureCopyWithImpl(this._self, this._then);

  final RejectedFailure _self;
  final $Res Function(RejectedFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,Object? message = freezed,Object? details = null,}) {
  return _then(RejectedFailure(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,details: null == details ? _self._details : details // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}


}

/// @nodoc


class UnknownFailure implements Failure {
  const UnknownFailure({this.message});
  

 final  String? message;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnknownFailureCopyWith<UnknownFailure> get copyWith => _$UnknownFailureCopyWithImpl<UnknownFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnknownFailure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'Failure.unknown(message: $message)';
}


}

/// @nodoc
abstract mixin class $UnknownFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $UnknownFailureCopyWith(UnknownFailure value, $Res Function(UnknownFailure) _then) = _$UnknownFailureCopyWithImpl;
@useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$UnknownFailureCopyWithImpl<$Res>
    implements $UnknownFailureCopyWith<$Res> {
  _$UnknownFailureCopyWithImpl(this._self, this._then);

  final UnknownFailure _self;
  final $Res Function(UnknownFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(UnknownFailure(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
