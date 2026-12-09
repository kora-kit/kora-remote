// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'engine.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RemoteConnection {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteConnection);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteConnection()';
}


}

/// @nodoc
class $RemoteConnectionCopyWith<$Res>  {
$RemoteConnectionCopyWith(RemoteConnection _, $Res Function(RemoteConnection) __);
}


/// Adds pattern-matching-related methods to [RemoteConnection].
extension RemoteConnectionPatterns on RemoteConnection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RemoteConnection_Ready value)?  ready,TResult Function( RemoteConnection_NeedsPairing value)?  needsPairing,TResult Function( RemoteConnection_ControlDisabled value)?  controlDisabled,TResult Function( RemoteConnection_Asleep value)?  asleep,TResult Function( RemoteConnection_Unreachable value)?  unreachable,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RemoteConnection_Ready() when ready != null:
return ready(_that);case RemoteConnection_NeedsPairing() when needsPairing != null:
return needsPairing(_that);case RemoteConnection_ControlDisabled() when controlDisabled != null:
return controlDisabled(_that);case RemoteConnection_Asleep() when asleep != null:
return asleep(_that);case RemoteConnection_Unreachable() when unreachable != null:
return unreachable(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RemoteConnection_Ready value)  ready,required TResult Function( RemoteConnection_NeedsPairing value)  needsPairing,required TResult Function( RemoteConnection_ControlDisabled value)  controlDisabled,required TResult Function( RemoteConnection_Asleep value)  asleep,required TResult Function( RemoteConnection_Unreachable value)  unreachable,}){
final _that = this;
switch (_that) {
case RemoteConnection_Ready():
return ready(_that);case RemoteConnection_NeedsPairing():
return needsPairing(_that);case RemoteConnection_ControlDisabled():
return controlDisabled(_that);case RemoteConnection_Asleep():
return asleep(_that);case RemoteConnection_Unreachable():
return unreachable(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RemoteConnection_Ready value)?  ready,TResult? Function( RemoteConnection_NeedsPairing value)?  needsPairing,TResult? Function( RemoteConnection_ControlDisabled value)?  controlDisabled,TResult? Function( RemoteConnection_Asleep value)?  asleep,TResult? Function( RemoteConnection_Unreachable value)?  unreachable,}){
final _that = this;
switch (_that) {
case RemoteConnection_Ready() when ready != null:
return ready(_that);case RemoteConnection_NeedsPairing() when needsPairing != null:
return needsPairing(_that);case RemoteConnection_ControlDisabled() when controlDisabled != null:
return controlDisabled(_that);case RemoteConnection_Asleep() when asleep != null:
return asleep(_that);case RemoteConnection_Unreachable() when unreachable != null:
return unreachable(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( List<String> keys,  bool text,  bool apps,  bool inputs)?  ready,TResult Function()?  needsPairing,TResult Function()?  controlDisabled,TResult Function( bool canWake)?  asleep,TResult Function( bool canWake)?  unreachable,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RemoteConnection_Ready() when ready != null:
return ready(_that.keys,_that.text,_that.apps,_that.inputs);case RemoteConnection_NeedsPairing() when needsPairing != null:
return needsPairing();case RemoteConnection_ControlDisabled() when controlDisabled != null:
return controlDisabled();case RemoteConnection_Asleep() when asleep != null:
return asleep(_that.canWake);case RemoteConnection_Unreachable() when unreachable != null:
return unreachable(_that.canWake);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( List<String> keys,  bool text,  bool apps,  bool inputs)  ready,required TResult Function()  needsPairing,required TResult Function()  controlDisabled,required TResult Function( bool canWake)  asleep,required TResult Function( bool canWake)  unreachable,}) {final _that = this;
switch (_that) {
case RemoteConnection_Ready():
return ready(_that.keys,_that.text,_that.apps,_that.inputs);case RemoteConnection_NeedsPairing():
return needsPairing();case RemoteConnection_ControlDisabled():
return controlDisabled();case RemoteConnection_Asleep():
return asleep(_that.canWake);case RemoteConnection_Unreachable():
return unreachable(_that.canWake);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( List<String> keys,  bool text,  bool apps,  bool inputs)?  ready,TResult? Function()?  needsPairing,TResult? Function()?  controlDisabled,TResult? Function( bool canWake)?  asleep,TResult? Function( bool canWake)?  unreachable,}) {final _that = this;
switch (_that) {
case RemoteConnection_Ready() when ready != null:
return ready(_that.keys,_that.text,_that.apps,_that.inputs);case RemoteConnection_NeedsPairing() when needsPairing != null:
return needsPairing();case RemoteConnection_ControlDisabled() when controlDisabled != null:
return controlDisabled();case RemoteConnection_Asleep() when asleep != null:
return asleep(_that.canWake);case RemoteConnection_Unreachable() when unreachable != null:
return unreachable(_that.canWake);case _:
  return null;

}
}

}

/// @nodoc


class RemoteConnection_Ready extends RemoteConnection {
  const RemoteConnection_Ready({required  List<String> keys, required this.text, required this.apps, required this.inputs}): _keys = keys,super._();
  

