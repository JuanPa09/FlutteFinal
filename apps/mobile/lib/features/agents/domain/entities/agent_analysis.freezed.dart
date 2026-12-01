// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agent_analysis.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Product {

 String get id; String get name; String get price; String? get currency; String? get description; String? get uses; String? get precautions; bool get possibleDuplicate;
/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductCopyWith<Product> get copyWith => _$ProductCopyWithImpl<Product>(this as Product, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Product&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.description, description) || other.description == description)&&(identical(other.uses, uses) || other.uses == uses)&&(identical(other.precautions, precautions) || other.precautions == precautions)&&(identical(other.possibleDuplicate, possibleDuplicate) || other.possibleDuplicate == possibleDuplicate));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,price,currency,description,uses,precautions,possibleDuplicate);

@override
String toString() {
  return 'Product(id: $id, name: $name, price: $price, currency: $currency, description: $description, uses: $uses, precautions: $precautions, possibleDuplicate: $possibleDuplicate)';
}


}

/// @nodoc
abstract mixin class $ProductCopyWith<$Res>  {
  factory $ProductCopyWith(Product value, $Res Function(Product) _then) = _$ProductCopyWithImpl;
@useResult
$Res call({
 String id, String name, String price, String? currency, String? description, String? uses, String? precautions, bool possibleDuplicate
});




}
/// @nodoc
class _$ProductCopyWithImpl<$Res>
    implements $ProductCopyWith<$Res> {
  _$ProductCopyWithImpl(this._self, this._then);

  final Product _self;
  final $Res Function(Product) _then;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? price = null,Object? currency = freezed,Object? description = freezed,Object? uses = freezed,Object? precautions = freezed,Object? possibleDuplicate = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,uses: freezed == uses ? _self.uses : uses // ignore: cast_nullable_to_non_nullable
as String?,precautions: freezed == precautions ? _self.precautions : precautions // ignore: cast_nullable_to_non_nullable
as String?,possibleDuplicate: null == possibleDuplicate ? _self.possibleDuplicate : possibleDuplicate // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Product].
extension ProductPatterns on Product {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Product value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Product() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Product value)  $default,){
final _that = this;
switch (_that) {
case _Product():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Product value)?  $default,){
final _that = this;
switch (_that) {
case _Product() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String price,  String? currency,  String? description,  String? uses,  String? precautions,  bool possibleDuplicate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that.id,_that.name,_that.price,_that.currency,_that.description,_that.uses,_that.precautions,_that.possibleDuplicate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String price,  String? currency,  String? description,  String? uses,  String? precautions,  bool possibleDuplicate)  $default,) {final _that = this;
switch (_that) {
case _Product():
return $default(_that.id,_that.name,_that.price,_that.currency,_that.description,_that.uses,_that.precautions,_that.possibleDuplicate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String price,  String? currency,  String? description,  String? uses,  String? precautions,  bool possibleDuplicate)?  $default,) {final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that.id,_that.name,_that.price,_that.currency,_that.description,_that.uses,_that.precautions,_that.possibleDuplicate);case _:
  return null;

}
}

}

/// @nodoc


class _Product implements Product {
  const _Product({required this.id, required this.name, required this.price, this.currency, this.description, this.uses, this.precautions, this.possibleDuplicate = false});
  

@override final  String id;
@override final  String name;
@override final  String price;
@override final  String? currency;
@override final  String? description;
@override final  String? uses;
@override final  String? precautions;
@override@JsonKey() final  bool possibleDuplicate;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductCopyWith<_Product> get copyWith => __$ProductCopyWithImpl<_Product>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Product&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.description, description) || other.description == description)&&(identical(other.uses, uses) || other.uses == uses)&&(identical(other.precautions, precautions) || other.precautions == precautions)&&(identical(other.possibleDuplicate, possibleDuplicate) || other.possibleDuplicate == possibleDuplicate));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,price,currency,description,uses,precautions,possibleDuplicate);

