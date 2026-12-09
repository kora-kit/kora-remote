// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'saved_device.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SavedDevice {

 String get id; String get name; String? get address; bool get infrared; bool get bridge;
/// Create a copy of SavedDevice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedDeviceCopyWith<SavedDevice> get copyWith => _$SavedDeviceCopyWithImpl<SavedDevice>(this as SavedDevice, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SavedDevice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedDevice&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.infrared, _this.infrared) || other.infrared == _this.infrared)&&(identical(other.bridge, _this.bridge) || other.bridge == _this.bridge));
}


@override
int get hashCode {
  final _this = this as SavedDevice;
  return Object.hash(runtimeType,_this.id,_this.name,_this.address,_this.infrared,_this.bridge);
}

@override
String toString() {
  final _this = this as SavedDevice;
  return 'SavedDevice(id: ${_this.id}, name: ${_this.name}, address: ${_this.address}, infrared: ${_this.infrared}, bridge: ${_this.bridge})';
}


}

/// @nodoc
abstract mixin class $SavedDeviceCopyWith<$Res>  {
  factory $SavedDeviceCopyWith(SavedDevice value, $Res Function(SavedDevice) _then) = _$SavedDeviceCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? address, bool infrared, bool bridge
});




}
/// @nodoc
class _$SavedDeviceCopyWithImpl<$Res>
    implements $SavedDeviceCopyWith<$Res> {
  _$SavedDeviceCopyWithImpl(this._self, this._then);

  final SavedDevice _self;
  final $Res Function(SavedDevice) _then;

/// Create a copy of SavedDevice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? address = freezed,Object? infrared = null,Object? bridge = null,}) {
  return _then(SavedDevice(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,infrared: null == infrared ? _self.infrared : infrared // ignore: cast_nullable_to_non_nullable
as bool,bridge: null == bridge ? _self.bridge : bridge // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SavedDevice].
extension SavedDevicePatterns on SavedDevice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SavedDevice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedDevice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SavedDevice value)  $default,){
final _that = this;
switch (_that) {
case _SavedDevice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SavedDevice value)?  $default,){
final _that = this;
switch (_that) {
case _SavedDevice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? address,  bool infrared,  bool bridge)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SavedDevice() when $default != null:
return $default(_that.id,_that.name,_that.address,_that.infrared,_that.bridge);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? address,  bool infrared,  bool bridge)  $default,) {final _that = this;
switch (_that) {
case _SavedDevice():
return $default(_that.id,_that.name,_that.address,_that.infrared,_that.bridge);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? address,  bool infrared,  bool bridge)?  $default,) {final _that = this;
switch (_that) {
case _SavedDevice() when $default != null:
return $default(_that.id,_that.name,_that.address,_that.infrared,_that.bridge);case _:
  return null;

}
}

}

/// @nodoc


class _SavedDevice implements SavedDevice {
  const _SavedDevice({required this.id, required this.name, this.address, this.infrared = false, this.bridge = false});
  

@override final  String id;
@override final  String name;
@override final  String? address;
@override@JsonKey() final  bool infrared;
@override@JsonKey() final  bool bridge;

/// Create a copy of SavedDevice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedDeviceCopyWith<_SavedDevice> get copyWith => __$SavedDeviceCopyWithImpl<_SavedDevice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedDevice&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.address, address) || other.address == address)&&(identical(other.infrared, infrared) || other.infrared == infrared)&&(identical(other.bridge, bridge) || other.bridge == bridge));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,address,infrared,bridge);
}

@override
String toString() {
    return 'SavedDevice(id: $id, name: $name, address: $address, infrared: $infrared, bridge: $bridge)';
}


}

/// @nodoc
abstract mixin class _$SavedDeviceCopyWith<$Res> implements $SavedDeviceCopyWith<$Res> {
  factory _$SavedDeviceCopyWith(_SavedDevice value, $Res Function(_SavedDevice) _then) = __$SavedDeviceCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? address, bool infrared, bool bridge
});




}
/// @nodoc
class __$SavedDeviceCopyWithImpl<$Res>
    implements _$SavedDeviceCopyWith<$Res> {
  __$SavedDeviceCopyWithImpl(this._self, this._then);

  final _SavedDevice _self;
  final $Res Function(_SavedDevice) _then;

/// Create a copy of SavedDevice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? address = freezed,Object? infrared = null,Object? bridge = null,}) {
  return _then(_SavedDevice(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,infrared: null == infrared ? _self.infrared : infrared // ignore: cast_nullable_to_non_nullable
as bool,bridge: null == bridge ? _self.bridge : bridge // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