 final  List<String> _keys;
 List<String> get keys {
  if (_keys is EqualUnmodifiableListView) return _keys;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_keys);
}

 final  bool text;
 final  bool apps;
 final  bool inputs;

/// Create a copy of RemoteConnection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteConnection_ReadyCopyWith<RemoteConnection_Ready> get copyWith => _$RemoteConnection_ReadyCopyWithImpl<RemoteConnection_Ready>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteConnection_Ready&&const DeepCollectionEquality().equals(other.keys, _keys)&&(identical(other.text, text) || other.text == text)&&(identical(other.apps, apps) || other.apps == apps)&&(identical(other.inputs, inputs) || other.inputs == inputs));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_keys),text,apps,inputs);
}

@override
String toString() {
    return 'RemoteConnection.ready(keys: $keys, text: $text, apps: $apps, inputs: $inputs)';
}


}

/// @nodoc
abstract mixin class $RemoteConnection_ReadyCopyWith<$Res> implements $RemoteConnectionCopyWith<$Res> {
  factory $RemoteConnection_ReadyCopyWith(RemoteConnection_Ready value, $Res Function(RemoteConnection_Ready) _then) = _$RemoteConnection_ReadyCopyWithImpl;
@useResult
$Res call({
 List<String> keys, bool text, bool apps, bool inputs
});




}
/// @nodoc
class _$RemoteConnection_ReadyCopyWithImpl<$Res>
    implements $RemoteConnection_ReadyCopyWith<$Res> {
  _$RemoteConnection_ReadyCopyWithImpl(this._self, this._then);

  final RemoteConnection_Ready _self;
  final $Res Function(RemoteConnection_Ready) _then;

/// Create a copy of RemoteConnection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? keys = null,Object? text = null,Object? apps = null,Object? inputs = null,}) {
  return _then(RemoteConnection_Ready(
keys: null == keys ? _self._keys : keys // ignore: cast_nullable_to_non_nullable
as List<String>,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as bool,apps: null == apps ? _self.apps : apps // ignore: cast_nullable_to_non_nullable
as bool,inputs: null == inputs ? _self.inputs : inputs // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class RemoteConnection_NeedsPairing extends RemoteConnection {
  const RemoteConnection_NeedsPairing(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteConnection_NeedsPairing);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteConnection.needsPairing()';
}


}




/// @nodoc


class RemoteConnection_ControlDisabled extends RemoteConnection {
  const RemoteConnection_ControlDisabled(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteConnection_ControlDisabled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteConnection.controlDisabled()';
}


}




/// @nodoc


class RemoteConnection_Asleep extends RemoteConnection {
  const RemoteConnection_Asleep({required this.canWake}): super._();
  

 final  bool canWake;

/// Create a copy of RemoteConnection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteConnection_AsleepCopyWith<RemoteConnection_Asleep> get copyWith => _$RemoteConnection_AsleepCopyWithImpl<RemoteConnection_Asleep>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteConnection_Asleep&&(identical(other.canWake, canWake) || other.canWake == canWake));
}


@override
int get hashCode {
    return Object.hash(runtimeType,canWake);
}

@override
String toString() {
    return 'RemoteConnection.asleep(canWake: $canWake)';
}


}