@override
String toString() {
  return 'Product(id: $id, name: $name, price: $price, currency: $currency, description: $description, uses: $uses, precautions: $precautions, possibleDuplicate: $possibleDuplicate)';
}


}

/// @nodoc
abstract mixin class _$ProductCopyWith<$Res> implements $ProductCopyWith<$Res> {
  factory _$ProductCopyWith(_Product value, $Res Function(_Product) _then) = __$ProductCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String price, String? currency, String? description, String? uses, String? precautions, bool possibleDuplicate
});




}
/// @nodoc
class __$ProductCopyWithImpl<$Res>
    implements _$ProductCopyWith<$Res> {
  __$ProductCopyWithImpl(this._self, this._then);

  final _Product _self;
  final $Res Function(_Product) _then;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? price = null,Object? currency = freezed,Object? description = freezed,Object? uses = freezed,Object? precautions = freezed,Object? possibleDuplicate = null,}) {
  return _then(_Product(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,uses: freezed == uses ? _self.uses : uses // ignore: cast_nullable_to_non_nullable
as String?,precautions: freezed == precautions ? _self.precautions : precautions // ignore: cast_nullable_to_non_nullable
as String?,possibleDuplicate: null == possibleDuplicate ? _self.possibleDuplicate : possibleDuplicate // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$McpServer {

 String get url; String get description; bool get allowed; String? get rejectionReason;
/// Create a copy of McpServer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$McpServerCopyWith<McpServer> get copyWith => _$McpServerCopyWithImpl<McpServer>(this as McpServer, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is McpServer&&(identical(other.url, url) || other.url == url)&&(identical(other.description, description) || other.description == description)&&(identical(other.allowed, allowed) || other.allowed == allowed)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason));
}


@override
int get hashCode => Object.hash(runtimeType,url,description,allowed,rejectionReason);

@override
String toString() {
  return 'McpServer(url: $url, description: $description, allowed: $allowed, rejectionReason: $rejectionReason)';
}


}

/// @nodoc
abstract mixin class $McpServerCopyWith<$Res>  {
  factory $McpServerCopyWith(McpServer value, $Res Function(McpServer) _then) = _$McpServerCopyWithImpl;
@useResult
$Res call({
 String url, String description, bool allowed, String? rejectionReason
});




}
/// @nodoc
class _$McpServerCopyWithImpl<$Res>
    implements $McpServerCopyWith<$Res> {
  _$McpServerCopyWithImpl(this._self, this._then);

  final McpServer _self;
  final $Res Function(McpServer) _then;

/// Create a copy of McpServer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? description = null,Object? allowed = null,Object? rejectionReason = freezed,}) {
  return _then(_self.copyWith(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,allowed: null == allowed ? _self.allowed : allowed // ignore: cast_nullable_to_non_nullable
as bool,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [McpServer].
extension McpServerPatterns on McpServer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _McpServer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _McpServer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _McpServer value)  $default,){
final _that = this;
switch (_that) {
case _McpServer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _McpServer value)?  $default,){
final _that = this;
switch (_that) {
case _McpServer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String url,  String description,  bool allowed,  String? rejectionReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _McpServer() when $default != null:
return $default(_that.url,_that.description,_that.allowed,_that.rejectionReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String url,  String description,  bool allowed,  String? rejectionReason)  $default,) {final _that = this;
switch (_that) {
case _McpServer():
return $default(_that.url,_that.description,_that.allowed,_that.rejectionReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String url,  String description,  bool allowed,  String? rejectionReason)?  $default,) {final _that = this;
switch (_that) {
case _McpServer() when $default != null:
return $default(_that.url,_that.description,_that.allowed,_that.rejectionReason);case _:
  return null;

}
}

}

/// @nodoc


class _McpServer implements McpServer {
  const _McpServer({required this.url, required this.description, required this.allowed, this.rejectionReason});
  

@override final  String url;
@override final  String description;
@override final  bool allowed;
@override final  String? rejectionReason;

/// Create a copy of McpServer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$McpServerCopyWith<_McpServer> get copyWith => __$McpServerCopyWithImpl<_McpServer>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _McpServer&&(identical(other.url, url) || other.url == url)&&(identical(other.description, description) || other.description == description)&&(identical(other.allowed, allowed) || other.allowed == allowed)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason));
}


@override
int get hashCode => Object.hash(runtimeType,url,description,allowed,rejectionReason);

@override
String toString() {
  return 'McpServer(url: $url, description: $description, allowed: $allowed, rejectionReason: $rejectionReason)';
}


}

/// @nodoc
abstract mixin class _$McpServerCopyWith<$Res> implements $McpServerCopyWith<$Res> {
  factory _$McpServerCopyWith(_McpServer value, $Res Function(_McpServer) _then) = __$McpServerCopyWithImpl;
@override @useResult
$Res call({
 String url, String description, bool allowed, String? rejectionReason
});




}
/// @nodoc
class __$McpServerCopyWithImpl<$Res>
    implements _$McpServerCopyWith<$Res> {
  __$McpServerCopyWithImpl(this._self, this._then);

  final _McpServer _self;
  final $Res Function(_McpServer) _then;

/// Create a copy of McpServer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? description = null,Object? allowed = null,Object? rejectionReason = freezed,}) {
  return _then(_McpServer(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,allowed: null == allowed ? _self.allowed : allowed // ignore: cast_nullable_to_non_nullable
as bool,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$AgentAnalysis {

 AnalysisStatus get status; bool get updating; String? get failureCode; String? get summary; AgentType? get suggestedType; AgentType? get effectiveType; AgentType? get typeOverride; String? get typeReason; String? get detectedCurrency; String? get currency; bool get currencyRequired; int get productCount; List<Product> get productsPreview; List<McpServer> get mcpServers; DateTime? get analyzedAt;
/// Create a copy of AgentAnalysis
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgentAnalysisCopyWith<AgentAnalysis> get copyWith => _$AgentAnalysisCopyWithImpl<AgentAnalysis>(this as AgentAnalysis, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgentAnalysis&&(identical(other.status, status) || other.status == status)&&(identical(other.updating, updating) || other.updating == updating)&&(identical(other.failureCode, failureCode) || other.failureCode == failureCode)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.suggestedType, suggestedType) || other.suggestedType == suggestedType)&&(identical(other.effectiveType, effectiveType) || other.effectiveType == effectiveType)&&(identical(other.typeOverride, typeOverride) || other.typeOverride == typeOverride)&&(identical(other.typeReason, typeReason) || other.typeReason == typeReason)&&(identical(other.detectedCurrency, detectedCurrency) || other.detectedCurrency == detectedCurrency)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.currencyRequired, currencyRequired) || other.currencyRequired == currencyRequired)&&(identical(other.productCount, productCount) || other.productCount == productCount)&&const DeepCollectionEquality().equals(other.productsPreview, productsPreview)&&const DeepCollectionEquality().equals(other.mcpServers, mcpServers)&&(identical(other.analyzedAt, analyzedAt) || other.analyzedAt == analyzedAt));
}


@override
int get hashCode => Object.hash(runtimeType,status,updating,failureCode,summary,suggestedType,effectiveType,typeOverride,typeReason,detectedCurrency,currency,currencyRequired,productCount,const DeepCollectionEquality().hash(productsPreview),const DeepCollectionEquality().hash(mcpServers),analyzedAt);

@override
String toString() {
  return 'AgentAnalysis(status: $status, updating: $updating, failureCode: $failureCode, summary: $summary, suggestedType: $suggestedType, effectiveType: $effectiveType, typeOverride: $typeOverride, typeReason: $typeReason, detectedCurrency: $detectedCurrency, currency: $currency, currencyRequired: $currencyRequired, productCount: $productCount, productsPreview: $productsPreview, mcpServers: $mcpServers, analyzedAt: $analyzedAt)';
}


}

