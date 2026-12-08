// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'engine_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EngineStatus {

 String get version; int get schemaVersion;
/// Create a copy of EngineStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EngineStatusCopyWith<EngineStatus> get copyWith => _$EngineStatusCopyWithImpl<EngineStatus>(this as EngineStatus, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EngineStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EngineStatus&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion));
}


@override
int get hashCode {
  final _this = this as EngineStatus;
  return Object.hash(runtimeType,_this.version,_this.schemaVersion);
}

@override
String toString() {
  final _this = this as EngineStatus;
  return 'EngineStatus(version: ${_this.version}, schemaVersion: ${_this.schemaVersion})';
}


}

/// @nodoc
abstract mixin class $EngineStatusCopyWith<$Res>  {
  factory $EngineStatusCopyWith(EngineStatus value, $Res Function(EngineStatus) _then) = _$EngineStatusCopyWithImpl;
@useResult
$Res call({
 String version, int schemaVersion
});




}
/// @nodoc
class _$EngineStatusCopyWithImpl<$Res>
    implements $EngineStatusCopyWith<$Res> {
  _$EngineStatusCopyWithImpl(this._self, this._then);

  final EngineStatus _self;
  final $Res Function(EngineStatus) _then;

/// Create a copy of EngineStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? schemaVersion = null,}) {
  return _then(EngineStatus(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [EngineStatus].
extension EngineStatusPatterns on EngineStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EngineStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EngineStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EngineStatus value)  $default,){
final _that = this;
switch (_that) {
case _EngineStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EngineStatus value)?  $default,){
final _that = this;
switch (_that) {
case _EngineStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String version,  int schemaVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EngineStatus() when $default != null:
return $default(_that.version,_that.schemaVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String version,  int schemaVersion)  $default,) {final _that = this;
switch (_that) {
case _EngineStatus():
return $default(_that.version,_that.schemaVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String version,  int schemaVersion)?  $default,) {final _that = this;
switch (_that) {
case _EngineStatus() when $default != null:
return $default(_that.version,_that.schemaVersion);case _:
  return null;

}
}

}

/// @nodoc


class _EngineStatus implements EngineStatus {
  const _EngineStatus({required this.version, required this.schemaVersion});
  

@override final  String version;
@override final  int schemaVersion;

/// Create a copy of EngineStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EngineStatusCopyWith<_EngineStatus> get copyWith => __$EngineStatusCopyWithImpl<_EngineStatus>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EngineStatus&&(identical(other.version, version) || other.version == version)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion));
}


@override
int get hashCode {
    return Object.hash(runtimeType,version,schemaVersion);
}

@override
String toString() {
    return 'EngineStatus(version: $version, schemaVersion: $schemaVersion)';
}


}

/// @nodoc
abstract mixin class _$EngineStatusCopyWith<$Res> implements $EngineStatusCopyWith<$Res> {
  factory _$EngineStatusCopyWith(_EngineStatus value, $Res Function(_EngineStatus) _then) = __$EngineStatusCopyWithImpl;
@override @useResult
$Res call({
 String version, int schemaVersion
});




}
/// @nodoc
class __$EngineStatusCopyWithImpl<$Res>
    implements _$EngineStatusCopyWith<$Res> {
  __$EngineStatusCopyWithImpl(this._self, this._then);

  final _EngineStatus _self;
  final $Res Function(_EngineStatus) _then;

/// Create a copy of EngineStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? schemaVersion = null,}) {
  return _then(_EngineStatus(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
