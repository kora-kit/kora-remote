// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'key_layout.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$KeyLayout {

 LayoutBase get base; List<RemoteKey> get keys; Set<RemoteKey> get hidden;
/// Create a copy of KeyLayout
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$KeyLayoutCopyWith<KeyLayout> get copyWith => _$KeyLayoutCopyWithImpl<KeyLayout>(this as KeyLayout, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as KeyLayout;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is KeyLayout&&(identical(other.base, _this.base) || other.base == _this.base)&&const DeepCollectionEquality().equals(other.keys, _this.keys)&&const DeepCollectionEquality().equals(other.hidden, _this.hidden));
}


@override
int get hashCode {
  final _this = this as KeyLayout;
  return Object.hash(runtimeType,_this.base,const DeepCollectionEquality().hash(_this.keys),const DeepCollectionEquality().hash(_this.hidden));
}

@override
String toString() {
  final _this = this as KeyLayout;
  return 'KeyLayout(base: ${_this.base}, keys: ${_this.keys}, hidden: ${_this.hidden})';
}


}

/// @nodoc
abstract mixin class $KeyLayoutCopyWith<$Res>  {
  factory $KeyLayoutCopyWith(KeyLayout value, $Res Function(KeyLayout) _then) = _$KeyLayoutCopyWithImpl;
@useResult
$Res call({
 LayoutBase base, List<RemoteKey> keys, Set<RemoteKey> hidden
});




}
/// @nodoc
class _$KeyLayoutCopyWithImpl<$Res>
    implements $KeyLayoutCopyWith<$Res> {
  _$KeyLayoutCopyWithImpl(this._self, this._then);

  final KeyLayout _self;
  final $Res Function(KeyLayout) _then;

/// Create a copy of KeyLayout
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? base = null,Object? keys = null,Object? hidden = null,}) {
  return _then(KeyLayout(
base: null == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as LayoutBase,keys: null == keys ? _self.keys : keys // ignore: cast_nullable_to_non_nullable
as List<RemoteKey>,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as Set<RemoteKey>,
  ));
}

}


/// Adds pattern-matching-related methods to [KeyLayout].
extension KeyLayoutPatterns on KeyLayout {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _KeyLayout value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _KeyLayout() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _KeyLayout value)  $default,){
final _that = this;
switch (_that) {
case _KeyLayout():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _KeyLayout value)?  $default,){
final _that = this;
switch (_that) {
case _KeyLayout() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LayoutBase base,  List<RemoteKey> keys,  Set<RemoteKey> hidden)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _KeyLayout() when $default != null:
return $default(_that.base,_that.keys,_that.hidden);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LayoutBase base,  List<RemoteKey> keys,  Set<RemoteKey> hidden)  $default,) {final _that = this;
switch (_that) {
case _KeyLayout():
return $default(_that.base,_that.keys,_that.hidden);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LayoutBase base,  List<RemoteKey> keys,  Set<RemoteKey> hidden)?  $default,) {final _that = this;
switch (_that) {
case _KeyLayout() when $default != null:
return $default(_that.base,_that.keys,_that.hidden);case _:
  return null;

}
}

}

/// @nodoc


class _KeyLayout implements KeyLayout {
  const _KeyLayout({this.base = LayoutBase.full,  List<RemoteKey> keys = const <RemoteKey>[],  Set<RemoteKey> hidden = const <RemoteKey>{}}): _keys = keys,_hidden = hidden;
  

@override@JsonKey() final  LayoutBase base;
 final  List<RemoteKey> _keys;
@override@JsonKey() List<RemoteKey> get keys {
  if (_keys is EqualUnmodifiableListView) return _keys;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_keys);
}

 final  Set<RemoteKey> _hidden;
@override@JsonKey() Set<RemoteKey> get hidden {
  if (_hidden is EqualUnmodifiableSetView) return _hidden;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_hidden);
}


/// Create a copy of KeyLayout
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$KeyLayoutCopyWith<_KeyLayout> get copyWith => __$KeyLayoutCopyWithImpl<_KeyLayout>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _KeyLayout&&(identical(other.base, base) || other.base == base)&&const DeepCollectionEquality().equals(other.keys, _keys)&&const DeepCollectionEquality().equals(other.hidden, _hidden));
}


@override
int get hashCode {
    return Object.hash(runtimeType,base,const DeepCollectionEquality().hash(_keys),const DeepCollectionEquality().hash(_hidden));
}

@override
String toString() {
    return 'KeyLayout(base: $base, keys: $keys, hidden: $hidden)';
}


}

/// @nodoc
abstract mixin class _$KeyLayoutCopyWith<$Res> implements $KeyLayoutCopyWith<$Res> {
  factory _$KeyLayoutCopyWith(_KeyLayout value, $Res Function(_KeyLayout) _then) = __$KeyLayoutCopyWithImpl;
@override @useResult
$Res call({
 LayoutBase base, List<RemoteKey> keys, Set<RemoteKey> hidden
});




}
/// @nodoc
class __$KeyLayoutCopyWithImpl<$Res>
    implements _$KeyLayoutCopyWith<$Res> {
  __$KeyLayoutCopyWithImpl(this._self, this._then);

  final _KeyLayout _self;
  final $Res Function(_KeyLayout) _then;

/// Create a copy of KeyLayout
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? base = null,Object? keys = null,Object? hidden = null,}) {
  return _then(_KeyLayout(
base: null == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as LayoutBase,keys: null == keys ? _self._keys : keys // ignore: cast_nullable_to_non_nullable
as List<RemoteKey>,hidden: null == hidden ? _self._hidden : hidden // ignore: cast_nullable_to_non_nullable
as Set<RemoteKey>,
  ));
}


}

// dart format on