/// @nodoc
abstract mixin class $AgentAnalysisCopyWith<$Res>  {
  factory $AgentAnalysisCopyWith(AgentAnalysis value, $Res Function(AgentAnalysis) _then) = _$AgentAnalysisCopyWithImpl;
@useResult
$Res call({
 AnalysisStatus status, bool updating, String? failureCode, String? summary, AgentType? suggestedType, AgentType? effectiveType, AgentType? typeOverride, String? typeReason, String? detectedCurrency, String? currency, bool currencyRequired, int productCount, List<Product> productsPreview, List<McpServer> mcpServers, DateTime? analyzedAt
});




}
/// @nodoc
class _$AgentAnalysisCopyWithImpl<$Res>
    implements $AgentAnalysisCopyWith<$Res> {
  _$AgentAnalysisCopyWithImpl(this._self, this._then);

  final AgentAnalysis _self;
  final $Res Function(AgentAnalysis) _then;

/// Create a copy of AgentAnalysis
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? updating = null,Object? failureCode = freezed,Object? summary = freezed,Object? suggestedType = freezed,Object? effectiveType = freezed,Object? typeOverride = freezed,Object? typeReason = freezed,Object? detectedCurrency = freezed,Object? currency = freezed,Object? currencyRequired = null,Object? productCount = null,Object? productsPreview = null,Object? mcpServers = null,Object? analyzedAt = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AnalysisStatus,updating: null == updating ? _self.updating : updating // ignore: cast_nullable_to_non_nullable
as bool,failureCode: freezed == failureCode ? _self.failureCode : failureCode // ignore: cast_nullable_to_non_nullable
as String?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,suggestedType: freezed == suggestedType ? _self.suggestedType : suggestedType // ignore: cast_nullable_to_non_nullable
as AgentType?,effectiveType: freezed == effectiveType ? _self.effectiveType : effectiveType // ignore: cast_nullable_to_non_nullable
as AgentType?,typeOverride: freezed == typeOverride ? _self.typeOverride : typeOverride // ignore: cast_nullable_to_non_nullable
as AgentType?,typeReason: freezed == typeReason ? _self.typeReason : typeReason // ignore: cast_nullable_to_non_nullable
as String?,detectedCurrency: freezed == detectedCurrency ? _self.detectedCurrency : detectedCurrency // ignore: cast_nullable_to_non_nullable
as String?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,currencyRequired: null == currencyRequired ? _self.currencyRequired : currencyRequired // ignore: cast_nullable_to_non_nullable
as bool,productCount: null == productCount ? _self.productCount : productCount // ignore: cast_nullable_to_non_nullable
as int,productsPreview: null == productsPreview ? _self.productsPreview : productsPreview // ignore: cast_nullable_to_non_nullable
as List<Product>,mcpServers: null == mcpServers ? _self.mcpServers : mcpServers // ignore: cast_nullable_to_non_nullable
as List<McpServer>,analyzedAt: freezed == analyzedAt ? _self.analyzedAt : analyzedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AgentAnalysis].
extension AgentAnalysisPatterns on AgentAnalysis {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgentAnalysis value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgentAnalysis() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgentAnalysis value)  $default,){
final _that = this;
switch (_that) {
case _AgentAnalysis():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgentAnalysis value)?  $default,){
final _that = this;
switch (_that) {
case _AgentAnalysis() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AnalysisStatus status,  bool updating,  String? failureCode,  String? summary,  AgentType? suggestedType,  AgentType? effectiveType,  AgentType? typeOverride,  String? typeReason,  String? detectedCurrency,  String? currency,  bool currencyRequired,  int productCount,  List<Product> productsPreview,  List<McpServer> mcpServers,  DateTime? analyzedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgentAnalysis() when $default != null:
return $default(_that.status,_that.updating,_that.failureCode,_that.summary,_that.suggestedType,_that.effectiveType,_that.typeOverride,_that.typeReason,_that.detectedCurrency,_that.currency,_that.currencyRequired,_that.productCount,_that.productsPreview,_that.mcpServers,_that.analyzedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AnalysisStatus status,  bool updating,  String? failureCode,  String? summary,  AgentType? suggestedType,  AgentType? effectiveType,  AgentType? typeOverride,  String? typeReason,  String? detectedCurrency,  String? currency,  bool currencyRequired,  int productCount,  List<Product> productsPreview,  List<McpServer> mcpServers,  DateTime? analyzedAt)  $default,) {final _that = this;
switch (_that) {
case _AgentAnalysis():
return $default(_that.status,_that.updating,_that.failureCode,_that.summary,_that.suggestedType,_that.effectiveType,_that.typeOverride,_that.typeReason,_that.detectedCurrency,_that.currency,_that.currencyRequired,_that.productCount,_that.productsPreview,_that.mcpServers,_that.analyzedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AnalysisStatus status,  bool updating,  String? failureCode,  String? summary,  AgentType? suggestedType,  AgentType? effectiveType,  AgentType? typeOverride,  String? typeReason,  String? detectedCurrency,  String? currency,  bool currencyRequired,  int productCount,  List<Product> productsPreview,  List<McpServer> mcpServers,  DateTime? analyzedAt)?  $default,) {final _that = this;
switch (_that) {
case _AgentAnalysis() when $default != null:
return $default(_that.status,_that.updating,_that.failureCode,_that.summary,_that.suggestedType,_that.effectiveType,_that.typeOverride,_that.typeReason,_that.detectedCurrency,_that.currency,_that.currencyRequired,_that.productCount,_that.productsPreview,_that.mcpServers,_that.analyzedAt);case _:
  return null;

}
}

}

/// @nodoc


class _AgentAnalysis extends AgentAnalysis {
  const _AgentAnalysis({required this.status, this.updating = false, this.failureCode, this.summary, this.suggestedType, this.effectiveType, this.typeOverride, this.typeReason, this.detectedCurrency, this.currency, this.currencyRequired = false, this.productCount = 0, final  List<Product> productsPreview = const [], final  List<McpServer> mcpServers = const [], this.analyzedAt}): _productsPreview = productsPreview,_mcpServers = mcpServers,super._();
  

@override final  AnalysisStatus status;
@override@JsonKey() final  bool updating;
@override final  String? failureCode;
@override final  String? summary;
@override final  AgentType? suggestedType;
@override final  AgentType? effectiveType;
@override final  AgentType? typeOverride;
@override final  String? typeReason;
@override final  String? detectedCurrency;
@override final  String? currency;
@override@JsonKey() final  bool currencyRequired;
@override@JsonKey() final  int productCount;
 final  List<Product> _productsPreview;
@override@JsonKey() List<Product> get productsPreview {
  if (_productsPreview is EqualUnmodifiableListView) return _productsPreview;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_productsPreview);
}

 final  List<McpServer> _mcpServers;
@override@JsonKey() List<McpServer> get mcpServers {
  if (_mcpServers is EqualUnmodifiableListView) return _mcpServers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mcpServers);
}

