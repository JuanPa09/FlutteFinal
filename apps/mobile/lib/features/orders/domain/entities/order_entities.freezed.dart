// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_entities.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OrderStatusChange {

 OrderStatus get status; DateTime get at;
/// Create a copy of OrderStatusChange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderStatusChangeCopyWith<OrderStatusChange> get copyWith => _$OrderStatusChangeCopyWithImpl<OrderStatusChange>(this as OrderStatusChange, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderStatusChange&&(identical(other.status, status) || other.status == status)&&(identical(other.at, at) || other.at == at));
}


@override
int get hashCode => Object.hash(runtimeType,status,at);

@override
String toString() {
  return 'OrderStatusChange(status: $status, at: $at)';
}


}

/// @nodoc
abstract mixin class $OrderStatusChangeCopyWith<$Res>  {
  factory $OrderStatusChangeCopyWith(OrderStatusChange value, $Res Function(OrderStatusChange) _then) = _$OrderStatusChangeCopyWithImpl;
@useResult
$Res call({
 OrderStatus status, DateTime at
});




}
/// @nodoc
class _$OrderStatusChangeCopyWithImpl<$Res>
    implements $OrderStatusChangeCopyWith<$Res> {
  _$OrderStatusChangeCopyWithImpl(this._self, this._then);

  final OrderStatusChange _self;
  final $Res Function(OrderStatusChange) _then;

/// Create a copy of OrderStatusChange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? at = null,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderStatusChange].
extension OrderStatusChangePatterns on OrderStatusChange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderStatusChange value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderStatusChange() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderStatusChange value)  $default,){
final _that = this;
switch (_that) {
case _OrderStatusChange():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderStatusChange value)?  $default,){
final _that = this;
switch (_that) {
case _OrderStatusChange() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( OrderStatus status,  DateTime at)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderStatusChange() when $default != null:
return $default(_that.status,_that.at);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( OrderStatus status,  DateTime at)  $default,) {final _that = this;
switch (_that) {
case _OrderStatusChange():
return $default(_that.status,_that.at);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( OrderStatus status,  DateTime at)?  $default,) {final _that = this;
switch (_that) {
case _OrderStatusChange() when $default != null:
return $default(_that.status,_that.at);case _:
  return null;

}
}

}

/// @nodoc


class _OrderStatusChange implements OrderStatusChange {
  const _OrderStatusChange({required this.status, required this.at});
  

@override final  OrderStatus status;
@override final  DateTime at;

/// Create a copy of OrderStatusChange
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderStatusChangeCopyWith<_OrderStatusChange> get copyWith => __$OrderStatusChangeCopyWithImpl<_OrderStatusChange>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderStatusChange&&(identical(other.status, status) || other.status == status)&&(identical(other.at, at) || other.at == at));
}


@override
int get hashCode => Object.hash(runtimeType,status,at);

@override
String toString() {
  return 'OrderStatusChange(status: $status, at: $at)';
}


}

/// @nodoc
abstract mixin class _$OrderStatusChangeCopyWith<$Res> implements $OrderStatusChangeCopyWith<$Res> {
  factory _$OrderStatusChangeCopyWith(_OrderStatusChange value, $Res Function(_OrderStatusChange) _then) = __$OrderStatusChangeCopyWithImpl;
@override @useResult
$Res call({
 OrderStatus status, DateTime at
});




}
/// @nodoc
class __$OrderStatusChangeCopyWithImpl<$Res>
    implements _$OrderStatusChangeCopyWith<$Res> {
  __$OrderStatusChangeCopyWithImpl(this._self, this._then);

  final _OrderStatusChange _self;
  final $Res Function(_OrderStatusChange) _then;

/// Create a copy of OrderStatusChange
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? at = null,}) {
  return _then(_OrderStatusChange(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$OrderLine {

 String get name; int get quantity; String get unitPrice; String get subtotal;
/// Create a copy of OrderLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderLineCopyWith<OrderLine> get copyWith => _$OrderLineCopyWithImpl<OrderLine>(this as OrderLine, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderLine&&(identical(other.name, name) || other.name == name)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal));
}


@override
int get hashCode => Object.hash(runtimeType,name,quantity,unitPrice,subtotal);

@override
String toString() {
  return 'OrderLine(name: $name, quantity: $quantity, unitPrice: $unitPrice, subtotal: $subtotal)';
}


}

/// @nodoc
abstract mixin class $OrderLineCopyWith<$Res>  {
  factory $OrderLineCopyWith(OrderLine value, $Res Function(OrderLine) _then) = _$OrderLineCopyWithImpl;
@useResult
$Res call({
 String name, int quantity, String unitPrice, String subtotal
});




}
/// @nodoc
class _$OrderLineCopyWithImpl<$Res>
    implements $OrderLineCopyWith<$Res> {
  _$OrderLineCopyWithImpl(this._self, this._then);

  final OrderLine _self;
  final $Res Function(OrderLine) _then;

/// Create a copy of OrderLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? quantity = null,Object? unitPrice = null,Object? subtotal = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as String,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderLine].
extension OrderLinePatterns on OrderLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderLine value)  $default,){
final _that = this;
switch (_that) {
case _OrderLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderLine value)?  $default,){
final _that = this;
switch (_that) {
case _OrderLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  int quantity,  String unitPrice,  String subtotal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderLine() when $default != null:
return $default(_that.name,_that.quantity,_that.unitPrice,_that.subtotal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  int quantity,  String unitPrice,  String subtotal)  $default,) {final _that = this;
switch (_that) {
case _OrderLine():
return $default(_that.name,_that.quantity,_that.unitPrice,_that.subtotal);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  int quantity,  String unitPrice,  String subtotal)?  $default,) {final _that = this;
switch (_that) {
case _OrderLine() when $default != null:
return $default(_that.name,_that.quantity,_that.unitPrice,_that.subtotal);case _:
  return null;

}
}

}

/// @nodoc


class _OrderLine implements OrderLine {
  const _OrderLine({required this.name, required this.quantity, required this.unitPrice, required this.subtotal});
  

@override final  String name;
@override final  int quantity;
@override final  String unitPrice;
@override final  String subtotal;

/// Create a copy of OrderLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderLineCopyWith<_OrderLine> get copyWith => __$OrderLineCopyWithImpl<_OrderLine>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderLine&&(identical(other.name, name) || other.name == name)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal));
}


@override
int get hashCode => Object.hash(runtimeType,name,quantity,unitPrice,subtotal);

@override
String toString() {
  return 'OrderLine(name: $name, quantity: $quantity, unitPrice: $unitPrice, subtotal: $subtotal)';
}


}