/// @nodoc
abstract mixin class $RemoteConnection_AsleepCopyWith<$Res> implements $RemoteConnectionCopyWith<$Res> {
  factory $RemoteConnection_AsleepCopyWith(RemoteConnection_Asleep value, $Res Function(RemoteConnection_Asleep) _then) = _$RemoteConnection_AsleepCopyWithImpl;
@useResult
$Res call({
 bool canWake
});




}
/// @nodoc
class _$RemoteConnection_AsleepCopyWithImpl<$Res>
    implements $RemoteConnection_AsleepCopyWith<$Res> {
  _$RemoteConnection_AsleepCopyWithImpl(this._self, this._then);

  final RemoteConnection_Asleep _self;
  final $Res Function(RemoteConnection_Asleep) _then;

/// Create a copy of RemoteConnection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? canWake = null,}) {
  return _then(RemoteConnection_Asleep(
canWake: null == canWake ? _self.canWake : canWake // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class RemoteConnection_Unreachable extends RemoteConnection {
  const RemoteConnection_Unreachable({required this.canWake}): super._();
  

 final  bool canWake;

/// Create a copy of RemoteConnection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteConnection_UnreachableCopyWith<RemoteConnection_Unreachable> get copyWith => _$RemoteConnection_UnreachableCopyWithImpl<RemoteConnection_Unreachable>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteConnection_Unreachable&&(identical(other.canWake, canWake) || other.canWake == canWake));
}


@override
int get hashCode {
    return Object.hash(runtimeType,canWake);
}

@override
String toString() {
    return 'RemoteConnection.unreachable(canWake: $canWake)';
}


}

/// @nodoc
abstract mixin class $RemoteConnection_UnreachableCopyWith<$Res> implements $RemoteConnectionCopyWith<$Res> {
  factory $RemoteConnection_UnreachableCopyWith(RemoteConnection_Unreachable value, $Res Function(RemoteConnection_Unreachable) _then) = _$RemoteConnection_UnreachableCopyWithImpl;
@useResult
$Res call({
 bool canWake
});




}
/// @nodoc
class _$RemoteConnection_UnreachableCopyWithImpl<$Res>
    implements $RemoteConnection_UnreachableCopyWith<$Res> {
  _$RemoteConnection_UnreachableCopyWithImpl(this._self, this._then);

  final RemoteConnection_Unreachable _self;
  final $Res Function(RemoteConnection_Unreachable) _then;

/// Create a copy of RemoteConnection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? canWake = null,}) {
  return _then(RemoteConnection_Unreachable(
canWake: null == canWake ? _self.canWake : canWake // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$RemoteDataImport {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteDataImport);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteDataImport()';
}


}

/// @nodoc
class $RemoteDataImportCopyWith<$Res>  {
$RemoteDataImportCopyWith(RemoteDataImport _, $Res Function(RemoteDataImport) __);
}


/// Adds pattern-matching-related methods to [RemoteDataImport].
extension RemoteDataImportPatterns on RemoteDataImport {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RemoteDataImport_Imported value)?  imported,TResult Function( RemoteDataImport_TooLarge value)?  tooLarge,TResult Function( RemoteDataImport_NotReadable value)?  notReadable,TResult Function( RemoteDataImport_NewerVersion value)?  newerVersion,TResult Function( RemoteDataImport_Invalid value)?  invalid,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RemoteDataImport_Imported() when imported != null:
return imported(_that);case RemoteDataImport_TooLarge() when tooLarge != null:
return tooLarge(_that);case RemoteDataImport_NotReadable() when notReadable != null:
return notReadable(_that);case RemoteDataImport_NewerVersion() when newerVersion != null:
return newerVersion(_that);case RemoteDataImport_Invalid() when invalid != null:
return invalid(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RemoteDataImport_Imported value)  imported,required TResult Function( RemoteDataImport_TooLarge value)  tooLarge,required TResult Function( RemoteDataImport_NotReadable value)  notReadable,required TResult Function( RemoteDataImport_NewerVersion value)  newerVersion,required TResult Function( RemoteDataImport_Invalid value)  invalid,}){
final _that = this;
switch (_that) {
case RemoteDataImport_Imported():
return imported(_that);case RemoteDataImport_TooLarge():
return tooLarge(_that);case RemoteDataImport_NotReadable():
return notReadable(_that);case RemoteDataImport_NewerVersion():
return newerVersion(_that);case RemoteDataImport_Invalid():
return invalid(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RemoteDataImport_Imported value)?  imported,TResult? Function( RemoteDataImport_TooLarge value)?  tooLarge,TResult? Function( RemoteDataImport_NotReadable value)?  notReadable,TResult? Function( RemoteDataImport_NewerVersion value)?  newerVersion,TResult? Function( RemoteDataImport_Invalid value)?  invalid,}){
final _that = this;
switch (_that) {
case RemoteDataImport_Imported() when imported != null:
return imported(_that);case RemoteDataImport_TooLarge() when tooLarge != null:
return tooLarge(_that);case RemoteDataImport_NotReadable() when notReadable != null:
return notReadable(_that);case RemoteDataImport_NewerVersion() when newerVersion != null:
return newerVersion(_that);case RemoteDataImport_Invalid() when invalid != null:
return invalid(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int devicesAdded,  int devicesSkipped,  int codeSetsAdded)?  imported,TResult Function()?  tooLarge,TResult Function()?  notReadable,TResult Function( BigInt version,  String writer)?  newerVersion,TResult Function( String field)?  invalid,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RemoteDataImport_Imported() when imported != null:
return imported(_that.devicesAdded,_that.devicesSkipped,_that.codeSetsAdded);case RemoteDataImport_TooLarge() when tooLarge != null:
return tooLarge();case RemoteDataImport_NotReadable() when notReadable != null:
return notReadable();case RemoteDataImport_NewerVersion() when newerVersion != null:
return newerVersion(_that.version,_that.writer);case RemoteDataImport_Invalid() when invalid != null:
return invalid(_that.field);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int devicesAdded,  int devicesSkipped,  int codeSetsAdded)  imported,required TResult Function()  tooLarge,required TResult Function()  notReadable,required TResult Function( BigInt version,  String writer)  newerVersion,required TResult Function( String field)  invalid,}) {final _that = this;
switch (_that) {
case RemoteDataImport_Imported():
return imported(_that.devicesAdded,_that.devicesSkipped,_that.codeSetsAdded);case RemoteDataImport_TooLarge():
return tooLarge();case RemoteDataImport_NotReadable():
return notReadable();case RemoteDataImport_NewerVersion():
return newerVersion(_that.version,_that.writer);case RemoteDataImport_Invalid():
return invalid(_that.field);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int devicesAdded,  int devicesSkipped,  int codeSetsAdded)?  imported,TResult? Function()?  tooLarge,TResult? Function()?  notReadable,TResult? Function( BigInt version,  String writer)?  newerVersion,TResult? Function( String field)?  invalid,}) {final _that = this;
switch (_that) {
case RemoteDataImport_Imported() when imported != null:
return imported(_that.devicesAdded,_that.devicesSkipped,_that.codeSetsAdded);case RemoteDataImport_TooLarge() when tooLarge != null:
return tooLarge();case RemoteDataImport_NotReadable() when notReadable != null:
return notReadable();case RemoteDataImport_NewerVersion() when newerVersion != null:
return newerVersion(_that.version,_that.writer);case RemoteDataImport_Invalid() when invalid != null:
return invalid(_that.field);case _:
  return null;

}
}

}

