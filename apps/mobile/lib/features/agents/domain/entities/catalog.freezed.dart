// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CatalogItem {

/// Reconoce el producto entre análisis (RN-11.2).
 String get key; String get name;/// Precio vigente; null = posible duplicado sin resolver.
 String? get price;/// Lo que dice la documentación (CA-2, CA-7, CA-13).
 List<String> get documentPrices; bool get corrected; bool get withdrawn; CatalogItemReview get review; String? get currency; String? get description; String? get uses; String? get precautions;
/// Create a copy of CatalogItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogItemCopyWith<CatalogItem> get copyWith => _$CatalogItemCopyWithImpl<CatalogItem>(this as CatalogItem, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogItem&&(identical(other.key, key) || other.key == key)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&const DeepCollectionEquality().equals(other.documentPrices, documentPrices)&&(identical(other.corrected, corrected) || other.corrected == corrected)&&(identical(other.withdrawn, withdrawn) || other.withdrawn == withdrawn)&&(identical(other.review, review) || other.review == review)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.description, description) || other.description == description)&&(identical(other.uses, uses) || other.uses == uses)&&(identical(other.precautions, precautions) || other.precautions == precautions));
}


@override
int get hashCode => Object.hash(runtimeType,key,name,price,const DeepCollectionEquality().hash(documentPrices),corrected,withdrawn,review,currency,description,uses,precautions);

@override
String toString() {
  return 'CatalogItem(key: $key, name: $name, price: $price, documentPrices: $documentPrices, corrected: $corrected, withdrawn: $withdrawn, review: $review, currency: $currency, description: $description, uses: $uses, precautions: $precautions)';
}


}

/// @nodoc
abstract mixin class $CatalogItemCopyWith<$Res>  {
  factory $CatalogItemCopyWith(CatalogItem value, $Res Function(CatalogItem) _then) = _$CatalogItemCopyWithImpl;
@useResult
$Res call({
 String key, String name, String? price, List<String> documentPrices, bool corrected, bool withdrawn, CatalogItemReview review, String? currency, String? description, String? uses, String? precautions
});




}
/// @nodoc
class _$CatalogItemCopyWithImpl<$Res>
    implements $CatalogItemCopyWith<$Res> {
  _$CatalogItemCopyWithImpl(this._self, this._then);

  final CatalogItem _self;
  final $Res Function(CatalogItem) _then;

/// Create a copy of CatalogItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? name = null,Object? price = freezed,Object? documentPrices = null,Object? corrected = null,Object? withdrawn = null,Object? review = null,Object? currency = freezed,Object? description = freezed,Object? uses = freezed,Object? precautions = freezed,}) {
  return _then(_self.copyWith(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String?,documentPrices: null == documentPrices ? _self.documentPrices : documentPrices // ignore: cast_nullable_to_non_nullable
as List<String>,corrected: null == corrected ? _self.corrected : corrected // ignore: cast_nullable_to_non_nullable
as bool,withdrawn: null == withdrawn ? _self.withdrawn : withdrawn // ignore: cast_nullable_to_non_nullable
as bool,review: null == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as CatalogItemReview,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,uses: freezed == uses ? _self.uses : uses // ignore: cast_nullable_to_non_nullable
as String?,precautions: freezed == precautions ? _self.precautions : precautions // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogItem].
extension CatalogItemPatterns on CatalogItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogItem value)  $default,){
final _that = this;
switch (_that) {
case _CatalogItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogItem value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  String name,  String? price,  List<String> documentPrices,  bool corrected,  bool withdrawn,  CatalogItemReview review,  String? currency,  String? description,  String? uses,  String? precautions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogItem() when $default != null:
return $default(_that.key,_that.name,_that.price,_that.documentPrices,_that.corrected,_that.withdrawn,_that.review,_that.currency,_that.description,_that.uses,_that.precautions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  String name,  String? price,  List<String> documentPrices,  bool corrected,  bool withdrawn,  CatalogItemReview review,  String? currency,  String? description,  String? uses,  String? precautions)  $default,) {final _that = this;
switch (_that) {
case _CatalogItem():
return $default(_that.key,_that.name,_that.price,_that.documentPrices,_that.corrected,_that.withdrawn,_that.review,_that.currency,_that.description,_that.uses,_that.precautions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  String name,  String? price,  List<String> documentPrices,  bool corrected,  bool withdrawn,  CatalogItemReview review,  String? currency,  String? description,  String? uses,  String? precautions)?  $default,) {final _that = this;
switch (_that) {
case _CatalogItem() when $default != null:
return $default(_that.key,_that.name,_that.price,_that.documentPrices,_that.corrected,_that.withdrawn,_that.review,_that.currency,_that.description,_that.uses,_that.precautions);case _:
  return null;

}
}

}

/// @nodoc


class _CatalogItem extends CatalogItem {
  const _CatalogItem({required this.key, required this.name, this.price, final  List<String> documentPrices = const [], this.corrected = false, this.withdrawn = false, this.review = CatalogItemReview.none, this.currency, this.description, this.uses, this.precautions}): _documentPrices = documentPrices,super._();
  

/// Reconoce el producto entre análisis (RN-11.2).
@override final  String key;
@override final  String name;
/// Precio vigente; null = posible duplicado sin resolver.
@override final  String? price;
/// Lo que dice la documentación (CA-2, CA-7, CA-13).
 final  List<String> _documentPrices;
/// Lo que dice la documentación (CA-2, CA-7, CA-13).
@override@JsonKey() List<String> get documentPrices {
  if (_documentPrices is EqualUnmodifiableListView) return _documentPrices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_documentPrices);
}

@override@JsonKey() final  bool corrected;
@override@JsonKey() final  bool withdrawn;
@override@JsonKey() final  CatalogItemReview review;
@override final  String? currency;
@override final  String? description;
@override final  String? uses;
@override final  String? precautions;

/// Create a copy of CatalogItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogItemCopyWith<_CatalogItem> get copyWith => __$CatalogItemCopyWithImpl<_CatalogItem>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogItem&&(identical(other.key, key) || other.key == key)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&const DeepCollectionEquality().equals(other._documentPrices, _documentPrices)&&(identical(other.corrected, corrected) || other.corrected == corrected)&&(identical(other.withdrawn, withdrawn) || other.withdrawn == withdrawn)&&(identical(other.review, review) || other.review == review)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.description, description) || other.description == description)&&(identical(other.uses, uses) || other.uses == uses)&&(identical(other.precautions, precautions) || other.precautions == precautions));
}


@override
int get hashCode => Object.hash(runtimeType,key,name,price,const DeepCollectionEquality().hash(_documentPrices),corrected,withdrawn,review,currency,description,uses,precautions);

@override
String toString() {
  return 'CatalogItem(key: $key, name: $name, price: $price, documentPrices: $documentPrices, corrected: $corrected, withdrawn: $withdrawn, review: $review, currency: $currency, description: $description, uses: $uses, precautions: $precautions)';
}


}

