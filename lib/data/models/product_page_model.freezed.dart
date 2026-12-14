// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product_page_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProductPageModel {

 List<ProductModel> get products; int get total;
/// Create a copy of ProductPageModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductPageModelCopyWith<ProductPageModel> get copyWith => _$ProductPageModelCopyWithImpl<ProductPageModel>(this as ProductPageModel, _$identity);

  /// Serializes this ProductPageModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProductPageModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductPageModel&&const DeepCollectionEquality().equals(other.products, _this.products)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProductPageModel;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.products),_this.total);
}

@override
String toString() {
  final _this = this as ProductPageModel;
  return 'ProductPageModel(products: ${_this.products}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $ProductPageModelCopyWith<$Res>  {
  factory $ProductPageModelCopyWith(ProductPageModel value, $Res Function(ProductPageModel) _then) = _$ProductPageModelCopyWithImpl;
@useResult
$Res call({
 List<ProductModel> products, int total
});




}
/// @nodoc
class _$ProductPageModelCopyWithImpl<$Res>
    implements $ProductPageModelCopyWith<$Res> {
  _$ProductPageModelCopyWithImpl(this._self, this._then);

  final ProductPageModel _self;
  final $Res Function(ProductPageModel) _then;

/// Create a copy of ProductPageModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? products = null,Object? total = null,}) {
  return _then(ProductPageModel(
products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as List<ProductModel>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductPageModel].
extension ProductPageModelPatterns on ProductPageModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductPageModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductPageModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductPageModel value)  $default,){
final _that = this;
switch (_that) {
case _ProductPageModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductPageModel value)?  $default,){
final _that = this;
switch (_that) {
case _ProductPageModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ProductModel> products,  int total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductPageModel() when $default != null:
return $default(_that.products,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ProductModel> products,  int total)  $default,) {final _that = this;
switch (_that) {
case _ProductPageModel():
return $default(_that.products,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ProductModel> products,  int total)?  $default,) {final _that = this;
switch (_that) {
case _ProductPageModel() when $default != null:
return $default(_that.products,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProductPageModel extends ProductPageModel {
  const _ProductPageModel({required  List<ProductModel> products, required this.total}): _products = products,super._();
  factory _ProductPageModel.fromJson(Map<String, dynamic> json) => _$ProductPageModelFromJson(json);

 final  List<ProductModel> _products;
@override List<ProductModel> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}

@override final  int total;

/// Create a copy of ProductPageModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductPageModelCopyWith<_ProductPageModel> get copyWith => __$ProductPageModelCopyWithImpl<_ProductPageModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductPageModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductPageModel&&const DeepCollectionEquality().equals(other.products, _products)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_products),total);
}

@override
String toString() {
    return 'ProductPageModel(products: $products, total: $total)';
}


}

/// @nodoc
abstract mixin class _$ProductPageModelCopyWith<$Res> implements $ProductPageModelCopyWith<$Res> {
  factory _$ProductPageModelCopyWith(_ProductPageModel value, $Res Function(_ProductPageModel) _then) = __$ProductPageModelCopyWithImpl;
@override @useResult
$Res call({
 List<ProductModel> products, int total
});




}
/// @nodoc
class __$ProductPageModelCopyWithImpl<$Res>
    implements _$ProductPageModelCopyWith<$Res> {
  __$ProductPageModelCopyWithImpl(this._self, this._then);

  final _ProductPageModel _self;
  final $Res Function(_ProductPageModel) _then;

/// Create a copy of ProductPageModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? products = null,Object? total = null,}) {
  return _then(_ProductPageModel(
products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<ProductModel>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