/// @nodoc


class RemoteDataImport_Imported extends RemoteDataImport {
  const RemoteDataImport_Imported({required this.devicesAdded, required this.devicesSkipped, required this.codeSetsAdded}): super._();
  

 final  int devicesAdded;
 final  int devicesSkipped;
 final  int codeSetsAdded;

/// Create a copy of RemoteDataImport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteDataImport_ImportedCopyWith<RemoteDataImport_Imported> get copyWith => _$RemoteDataImport_ImportedCopyWithImpl<RemoteDataImport_Imported>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteDataImport_Imported&&(identical(other.devicesAdded, devicesAdded) || other.devicesAdded == devicesAdded)&&(identical(other.devicesSkipped, devicesSkipped) || other.devicesSkipped == devicesSkipped)&&(identical(other.codeSetsAdded, codeSetsAdded) || other.codeSetsAdded == codeSetsAdded));
}


@override
int get hashCode {
    return Object.hash(runtimeType,devicesAdded,devicesSkipped,codeSetsAdded);
}

@override
String toString() {
    return 'RemoteDataImport.imported(devicesAdded: $devicesAdded, devicesSkipped: $devicesSkipped, codeSetsAdded: $codeSetsAdded)';
}


}

/// @nodoc
abstract mixin class $RemoteDataImport_ImportedCopyWith<$Res> implements $RemoteDataImportCopyWith<$Res> {
  factory $RemoteDataImport_ImportedCopyWith(RemoteDataImport_Imported value, $Res Function(RemoteDataImport_Imported) _then) = _$RemoteDataImport_ImportedCopyWithImpl;
@useResult
$Res call({
 int devicesAdded, int devicesSkipped, int codeSetsAdded
});




}
/// @nodoc
class _$RemoteDataImport_ImportedCopyWithImpl<$Res>
    implements $RemoteDataImport_ImportedCopyWith<$Res> {
  _$RemoteDataImport_ImportedCopyWithImpl(this._self, this._then);

  final RemoteDataImport_Imported _self;
  final $Res Function(RemoteDataImport_Imported) _then;

/// Create a copy of RemoteDataImport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? devicesAdded = null,Object? devicesSkipped = null,Object? codeSetsAdded = null,}) {
  return _then(RemoteDataImport_Imported(
devicesAdded: null == devicesAdded ? _self.devicesAdded : devicesAdded // ignore: cast_nullable_to_non_nullable
as int,devicesSkipped: null == devicesSkipped ? _self.devicesSkipped : devicesSkipped // ignore: cast_nullable_to_non_nullable
as int,codeSetsAdded: null == codeSetsAdded ? _self.codeSetsAdded : codeSetsAdded // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class RemoteDataImport_TooLarge extends RemoteDataImport {
  const RemoteDataImport_TooLarge(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteDataImport_TooLarge);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteDataImport.tooLarge()';
}


}




/// @nodoc


class RemoteDataImport_NotReadable extends RemoteDataImport {
  const RemoteDataImport_NotReadable(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteDataImport_NotReadable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteDataImport.notReadable()';
}


}




/// @nodoc


class RemoteDataImport_NewerVersion extends RemoteDataImport {
  const RemoteDataImport_NewerVersion({required this.version, required this.writer}): super._();
  

 final  BigInt version;
 final  String writer;

/// Create a copy of RemoteDataImport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteDataImport_NewerVersionCopyWith<RemoteDataImport_NewerVersion> get copyWith => _$RemoteDataImport_NewerVersionCopyWithImpl<RemoteDataImport_NewerVersion>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteDataImport_NewerVersion&&(identical(other.version, version) || other.version == version)&&(identical(other.writer, writer) || other.writer == writer));
}


@override
int get hashCode {
    return Object.hash(runtimeType,version,writer);
}

@override
String toString() {
    return 'RemoteDataImport.newerVersion(version: $version, writer: $writer)';
}


}