@override final  DateTime? analyzedAt;

/// Create a copy of AgentAnalysis
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgentAnalysisCopyWith<_AgentAnalysis> get copyWith => __$AgentAnalysisCopyWithImpl<_AgentAnalysis>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgentAnalysis&&(identical(other.status, status) || other.status == status)&&(identical(other.updating, updating) || other.updating == updating)&&(identical(other.failureCode, failureCode) || other.failureCode == failureCode)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.suggestedType, suggestedType) || other.suggestedType == suggestedType)&&(identical(other.effectiveType, effectiveType) || other.effectiveType == effectiveType)&&(identical(other.typeOverride, typeOverride) || other.typeOverride == typeOverride)&&(identical(other.typeReason, typeReason) || other.typeReason == typeReason)&&(identical(other.detectedCurrency, detectedCurrency) || other.detectedCurrency == detectedCurrency)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.currencyRequired, currencyRequired) || other.currencyRequired == currencyRequired)&&(identical(other.productCount, productCount) || other.productCount == productCount)&&const DeepCollectionEquality().equals(other._productsPreview, _productsPreview)&&const DeepCollectionEquality().equals(other._mcpServers, _mcpServers)&&(identical(other.analyzedAt, analyzedAt) || other.analyzedAt == analyzedAt));
}