/// @nodoc
abstract mixin class _$CatalogItemCopyWith<$Res> implements $CatalogItemCopyWith<$Res> {
  factory _$CatalogItemCopyWith(_CatalogItem value, $Res Function(_CatalogItem) _then) = __$CatalogItemCopyWithImpl;
@override @useResult
$Res call({
 String key, String name, String? price, List<String> documentPrices, bool corrected, bool withdrawn, CatalogItemReview review, String? currency, String? description, String? uses, String? precautions
});




}
/// @nodoc
class __$CatalogItemCopyWithImpl<$Res>
    implements _$CatalogItemCopyWith<$Res> {
  __$CatalogItemCopyWithImpl(this._self, this._then);

  final _CatalogItem _self;
  final $Res Function(_CatalogItem) _then;

/// Create a copy of CatalogItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? name = null,Object? price = freezed,Object? documentPrices = null,Object? corrected = null,Object? withdrawn = null,Object? review = null,Object? currency = freezed,Object? description = freezed,Object? uses = freezed,Object? precautions = freezed,}) {
  return _then(_CatalogItem(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String?,documentPrices: null == documentPrices ? _self._documentPrices : documentPrices // ignore: cast_nullable_to_non_nullable
as List<String>,corrected: null == corrected ? _self.corrected : corrected // ignore: cast_nullable_to_non_nullable
as bool,withdrawn: null == withdrawn ? _self.withdrawn : withdrawn // ignore: cast_nullable_to_non_nullable
as bool,review: null == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as CatalogItemReview,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,uses: freezed == uses ? _self.uses : uses // ignore: cast_nullable_to_non_nullable
as String?,precautions: freezed == precautions ? _self.precautions : precautions // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$WaitingCorrection {

 String get key; String get name; String? get price; bool get withdrawn;
/// Create a copy of WaitingCorrection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WaitingCorrectionCopyWith<WaitingCorrection> get copyWith => _$WaitingCorrectionCopyWithImpl<WaitingCorrection>(this as WaitingCorrection, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WaitingCorrection&&(identical(other.key, key) || other.key == key)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.withdrawn, withdrawn) || other.withdrawn == withdrawn));
}


@override
int get hashCode => Object.hash(runtimeType,key,name,price,withdrawn);

@override
String toString() {
  return 'WaitingCorrection(key: $key, name: $name, price: $price, withdrawn: $withdrawn)';
}


}

/// @nodoc
abstract mixin class $WaitingCorrectionCopyWith<$Res>  {
  factory $WaitingCorrectionCopyWith(WaitingCorrection value, $Res Function(WaitingCorrection) _then) = _$WaitingCorrectionCopyWithImpl;
@useResult
$Res call({
 String key, String name, String? price, bool withdrawn
});




}
/// @nodoc
class _$WaitingCorrectionCopyWithImpl<$Res>
    implements $WaitingCorrectionCopyWith<$Res> {
  _$WaitingCorrectionCopyWithImpl(this._self, this._then);

  final WaitingCorrection _self;
  final $Res Function(WaitingCorrection) _then;

/// Create a copy of WaitingCorrection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? name = null,Object? price = freezed,Object? withdrawn = null,}) {
  return _then(_self.copyWith(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String?,withdrawn: null == withdrawn ? _self.withdrawn : withdrawn // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [WaitingCorrection].
extension WaitingCorrectionPatterns on WaitingCorrection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WaitingCorrection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WaitingCorrection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WaitingCorrection value)  $default,){
final _that = this;
switch (_that) {
case _WaitingCorrection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WaitingCorrection value)?  $default,){
final _that = this;
switch (_that) {
case _WaitingCorrection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  String name,  String? price,  bool withdrawn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WaitingCorrection() when $default != null:
return $default(_that.key,_that.name,_that.price,_that.withdrawn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  String name,  String? price,  bool withdrawn)  $default,) {final _that = this;
switch (_that) {
case _WaitingCorrection():
return $default(_that.key,_that.name,_that.price,_that.withdrawn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  String name,  String? price,  bool withdrawn)?  $default,) {final _that = this;
switch (_that) {
case _WaitingCorrection() when $default != null:
return $default(_that.key,_that.name,_that.price,_that.withdrawn);case _:
  return null;

}
}

}

/// @nodoc


class _WaitingCorrection implements WaitingCorrection {
  const _WaitingCorrection({required this.key, required this.name, this.price, this.withdrawn = false});
  

@override final  String key;
@override final  String name;
@override final  String? price;
@override@JsonKey() final  bool withdrawn;

/// Create a copy of WaitingCorrection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WaitingCorrectionCopyWith<_WaitingCorrection> get copyWith => __$WaitingCorrectionCopyWithImpl<_WaitingCorrection>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WaitingCorrection&&(identical(other.key, key) || other.key == key)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.withdrawn, withdrawn) || other.withdrawn == withdrawn));
}


@override
int get hashCode => Object.hash(runtimeType,key,name,price,withdrawn);

@override
String toString() {
  return 'WaitingCorrection(key: $key, name: $name, price: $price, withdrawn: $withdrawn)';
}


}

/// @nodoc
abstract mixin class _$WaitingCorrectionCopyWith<$Res> implements $WaitingCorrectionCopyWith<$Res> {
  factory _$WaitingCorrectionCopyWith(_WaitingCorrection value, $Res Function(_WaitingCorrection) _then) = __$WaitingCorrectionCopyWithImpl;
@override @useResult
$Res call({
 String key, String name, String? price, bool withdrawn
});




}
/// @nodoc
class __$WaitingCorrectionCopyWithImpl<$Res>
    implements _$WaitingCorrectionCopyWith<$Res> {
  __$WaitingCorrectionCopyWithImpl(this._self, this._then);

  final _WaitingCorrection _self;
  final $Res Function(_WaitingCorrection) _then;

/// Create a copy of WaitingCorrection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? name = null,Object? price = freezed,Object? withdrawn = null,}) {
  return _then(_WaitingCorrection(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String?,withdrawn: null == withdrawn ? _self.withdrawn : withdrawn // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$CatalogReview {

 int get duplicates; int get conflicts; int get waiting;
/// Create a copy of CatalogReview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogReviewCopyWith<CatalogReview> get copyWith => _$CatalogReviewCopyWithImpl<CatalogReview>(this as CatalogReview, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogReview&&(identical(other.duplicates, duplicates) || other.duplicates == duplicates)&&(identical(other.conflicts, conflicts) || other.conflicts == conflicts)&&(identical(other.waiting, waiting) || other.waiting == waiting));
}


@override
int get hashCode => Object.hash(runtimeType,duplicates,conflicts,waiting);

@override
String toString() {
  return 'CatalogReview(duplicates: $duplicates, conflicts: $conflicts, waiting: $waiting)';
}


}

/// @nodoc
abstract mixin class $CatalogReviewCopyWith<$Res>  {
  factory $CatalogReviewCopyWith(CatalogReview value, $Res Function(CatalogReview) _then) = _$CatalogReviewCopyWithImpl;
@useResult
$Res call({
 int duplicates, int conflicts, int waiting
});




}
/// @nodoc
class _$CatalogReviewCopyWithImpl<$Res>
    implements $CatalogReviewCopyWith<$Res> {
  _$CatalogReviewCopyWithImpl(this._self, this._then);

  final CatalogReview _self;
  final $Res Function(CatalogReview) _then;

/// Create a copy of CatalogReview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? duplicates = null,Object? conflicts = null,Object? waiting = null,}) {
  return _then(_self.copyWith(
duplicates: null == duplicates ? _self.duplicates : duplicates // ignore: cast_nullable_to_non_nullable
as int,conflicts: null == conflicts ? _self.conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as int,waiting: null == waiting ? _self.waiting : waiting // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogReview].
extension CatalogReviewPatterns on CatalogReview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogReview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogReview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogReview value)  $default,){
final _that = this;
switch (_that) {
case _CatalogReview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogReview value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogReview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int duplicates,  int conflicts,  int waiting)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogReview() when $default != null:
return $default(_that.duplicates,_that.conflicts,_that.waiting);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int duplicates,  int conflicts,  int waiting)  $default,) {final _that = this;
switch (_that) {
case _CatalogReview():
return $default(_that.duplicates,_that.conflicts,_that.waiting);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int duplicates,  int conflicts,  int waiting)?  $default,) {final _that = this;
switch (_that) {
case _CatalogReview() when $default != null:
return $default(_that.duplicates,_that.conflicts,_that.waiting);case _:
  return null;

}
}

}

/// @nodoc


class _CatalogReview extends CatalogReview {
  const _CatalogReview({this.duplicates = 0, this.conflicts = 0, this.waiting = 0}): super._();
  

@override@JsonKey() final  int duplicates;
@override@JsonKey() final  int conflicts;
@override@JsonKey() final  int waiting;

/// Create a copy of CatalogReview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogReviewCopyWith<_CatalogReview> get copyWith => __$CatalogReviewCopyWithImpl<_CatalogReview>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogReview&&(identical(other.duplicates, duplicates) || other.duplicates == duplicates)&&(identical(other.conflicts, conflicts) || other.conflicts == conflicts)&&(identical(other.waiting, waiting) || other.waiting == waiting));
}


@override
int get hashCode => Object.hash(runtimeType,duplicates,conflicts,waiting);

@override
String toString() {
  return 'CatalogReview(duplicates: $duplicates, conflicts: $conflicts, waiting: $waiting)';
}


}

/// @nodoc
abstract mixin class _$CatalogReviewCopyWith<$Res> implements $CatalogReviewCopyWith<$Res> {
  factory _$CatalogReviewCopyWith(_CatalogReview value, $Res Function(_CatalogReview) _then) = __$CatalogReviewCopyWithImpl;
@override @useResult
$Res call({
 int duplicates, int conflicts, int waiting
});




}
/// @nodoc
class __$CatalogReviewCopyWithImpl<$Res>
    implements _$CatalogReviewCopyWith<$Res> {
  __$CatalogReviewCopyWithImpl(this._self, this._then);

  final _CatalogReview _self;
  final $Res Function(_CatalogReview) _then;

/// Create a copy of CatalogReview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? duplicates = null,Object? conflicts = null,Object? waiting = null,}) {
  return _then(_CatalogReview(
duplicates: null == duplicates ? _self.duplicates : duplicates // ignore: cast_nullable_to_non_nullable
as int,conflicts: null == conflicts ? _self.conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as int,waiting: null == waiting ? _self.waiting : waiting // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$Catalog {

 String? get currency; List<CatalogItem> get items; List<WaitingCorrection> get waiting; int get offered; CatalogReview get review;
/// Create a copy of Catalog
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogCopyWith<Catalog> get copyWith => _$CatalogCopyWithImpl<Catalog>(this as Catalog, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Catalog&&(identical(other.currency, currency) || other.currency == currency)&&const DeepCollectionEquality().equals(other.items, items)&&const DeepCollectionEquality().equals(other.waiting, waiting)&&(identical(other.offered, offered) || other.offered == offered)&&(identical(other.review, review) || other.review == review));
}


@override
int get hashCode => Object.hash(runtimeType,currency,const DeepCollectionEquality().hash(items),const DeepCollectionEquality().hash(waiting),offered,review);

@override
String toString() {
  return 'Catalog(currency: $currency, items: $items, waiting: $waiting, offered: $offered, review: $review)';
}


}

/// @nodoc
abstract mixin class $CatalogCopyWith<$Res>  {
  factory $CatalogCopyWith(Catalog value, $Res Function(Catalog) _then) = _$CatalogCopyWithImpl;
@useResult
$Res call({
 String? currency, List<CatalogItem> items, List<WaitingCorrection> waiting, int offered, CatalogReview review
});


$CatalogReviewCopyWith<$Res> get review;

}
/// @nodoc
class _$CatalogCopyWithImpl<$Res>
    implements $CatalogCopyWith<$Res> {
  _$CatalogCopyWithImpl(this._self, this._then);

  final Catalog _self;
  final $Res Function(Catalog) _then;

/// Create a copy of Catalog
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currency = freezed,Object? items = null,Object? waiting = null,Object? offered = null,Object? review = null,}) {
  return _then(_self.copyWith(
currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<CatalogItem>,waiting: null == waiting ? _self.waiting : waiting // ignore: cast_nullable_to_non_nullable
as List<WaitingCorrection>,offered: null == offered ? _self.offered : offered // ignore: cast_nullable_to_non_nullable
as int,review: null == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as CatalogReview,
  ));
}
/// Create a copy of Catalog
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogReviewCopyWith<$Res> get review {
  
  return $CatalogReviewCopyWith<$Res>(_self.review, (value) {
    return _then(_self.copyWith(review: value));
  });
}
}