/// @nodoc
abstract mixin class _$OrderLineCopyWith<$Res> implements $OrderLineCopyWith<$Res> {
  factory _$OrderLineCopyWith(_OrderLine value, $Res Function(_OrderLine) _then) = __$OrderLineCopyWithImpl;
@override @useResult
$Res call({
 String name, int quantity, String unitPrice, String subtotal
});




}
/// @nodoc
class __$OrderLineCopyWithImpl<$Res>
    implements _$OrderLineCopyWith<$Res> {
  __$OrderLineCopyWithImpl(this._self, this._then);

  final _OrderLine _self;
  final $Res Function(_OrderLine) _then;

/// Create a copy of OrderLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? quantity = null,Object? unitPrice = null,Object? subtotal = null,}) {
  return _then(_OrderLine(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as String,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$OrderProposal {

 String get id; ProposalStatus get status; List<OrderLine> get items; String get currency; String get total; DateTime get expiresAt;/// CA-7: qué cambió al intentar confirmar.
 String? get changeNote; String? get orderId; String? get orderNumber;/// CA-21: de la conversación de prueba del admin; no se confirma.
 bool get test;
/// Create a copy of OrderProposal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderProposalCopyWith<OrderProposal> get copyWith => _$OrderProposalCopyWithImpl<OrderProposal>(this as OrderProposal, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderProposal&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.total, total) || other.total == total)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.changeNote, changeNote) || other.changeNote == changeNote)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.orderNumber, orderNumber) || other.orderNumber == orderNumber)&&(identical(other.test, test) || other.test == test));
}


@override
int get hashCode => Object.hash(runtimeType,id,status,const DeepCollectionEquality().hash(items),currency,total,expiresAt,changeNote,orderId,orderNumber,test);

@override
String toString() {
  return 'OrderProposal(id: $id, status: $status, items: $items, currency: $currency, total: $total, expiresAt: $expiresAt, changeNote: $changeNote, orderId: $orderId, orderNumber: $orderNumber, test: $test)';
}


}

/// @nodoc
abstract mixin class $OrderProposalCopyWith<$Res>  {
  factory $OrderProposalCopyWith(OrderProposal value, $Res Function(OrderProposal) _then) = _$OrderProposalCopyWithImpl;
@useResult
$Res call({
 String id, ProposalStatus status, List<OrderLine> items, String currency, String total, DateTime expiresAt, String? changeNote, String? orderId, String? orderNumber, bool test
});




}
/// @nodoc
class _$OrderProposalCopyWithImpl<$Res>
    implements $OrderProposalCopyWith<$Res> {
  _$OrderProposalCopyWithImpl(this._self, this._then);

  final OrderProposal _self;
  final $Res Function(OrderProposal) _then;

/// Create a copy of OrderProposal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? items = null,Object? currency = null,Object? total = null,Object? expiresAt = null,Object? changeNote = freezed,Object? orderId = freezed,Object? orderNumber = freezed,Object? test = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProposalStatus,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<OrderLine>,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,changeNote: freezed == changeNote ? _self.changeNote : changeNote // ignore: cast_nullable_to_non_nullable
as String?,orderId: freezed == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String?,orderNumber: freezed == orderNumber ? _self.orderNumber : orderNumber // ignore: cast_nullable_to_non_nullable
as String?,test: null == test ? _self.test : test // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderProposal].
extension OrderProposalPatterns on OrderProposal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderProposal value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderProposal() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderProposal value)  $default,){
final _that = this;
switch (_that) {
case _OrderProposal():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderProposal value)?  $default,){
final _that = this;
switch (_that) {
case _OrderProposal() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ProposalStatus status,  List<OrderLine> items,  String currency,  String total,  DateTime expiresAt,  String? changeNote,  String? orderId,  String? orderNumber,  bool test)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderProposal() when $default != null:
return $default(_that.id,_that.status,_that.items,_that.currency,_that.total,_that.expiresAt,_that.changeNote,_that.orderId,_that.orderNumber,_that.test);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ProposalStatus status,  List<OrderLine> items,  String currency,  String total,  DateTime expiresAt,  String? changeNote,  String? orderId,  String? orderNumber,  bool test)  $default,) {final _that = this;
switch (_that) {
case _OrderProposal():
return $default(_that.id,_that.status,_that.items,_that.currency,_that.total,_that.expiresAt,_that.changeNote,_that.orderId,_that.orderNumber,_that.test);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ProposalStatus status,  List<OrderLine> items,  String currency,  String total,  DateTime expiresAt,  String? changeNote,  String? orderId,  String? orderNumber,  bool test)?  $default,) {final _that = this;
switch (_that) {
case _OrderProposal() when $default != null:
return $default(_that.id,_that.status,_that.items,_that.currency,_that.total,_that.expiresAt,_that.changeNote,_that.orderId,_that.orderNumber,_that.test);case _:
  return null;

}
}

}