@override
int get hashCode => Object.hash(runtimeType,status,updating,failureCode,summary,suggestedType,effectiveType,typeOverride,typeReason,detectedCurrency,currency,currencyRequired,productCount,const DeepCollectionEquality().hash(_productsPreview),const DeepCollectionEquality().hash(_mcpServers),analyzedAt);

@override
String toString() {
  return 'AgentAnalysis(status: $status, updating: $updating, failureCode: $failureCode, summary: $summary, suggestedType: $suggestedType, effectiveType: $effectiveType, typeOverride: $typeOverride, typeReason: $typeReason, detectedCurrency: $detectedCurrency, currency: $currency, currencyRequired: $currencyRequired, productCount: $productCount, productsPreview: $productsPreview, mcpServers: $mcpServers, analyzedAt: $analyzedAt)';
}


}

/// @nodoc
abstract mixin class _$AgentAnalysisCopyWith<$Res> implements $AgentAnalysisCopyWith<$Res> {
  factory _$AgentAnalysisCopyWith(_AgentAnalysis value, $Res Function(_AgentAnalysis) _then) = __$AgentAnalysisCopyWithImpl;
@override @useResult
$Res call({
 AnalysisStatus status, bool updating, String? failureCode, String? summary, AgentType? suggestedType, AgentType? effectiveType, AgentType? typeOverride, String? typeReason, String? detectedCurrency, String? currency, bool currencyRequired, int productCount, List<Product> productsPreview, List<McpServer> mcpServers, DateTime? analyzedAt
});




}
/// @nodoc
class __$AgentAnalysisCopyWithImpl<$Res>
    implements _$AgentAnalysisCopyWith<$Res> {
  __$AgentAnalysisCopyWithImpl(this._self, this._then);

  final _AgentAnalysis _self;
  final $Res Function(_AgentAnalysis) _then;

/// Create a copy of AgentAnalysis
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? updating = null,Object? failureCode = freezed,Object? summary = freezed,Object? suggestedType = freezed,Object? effectiveType = freezed,Object? typeOverride = freezed,Object? typeReason = freezed,Object? detectedCurrency = freezed,Object? currency = freezed,Object? currencyRequired = null,Object? productCount = null,Object? productsPreview = null,Object? mcpServers = null,Object? analyzedAt = freezed,}) {
  return _then(_AgentAnalysis(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AnalysisStatus,updating: null == updating ? _self.updating : updating // ignore: cast_nullable_to_non_nullable
as bool,failureCode: freezed == failureCode ? _self.failureCode : failureCode // ignore: cast_nullable_to_non_nullable
as String?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String?,suggestedType: freezed == suggestedType ? _self.suggestedType : suggestedType // ignore: cast_nullable_to_non_nullable
as AgentType?,effectiveType: freezed == effectiveType ? _self.effectiveType : effectiveType // ignore: cast_nullable_to_non_nullable
as AgentType?,typeOverride: freezed == typeOverride ? _self.typeOverride : typeOverride // ignore: cast_nullable_to_non_nullable
as AgentType?,typeReason: freezed == typeReason ? _self.typeReason : typeReason // ignore: cast_nullable_to_non_nullable
as String?,detectedCurrency: freezed == detectedCurrency ? _self.detectedCurrency : detectedCurrency // ignore: cast_nullable_to_non_nullable
as String?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,currencyRequired: null == currencyRequired ? _self.currencyRequired : currencyRequired // ignore: cast_nullable_to_non_nullable
as bool,productCount: null == productCount ? _self.productCount : productCount // ignore: cast_nullable_to_non_nullable
as int,productsPreview: null == productsPreview ? _self._productsPreview : productsPreview // ignore: cast_nullable_to_non_nullable
as List<Product>,mcpServers: null == mcpServers ? _self._mcpServers : mcpServers // ignore: cast_nullable_to_non_nullable
as List<McpServer>,analyzedAt: freezed == analyzedAt ? _self.analyzedAt : analyzedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
