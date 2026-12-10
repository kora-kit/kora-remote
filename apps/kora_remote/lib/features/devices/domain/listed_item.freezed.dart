// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'listed_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ListedItem {

 String get name; String get reference;
/// Create a copy of ListedItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListedItemCopyWith<ListedItem> get copyWith => _$ListedItemCopyWithImpl<ListedItem>(this as ListedItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ListedItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListedItem&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.reference, _this.reference) || other.reference == _this.reference));
}


@override
int get hashCode {
  final _this = this as ListedItem;
  return Object.hash(runtimeType,_this.name,_this.reference);
}

@override
String toString() {
  final _this = this as ListedItem;
  return 'ListedItem(name: ${_this.name}, reference: ${_this.reference})';
}


}

/// @nodoc
abstract mixin class $ListedItemCopyWith<$Res>  {
  factory $ListedItemCopyWith(ListedItem value, $Res Function(ListedItem) _then) = _$ListedItemCopyWithImpl;
@useResult
$Res call({
 String name, String reference
});




}
/// @nodoc
class _$ListedItemCopyWithImpl<$Res>
    implements $ListedItemCopyWith<$Res> {
  _$ListedItemCopyWithImpl(this._self, this._then);

  final ListedItem _self;
  final $Res Function(ListedItem) _then;

/// Create a copy of ListedItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? reference = null,}) {
  return _then(ListedItem(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,reference: null == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ListedItem].
extension ListedItemPatterns on ListedItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListedItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListedItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListedItem value)  $default,){
final _that = this;
switch (_that) {
case _ListedItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListedItem value)?  $default,){
final _that = this;
switch (_that) {
case _ListedItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String reference)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListedItem() when $default != null:
return $default(_that.name,_that.reference);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String reference)  $default,) {final _that = this;
switch (_that) {
case _ListedItem():
return $default(_that.name,_that.reference);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String reference)?  $default,) {final _that = this;
switch (_that) {
case _ListedItem() when $default != null:
return $default(_that.name,_that.reference);case _:
  return null;

}
}

}

/// @nodoc


class _ListedItem implements ListedItem {
  const _ListedItem({required this.name, required this.reference});
  

@override final  String name;
@override final  String reference;

/// Create a copy of ListedItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListedItemCopyWith<_ListedItem> get copyWith => __$ListedItemCopyWithImpl<_ListedItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListedItem&&(identical(other.name, name) || other.name == name)&&(identical(other.reference, reference) || other.reference == reference));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,reference);
}

@override
String toString() {
    return 'ListedItem(name: $name, reference: $reference)';
}


}

/// @nodoc
abstract mixin class _$ListedItemCopyWith<$Res> implements $ListedItemCopyWith<$Res> {
  factory _$ListedItemCopyWith(_ListedItem value, $Res Function(_ListedItem) _then) = __$ListedItemCopyWithImpl;
@override @useResult
$Res call({
 String name, String reference
});




}
/// @nodoc
class __$ListedItemCopyWithImpl<$Res>
    implements _$ListedItemCopyWith<$Res> {
  __$ListedItemCopyWithImpl(this._self, this._then);

  final _ListedItem _self;
  final $Res Function(_ListedItem) _then;

/// Create a copy of ListedItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? reference = null,}) {
  return _then(_ListedItem(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,reference: null == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