/// Adds pattern-matching-related methods to [Catalog].
extension CatalogPatterns on Catalog {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Catalog value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Catalog() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Catalog value)  $default,){
final _that = this;
switch (_that) {
case _Catalog():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Catalog value)?  $default,){
final _that = this;
switch (_that) {
case _Catalog() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? currency,  List<CatalogItem> items,  List<WaitingCorrection> waiting,  int offered,  CatalogReview review)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Catalog() when $default != null:
return $default(_that.currency,_that.items,_that.waiting,_that.offered,_that.review);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? currency,  List<CatalogItem> items,  List<WaitingCorrection> waiting,  int offered,  CatalogReview review)  $default,) {final _that = this;
switch (_that) {
case _Catalog():
return $default(_that.currency,_that.items,_that.waiting,_that.offered,_that.review);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? currency,  List<CatalogItem> items,  List<WaitingCorrection> waiting,  int offered,  CatalogReview review)?  $default,) {final _that = this;
switch (_that) {
case _Catalog() when $default != null:
return $default(_that.currency,_that.items,_that.waiting,_that.offered,_that.review);case _:
  return null;

}
}

}

/// @nodoc


class _Catalog implements Catalog {
  const _Catalog({this.currency, final  List<CatalogItem> items = const [], final  List<WaitingCorrection> waiting = const [], this.offered = 0, this.review = CatalogReview.empty}): _items = items,_waiting = waiting;
  

@override final  String? currency;
 final  List<CatalogItem> _items;
@override@JsonKey() List<CatalogItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  List<WaitingCorrection> _waiting;
@override@JsonKey() List<WaitingCorrection> get waiting {
  if (_waiting is EqualUnmodifiableListView) return _waiting;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_waiting);
}

