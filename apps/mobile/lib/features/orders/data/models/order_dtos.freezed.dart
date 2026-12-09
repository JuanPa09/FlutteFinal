// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OrderLineDto {

 String get name; int get quantity; String get unitPrice; String get subtotal;
/// Create a copy of OrderLineDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderLineDtoCopyWith<OrderLineDto> get copyWith => _$OrderLineDtoCopyWithImpl<OrderLineDto>(this as OrderLineDto, _$identity);

  /// Serializes this OrderLineDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderLineDto&&(identical(other.name, name) || other.name == name)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,quantity,unitPrice,subtotal);

@override
String toString() {
  return 'OrderLineDto(name: $name, quantity: $quantity, unitPrice: $unitPrice, subtotal: $subtotal)';
}


}

/// @nodoc
abstract mixin class $OrderLineDtoCopyWith<$Res>  {
  factory $OrderLineDtoCopyWith(OrderLineDto value, $Res Function(OrderLineDto) _then) = _$OrderLineDtoCopyWithImpl;
@useResult
$Res call({
 String name, int quantity, String unitPrice, String subtotal
});




}
/// @nodoc
class _$OrderLineDtoCopyWithImpl<$Res>
    implements $OrderLineDtoCopyWith<$Res> {
  _$OrderLineDtoCopyWithImpl(this._self, this._then);

  final OrderLineDto _self;
  final $Res Function(OrderLineDto) _then;

/// Create a copy of OrderLineDto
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


/// Adds pattern-matching-related methods to [OrderLineDto].
extension OrderLineDtoPatterns on OrderLineDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderLineDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderLineDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderLineDto value)  $default,){
final _that = this;
switch (_that) {
case _OrderLineDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderLineDto value)?  $default,){
final _that = this;
switch (_that) {
case _OrderLineDto() when $default != null:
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
case _OrderLineDto() when $default != null:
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
case _OrderLineDto():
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
case _OrderLineDto() when $default != null:
return $default(_that.name,_that.quantity,_that.unitPrice,_that.subtotal);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderLineDto extends OrderLineDto {
  const _OrderLineDto({required this.name, required this.quantity, required this.unitPrice, required this.subtotal}): super._();
  factory _OrderLineDto.fromJson(Map<String, dynamic> json) => _$OrderLineDtoFromJson(json);

@override final  String name;
@override final  int quantity;
@override final  String unitPrice;
@override final  String subtotal;

/// Create a copy of OrderLineDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderLineDtoCopyWith<_OrderLineDto> get copyWith => __$OrderLineDtoCopyWithImpl<_OrderLineDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderLineDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderLineDto&&(identical(other.name, name) || other.name == name)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,quantity,unitPrice,subtotal);

@override
String toString() {
  return 'OrderLineDto(name: $name, quantity: $quantity, unitPrice: $unitPrice, subtotal: $subtotal)';
}


}

/// @nodoc
abstract mixin class _$OrderLineDtoCopyWith<$Res> implements $OrderLineDtoCopyWith<$Res> {
  factory _$OrderLineDtoCopyWith(_OrderLineDto value, $Res Function(_OrderLineDto) _then) = __$OrderLineDtoCopyWithImpl;
@override @useResult
$Res call({
 String name, int quantity, String unitPrice, String subtotal
});




}
/// @nodoc
class __$OrderLineDtoCopyWithImpl<$Res>
    implements _$OrderLineDtoCopyWith<$Res> {
  __$OrderLineDtoCopyWithImpl(this._self, this._then);

  final _OrderLineDto _self;
  final $Res Function(_OrderLineDto) _then;

/// Create a copy of OrderLineDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? quantity = null,Object? unitPrice = null,Object? subtotal = null,}) {
  return _then(_OrderLineDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as String,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$OrderProposalDto {

 String get id; String get status; List<OrderLineDto> get items; String get currency; String get total; DateTime get expiresAt; String? get changeNote; String? get orderId; String? get orderNumber; bool get test;
/// Create a copy of OrderProposalDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderProposalDtoCopyWith<OrderProposalDto> get copyWith => _$OrderProposalDtoCopyWithImpl<OrderProposalDto>(this as OrderProposalDto, _$identity);

  /// Serializes this OrderProposalDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderProposalDto&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.total, total) || other.total == total)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.changeNote, changeNote) || other.changeNote == changeNote)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.orderNumber, orderNumber) || other.orderNumber == orderNumber)&&(identical(other.test, test) || other.test == test));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,status,const DeepCollectionEquality().hash(items),currency,total,expiresAt,changeNote,orderId,orderNumber,test);

@override
String toString() {
  return 'OrderProposalDto(id: $id, status: $status, items: $items, currency: $currency, total: $total, expiresAt: $expiresAt, changeNote: $changeNote, orderId: $orderId, orderNumber: $orderNumber, test: $test)';
}


}

/// @nodoc
abstract mixin class $OrderProposalDtoCopyWith<$Res>  {
  factory $OrderProposalDtoCopyWith(OrderProposalDto value, $Res Function(OrderProposalDto) _then) = _$OrderProposalDtoCopyWithImpl;
@useResult
$Res call({
 String id, String status, List<OrderLineDto> items, String currency, String total, DateTime expiresAt, String? changeNote, String? orderId, String? orderNumber, bool test
});




}
/// @nodoc
class _$OrderProposalDtoCopyWithImpl<$Res>
    implements $OrderProposalDtoCopyWith<$Res> {
  _$OrderProposalDtoCopyWithImpl(this._self, this._then);

  final OrderProposalDto _self;
  final $Res Function(OrderProposalDto) _then;

/// Create a copy of OrderProposalDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? items = null,Object? currency = null,Object? total = null,Object? expiresAt = null,Object? changeNote = freezed,Object? orderId = freezed,Object? orderNumber = freezed,Object? test = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<OrderLineDto>,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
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


/// Adds pattern-matching-related methods to [OrderProposalDto].
extension OrderProposalDtoPatterns on OrderProposalDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderProposalDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderProposalDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderProposalDto value)  $default,){
final _that = this;
switch (_that) {
case _OrderProposalDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderProposalDto value)?  $default,){
final _that = this;
switch (_that) {
case _OrderProposalDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String status,  List<OrderLineDto> items,  String currency,  String total,  DateTime expiresAt,  String? changeNote,  String? orderId,  String? orderNumber,  bool test)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderProposalDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String status,  List<OrderLineDto> items,  String currency,  String total,  DateTime expiresAt,  String? changeNote,  String? orderId,  String? orderNumber,  bool test)  $default,) {final _that = this;
switch (_that) {
case _OrderProposalDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String status,  List<OrderLineDto> items,  String currency,  String total,  DateTime expiresAt,  String? changeNote,  String? orderId,  String? orderNumber,  bool test)?  $default,) {final _that = this;
switch (_that) {
case _OrderProposalDto() when $default != null:
return $default(_that.id,_that.status,_that.items,_that.currency,_that.total,_that.expiresAt,_that.changeNote,_that.orderId,_that.orderNumber,_that.test);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderProposalDto extends OrderProposalDto {
  const _OrderProposalDto({required this.id, required this.status, required final  List<OrderLineDto> items, required this.currency, required this.total, required this.expiresAt, this.changeNote, this.orderId, this.orderNumber, this.test = false}): _items = items,super._();
  factory _OrderProposalDto.fromJson(Map<String, dynamic> json) => _$OrderProposalDtoFromJson(json);

@override final  String id;
@override final  String status;
 final  List<OrderLineDto> _items;
@override List<OrderLineDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  String currency;
@override final  String total;
@override final  DateTime expiresAt;
@override final  String? changeNote;
@override final  String? orderId;
@override final  String? orderNumber;
@override@JsonKey() final  bool test;

/// Create a copy of OrderProposalDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderProposalDtoCopyWith<_OrderProposalDto> get copyWith => __$OrderProposalDtoCopyWithImpl<_OrderProposalDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderProposalDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderProposalDto&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.total, total) || other.total == total)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.changeNote, changeNote) || other.changeNote == changeNote)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.orderNumber, orderNumber) || other.orderNumber == orderNumber)&&(identical(other.test, test) || other.test == test));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,status,const DeepCollectionEquality().hash(_items),currency,total,expiresAt,changeNote,orderId,orderNumber,test);

@override
String toString() {
  return 'OrderProposalDto(id: $id, status: $status, items: $items, currency: $currency, total: $total, expiresAt: $expiresAt, changeNote: $changeNote, orderId: $orderId, orderNumber: $orderNumber, test: $test)';
}


}

/// @nodoc
abstract mixin class _$OrderProposalDtoCopyWith<$Res> implements $OrderProposalDtoCopyWith<$Res> {
  factory _$OrderProposalDtoCopyWith(_OrderProposalDto value, $Res Function(_OrderProposalDto) _then) = __$OrderProposalDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String status, List<OrderLineDto> items, String currency, String total, DateTime expiresAt, String? changeNote, String? orderId, String? orderNumber, bool test
});




}
/// @nodoc
class __$OrderProposalDtoCopyWithImpl<$Res>
    implements _$OrderProposalDtoCopyWith<$Res> {
  __$OrderProposalDtoCopyWithImpl(this._self, this._then);

  final _OrderProposalDto _self;
  final $Res Function(_OrderProposalDto) _then;

/// Create a copy of OrderProposalDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? items = null,Object? currency = null,Object? total = null,Object? expiresAt = null,Object? changeNote = freezed,Object? orderId = freezed,Object? orderNumber = freezed,Object? test = null,}) {
  return _then(_OrderProposalDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<OrderLineDto>,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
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
mixin _$OrderSummaryDto {

 String get id; String get number; String? get agentId; String get agentName; String get businessName; DateTime get createdAt; String get total; String get currency; String get status; String? get customerName;
/// Create a copy of OrderSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderSummaryDtoCopyWith<OrderSummaryDto> get copyWith => _$OrderSummaryDtoCopyWithImpl<OrderSummaryDto>(this as OrderSummaryDto, _$identity);

  /// Serializes this OrderSummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderSummaryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.agentName, agentName) || other.agentName == agentName)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.status, status) || other.status == status)&&(identical(other.customerName, customerName) || other.customerName == customerName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,number,agentId,agentName,businessName,createdAt,total,currency,status,customerName);

@override
String toString() {
  return 'OrderSummaryDto(id: $id, number: $number, agentId: $agentId, agentName: $agentName, businessName: $businessName, createdAt: $createdAt, total: $total, currency: $currency, status: $status, customerName: $customerName)';
}


}

/// @nodoc
abstract mixin class $OrderSummaryDtoCopyWith<$Res>  {
  factory $OrderSummaryDtoCopyWith(OrderSummaryDto value, $Res Function(OrderSummaryDto) _then) = _$OrderSummaryDtoCopyWithImpl;
@useResult
$Res call({
 String id, String number, String? agentId, String agentName, String businessName, DateTime createdAt, String total, String currency, String status, String? customerName
});




}
/// @nodoc
class _$OrderSummaryDtoCopyWithImpl<$Res>
    implements $OrderSummaryDtoCopyWith<$Res> {
  _$OrderSummaryDtoCopyWithImpl(this._self, this._then);

  final OrderSummaryDto _self;
  final $Res Function(OrderSummaryDto) _then;

/// Create a copy of OrderSummaryDto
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
as String,customerName: freezed == customerName ? _self.customerName : customerName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderSummaryDto].
extension OrderSummaryDtoPatterns on OrderSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _OrderSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _OrderSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String number,  String? agentId,  String agentName,  String businessName,  DateTime createdAt,  String total,  String currency,  String status,  String? customerName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderSummaryDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String number,  String? agentId,  String agentName,  String businessName,  DateTime createdAt,  String total,  String currency,  String status,  String? customerName)  $default,) {final _that = this;
switch (_that) {
case _OrderSummaryDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String number,  String? agentId,  String agentName,  String businessName,  DateTime createdAt,  String total,  String currency,  String status,  String? customerName)?  $default,) {final _that = this;
switch (_that) {
case _OrderSummaryDto() when $default != null:
return $default(_that.id,_that.number,_that.agentId,_that.agentName,_that.businessName,_that.createdAt,_that.total,_that.currency,_that.status,_that.customerName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderSummaryDto extends OrderSummaryDto {
  const _OrderSummaryDto({required this.id, required this.number, this.agentId, required this.agentName, required this.businessName, required this.createdAt, required this.total, required this.currency, required this.status, this.customerName}): super._();
  factory _OrderSummaryDto.fromJson(Map<String, dynamic> json) => _$OrderSummaryDtoFromJson(json);

@override final  String id;
@override final  String number;
@override final  String? agentId;
@override final  String agentName;
@override final  String businessName;
@override final  DateTime createdAt;
@override final  String total;
@override final  String currency;
@override final  String status;
@override final  String? customerName;

/// Create a copy of OrderSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderSummaryDtoCopyWith<_OrderSummaryDto> get copyWith => __$OrderSummaryDtoCopyWithImpl<_OrderSummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderSummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderSummaryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.agentName, agentName) || other.agentName == agentName)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.status, status) || other.status == status)&&(identical(other.customerName, customerName) || other.customerName == customerName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,number,agentId,agentName,businessName,createdAt,total,currency,status,customerName);

@override
String toString() {
  return 'OrderSummaryDto(id: $id, number: $number, agentId: $agentId, agentName: $agentName, businessName: $businessName, createdAt: $createdAt, total: $total, currency: $currency, status: $status, customerName: $customerName)';
}


}

/// @nodoc
abstract mixin class _$OrderSummaryDtoCopyWith<$Res> implements $OrderSummaryDtoCopyWith<$Res> {
  factory _$OrderSummaryDtoCopyWith(_OrderSummaryDto value, $Res Function(_OrderSummaryDto) _then) = __$OrderSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String number, String? agentId, String agentName, String businessName, DateTime createdAt, String total, String currency, String status, String? customerName
});




}
/// @nodoc
class __$OrderSummaryDtoCopyWithImpl<$Res>
    implements _$OrderSummaryDtoCopyWith<$Res> {
  __$OrderSummaryDtoCopyWithImpl(this._self, this._then);

  final _OrderSummaryDto _self;
  final $Res Function(_OrderSummaryDto) _then;

/// Create a copy of OrderSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? agentId = freezed,Object? agentName = null,Object? businessName = null,Object? createdAt = null,Object? total = null,Object? currency = null,Object? status = null,Object? customerName = freezed,}) {
  return _then(_OrderSummaryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,agentId: freezed == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String?,agentName: null == agentName ? _self.agentName : agentName // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,customerName: freezed == customerName ? _self.customerName : customerName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$OrderStatusChangeDto {

 String get status; DateTime get at;
/// Create a copy of OrderStatusChangeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderStatusChangeDtoCopyWith<OrderStatusChangeDto> get copyWith => _$OrderStatusChangeDtoCopyWithImpl<OrderStatusChangeDto>(this as OrderStatusChangeDto, _$identity);

  /// Serializes this OrderStatusChangeDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderStatusChangeDto&&(identical(other.status, status) || other.status == status)&&(identical(other.at, at) || other.at == at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,at);

@override
String toString() {
  return 'OrderStatusChangeDto(status: $status, at: $at)';
}


}

/// @nodoc
abstract mixin class $OrderStatusChangeDtoCopyWith<$Res>  {
  factory $OrderStatusChangeDtoCopyWith(OrderStatusChangeDto value, $Res Function(OrderStatusChangeDto) _then) = _$OrderStatusChangeDtoCopyWithImpl;
@useResult
$Res call({
 String status, DateTime at
});




}
/// @nodoc
class _$OrderStatusChangeDtoCopyWithImpl<$Res>
    implements $OrderStatusChangeDtoCopyWith<$Res> {
  _$OrderStatusChangeDtoCopyWithImpl(this._self, this._then);

  final OrderStatusChangeDto _self;
  final $Res Function(OrderStatusChangeDto) _then;

/// Create a copy of OrderStatusChangeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? at = null,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderStatusChangeDto].
extension OrderStatusChangeDtoPatterns on OrderStatusChangeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderStatusChangeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderStatusChangeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderStatusChangeDto value)  $default,){
final _that = this;
switch (_that) {
case _OrderStatusChangeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderStatusChangeDto value)?  $default,){
final _that = this;
switch (_that) {
case _OrderStatusChangeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String status,  DateTime at)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderStatusChangeDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String status,  DateTime at)  $default,) {final _that = this;
switch (_that) {
case _OrderStatusChangeDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String status,  DateTime at)?  $default,) {final _that = this;
switch (_that) {
case _OrderStatusChangeDto() when $default != null:
return $default(_that.status,_that.at);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderStatusChangeDto extends OrderStatusChangeDto {
  const _OrderStatusChangeDto({required this.status, required this.at}): super._();
  factory _OrderStatusChangeDto.fromJson(Map<String, dynamic> json) => _$OrderStatusChangeDtoFromJson(json);

@override final  String status;
@override final  DateTime at;

/// Create a copy of OrderStatusChangeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderStatusChangeDtoCopyWith<_OrderStatusChangeDto> get copyWith => __$OrderStatusChangeDtoCopyWithImpl<_OrderStatusChangeDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderStatusChangeDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderStatusChangeDto&&(identical(other.status, status) || other.status == status)&&(identical(other.at, at) || other.at == at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,at);

@override
String toString() {
  return 'OrderStatusChangeDto(status: $status, at: $at)';
}


}

/// @nodoc
abstract mixin class _$OrderStatusChangeDtoCopyWith<$Res> implements $OrderStatusChangeDtoCopyWith<$Res> {
  factory _$OrderStatusChangeDtoCopyWith(_OrderStatusChangeDto value, $Res Function(_OrderStatusChangeDto) _then) = __$OrderStatusChangeDtoCopyWithImpl;
@override @useResult
$Res call({
 String status, DateTime at
});




}
/// @nodoc
class __$OrderStatusChangeDtoCopyWithImpl<$Res>
    implements _$OrderStatusChangeDtoCopyWith<$Res> {
  __$OrderStatusChangeDtoCopyWithImpl(this._self, this._then);

  final _OrderStatusChangeDto _self;
  final $Res Function(_OrderStatusChangeDto) _then;

/// Create a copy of OrderStatusChangeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? at = null,}) {
  return _then(_OrderStatusChangeDto(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$OrdersPageDto {

 List<OrderSummaryDto> get orders; String? get nextCursor;
/// Create a copy of OrdersPageDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrdersPageDtoCopyWith<OrdersPageDto> get copyWith => _$OrdersPageDtoCopyWithImpl<OrdersPageDto>(this as OrdersPageDto, _$identity);

  /// Serializes this OrdersPageDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrdersPageDto&&const DeepCollectionEquality().equals(other.orders, orders)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(orders),nextCursor);

@override
String toString() {
  return 'OrdersPageDto(orders: $orders, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class $OrdersPageDtoCopyWith<$Res>  {
  factory $OrdersPageDtoCopyWith(OrdersPageDto value, $Res Function(OrdersPageDto) _then) = _$OrdersPageDtoCopyWithImpl;
@useResult
$Res call({
 List<OrderSummaryDto> orders, String? nextCursor
});




}
/// @nodoc
class _$OrdersPageDtoCopyWithImpl<$Res>
    implements $OrdersPageDtoCopyWith<$Res> {
  _$OrdersPageDtoCopyWithImpl(this._self, this._then);

  final OrdersPageDto _self;
  final $Res Function(OrdersPageDto) _then;

/// Create a copy of OrdersPageDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orders = null,Object? nextCursor = freezed,}) {
  return _then(_self.copyWith(
orders: null == orders ? _self.orders : orders // ignore: cast_nullable_to_non_nullable
as List<OrderSummaryDto>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrdersPageDto].
extension OrdersPageDtoPatterns on OrdersPageDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrdersPageDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrdersPageDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrdersPageDto value)  $default,){
final _that = this;
switch (_that) {
case _OrdersPageDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrdersPageDto value)?  $default,){
final _that = this;
switch (_that) {
case _OrdersPageDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<OrderSummaryDto> orders,  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrdersPageDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<OrderSummaryDto> orders,  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _OrdersPageDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<OrderSummaryDto> orders,  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _OrdersPageDto() when $default != null:
return $default(_that.orders,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrdersPageDto extends OrdersPageDto {
  const _OrdersPageDto({required final  List<OrderSummaryDto> orders, this.nextCursor}): _orders = orders,super._();
  factory _OrdersPageDto.fromJson(Map<String, dynamic> json) => _$OrdersPageDtoFromJson(json);

 final  List<OrderSummaryDto> _orders;
@override List<OrderSummaryDto> get orders {
  if (_orders is EqualUnmodifiableListView) return _orders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_orders);
}

@override final  String? nextCursor;

/// Create a copy of OrdersPageDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrdersPageDtoCopyWith<_OrdersPageDto> get copyWith => __$OrdersPageDtoCopyWithImpl<_OrdersPageDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrdersPageDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrdersPageDto&&const DeepCollectionEquality().equals(other._orders, _orders)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_orders),nextCursor);

@override
String toString() {
  return 'OrdersPageDto(orders: $orders, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$OrdersPageDtoCopyWith<$Res> implements $OrdersPageDtoCopyWith<$Res> {
  factory _$OrdersPageDtoCopyWith(_OrdersPageDto value, $Res Function(_OrdersPageDto) _then) = __$OrdersPageDtoCopyWithImpl;
@override @useResult
$Res call({
 List<OrderSummaryDto> orders, String? nextCursor
});




}
/// @nodoc
class __$OrdersPageDtoCopyWithImpl<$Res>
    implements _$OrdersPageDtoCopyWith<$Res> {
  __$OrdersPageDtoCopyWithImpl(this._self, this._then);

  final _OrdersPageDto _self;
  final $Res Function(_OrdersPageDto) _then;

/// Create a copy of OrdersPageDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orders = null,Object? nextCursor = freezed,}) {
  return _then(_OrdersPageDto(
orders: null == orders ? _self._orders : orders // ignore: cast_nullable_to_non_nullable
as List<OrderSummaryDto>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$OrderDto {

 String get id; String get number; String? get agentId; String get agentName; String get businessName; DateTime get createdAt; String get total; String get currency; String get status; List<OrderLineDto> get items; String get customerName; String get phone; String get address; String? get note; String? get fallbackContact; List<OrderStatusChangeDto> get history; String? get cancelReason;
/// Create a copy of OrderDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderDtoCopyWith<OrderDto> get copyWith => _$OrderDtoCopyWithImpl<OrderDto>(this as OrderDto, _$identity);

  /// Serializes this OrderDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderDto&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.agentName, agentName) || other.agentName == agentName)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.customerName, customerName) || other.customerName == customerName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.address, address) || other.address == address)&&(identical(other.note, note) || other.note == note)&&(identical(other.fallbackContact, fallbackContact) || other.fallbackContact == fallbackContact)&&const DeepCollectionEquality().equals(other.history, history)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,number,agentId,agentName,businessName,createdAt,total,currency,status,const DeepCollectionEquality().hash(items),customerName,phone,address,note,fallbackContact,const DeepCollectionEquality().hash(history),cancelReason);

@override
String toString() {
  return 'OrderDto(id: $id, number: $number, agentId: $agentId, agentName: $agentName, businessName: $businessName, createdAt: $createdAt, total: $total, currency: $currency, status: $status, items: $items, customerName: $customerName, phone: $phone, address: $address, note: $note, fallbackContact: $fallbackContact, history: $history, cancelReason: $cancelReason)';
}


}

/// @nodoc
abstract mixin class $OrderDtoCopyWith<$Res>  {
  factory $OrderDtoCopyWith(OrderDto value, $Res Function(OrderDto) _then) = _$OrderDtoCopyWithImpl;
@useResult
$Res call({
 String id, String number, String? agentId, String agentName, String businessName, DateTime createdAt, String total, String currency, String status, List<OrderLineDto> items, String customerName, String phone, String address, String? note, String? fallbackContact, List<OrderStatusChangeDto> history, String? cancelReason
});




}
/// @nodoc
class _$OrderDtoCopyWithImpl<$Res>
    implements $OrderDtoCopyWith<$Res> {
  _$OrderDtoCopyWithImpl(this._self, this._then);

  final OrderDto _self;
  final $Res Function(OrderDto) _then;

/// Create a copy of OrderDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? agentId = freezed,Object? agentName = null,Object? businessName = null,Object? createdAt = null,Object? total = null,Object? currency = null,Object? status = null,Object? items = null,Object? customerName = null,Object? phone = null,Object? address = null,Object? note = freezed,Object? fallbackContact = freezed,Object? history = null,Object? cancelReason = freezed,}) {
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
as String,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<OrderLineDto>,customerName: null == customerName ? _self.customerName : customerName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,fallbackContact: freezed == fallbackContact ? _self.fallbackContact : fallbackContact // ignore: cast_nullable_to_non_nullable
as String?,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as List<OrderStatusChangeDto>,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderDto].
extension OrderDtoPatterns on OrderDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderDto value)  $default,){
final _that = this;
switch (_that) {
case _OrderDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderDto value)?  $default,){
final _that = this;
switch (_that) {
case _OrderDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String number,  String? agentId,  String agentName,  String businessName,  DateTime createdAt,  String total,  String currency,  String status,  List<OrderLineDto> items,  String customerName,  String phone,  String address,  String? note,  String? fallbackContact,  List<OrderStatusChangeDto> history,  String? cancelReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderDto() when $default != null:
return $default(_that.id,_that.number,_that.agentId,_that.agentName,_that.businessName,_that.createdAt,_that.total,_that.currency,_that.status,_that.items,_that.customerName,_that.phone,_that.address,_that.note,_that.fallbackContact,_that.history,_that.cancelReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String number,  String? agentId,  String agentName,  String businessName,  DateTime createdAt,  String total,  String currency,  String status,  List<OrderLineDto> items,  String customerName,  String phone,  String address,  String? note,  String? fallbackContact,  List<OrderStatusChangeDto> history,  String? cancelReason)  $default,) {final _that = this;
switch (_that) {
case _OrderDto():
return $default(_that.id,_that.number,_that.agentId,_that.agentName,_that.businessName,_that.createdAt,_that.total,_that.currency,_that.status,_that.items,_that.customerName,_that.phone,_that.address,_that.note,_that.fallbackContact,_that.history,_that.cancelReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String number,  String? agentId,  String agentName,  String businessName,  DateTime createdAt,  String total,  String currency,  String status,  List<OrderLineDto> items,  String customerName,  String phone,  String address,  String? note,  String? fallbackContact,  List<OrderStatusChangeDto> history,  String? cancelReason)?  $default,) {final _that = this;
switch (_that) {
case _OrderDto() when $default != null:
return $default(_that.id,_that.number,_that.agentId,_that.agentName,_that.businessName,_that.createdAt,_that.total,_that.currency,_that.status,_that.items,_that.customerName,_that.phone,_that.address,_that.note,_that.fallbackContact,_that.history,_that.cancelReason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderDto extends OrderDto {
  const _OrderDto({required this.id, required this.number, this.agentId, required this.agentName, required this.businessName, required this.createdAt, required this.total, required this.currency, required this.status, required final  List<OrderLineDto> items, required this.customerName, required this.phone, required this.address, this.note, this.fallbackContact, final  List<OrderStatusChangeDto> history = const [], this.cancelReason}): _items = items,_history = history,super._();
  factory _OrderDto.fromJson(Map<String, dynamic> json) => _$OrderDtoFromJson(json);

@override final  String id;
@override final  String number;
@override final  String? agentId;
@override final  String agentName;
@override final  String businessName;
@override final  DateTime createdAt;
@override final  String total;
@override final  String currency;
@override final  String status;
 final  List<OrderLineDto> _items;
@override List<OrderLineDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  String customerName;
@override final  String phone;
@override final  String address;
@override final  String? note;
@override final  String? fallbackContact;
 final  List<OrderStatusChangeDto> _history;
@override@JsonKey() List<OrderStatusChangeDto> get history {
  if (_history is EqualUnmodifiableListView) return _history;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_history);
}

@override final  String? cancelReason;

/// Create a copy of OrderDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderDtoCopyWith<_OrderDto> get copyWith => __$OrderDtoCopyWithImpl<_OrderDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderDto&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.agentId, agentId) || other.agentId == agentId)&&(identical(other.agentName, agentName) || other.agentName == agentName)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.customerName, customerName) || other.customerName == customerName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.address, address) || other.address == address)&&(identical(other.note, note) || other.note == note)&&(identical(other.fallbackContact, fallbackContact) || other.fallbackContact == fallbackContact)&&const DeepCollectionEquality().equals(other._history, _history)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,number,agentId,agentName,businessName,createdAt,total,currency,status,const DeepCollectionEquality().hash(_items),customerName,phone,address,note,fallbackContact,const DeepCollectionEquality().hash(_history),cancelReason);

@override
String toString() {
  return 'OrderDto(id: $id, number: $number, agentId: $agentId, agentName: $agentName, businessName: $businessName, createdAt: $createdAt, total: $total, currency: $currency, status: $status, items: $items, customerName: $customerName, phone: $phone, address: $address, note: $note, fallbackContact: $fallbackContact, history: $history, cancelReason: $cancelReason)';
}


}

/// @nodoc
abstract mixin class _$OrderDtoCopyWith<$Res> implements $OrderDtoCopyWith<$Res> {
  factory _$OrderDtoCopyWith(_OrderDto value, $Res Function(_OrderDto) _then) = __$OrderDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String number, String? agentId, String agentName, String businessName, DateTime createdAt, String total, String currency, String status, List<OrderLineDto> items, String customerName, String phone, String address, String? note, String? fallbackContact, List<OrderStatusChangeDto> history, String? cancelReason
});




}
/// @nodoc
class __$OrderDtoCopyWithImpl<$Res>
    implements _$OrderDtoCopyWith<$Res> {
  __$OrderDtoCopyWithImpl(this._self, this._then);

  final _OrderDto _self;
  final $Res Function(_OrderDto) _then;

/// Create a copy of OrderDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? agentId = freezed,Object? agentName = null,Object? businessName = null,Object? createdAt = null,Object? total = null,Object? currency = null,Object? status = null,Object? items = null,Object? customerName = null,Object? phone = null,Object? address = null,Object? note = freezed,Object? fallbackContact = freezed,Object? history = null,Object? cancelReason = freezed,}) {
  return _then(_OrderDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,agentId: freezed == agentId ? _self.agentId : agentId // ignore: cast_nullable_to_non_nullable
as String?,agentName: null == agentName ? _self.agentName : agentName // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<OrderLineDto>,customerName: null == customerName ? _self.customerName : customerName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,fallbackContact: freezed == fallbackContact ? _self.fallbackContact : fallbackContact // ignore: cast_nullable_to_non_nullable
as String?,history: null == history ? _self._history : history // ignore: cast_nullable_to_non_nullable
as List<OrderStatusChangeDto>,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