/// @nodoc
abstract mixin class $RemoteDataImport_NewerVersionCopyWith<$Res> implements $RemoteDataImportCopyWith<$Res> {
  factory $RemoteDataImport_NewerVersionCopyWith(RemoteDataImport_NewerVersion value, $Res Function(RemoteDataImport_NewerVersion) _then) = _$RemoteDataImport_NewerVersionCopyWithImpl;
@useResult
$Res call({
 BigInt version, String writer
});




}
/// @nodoc
class _$RemoteDataImport_NewerVersionCopyWithImpl<$Res>
    implements $RemoteDataImport_NewerVersionCopyWith<$Res> {
  _$RemoteDataImport_NewerVersionCopyWithImpl(this._self, this._then);

  final RemoteDataImport_NewerVersion _self;
  final $Res Function(RemoteDataImport_NewerVersion) _then;

/// Create a copy of RemoteDataImport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? version = null,Object? writer = null,}) {
  return _then(RemoteDataImport_NewerVersion(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as BigInt,writer: null == writer ? _self.writer : writer // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class RemoteDataImport_Invalid extends RemoteDataImport {
  const RemoteDataImport_Invalid({required this.field}): super._();
  

 final  String field;

/// Create a copy of RemoteDataImport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteDataImport_InvalidCopyWith<RemoteDataImport_Invalid> get copyWith => _$RemoteDataImport_InvalidCopyWithImpl<RemoteDataImport_Invalid>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteDataImport_Invalid&&(identical(other.field, field) || other.field == field));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field);
}

@override
String toString() {
    return 'RemoteDataImport.invalid(field: $field)';
}


}

/// @nodoc
abstract mixin class $RemoteDataImport_InvalidCopyWith<$Res> implements $RemoteDataImportCopyWith<$Res> {
  factory $RemoteDataImport_InvalidCopyWith(RemoteDataImport_Invalid value, $Res Function(RemoteDataImport_Invalid) _then) = _$RemoteDataImport_InvalidCopyWithImpl;
@useResult
$Res call({
 String field
});




}
/// @nodoc
class _$RemoteDataImport_InvalidCopyWithImpl<$Res>
    implements $RemoteDataImport_InvalidCopyWith<$Res> {
  _$RemoteDataImport_InvalidCopyWithImpl(this._self, this._then);

  final RemoteDataImport_Invalid _self;
  final $Res Function(RemoteDataImport_Invalid) _then;

/// Create a copy of RemoteDataImport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field = null,}) {
  return _then(RemoteDataImport_Invalid(
field: null == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$RemoteDiscoveryEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteDiscoveryEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteDiscoveryEvent()';
}


}

/// @nodoc
class $RemoteDiscoveryEventCopyWith<$Res>  {
$RemoteDiscoveryEventCopyWith(RemoteDiscoveryEvent _, $Res Function(RemoteDiscoveryEvent) __);
}


/// Adds pattern-matching-related methods to [RemoteDiscoveryEvent].
extension RemoteDiscoveryEventPatterns on RemoteDiscoveryEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RemoteDiscoveryEvent_Found value)?  found,TResult Function( RemoteDiscoveryEvent_Finished value)?  finished,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RemoteDiscoveryEvent_Found() when found != null:
return found(_that);case RemoteDiscoveryEvent_Finished() when finished != null:
return finished(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RemoteDiscoveryEvent_Found value)  found,required TResult Function( RemoteDiscoveryEvent_Finished value)  finished,}){
final _that = this;
switch (_that) {
case RemoteDiscoveryEvent_Found():
return found(_that);case RemoteDiscoveryEvent_Finished():
return finished(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RemoteDiscoveryEvent_Found value)?  found,TResult? Function( RemoteDiscoveryEvent_Finished value)?  finished,}){
final _that = this;
switch (_that) {
case RemoteDiscoveryEvent_Found() when found != null:
return found(_that);case RemoteDiscoveryEvent_Finished() when finished != null:
return finished(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( RemoteCandidate candidate)?  found,TResult Function( int others,  bool limitReached)?  finished,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RemoteDiscoveryEvent_Found() when found != null:
return found(_that.candidate);case RemoteDiscoveryEvent_Finished() when finished != null:
return finished(_that.others,_that.limitReached);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( RemoteCandidate candidate)  found,required TResult Function( int others,  bool limitReached)  finished,}) {final _that = this;
switch (_that) {
case RemoteDiscoveryEvent_Found():
return found(_that.candidate);case RemoteDiscoveryEvent_Finished():
return finished(_that.others,_that.limitReached);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( RemoteCandidate candidate)?  found,TResult? Function( int others,  bool limitReached)?  finished,}) {final _that = this;
switch (_that) {
case RemoteDiscoveryEvent_Found() when found != null:
return found(_that.candidate);case RemoteDiscoveryEvent_Finished() when finished != null:
return finished(_that.others,_that.limitReached);case _:
  return null;

}
}

}

/// @nodoc


class RemoteDiscoveryEvent_Found extends RemoteDiscoveryEvent {
  const RemoteDiscoveryEvent_Found({required this.candidate}): super._();
  

 final  RemoteCandidate candidate;

/// Create a copy of RemoteDiscoveryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteDiscoveryEvent_FoundCopyWith<RemoteDiscoveryEvent_Found> get copyWith => _$RemoteDiscoveryEvent_FoundCopyWithImpl<RemoteDiscoveryEvent_Found>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteDiscoveryEvent_Found&&(identical(other.candidate, candidate) || other.candidate == candidate));
}


@override
int get hashCode {
    return Object.hash(runtimeType,candidate);
}

@override
String toString() {
    return 'RemoteDiscoveryEvent.found(candidate: $candidate)';
}


}