@override@JsonKey() final  int offered;
@override@JsonKey() final  CatalogReview review;

/// Create a copy of Catalog
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogCopyWith<_Catalog> get copyWith => __$CatalogCopyWithImpl<_Catalog>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Catalog&&(identical(other.currency, currency) || other.currency == currency)&&const DeepCollectionEquality().equals(other._items, _items)&&const DeepCollectionEquality().equals(other._waiting, _waiting)&&(identical(other.offered, offered) || other.offered == offered)&&(identical(other.review, review) || other.review == review));
}


@override
int get hashCode => Object.hash(runtimeType,currency,const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_waiting),offered,review);

@override
String toString() {
  return 'Catalog(currency: $currency, items: $items, waiting: $waiting, offered: $offered, review: $review)';
}


}

/// @nodoc
abstract mixin class _$CatalogCopyWith<$Res> implements $CatalogCopyWith<$Res> {
  factory _$CatalogCopyWith(_Catalog value, $Res Function(_Catalog) _then) = __$CatalogCopyWithImpl;
@override @useResult
$Res call({
 String? currency, List<CatalogItem> items, List<WaitingCorrection> waiting, int offered, CatalogReview review
});


@override $CatalogReviewCopyWith<$Res> get review;

}
/// @nodoc
class __$CatalogCopyWithImpl<$Res>
    implements _$CatalogCopyWith<$Res> {
  __$CatalogCopyWithImpl(this._self, this._then);

  final _Catalog _self;
  final $Res Function(_Catalog) _then;

/// Create a copy of Catalog
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currency = freezed,Object? items = null,Object? waiting = null,Object? offered = null,Object? review = null,}) {
  return _then(_Catalog(
currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CatalogItem>,waiting: null == waiting ? _self._waiting : waiting // ignore: cast_nullable_to_non_nullable
as List<WaitingCorrection>,offered: null == offered ? _self.offered : offered // ignore: cast_nullable_to_non_nullable
as int,review: null == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as CatalogReview,
  ));
}