/// @nodoc


class _OrderProposal extends OrderProposal {
  const _OrderProposal({required this.id, required this.status, required final  List<OrderLine> items, required this.currency, required this.total, required this.expiresAt, this.changeNote, this.orderId, this.orderNumber, this.test = false}): _items = items,super._();
  

@override final  String id;
@override final  ProposalStatus status;
 final  List<OrderLine> _items;
@override List<OrderLine> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  String currency;
@override final  String total;
@override final  DateTime expiresAt;
/// CA-7: qué cambió al intentar confirmar.
@override final  String? changeNote;
@override final  String? orderId;
@override final  String? orderNumber;
/// CA-21: de la conversación de prueba del admin; no se confirma.
@override@JsonKey() final  bool test;

/// Create a copy of OrderProposal
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderProposalCopyWith<_OrderProposal> get copyWith => __$OrderProposalCopyWithImpl<_OrderProposal>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderProposal&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.total, total) || other.total == total)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.changeNote, changeNote) || other.changeNote == changeNote)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.orderNumber, orderNumber) || other.orderNumber == orderNumber)&&(identical(other.test, test) || other.test == test));
}


@override
int get hashCode => Object.hash(runtimeType,id,status,const DeepCollectionEquality().hash(_items),currency,total,expiresAt,changeNote,orderId,orderNumber,test);

@override
String toString() {
  return 'OrderProposal(id: $id, status: $status, items: $items, currency: $currency, total: $total, expiresAt: $expiresAt, changeNote: $changeNote, orderId: $orderId, orderNumber: $orderNumber, test: $test)';
}


}