/// @nodoc
abstract mixin class $RemoteDiscoveryEvent_FoundCopyWith<$Res> implements $RemoteDiscoveryEventCopyWith<$Res> {
  factory $RemoteDiscoveryEvent_FoundCopyWith(RemoteDiscoveryEvent_Found value, $Res Function(RemoteDiscoveryEvent_Found) _then) = _$RemoteDiscoveryEvent_FoundCopyWithImpl;
@useResult
$Res call({
 RemoteCandidate candidate
});




}
/// @nodoc
class _$RemoteDiscoveryEvent_FoundCopyWithImpl<$Res>
    implements $RemoteDiscoveryEvent_FoundCopyWith<$Res> {
  _$RemoteDiscoveryEvent_FoundCopyWithImpl(this._self, this._then);

  final RemoteDiscoveryEvent_Found _self;
  final $Res Function(RemoteDiscoveryEvent_Found) _then;

/// Create a copy of RemoteDiscoveryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? candidate = null,}) {
  return _then(RemoteDiscoveryEvent_Found(
candidate: null == candidate ? _self.candidate : candidate // ignore: cast_nullable_to_non_nullable
as RemoteCandidate,
  ));
}


}

/// @nodoc


class RemoteDiscoveryEvent_Finished extends RemoteDiscoveryEvent {
  const RemoteDiscoveryEvent_Finished({required this.others, required this.limitReached}): super._();
  

 final  int others;
 final  bool limitReached;

/// Create a copy of RemoteDiscoveryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteDiscoveryEvent_FinishedCopyWith<RemoteDiscoveryEvent_Finished> get copyWith => _$RemoteDiscoveryEvent_FinishedCopyWithImpl<RemoteDiscoveryEvent_Finished>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteDiscoveryEvent_Finished&&(identical(other.others, others) || other.others == others)&&(identical(other.limitReached, limitReached) || other.limitReached == limitReached));
}


@override
int get hashCode {
    return Object.hash(runtimeType,others,limitReached);
}

@override
String toString() {
    return 'RemoteDiscoveryEvent.finished(others: $others, limitReached: $limitReached)';
}


}

/// @nodoc
abstract mixin class $RemoteDiscoveryEvent_FinishedCopyWith<$Res> implements $RemoteDiscoveryEventCopyWith<$Res> {
  factory $RemoteDiscoveryEvent_FinishedCopyWith(RemoteDiscoveryEvent_Finished value, $Res Function(RemoteDiscoveryEvent_Finished) _then) = _$RemoteDiscoveryEvent_FinishedCopyWithImpl;
@useResult
$Res call({
 int others, bool limitReached
});




}
/// @nodoc
class _$RemoteDiscoveryEvent_FinishedCopyWithImpl<$Res>
    implements $RemoteDiscoveryEvent_FinishedCopyWith<$Res> {
  _$RemoteDiscoveryEvent_FinishedCopyWithImpl(this._self, this._then);

  final RemoteDiscoveryEvent_Finished _self;
  final $Res Function(RemoteDiscoveryEvent_Finished) _then;

/// Create a copy of RemoteDiscoveryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? others = null,Object? limitReached = null,}) {
  return _then(RemoteDiscoveryEvent_Finished(
others: null == others ? _self.others : others // ignore: cast_nullable_to_non_nullable
as int,limitReached: null == limitReached ? _self.limitReached : limitReached // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$RemoteImport {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteImport);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteImport()';
}


}

/// @nodoc
class $RemoteImportCopyWith<$Res>  {
$RemoteImportCopyWith(RemoteImport _, $Res Function(RemoteImport) __);
}


/// Adds pattern-matching-related methods to [RemoteImport].
extension RemoteImportPatterns on RemoteImport {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RemoteImport_Imported value)?  imported,TResult Function( RemoteImport_AlreadyPresent value)?  alreadyPresent,TResult Function( RemoteImport_TooLarge value)?  tooLarge,TResult Function( RemoteImport_NotReadable value)?  notReadable,TResult Function( RemoteImport_NewerVersion value)?  newerVersion,TResult Function( RemoteImport_Invalid value)?  invalid,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RemoteImport_Imported() when imported != null:
return imported(_that);case RemoteImport_AlreadyPresent() when alreadyPresent != null:
return alreadyPresent(_that);case RemoteImport_TooLarge() when tooLarge != null:
return tooLarge(_that);case RemoteImport_NotReadable() when notReadable != null:
return notReadable(_that);case RemoteImport_NewerVersion() when newerVersion != null:
return newerVersion(_that);case RemoteImport_Invalid() when invalid != null:
return invalid(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RemoteImport_Imported value)  imported,required TResult Function( RemoteImport_AlreadyPresent value)  alreadyPresent,required TResult Function( RemoteImport_TooLarge value)  tooLarge,required TResult Function( RemoteImport_NotReadable value)  notReadable,required TResult Function( RemoteImport_NewerVersion value)  newerVersion,required TResult Function( RemoteImport_Invalid value)  invalid,}){
final _that = this;
switch (_that) {
case RemoteImport_Imported():
return imported(_that);case RemoteImport_AlreadyPresent():
return alreadyPresent(_that);case RemoteImport_TooLarge():
return tooLarge(_that);case RemoteImport_NotReadable():
return notReadable(_that);case RemoteImport_NewerVersion():
return newerVersion(_that);case RemoteImport_Invalid():
return invalid(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RemoteImport_Imported value)?  imported,TResult? Function( RemoteImport_AlreadyPresent value)?  alreadyPresent,TResult? Function( RemoteImport_TooLarge value)?  tooLarge,TResult? Function( RemoteImport_NotReadable value)?  notReadable,TResult? Function( RemoteImport_NewerVersion value)?  newerVersion,TResult? Function( RemoteImport_Invalid value)?  invalid,}){
final _that = this;
switch (_that) {
case RemoteImport_Imported() when imported != null:
return imported(_that);case RemoteImport_AlreadyPresent() when alreadyPresent != null:
return alreadyPresent(_that);case RemoteImport_TooLarge() when tooLarge != null:
return tooLarge(_that);case RemoteImport_NotReadable() when notReadable != null:
return notReadable(_that);case RemoteImport_NewerVersion() when newerVersion != null:
return newerVersion(_that);case RemoteImport_Invalid() when invalid != null:
return invalid(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( RemoteCodeSet codeSet)?  imported,TResult Function( RemoteCodeSet codeSet)?  alreadyPresent,TResult Function()?  tooLarge,TResult Function()?  notReadable,TResult Function( BigInt version)?  newerVersion,TResult Function( int? code,  String field)?  invalid,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RemoteImport_Imported() when imported != null:
return imported(_that.codeSet);case RemoteImport_AlreadyPresent() when alreadyPresent != null:
return alreadyPresent(_that.codeSet);case RemoteImport_TooLarge() when tooLarge != null:
return tooLarge();case RemoteImport_NotReadable() when notReadable != null:
return notReadable();case RemoteImport_NewerVersion() when newerVersion != null:
return newerVersion(_that.version);case RemoteImport_Invalid() when invalid != null:
return invalid(_that.code,_that.field);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( RemoteCodeSet codeSet)  imported,required TResult Function( RemoteCodeSet codeSet)  alreadyPresent,required TResult Function()  tooLarge,required TResult Function()  notReadable,required TResult Function( BigInt version)  newerVersion,required TResult Function( int? code,  String field)  invalid,}) {final _that = this;
switch (_that) {
case RemoteImport_Imported():
return imported(_that.codeSet);case RemoteImport_AlreadyPresent():
return alreadyPresent(_that.codeSet);case RemoteImport_TooLarge():
return tooLarge();case RemoteImport_NotReadable():
return notReadable();case RemoteImport_NewerVersion():
return newerVersion(_that.version);case RemoteImport_Invalid():
return invalid(_that.code,_that.field);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( RemoteCodeSet codeSet)?  imported,TResult? Function( RemoteCodeSet codeSet)?  alreadyPresent,TResult? Function()?  tooLarge,TResult? Function()?  notReadable,TResult? Function( BigInt version)?  newerVersion,TResult? Function( int? code,  String field)?  invalid,}) {final _that = this;
switch (_that) {
case RemoteImport_Imported() when imported != null:
return imported(_that.codeSet);case RemoteImport_AlreadyPresent() when alreadyPresent != null:
return alreadyPresent(_that.codeSet);case RemoteImport_TooLarge() when tooLarge != null:
return tooLarge();case RemoteImport_NotReadable() when notReadable != null:
return notReadable();case RemoteImport_NewerVersion() when newerVersion != null:
return newerVersion(_that.version);case RemoteImport_Invalid() when invalid != null:
return invalid(_that.code,_that.field);case _:
  return null;

}
}

}