/// Create a copy of Catalog
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogReviewCopyWith<$Res> get review {
  
  return $CatalogReviewCopyWith<$Res>(_self.review, (value) {
    return _then(_self.copyWith(review: value));
  });
}
}

/// @nodoc
mixin _$CatalogChange {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogChange);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CatalogChange()';
}


}

/// @nodoc
class $CatalogChangeCopyWith<$Res>  {
$CatalogChangeCopyWith(CatalogChange _, $Res Function(CatalogChange) __);
}


/// Adds pattern-matching-related methods to [CatalogChange].
extension CatalogChangePatterns on CatalogChange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SetPriceChange value)?  setPrice,TResult Function( UsePriceFromDocument value)?  usePriceFromDocument,TResult Function( SetWithdrawnChange value)?  setWithdrawn,TResult Function( DiscardWaitingChange value)?  discardWaiting,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SetPriceChange() when setPrice != null:
return setPrice(_that);case UsePriceFromDocument() when usePriceFromDocument != null:
return usePriceFromDocument(_that);case SetWithdrawnChange() when setWithdrawn != null:
return setWithdrawn(_that);case DiscardWaitingChange() when discardWaiting != null:
return discardWaiting(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SetPriceChange value)  setPrice,required TResult Function( UsePriceFromDocument value)  usePriceFromDocument,required TResult Function( SetWithdrawnChange value)  setWithdrawn,required TResult Function( DiscardWaitingChange value)  discardWaiting,}){
final _that = this;
switch (_that) {
case SetPriceChange():
return setPrice(_that);case UsePriceFromDocument():
return usePriceFromDocument(_that);case SetWithdrawnChange():
return setWithdrawn(_that);case DiscardWaitingChange():
return discardWaiting(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SetPriceChange value)?  setPrice,TResult? Function( UsePriceFromDocument value)?  usePriceFromDocument,TResult? Function( SetWithdrawnChange value)?  setWithdrawn,TResult? Function( DiscardWaitingChange value)?  discardWaiting,}){
final _that = this;
switch (_that) {
case SetPriceChange() when setPrice != null:
return setPrice(_that);case UsePriceFromDocument() when usePriceFromDocument != null:
return usePriceFromDocument(_that);case SetWithdrawnChange() when setWithdrawn != null:
return setWithdrawn(_that);case DiscardWaitingChange() when discardWaiting != null:
return discardWaiting(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String price)?  setPrice,TResult Function()?  usePriceFromDocument,TResult Function( bool withdrawn)?  setWithdrawn,TResult Function()?  discardWaiting,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SetPriceChange() when setPrice != null:
return setPrice(_that.price);case UsePriceFromDocument() when usePriceFromDocument != null:
return usePriceFromDocument();case SetWithdrawnChange() when setWithdrawn != null:
return setWithdrawn(_that.withdrawn);case DiscardWaitingChange() when discardWaiting != null:
return discardWaiting();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String price)  setPrice,required TResult Function()  usePriceFromDocument,required TResult Function( bool withdrawn)  setWithdrawn,required TResult Function()  discardWaiting,}) {final _that = this;
switch (_that) {
case SetPriceChange():
return setPrice(_that.price);case UsePriceFromDocument():
return usePriceFromDocument();case SetWithdrawnChange():
return setWithdrawn(_that.withdrawn);case DiscardWaitingChange():
return discardWaiting();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String price)?  setPrice,TResult? Function()?  usePriceFromDocument,TResult? Function( bool withdrawn)?  setWithdrawn,TResult? Function()?  discardWaiting,}) {final _that = this;
switch (_that) {
case SetPriceChange() when setPrice != null:
return setPrice(_that.price);case UsePriceFromDocument() when usePriceFromDocument != null:
return usePriceFromDocument();case SetWithdrawnChange() when setWithdrawn != null:
return setWithdrawn(_that.withdrawn);case DiscardWaitingChange() when discardWaiting != null:
return discardWaiting();case _:
  return null;

}
}

}