/// @nodoc
abstract mixin class _$OrderProposalCopyWith<$Res> implements $OrderProposalCopyWith<$Res> {
  factory _$OrderProposalCopyWith(_OrderProposal value, $Res Function(_OrderProposal) _then) = __$OrderProposalCopyWithImpl;
@override @useResult
$Res call({
 String id, ProposalStatus status, List<OrderLine> items, String currency, String total, DateTime expiresAt, String? changeNote, String? orderId, String? orderNumber, bool test
});




}
/// @nodoc
class __$OrderProposalCopyWithImpl<$Res>
    implements _$OrderProposalCopyWith<$Res> {
  __$OrderProposalCopyWithImpl(this._self, this._then);

  final _OrderProposal _self;
  final $Res Function(_OrderProposal) _then;

/// Create a copy of OrderProposal
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? items = null,Object? currency = null,Object? total = null,Object? expiresAt = null,Object? changeNote = freezed,Object? orderId = freezed,Object? orderNumber = freezed,Object? test = null,}) {
  return _then(_OrderProposal(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProposalStatus,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<OrderLine>,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,changeNote: freezed == changeNote ? _self.changeNote : changeNote // ignore: cast_nullable_to_non_nullable
as String?,orderId: freezed == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String?,orderNumber: freezed == orderNumber ? _self.orderNumber : orderNumber // ignore: cast_nullable_to_non_nullable
as String?,test: null == test ? _self.test : test // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$OrderSummary {

 String get id; String get number; String? get agentId; String get agentName; String get businessName; DateTime get createdAt; String get total; String get currency; OrderStatus get status;/// Spec 009 (CA-1): solo en la lista del admin.
 String? get customerName;
/// Create a copy of OrderSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderSummaryCopyWith<OrderSummary> get copyWith => _$OrderSummaryCopyWithImpl<OrderSummary>(this as OrderSummary, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.agentName, agentName) || other.agentName == agentName)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.status, status) || other.status == status)&&(identical(other.customerName, customerName) || other.customerName == customerName));
}


@override
int get hashCode => Object.hash(runtimeType,id,number,agentId,agentName,businessName,createdAt,total,currency,status,customerName);

@override
String toString() {
  return 'OrderSummary(id: $id, number: $number, agentId: $agentId, agentName: $agentName, businessName: $businessName, createdAt: $createdAt, total: $total, currency: $currency, status: $status, customerName: $customerName)';
}


}

/// @nodoc
abstract mixin class $OrderSummaryCopyWith<$Res>  {
  factory $OrderSummaryCopyWith(OrderSummary value, $Res Function(OrderSummary) _then) = _$OrderSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String number, String? agentId, String agentName, String businessName, DateTime createdAt, String total, String currency, OrderStatus status, String? customerName
});




}
/// @nodoc
class _$OrderSummaryCopyWithImpl<$Res>
    implements $OrderSummaryCopyWith<$Res> {
  _$OrderSummaryCopyWithImpl(this._self, this._then);

  final OrderSummary _self;
  final $Res Function(OrderSummary) _then;

/// Create a copy of OrderSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? agentId = freezed,Object? agentName = null,Object? businessName = null,Object? createdAt = null,Object? total = null,Object? currency = null,Object? status = null,Object? customerName = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,agentId: freezed == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String?,agentName: null == agentName ? _self.agentName : agentName // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,customerName: freezed == customerName ? _self.customerName : customerName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderSummary].
extension OrderSummaryPatterns on OrderSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderSummary value)  $default,){
final _that = this;
switch (_that) {
case _OrderSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderSummary value)?  $default,){
final _that = this;
switch (_that) {
case _OrderSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String number,  String? agentId,  String agentName,  String businessName,  DateTime createdAt,  String total,  String currency,  OrderStatus status,  String? customerName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderSummary() when $default != null:
return $default(_that.id,_that.number,_that.agentId,_that.agentName,_that.businessName,_that.createdAt,_that.total,_that.currency,_that.status,_that.customerName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String number,  String? agentId,  String agentName,  String businessName,  DateTime createdAt,  String total,  String currency,  OrderStatus status,  String? customerName)  $default,) {final _that = this;
switch (_that) {
case _OrderSummary():
return $default(_that.id,_that.number,_that.agentId,_that.agentName,_that.businessName,_that.createdAt,_that.total,_that.currency,_that.status,_that.customerName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String number,  String? agentId,  String agentName,  String businessName,  DateTime createdAt,  String total,  String currency,  OrderStatus status,  String? customerName)?  $default,) {final _that = this;
switch (_that) {
case _OrderSummary() when $default != null:
return $default(_that.id,_that.number,_that.agentId,_that.agentName,_that.businessName,_that.createdAt,_that.total,_that.currency,_that.status,_that.customerName);case _:
  return null;

}
}

}

/// @nodoc


class _OrderSummary implements OrderSummary {
  const _OrderSummary({required this.id, required this.number, this.agentId, required this.agentName, required this.businessName, required this.createdAt, required this.total, required this.currency, required this.status, this.customerName});
  

@override final  String id;
@override final  String number;
@override final  String? agentId;
@override final  String agentName;
@override final  String businessName;
@override final  DateTime createdAt;
@override final  String total;
@override final  String currency;
@override final  OrderStatus status;
/// Spec 009 (CA-1): solo en la lista del admin.
@override final  String? customerName;

/// Create a copy of OrderSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderSummaryCopyWith<_OrderSummary> get copyWith => __$OrderSummaryCopyWithImpl<_OrderSummary>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.agentName, agentName) || other.agentName == agentName)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.status, status) || other.status == status)&&(identical(other.customerName, customerName) || other.customerName == customerName));
}


@override
int get hashCode => Object.hash(runtimeType,id,number,agentId,agentName,businessName,createdAt,total,currency,status,customerName);

@override
String toString() {
  return 'OrderSummary(id: $id, number: $number, agentId: $agentId, agentName: $agentName, businessName: $businessName, createdAt: $createdAt, total: $total, currency: $currency, status: $status, customerName: $customerName)';
}


}