/// @nodoc


class RemoteImport_Imported extends RemoteImport {
  const RemoteImport_Imported({required this.codeSet}): super._();
  

 final  RemoteCodeSet codeSet;

/// Create a copy of RemoteImport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteImport_ImportedCopyWith<RemoteImport_Imported> get copyWith => _$RemoteImport_ImportedCopyWithImpl<RemoteImport_Imported>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteImport_Imported&&(identical(other.codeSet, codeSet) || other.codeSet == codeSet));
}


@override
int get hashCode {
    return Object.hash(runtimeType,codeSet);
}

@override
String toString() {
    return 'RemoteImport.imported(codeSet: $codeSet)';
}


}

/// @nodoc
abstract mixin class $RemoteImport_ImportedCopyWith<$Res> implements $RemoteImportCopyWith<$Res> {
  factory $RemoteImport_ImportedCopyWith(RemoteImport_Imported value, $Res Function(RemoteImport_Imported) _then) = _$RemoteImport_ImportedCopyWithImpl;
@useResult
$Res call({
 RemoteCodeSet codeSet
});




}
/// @nodoc
class _$RemoteImport_ImportedCopyWithImpl<$Res>
    implements $RemoteImport_ImportedCopyWith<$Res> {
  _$RemoteImport_ImportedCopyWithImpl(this._self, this._then);

  final RemoteImport_Imported _self;
  final $Res Function(RemoteImport_Imported) _then;

/// Create a copy of RemoteImport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? codeSet = null,}) {
  return _then(RemoteImport_Imported(
codeSet: null == codeSet ? _self.codeSet : codeSet // ignore: cast_nullable_to_non_nullable
as RemoteCodeSet,
  ));
}


}

/// @nodoc


class RemoteImport_AlreadyPresent extends RemoteImport {
  const RemoteImport_AlreadyPresent({required this.codeSet}): super._();
  

