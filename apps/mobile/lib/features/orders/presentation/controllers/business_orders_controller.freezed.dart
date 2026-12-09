// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'business_orders_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BusinessOrdersState {

 OrderFilter get filter; List<OrderSummary> get orders; String? get nextCursor; bool get loadingMore; Failure? get loadMoreError;
/// Create a copy of BusinessOrdersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BusinessOrdersStateCopyWith<BusinessOrdersState> get copyWith => _$BusinessOrdersStateCopyWithImpl<BusinessOrdersState>(this as BusinessOrdersState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessOrdersState&&(identical(other.filter, filter) || other.filter == filter)&&const DeepCollectionEquality().equals(other.orders, orders)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.loadMoreError, loadMoreError) || other.loadMoreError == loadMoreError));
}


@override
int get hashCode => Object.hash(runtimeType,filter,const DeepCollectionEquality().hash(orders),nextCursor,loadingMore,loadMoreError);

@override
String toString() {
  return 'BusinessOrdersState(filter: $filter, orders: $orders, nextCursor: $nextCursor, loadingMore: $loadingMore, loadMoreError: $loadMoreError)';
}


}

/// @nodoc
abstract mixin class $BusinessOrdersStateCopyWith<$Res>  {
  factory $BusinessOrdersStateCopyWith(BusinessOrdersState value, $Res Function(BusinessOrdersState) _then) = _$BusinessOrdersStateCopyWithImpl;
@useResult
$Res call({
 OrderFilter filter, List<OrderSummary> orders, String? nextCursor, bool loadingMore, Failure? loadMoreError
});


$OrderFilterCopyWith<$Res> get filter;$FailureCopyWith<$Res>? get loadMoreError;

}
/// @nodoc
class _$BusinessOrdersStateCopyWithImpl<$Res>
    implements $BusinessOrdersStateCopyWith<$Res> {
  _$BusinessOrdersStateCopyWithImpl(this._self, this._then);

  final BusinessOrdersState _self;
  final $Res Function(BusinessOrdersState) _then;

/// Create a copy of BusinessOrdersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? filter = null,Object? orders = null,Object? nextCursor = freezed,Object? loadingMore = null,Object? loadMoreError = freezed,}) {
  return _then(_self.copyWith(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as OrderFilter,orders: null == orders ? _self.orders : orders // ignore: cast_nullable_to_non_nullable
as List<OrderSummary>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreError: freezed == loadMoreError ? _self.loadMoreError : loadMoreError // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of BusinessOrdersState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderFilterCopyWith<$Res> get filter {
  
  return $OrderFilterCopyWith<$Res>(_self.filter, (value) {
    return _then(_self.copyWith(filter: value));
  });
}/// Create a copy of BusinessOrdersState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get loadMoreError {
    if (_self.loadMoreError == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.loadMoreError!, (value) {
    return _then(_self.copyWith(loadMoreError: value));
  });
}
}


/// Adds pattern-matching-related methods to [BusinessOrdersState].
extension BusinessOrdersStatePatterns on BusinessOrdersState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BusinessOrdersState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BusinessOrdersState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BusinessOrdersState value)  $default,){
final _that = this;
switch (_that) {
case _BusinessOrdersState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BusinessOrdersState value)?  $default,){
final _that = this;
switch (_that) {
case _BusinessOrdersState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( OrderFilter filter,  List<OrderSummary> orders,  String? nextCursor,  bool loadingMore,  Failure? loadMoreError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BusinessOrdersState() when $default != null:
return $default(_that.filter,_that.orders,_that.nextCursor,_that.loadingMore,_that.loadMoreError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( OrderFilter filter,  List<OrderSummary> orders,  String? nextCursor,  bool loadingMore,  Failure? loadMoreError)  $default,) {final _that = this;
switch (_that) {
case _BusinessOrdersState():
return $default(_that.filter,_that.orders,_that.nextCursor,_that.loadingMore,_that.loadMoreError);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( OrderFilter filter,  List<OrderSummary> orders,  String? nextCursor,  bool loadingMore,  Failure? loadMoreError)?  $default,) {final _that = this;
switch (_that) {
case _BusinessOrdersState() when $default != null:
return $default(_that.filter,_that.orders,_that.nextCursor,_that.loadingMore,_that.loadMoreError);case _:
  return null;

}
}

}

/// @nodoc


class _BusinessOrdersState implements BusinessOrdersState {
  const _BusinessOrdersState({required this.filter, required final  List<OrderSummary> orders, this.nextCursor, this.loadingMore = false, this.loadMoreError}): _orders = orders;
  

@override final  OrderFilter filter;
 final  List<OrderSummary> _orders;
@override List<OrderSummary> get orders {
  if (_orders is EqualUnmodifiableListView) return _orders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_orders);
}

@override final  String? nextCursor;
@override@JsonKey() final  bool loadingMore;
@override final  Failure? loadMoreError;

/// Create a copy of BusinessOrdersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BusinessOrdersStateCopyWith<_BusinessOrdersState> get copyWith => __$BusinessOrdersStateCopyWithImpl<_BusinessOrdersState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BusinessOrdersState&&(identical(other.filter, filter) || other.filter == filter)&&const DeepCollectionEquality().equals(other._orders, _orders)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.loadMoreError, loadMoreError) || other.loadMoreError == loadMoreError));
}


@override
int get hashCode => Object.hash(runtimeType,filter,const DeepCollectionEquality().hash(_orders),nextCursor,loadingMore,loadMoreError);

@override
String toString() {
  return 'BusinessOrdersState(filter: $filter, orders: $orders, nextCursor: $nextCursor, loadingMore: $loadingMore, loadMoreError: $loadMoreError)';
}


}

/// @nodoc
abstract mixin class _$BusinessOrdersStateCopyWith<$Res> implements $BusinessOrdersStateCopyWith<$Res> {
  factory _$BusinessOrdersStateCopyWith(_BusinessOrdersState value, $Res Function(_BusinessOrdersState) _then) = __$BusinessOrdersStateCopyWithImpl;
@override @useResult
$Res call({
 OrderFilter filter, List<OrderSummary> orders, String? nextCursor, bool loadingMore, Failure? loadMoreError
});


@override $OrderFilterCopyWith<$Res> get filter;@override $FailureCopyWith<$Res>? get loadMoreError;

}
/// @nodoc
class __$BusinessOrdersStateCopyWithImpl<$Res>
    implements _$BusinessOrdersStateCopyWith<$Res> {
  __$BusinessOrdersStateCopyWithImpl(this._self, this._then);

  final _BusinessOrdersState _self;
  final $Res Function(_BusinessOrdersState) _then;

/// Create a copy of BusinessOrdersState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filter = null,Object? orders = null,Object? nextCursor = freezed,Object? loadingMore = null,Object? loadMoreError = freezed,}) {
  return _then(_BusinessOrdersState(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as OrderFilter,orders: null == orders ? _self._orders : orders // ignore: cast_nullable_to_non_nullable
as List<OrderSummary>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreError: freezed == loadMoreError ? _self.loadMoreError : loadMoreError // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of BusinessOrdersState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderFilterCopyWith<$Res> get filter {
  
  return $OrderFilterCopyWith<$Res>(_self.filter, (value) {
    return _then(_self.copyWith(filter: value));
  });
}/// Create a copy of BusinessOrdersState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get loadMoreError {
    if (_self.loadMoreError == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.loadMoreError!, (value) {
    return _then(_self.copyWith(loadMoreError: value));
  });
}
}

// dart format on
