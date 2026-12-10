// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'number_codes_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NumberCodesState {

 List<EnteredCode> get entries; bool get busy; NumberCodeCheck? get refused; CodeSetImport? get rejected; DeviceFailure? get failure;
/// Create a copy of NumberCodesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NumberCodesStateCopyWith<NumberCodesState> get copyWith => _$NumberCodesStateCopyWithImpl<NumberCodesState>(this as NumberCodesState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NumberCodesState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NumberCodesState&&const DeepCollectionEquality().equals(other.entries, _this.entries)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.refused, _this.refused) || other.refused == _this.refused)&&(identical(other.rejected, _this.rejected) || other.rejected == _this.rejected)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as NumberCodesState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.entries),_this.busy,_this.refused,_this.rejected,_this.failure);
}

@override
String toString() {
  final _this = this as NumberCodesState;
  return 'NumberCodesState(entries: ${_this.entries}, busy: ${_this.busy}, refused: ${_this.refused}, rejected: ${_this.rejected}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $NumberCodesStateCopyWith<$Res>  {
  factory $NumberCodesStateCopyWith(NumberCodesState value, $Res Function(NumberCodesState) _then) = _$NumberCodesStateCopyWithImpl;
@useResult
$Res call({
 List<EnteredCode> entries, bool busy, NumberCodeCheck? refused, CodeSetImport? rejected, DeviceFailure? failure
});




}
/// @nodoc
class _$NumberCodesStateCopyWithImpl<$Res>
    implements $NumberCodesStateCopyWith<$Res> {
  _$NumberCodesStateCopyWithImpl(this._self, this._then);

  final NumberCodesState _self;
  final $Res Function(NumberCodesState) _then;

/// Create a copy of NumberCodesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entries = null,Object? busy = null,Object? refused = freezed,Object? rejected = freezed,Object? failure = freezed,}) {
  return _then(NumberCodesState(
entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<EnteredCode>,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,refused: freezed == refused ? _self.refused : refused // ignore: cast_nullable_to_non_nullable
as NumberCodeCheck?,rejected: freezed == rejected ? _self.rejected : rejected // ignore: cast_nullable_to_non_nullable
as CodeSetImport?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as DeviceFailure?,
  ));
}

}


/// Adds pattern-matching-related methods to [NumberCodesState].
extension NumberCodesStatePatterns on NumberCodesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NumberCodesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NumberCodesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NumberCodesState value)  $default,){
final _that = this;
switch (_that) {
case _NumberCodesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NumberCodesState value)?  $default,){
final _that = this;
switch (_that) {
case _NumberCodesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<EnteredCode> entries,  bool busy,  NumberCodeCheck? refused,  CodeSetImport? rejected,  DeviceFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NumberCodesState() when $default != null:
return $default(_that.entries,_that.busy,_that.refused,_that.rejected,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<EnteredCode> entries,  bool busy,  NumberCodeCheck? refused,  CodeSetImport? rejected,  DeviceFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _NumberCodesState():
return $default(_that.entries,_that.busy,_that.refused,_that.rejected,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<EnteredCode> entries,  bool busy,  NumberCodeCheck? refused,  CodeSetImport? rejected,  DeviceFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _NumberCodesState() when $default != null:
return $default(_that.entries,_that.busy,_that.refused,_that.rejected,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _NumberCodesState implements NumberCodesState {
  const _NumberCodesState({ List<EnteredCode> entries = const <EnteredCode>[], this.busy = false, this.refused, this.rejected, this.failure}): _entries = entries;
  

 final  List<EnteredCode> _entries;
@override@JsonKey() List<EnteredCode> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

@override@JsonKey() final  bool busy;
@override final  NumberCodeCheck? refused;
@override final  CodeSetImport? rejected;
@override final  DeviceFailure? failure;

/// Create a copy of NumberCodesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NumberCodesStateCopyWith<_NumberCodesState> get copyWith => __$NumberCodesStateCopyWithImpl<_NumberCodesState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NumberCodesState&&const DeepCollectionEquality().equals(other.entries, _entries)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.refused, refused) || other.refused == refused)&&(identical(other.rejected, rejected) || other.rejected == rejected)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_entries),busy,refused,rejected,failure);
}

@override
String toString() {
    return 'NumberCodesState(entries: $entries, busy: $busy, refused: $refused, rejected: $rejected, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$NumberCodesStateCopyWith<$Res> implements $NumberCodesStateCopyWith<$Res> {
  factory _$NumberCodesStateCopyWith(_NumberCodesState value, $Res Function(_NumberCodesState) _then) = __$NumberCodesStateCopyWithImpl;
@override @useResult
$Res call({
 List<EnteredCode> entries, bool busy, NumberCodeCheck? refused, CodeSetImport? rejected, DeviceFailure? failure
});




}
/// @nodoc
class __$NumberCodesStateCopyWithImpl<$Res>
    implements _$NumberCodesStateCopyWith<$Res> {
  __$NumberCodesStateCopyWithImpl(this._self, this._then);

  final _NumberCodesState _self;
  final $Res Function(_NumberCodesState) _then;

/// Create a copy of NumberCodesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entries = null,Object? busy = null,Object? refused = freezed,Object? rejected = freezed,Object? failure = freezed,}) {
  return _then(_NumberCodesState(
entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<EnteredCode>,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,refused: freezed == refused ? _self.refused : refused // ignore: cast_nullable_to_non_nullable
as NumberCodeCheck?,rejected: freezed == rejected ? _self.rejected : rejected // ignore: cast_nullable_to_non_nullable
as CodeSetImport?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as DeviceFailure?,
  ));
}


}

// dart format on