 final  RemoteCodeSet codeSet;

/// Create a copy of RemoteImport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteImport_AlreadyPresentCopyWith<RemoteImport_AlreadyPresent> get copyWith => _$RemoteImport_AlreadyPresentCopyWithImpl<RemoteImport_AlreadyPresent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteImport_AlreadyPresent&&(identical(other.codeSet, codeSet) || other.codeSet == codeSet));
}


@override
int get hashCode {
    return Object.hash(runtimeType,codeSet);
}

@override
String toString() {
    return 'RemoteImport.alreadyPresent(codeSet: $codeSet)';
}


}

/// @nodoc
abstract mixin class $RemoteImport_AlreadyPresentCopyWith<$Res> implements $RemoteImportCopyWith<$Res> {
  factory $RemoteImport_AlreadyPresentCopyWith(RemoteImport_AlreadyPresent value, $Res Function(RemoteImport_AlreadyPresent) _then) = _$RemoteImport_AlreadyPresentCopyWithImpl;
@useResult
$Res call({
 RemoteCodeSet codeSet
});




}
/// @nodoc
class _$RemoteImport_AlreadyPresentCopyWithImpl<$Res>
    implements $RemoteImport_AlreadyPresentCopyWith<$Res> {
  _$RemoteImport_AlreadyPresentCopyWithImpl(this._self, this._then);

  final RemoteImport_AlreadyPresent _self;
  final $Res Function(RemoteImport_AlreadyPresent) _then;

/// Create a copy of RemoteImport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? codeSet = null,}) {
  return _then(RemoteImport_AlreadyPresent(
codeSet: null == codeSet ? _self.codeSet : codeSet // ignore: cast_nullable_to_non_nullable
as RemoteCodeSet,
  ));
}


}

/// @nodoc


class RemoteImport_TooLarge extends RemoteImport {
  const RemoteImport_TooLarge(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteImport_TooLarge);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteImport.tooLarge()';
}


}




/// @nodoc


class RemoteImport_NotReadable extends RemoteImport {
  const RemoteImport_NotReadable(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteImport_NotReadable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RemoteImport.notReadable()';
}


}




/// @nodoc


class RemoteImport_NewerVersion extends RemoteImport {
  const RemoteImport_NewerVersion({required this.version}): super._();
  

 final  BigInt version;

/// Create a copy of RemoteImport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteImport_NewerVersionCopyWith<RemoteImport_NewerVersion> get copyWith => _$RemoteImport_NewerVersionCopyWithImpl<RemoteImport_NewerVersion>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteImport_NewerVersion&&(identical(other.version, version) || other.version == version));
}


@override
int get hashCode {
    return Object.hash(runtimeType,version);
}

@override
String toString() {
    return 'RemoteImport.newerVersion(version: $version)';
}


}

/// @nodoc
abstract mixin class $RemoteImport_NewerVersionCopyWith<$Res> implements $RemoteImportCopyWith<$Res> {
  factory $RemoteImport_NewerVersionCopyWith(RemoteImport_NewerVersion value, $Res Function(RemoteImport_NewerVersion) _then) = _$RemoteImport_NewerVersionCopyWithImpl;
@useResult
$Res call({
 BigInt version
});




}
/// @nodoc
class _$RemoteImport_NewerVersionCopyWithImpl<$Res>
    implements $RemoteImport_NewerVersionCopyWith<$Res> {
  _$RemoteImport_NewerVersionCopyWithImpl(this._self, this._then);

  final RemoteImport_NewerVersion _self;
  final $Res Function(RemoteImport_NewerVersion) _then;

/// Create a copy of RemoteImport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? version = null,}) {
  return _then(RemoteImport_NewerVersion(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}


}

/// @nodoc


class RemoteImport_Invalid extends RemoteImport {
  const RemoteImport_Invalid({this.code, required this.field}): super._();
  

 final  int? code;
 final  String field;

/// Create a copy of RemoteImport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemoteImport_InvalidCopyWith<RemoteImport_Invalid> get copyWith => _$RemoteImport_InvalidCopyWithImpl<RemoteImport_Invalid>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RemoteImport_Invalid&&(identical(other.code, code) || other.code == code)&&(identical(other.field, field) || other.field == field));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,field);
}

@override
String toString() {
    return 'RemoteImport.invalid(code: $code, field: $field)';
}


}

/// @nodoc
abstract mixin class $RemoteImport_InvalidCopyWith<$Res> implements $RemoteImportCopyWith<$Res> {
  factory $RemoteImport_InvalidCopyWith(RemoteImport_Invalid value, $Res Function(RemoteImport_Invalid) _then) = _$RemoteImport_InvalidCopyWithImpl;
@useResult
$Res call({
 int? code, String field
});




}
/// @nodoc
class _$RemoteImport_InvalidCopyWithImpl<$Res>
    implements $RemoteImport_InvalidCopyWith<$Res> {
  _$RemoteImport_InvalidCopyWithImpl(this._self, this._then);

  final RemoteImport_Invalid _self;
  final $Res Function(RemoteImport_Invalid) _then;

/// Create a copy of RemoteImport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = freezed,Object? field = null,}) {
  return _then(RemoteImport_Invalid(
code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as int?,field: null == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