/// @nodoc


class SetPriceChange implements CatalogChange {
  const SetPriceChange(this.price);
  

 final  String price;

/// Create a copy of CatalogChange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetPriceChangeCopyWith<SetPriceChange> get copyWith => _$SetPriceChangeCopyWithImpl<SetPriceChange>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SetPriceChange&&(identical(other.price, price) || other.price == price));
}


@override
int get hashCode => Object.hash(runtimeType,price);

@override
String toString() {
  return 'CatalogChange.setPrice(price: $price)';
}


}

/// @nodoc
abstract mixin class $SetPriceChangeCopyWith<$Res> implements $CatalogChangeCopyWith<$Res> {
  factory $SetPriceChangeCopyWith(SetPriceChange value, $Res Function(SetPriceChange) _then) = _$SetPriceChangeCopyWithImpl;
@useResult
$Res call({
 String price
});




}
/// @nodoc
class _$SetPriceChangeCopyWithImpl<$Res>
    implements $SetPriceChangeCopyWith<$Res> {
  _$SetPriceChangeCopyWithImpl(this._self, this._then);

  final SetPriceChange _self;
  final $Res Function(SetPriceChange) _then;

/// Create a copy of CatalogChange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? price = null,}) {
  return _then(SetPriceChange(
null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class UsePriceFromDocument implements CatalogChange {
  const UsePriceFromDocument();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UsePriceFromDocument);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CatalogChange.usePriceFromDocument()';
}


}




/// @nodoc


class SetWithdrawnChange implements CatalogChange {
  const SetWithdrawnChange(this.withdrawn);
  

 final  bool withdrawn;

/// Create a copy of CatalogChange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetWithdrawnChangeCopyWith<SetWithdrawnChange> get copyWith => _$SetWithdrawnChangeCopyWithImpl<SetWithdrawnChange>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SetWithdrawnChange&&(identical(other.withdrawn, withdrawn) || other.withdrawn == withdrawn));
}


@override
int get hashCode => Object.hash(runtimeType,withdrawn);

@override
String toString() {
  return 'CatalogChange.setWithdrawn(withdrawn: $withdrawn)';
}


}

/// @nodoc
abstract mixin class $SetWithdrawnChangeCopyWith<$Res> implements $CatalogChangeCopyWith<$Res> {
  factory $SetWithdrawnChangeCopyWith(SetWithdrawnChange value, $Res Function(SetWithdrawnChange) _then) = _$SetWithdrawnChangeCopyWithImpl;
@useResult
$Res call({
 bool withdrawn
});




}
/// @nodoc
class _$SetWithdrawnChangeCopyWithImpl<$Res>
    implements $SetWithdrawnChangeCopyWith<$Res> {
  _$SetWithdrawnChangeCopyWithImpl(this._self, this._then);

  final SetWithdrawnChange _self;
  final $Res Function(SetWithdrawnChange) _then;

/// Create a copy of CatalogChange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? withdrawn = null,}) {
  return _then(SetWithdrawnChange(
null == withdrawn ? _self.withdrawn : withdrawn // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class DiscardWaitingChange implements CatalogChange {
  const DiscardWaitingChange();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscardWaitingChange);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CatalogChange.discardWaiting()';
}


}




// dart format on