/// @nodoc
abstract mixin class _$OrderSummaryCopyWith<$Res> implements $OrderSummaryCopyWith<$Res> {
  factory _$OrderSummaryCopyWith(_OrderSummary value, $Res Function(_OrderSummary) _then) = __$OrderSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String number, String? agentId, String agentName, String businessName, DateTime createdAt, String total, String currency, OrderStatus status, String? customerName
});




}
/// @nodoc
class __$OrderSummaryCopyWithImpl<$Res>
    implements _$OrderSummaryCopyWith<$Res> {
  __$OrderSummaryCopyWithImpl(this._self, this._then);

  final _OrderSummary _self;
  final $Res Function(_OrderSummary) _then;

/// Create a copy of OrderSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? agentId = freezed,Object? agentName = null,Object? businessName = null,Object? createdAt = null,Object? total = null,Object? currency = null,Object? status = null,Object? customerName = freezed,}) {
  return _then(_OrderSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,agentId: freezed == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String?,agentName: null == agentName ? _self.agentName : agentName // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,customerName: freezed == customerName ? _self.customerName : customerName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$OrdersPage {

 List<OrderSummary> get orders; String? get nextCursor;
/// Create a copy of OrdersPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrdersPageCopyWith<OrdersPage> get copyWith => _$OrdersPageCopyWithImpl<OrdersPage>(this as OrdersPage, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrdersPage&&const DeepCollectionEquality().equals(other.orders, orders)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(orders),nextCursor);

@override
String toString() {
  return 'OrdersPage(orders: $orders, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class $OrdersPageCopyWith<$Res>  {
  factory $OrdersPageCopyWith(OrdersPage value, $Res Function(OrdersPage) _then) = _$OrdersPageCopyWithImpl;
@useResult
$Res call({
 List<OrderSummary> orders, String? nextCursor
});




}
/// @nodoc
class _$OrdersPageCopyWithImpl<$Res>
    implements $OrdersPageCopyWith<$Res> {
  _$OrdersPageCopyWithImpl(this._self, this._then);

  final OrdersPage _self;
  final $Res Function(OrdersPage) _then;

/// Create a copy of OrdersPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orders = null,Object? nextCursor = freezed,}) {
  return _then(_self.copyWith(
orders: null == orders ? _self.orders : orders // ignore: cast_nullable_to_non_nullable
as List<OrderSummary>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrdersPage].
extension OrdersPagePatterns on OrdersPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrdersPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrdersPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrdersPage value)  $default,){
final _that = this;
switch (_that) {
case _OrdersPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrdersPage value)?  $default,){
final _that = this;
switch (_that) {
case _OrdersPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<OrderSummary> orders,  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrdersPage() when $default != null:
return $default(_that.orders,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<OrderSummary> orders,  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _OrdersPage():
return $default(_that.orders,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<OrderSummary> orders,  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _OrdersPage() when $default != null:
return $default(_that.orders,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc


class _OrdersPage implements OrdersPage {
  const _OrdersPage({required final  List<OrderSummary> orders, this.nextCursor}): _orders = orders;
  

 final  List<OrderSummary> _orders;
@override List<OrderSummary> get orders {
  if (_orders is EqualUnmodifiableListView) return _orders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_orders);
}

@override final  String? nextCursor;

/// Create a copy of OrdersPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrdersPageCopyWith<_OrdersPage> get copyWith => __$OrdersPageCopyWithImpl<_OrdersPage>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrdersPage&&const DeepCollectionEquality().equals(other._orders, _orders)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_orders),nextCursor);

@override
String toString() {
  return 'OrdersPage(orders: $orders, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$OrdersPageCopyWith<$Res> implements $OrdersPageCopyWith<$Res> {
  factory _$OrdersPageCopyWith(_OrdersPage value, $Res Function(_OrdersPage) _then) = __$OrdersPageCopyWithImpl;
@override @useResult
$Res call({
 List<OrderSummary> orders, String? nextCursor
});




}
/// @nodoc
class __$OrdersPageCopyWithImpl<$Res>
    implements _$OrdersPageCopyWith<$Res> {
  __$OrdersPageCopyWithImpl(this._self, this._then);

  final _OrdersPage _self;
  final $Res Function(_OrdersPage) _then;

/// Create a copy of OrdersPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orders = null,Object? nextCursor = freezed,}) {
  return _then(_OrdersPage(
orders: null == orders ? _self._orders : orders // ignore: cast_nullable_to_non_nullable
as List<OrderSummary>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$Order {

 OrderSummary get summary; List<OrderLine> get items; String get customerName; String get phone; String get address; String? get note;/// CA-16: el contacto del negocio para pedir cambios.
 String? get fallbackContact;/// Spec 009 (CA-7): cuándo pasó a cada estado.
 List<OrderStatusChange> get history;/// Spec 009 (CA-13b): el motivo que escribió el negocio, si se canceló.
 String? get cancelReason;
/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderCopyWith<Order> get copyWith => _$OrderCopyWithImpl<Order>(this as Order, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Order&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.customerName, customerName) || other.customerName == customerName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.address, address) || other.address == address)&&(identical(other.note, note) || other.note == note)&&(identical(other.fallbackContact, fallbackContact) || other.fallbackContact == fallbackContact)&&const DeepCollectionEquality().equals(other.history, history)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason));
}


@override
int get hashCode => Object.hash(runtimeType,summary,const DeepCollectionEquality().hash(items),customerName,phone,address,note,fallbackContact,const DeepCollectionEquality().hash(history),cancelReason);

@override
String toString() {
  return 'Order(summary: $summary, items: $items, customerName: $customerName, phone: $phone, address: $address, note: $note, fallbackContact: $fallbackContact, history: $history, cancelReason: $cancelReason)';
}


}

/// @nodoc
abstract mixin class $OrderCopyWith<$Res>  {
  factory $OrderCopyWith(Order value, $Res Function(Order) _then) = _$OrderCopyWithImpl;
@useResult
$Res call({
 OrderSummary summary, List<OrderLine> items, String customerName, String phone, String address, String? note, String? fallbackContact, List<OrderStatusChange> history, String? cancelReason
});


$OrderSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class _$OrderCopyWithImpl<$Res>
    implements $OrderCopyWith<$Res> {
  _$OrderCopyWithImpl(this._self, this._then);

  final Order _self;
  final $Res Function(Order) _then;

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? summary = null,Object? items = null,Object? customerName = null,Object? phone = null,Object? address = null,Object? note = freezed,Object? fallbackContact = freezed,Object? history = null,Object? cancelReason = freezed,}) {
  return _then(_self.copyWith(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as OrderSummary,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<OrderLine>,customerName: null == customerName ? _self.customerName : customerName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,fallbackContact: freezed == fallbackContact ? _self.fallbackContact : fallbackContact // ignore: cast_nullable_to_non_nullable
as String?,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as List<OrderStatusChange>,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderSummaryCopyWith<$Res> get summary {
  
  return $OrderSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [Order].
extension OrderPatterns on Order {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Order value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Order() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Order value)  $default,){
final _that = this;
switch (_that) {
case _Order():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Order value)?  $default,){
final _that = this;
switch (_that) {
case _Order() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( OrderSummary summary,  List<OrderLine> items,  String customerName,  String phone,  String address,  String? note,  String? fallbackContact,  List<OrderStatusChange> history,  String? cancelReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Order() when $default != null:
return $default(_that.summary,_that.items,_that.customerName,_that.phone,_that.address,_that.note,_that.fallbackContact,_that.history,_that.cancelReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( OrderSummary summary,  List<OrderLine> items,  String customerName,  String phone,  String address,  String? note,  String? fallbackContact,  List<OrderStatusChange> history,  String? cancelReason)  $default,) {final _that = this;
switch (_that) {
case _Order():
return $default(_that.summary,_that.items,_that.customerName,_that.phone,_that.address,_that.note,_that.fallbackContact,_that.history,_that.cancelReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( OrderSummary summary,  List<OrderLine> items,  String customerName,  String phone,  String address,  String? note,  String? fallbackContact,  List<OrderStatusChange> history,  String? cancelReason)?  $default,) {final _that = this;
switch (_that) {
case _Order() when $default != null:
return $default(_that.summary,_that.items,_that.customerName,_that.phone,_that.address,_that.note,_that.fallbackContact,_that.history,_that.cancelReason);case _:
  return null;

}
}

}

/// @nodoc


class _Order implements Order {
  const _Order({required this.summary, required final  List<OrderLine> items, required this.customerName, required this.phone, required this.address, this.note, this.fallbackContact, final  List<OrderStatusChange> history = const [], this.cancelReason}): _items = items,_history = history;
  

@override final  OrderSummary summary;
 final  List<OrderLine> _items;
@override List<OrderLine> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  String customerName;
@override final  String phone;
@override final  String address;
@override final  String? note;
/// CA-16: el contacto del negocio para pedir cambios.
@override final  String? fallbackContact;
/// Spec 009 (CA-7): cuándo pasó a cada estado.
 final  List<OrderStatusChange> _history;
/// Spec 009 (CA-7): cuándo pasó a cada estado.
@override@JsonKey() List<OrderStatusChange> get history {
  if (_history is EqualUnmodifiableListView) return _history;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_history);
}

/// Spec 009 (CA-13b): el motivo que escribió el negocio, si se canceló.
@override final  String? cancelReason;

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderCopyWith<_Order> get copyWith => __$OrderCopyWithImpl<_Order>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Order&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.customerName, customerName) || other.customerName == customerName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.address, address) || other.address == address)&&(identical(other.note, note) || other.note == note)&&(identical(other.fallbackContact, fallbackContact) || other.fallbackContact == fallbackContact)&&const DeepCollectionEquality().equals(other._history, _history)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason));
}


@override
int get hashCode => Object.hash(runtimeType,summary,const DeepCollectionEquality().hash(_items),customerName,phone,address,note,fallbackContact,const DeepCollectionEquality().hash(_history),cancelReason);

@override
String toString() {
  return 'Order(summary: $summary, items: $items, customerName: $customerName, phone: $phone, address: $address, note: $note, fallbackContact: $fallbackContact, history: $history, cancelReason: $cancelReason)';
}


}

/// @nodoc
abstract mixin class _$OrderCopyWith<$Res> implements $OrderCopyWith<$Res> {
  factory _$OrderCopyWith(_Order value, $Res Function(_Order) _then) = __$OrderCopyWithImpl;
@override @useResult
$Res call({
 OrderSummary summary, List<OrderLine> items, String customerName, String phone, String address, String? note, String? fallbackContact, List<OrderStatusChange> history, String? cancelReason
});


@override $OrderSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class __$OrderCopyWithImpl<$Res>
    implements _$OrderCopyWith<$Res> {
  __$OrderCopyWithImpl(this._self, this._then);

  final _Order _self;
  final $Res Function(_Order) _then;

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? summary = null,Object? items = null,Object? customerName = null,Object? phone = null,Object? address = null,Object? note = freezed,Object? fallbackContact = freezed,Object? history = null,Object? cancelReason = freezed,}) {
  return _then(_Order(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as OrderSummary,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<OrderLine>,customerName: null == customerName ? _self.customerName : customerName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,fallbackContact: freezed == fallbackContact ? _self.fallbackContact : fallbackContact // ignore: cast_nullable_to_non_nullable
as String?,history: null == history ? _self._history : history // ignore: cast_nullable_to_non_nullable
as List<OrderStatusChange>,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderSummaryCopyWith<$Res> get summary {
  
  return $OrderSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

/// @nodoc
mixin _$DeliveryDetails {

 String get phone; String get address; String? get note;
/// Create a copy of DeliveryDetails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeliveryDetailsCopyWith<DeliveryDetails> get copyWith => _$DeliveryDetailsCopyWithImpl<DeliveryDetails>(this as DeliveryDetails, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeliveryDetails&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.address, address) || other.address == address)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,phone,address,note);

@override
String toString() {
  return 'DeliveryDetails(phone: $phone, address: $address, note: $note)';
}


}

/// @nodoc
abstract mixin class $DeliveryDetailsCopyWith<$Res>  {
  factory $DeliveryDetailsCopyWith(DeliveryDetails value, $Res Function(DeliveryDetails) _then) = _$DeliveryDetailsCopyWithImpl;
@useResult
$Res call({
 String phone, String address, String? note
});




}
/// @nodoc
class _$DeliveryDetailsCopyWithImpl<$Res>
    implements $DeliveryDetailsCopyWith<$Res> {
  _$DeliveryDetailsCopyWithImpl(this._self, this._then);

  final DeliveryDetails _self;
  final $Res Function(DeliveryDetails) _then;

/// Create a copy of DeliveryDetails
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phone = null,Object? address = null,Object? note = freezed,}) {
  return _then(_self.copyWith(
phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DeliveryDetails].
extension DeliveryDetailsPatterns on DeliveryDetails {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeliveryDetails value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeliveryDetails() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeliveryDetails value)  $default,){
final _that = this;
switch (_that) {
case _DeliveryDetails():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeliveryDetails value)?  $default,){
final _that = this;
switch (_that) {
case _DeliveryDetails() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String phone,  String address,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeliveryDetails() when $default != null:
return $default(_that.phone,_that.address,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String phone,  String address,  String? note)  $default,) {final _that = this;
switch (_that) {
case _DeliveryDetails():
return $default(_that.phone,_that.address,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String phone,  String address,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _DeliveryDetails() when $default != null:
return $default(_that.phone,_that.address,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _DeliveryDetails implements DeliveryDetails {
  const _DeliveryDetails({required this.phone, required this.address, this.note});
  

@override final  String phone;
@override final  String address;
@override final  String? note;

/// Create a copy of DeliveryDetails
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeliveryDetailsCopyWith<_DeliveryDetails> get copyWith => __$DeliveryDetailsCopyWithImpl<_DeliveryDetails>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeliveryDetails&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.address, address) || other.address == address)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,phone,address,note);

@override
String toString() {
  return 'DeliveryDetails(phone: $phone, address: $address, note: $note)';
}


}

/// @nodoc
abstract mixin class _$DeliveryDetailsCopyWith<$Res> implements $DeliveryDetailsCopyWith<$Res> {
  factory _$DeliveryDetailsCopyWith(_DeliveryDetails value, $Res Function(_DeliveryDetails) _then) = __$DeliveryDetailsCopyWithImpl;
@override @useResult
$Res call({
 String phone, String address, String? note
});




}
/// @nodoc
class __$DeliveryDetailsCopyWithImpl<$Res>
    implements _$DeliveryDetailsCopyWith<$Res> {
  __$DeliveryDetailsCopyWithImpl(this._self, this._then);

  final _DeliveryDetails _self;
  final $Res Function(_DeliveryDetails) _then;

/// Create a copy of DeliveryDetails
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phone = null,Object? address = null,Object? note = freezed,}) {
  return _then(_DeliveryDetails(
phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$DeliveryDefaults {

 String? get phone; String? get address;
/// Create a copy of DeliveryDefaults
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeliveryDefaultsCopyWith<DeliveryDefaults> get copyWith => _$DeliveryDefaultsCopyWithImpl<DeliveryDefaults>(this as DeliveryDefaults, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeliveryDefaults&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.address, address) || other.address == address));
}


@override
int get hashCode => Object.hash(runtimeType,phone,address);

@override
String toString() {
  return 'DeliveryDefaults(phone: $phone, address: $address)';
}


}

/// @nodoc
abstract mixin class $DeliveryDefaultsCopyWith<$Res>  {
  factory $DeliveryDefaultsCopyWith(DeliveryDefaults value, $Res Function(DeliveryDefaults) _then) = _$DeliveryDefaultsCopyWithImpl;
@useResult
$Res call({
 String? phone, String? address
});




}
/// @nodoc
class _$DeliveryDefaultsCopyWithImpl<$Res>
    implements $DeliveryDefaultsCopyWith<$Res> {
  _$DeliveryDefaultsCopyWithImpl(this._self, this._then);

  final DeliveryDefaults _self;
  final $Res Function(DeliveryDefaults) _then;

/// Create a copy of DeliveryDefaults
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phone = freezed,Object? address = freezed,}) {
  return _then(_self.copyWith(
phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DeliveryDefaults].
extension DeliveryDefaultsPatterns on DeliveryDefaults {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeliveryDefaults value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeliveryDefaults() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeliveryDefaults value)  $default,){
final _that = this;
switch (_that) {
case _DeliveryDefaults():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeliveryDefaults value)?  $default,){
final _that = this;
switch (_that) {
case _DeliveryDefaults() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? phone,  String? address)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeliveryDefaults() when $default != null:
return $default(_that.phone,_that.address);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? phone,  String? address)  $default,) {final _that = this;
switch (_that) {
case _DeliveryDefaults():
return $default(_that.phone,_that.address);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? phone,  String? address)?  $default,) {final _that = this;
switch (_that) {
case _DeliveryDefaults() when $default != null:
return $default(_that.phone,_that.address);case _:
  return null;

}
}

}

/// @nodoc


class _DeliveryDefaults implements DeliveryDefaults {
  const _DeliveryDefaults({this.phone, this.address});
  

@override final  String? phone;
@override final  String? address;

/// Create a copy of DeliveryDefaults
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeliveryDefaultsCopyWith<_DeliveryDefaults> get copyWith => __$DeliveryDefaultsCopyWithImpl<_DeliveryDefaults>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeliveryDefaults&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.address, address) || other.address == address));
}


@override
int get hashCode => Object.hash(runtimeType,phone,address);

@override
String toString() {
  return 'DeliveryDefaults(phone: $phone, address: $address)';
}


}

/// @nodoc
abstract mixin class _$DeliveryDefaultsCopyWith<$Res> implements $DeliveryDefaultsCopyWith<$Res> {
  factory _$DeliveryDefaultsCopyWith(_DeliveryDefaults value, $Res Function(_DeliveryDefaults) _then) = __$DeliveryDefaultsCopyWithImpl;
@override @useResult
$Res call({
 String? phone, String? address
});




}
/// @nodoc
class __$DeliveryDefaultsCopyWithImpl<$Res>
    implements _$DeliveryDefaultsCopyWith<$Res> {
  __$DeliveryDefaultsCopyWithImpl(this._self, this._then);

  final _DeliveryDefaults _self;
  final $Res Function(_DeliveryDefaults) _then;

/// Create a copy of DeliveryDefaults
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phone = freezed,Object? address = freezed,}) {
  return _then(_DeliveryDefaults(
phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$OrderFilter {

 OrderStatus? get status; String? get agentId;
/// Create a copy of OrderFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderFilterCopyWith<OrderFilter> get copyWith => _$OrderFilterCopyWithImpl<OrderFilter>(this as OrderFilter, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderFilter&&(identical(other.status, status) || other.status == status)&&(identical(other.agentId, agentId) || other.agentId == agentId));
}


@override
int get hashCode => Object.hash(runtimeType,status,agentId);

@override
String toString() {
  return 'OrderFilter(status: $status, agentId: $agentId)';
}


}

/// @nodoc
abstract mixin class $OrderFilterCopyWith<$Res>  {
  factory $OrderFilterCopyWith(OrderFilter value, $Res Function(OrderFilter) _then) = _$OrderFilterCopyWithImpl;
@useResult
$Res call({
 OrderStatus? status, String? agentId
});




}
/// @nodoc
class _$OrderFilterCopyWithImpl<$Res>
    implements $OrderFilterCopyWith<$Res> {
  _$OrderFilterCopyWithImpl(this._self, this._then);

  final OrderFilter _self;
  final $Res Function(OrderFilter) _then;

/// Create a copy of OrderFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = freezed,Object? agentId = freezed,}) {
  return _then(_self.copyWith(
status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus?,agentId: freezed == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderFilter].
extension OrderFilterPatterns on OrderFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderFilter value)  $default,){
final _that = this;
switch (_that) {
case _OrderFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderFilter value)?  $default,){
final _that = this;
switch (_that) {
case _OrderFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( OrderStatus? status,  String? agentId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderFilter() when $default != null:
return $default(_that.status,_that.agentId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( OrderStatus? status,  String? agentId)  $default,) {final _that = this;
switch (_that) {
case _OrderFilter():
return $default(_that.status,_that.agentId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( OrderStatus? status,  String? agentId)?  $default,) {final _that = this;
switch (_that) {
case _OrderFilter() when $default != null:
return $default(_that.status,_that.agentId);case _:
  return null;

}
}

}

/// @nodoc


class _OrderFilter implements OrderFilter {
  const _OrderFilter({this.status, this.agentId});
  

@override final  OrderStatus? status;
@override final  String? agentId;

/// Create a copy of OrderFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderFilterCopyWith<_OrderFilter> get copyWith => __$OrderFilterCopyWithImpl<_OrderFilter>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderFilter&&(identical(other.status, status) || other.status == status)&&(identical(other.agentId, agentId) || other.agentId == agentId));
}


@override
int get hashCode => Object.hash(runtimeType,status,agentId);

@override
String toString() {
  return 'OrderFilter(status: $status, agentId: $agentId)';
}


}

/// @nodoc
abstract mixin class _$OrderFilterCopyWith<$Res> implements $OrderFilterCopyWith<$Res> {
  factory _$OrderFilterCopyWith(_OrderFilter value, $Res Function(_OrderFilter) _then) = __$OrderFilterCopyWithImpl;
@override @useResult
$Res call({
 OrderStatus? status, String? agentId
});




}
/// @nodoc
class __$OrderFilterCopyWithImpl<$Res>
    implements _$OrderFilterCopyWith<$Res> {
  __$OrderFilterCopyWithImpl(this._self, this._then);

  final _OrderFilter _self;
  final $Res Function(_OrderFilter) _then;

/// Create a copy of OrderFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = freezed,Object? agentId = freezed,}) {
  return _then(_OrderFilter(
status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus?,agentId: freezed == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
