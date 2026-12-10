// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'infrared_setup_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InfraredSetupState {

 CodeSet? get codeSet; bool get alreadyPresent; bool get busy; CodeSetImport? get rejected; DeviceFailure? get failure; RemoteKey? get tested; TestAnswer? get answer; bool get choosingKind; List<CodeCandidate> get candidates; int get candidate; bool get noMatch;
/// Create a copy of InfraredSetupState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InfraredSetupStateCopyWith<InfraredSetupState> get copyWith => _$InfraredSetupStateCopyWithImpl<InfraredSetupState>(this as InfraredSetupState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as InfraredSetupState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InfraredSetupState&&(identical(other.codeSet, _this.codeSet) || other.codeSet == _this.codeSet)&&(identical(other.alreadyPresent, _this.alreadyPresent) || other.alreadyPresent == _this.alreadyPresent)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.rejected, _this.rejected) || other.rejected == _this.rejected)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.tested, _this.tested) || other.tested == _this.tested)&&(identical(other.answer, _this.answer) || other.answer == _this.answer)&&(identical(other.choosingKind, _this.choosingKind) || other.choosingKind == _this.choosingKind)&&const DeepCollectionEquality().equals(other.candidates, _this.candidates)&&(identical(other.candidate, _this.candidate) || other.candidate == _this.candidate)&&(identical(other.noMatch, _this.noMatch) || other.noMatch == _this.noMatch));
}


@override
int get hashCode {
  final _this = this as InfraredSetupState;
  return Object.hash(runtimeType,_this.codeSet,_this.alreadyPresent,_this.busy,_this.rejected,_this.failure,_this.tested,_this.answer,_this.choosingKind,const DeepCollectionEquality().hash(_this.candidates),_this.candidate,_this.noMatch);
}

@override
String toString() {
  final _this = this as InfraredSetupState;
  return 'InfraredSetupState(codeSet: ${_this.codeSet}, alreadyPresent: ${_this.alreadyPresent}, busy: ${_this.busy}, rejected: ${_this.rejected}, failure: ${_this.failure}, tested: ${_this.tested}, answer: ${_this.answer}, choosingKind: ${_this.choosingKind}, candidates: ${_this.candidates}, candidate: ${_this.candidate}, noMatch: ${_this.noMatch})';
}


}

/// @nodoc
abstract mixin class $InfraredSetupStateCopyWith<$Res>  {
  factory $InfraredSetupStateCopyWith(InfraredSetupState value, $Res Function(InfraredSetupState) _then) = _$InfraredSetupStateCopyWithImpl;
@useResult
$Res call({
 CodeSet? codeSet, bool alreadyPresent, bool busy, CodeSetImport? rejected, DeviceFailure? failure, RemoteKey? tested, TestAnswer? answer, bool choosingKind, List<CodeCandidate> candidates, int candidate, bool noMatch
});




}
/// @nodoc
class _$InfraredSetupStateCopyWithImpl<$Res>
    implements $InfraredSetupStateCopyWith<$Res> {
  _$InfraredSetupStateCopyWithImpl(this._self, this._then);

  final InfraredSetupState _self;
  final $Res Function(InfraredSetupState) _then;

/// Create a copy of InfraredSetupState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? codeSet = freezed,Object? alreadyPresent = null,Object? busy = null,Object? rejected = freezed,Object? failure = freezed,Object? tested = freezed,Object? answer = freezed,Object? choosingKind = null,Object? candidates = null,Object? candidate = null,Object? noMatch = null,}) {
  return _then(InfraredSetupState(
codeSet: freezed == codeSet ? _self.codeSet : codeSet // ignore: cast_nullable_to_non_nullable
as CodeSet?,alreadyPresent: null == alreadyPresent ? _self.alreadyPresent : alreadyPresent // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,rejected: freezed == rejected ? _self.rejected : rejected // ignore: cast_nullable_to_non_nullable
as CodeSetImport?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as DeviceFailure?,tested: freezed == tested ? _self.tested : tested // ignore: cast_nullable_to_non_nullable
as RemoteKey?,answer: freezed == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as TestAnswer?,choosingKind: null == choosingKind ? _self.choosingKind : choosingKind // ignore: cast_nullable_to_non_nullable
as bool,candidates: null == candidates ? _self.candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<CodeCandidate>,candidate: null == candidate ? _self.candidate : candidate // ignore: cast_nullable_to_non_nullable
as int,noMatch: null == noMatch ? _self.noMatch : noMatch // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [InfraredSetupState].
extension InfraredSetupStatePatterns on InfraredSetupState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InfraredSetupState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InfraredSetupState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InfraredSetupState value)  $default,){
final _that = this;
switch (_that) {
case _InfraredSetupState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InfraredSetupState value)?  $default,){
final _that = this;
switch (_that) {
case _InfraredSetupState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CodeSet? codeSet,  bool alreadyPresent,  bool busy,  CodeSetImport? rejected,  DeviceFailure? failure,  RemoteKey? tested,  TestAnswer? answer,  bool choosingKind,  List<CodeCandidate> candidates,  int candidate,  bool noMatch)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InfraredSetupState() when $default != null:
return $default(_that.codeSet,_that.alreadyPresent,_that.busy,_that.rejected,_that.failure,_that.tested,_that.answer,_that.choosingKind,_that.candidates,_that.candidate,_that.noMatch);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CodeSet? codeSet,  bool alreadyPresent,  bool busy,  CodeSetImport? rejected,  DeviceFailure? failure,  RemoteKey? tested,  TestAnswer? answer,  bool choosingKind,  List<CodeCandidate> candidates,  int candidate,  bool noMatch)  $default,) {final _that = this;
switch (_that) {
case _InfraredSetupState():
return $default(_that.codeSet,_that.alreadyPresent,_that.busy,_that.rejected,_that.failure,_that.tested,_that.answer,_that.choosingKind,_that.candidates,_that.candidate,_that.noMatch);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CodeSet? codeSet,  bool alreadyPresent,  bool busy,  CodeSetImport? rejected,  DeviceFailure? failure,  RemoteKey? tested,  TestAnswer? answer,  bool choosingKind,  List<CodeCandidate> candidates,  int candidate,  bool noMatch)?  $default,) {final _that = this;
switch (_that) {
case _InfraredSetupState() when $default != null:
return $default(_that.codeSet,_that.alreadyPresent,_that.busy,_that.rejected,_that.failure,_that.tested,_that.answer,_that.choosingKind,_that.candidates,_that.candidate,_that.noMatch);case _:
  return null;

}
}

}

/// @nodoc


class _InfraredSetupState implements InfraredSetupState {
  const _InfraredSetupState({this.codeSet, this.alreadyPresent = false, this.busy = false, this.rejected, this.failure, this.tested, this.answer, this.choosingKind = false,  List<CodeCandidate> candidates = const <CodeCandidate>[], this.candidate = 0, this.noMatch = false}): _candidates = candidates;
  

@override final  CodeSet? codeSet;
@override@JsonKey() final  bool alreadyPresent;
@override@JsonKey() final  bool busy;
@override final  CodeSetImport? rejected;
@override final  DeviceFailure? failure;
@override final  RemoteKey? tested;
@override final  TestAnswer? answer;
@override@JsonKey() final  bool choosingKind;
 final  List<CodeCandidate> _candidates;
@override@JsonKey() List<CodeCandidate> get candidates {
  if (_candidates is EqualUnmodifiableListView) return _candidates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_candidates);
}

@override@JsonKey() final  int candidate;
@override@JsonKey() final  bool noMatch;

/// Create a copy of InfraredSetupState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InfraredSetupStateCopyWith<_InfraredSetupState> get copyWith => __$InfraredSetupStateCopyWithImpl<_InfraredSetupState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InfraredSetupState&&(identical(other.codeSet, codeSet) || other.codeSet == codeSet)&&(identical(other.alreadyPresent, alreadyPresent) || other.alreadyPresent == alreadyPresent)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.rejected, rejected) || other.rejected == rejected)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.tested, tested) || other.tested == tested)&&(identical(other.answer, answer) || other.answer == answer)&&(identical(other.choosingKind, choosingKind) || other.choosingKind == choosingKind)&&const DeepCollectionEquality().equals(other.candidates, _candidates)&&(identical(other.candidate, candidate) || other.candidate == candidate)&&(identical(other.noMatch, noMatch) || other.noMatch == noMatch));
}


@override
int get hashCode {
    return Object.hash(runtimeType,codeSet,alreadyPresent,busy,rejected,failure,tested,answer,choosingKind,const DeepCollectionEquality().hash(_candidates),candidate,noMatch);
}

@override
String toString() {
    return 'InfraredSetupState(codeSet: $codeSet, alreadyPresent: $alreadyPresent, busy: $busy, rejected: $rejected, failure: $failure, tested: $tested, answer: $answer, choosingKind: $choosingKind, candidates: $candidates, candidate: $candidate, noMatch: $noMatch)';
}


}

/// @nodoc
abstract mixin class _$InfraredSetupStateCopyWith<$Res> implements $InfraredSetupStateCopyWith<$Res> {
  factory _$InfraredSetupStateCopyWith(_InfraredSetupState value, $Res Function(_InfraredSetupState) _then) = __$InfraredSetupStateCopyWithImpl;
@override @useResult
$Res call({
 CodeSet? codeSet, bool alreadyPresent, bool busy, CodeSetImport? rejected, DeviceFailure? failure, RemoteKey? tested, TestAnswer? answer, bool choosingKind, List<CodeCandidate> candidates, int candidate, bool noMatch
});




}
/// @nodoc
class __$InfraredSetupStateCopyWithImpl<$Res>
    implements _$InfraredSetupStateCopyWith<$Res> {
  __$InfraredSetupStateCopyWithImpl(this._self, this._then);

  final _InfraredSetupState _self;
  final $Res Function(_InfraredSetupState) _then;

/// Create a copy of InfraredSetupState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? codeSet = freezed,Object? alreadyPresent = null,Object? busy = null,Object? rejected = freezed,Object? failure = freezed,Object? tested = freezed,Object? answer = freezed,Object? choosingKind = null,Object? candidates = null,Object? candidate = null,Object? noMatch = null,}) {
  return _then(_InfraredSetupState(
codeSet: freezed == codeSet ? _self.codeSet : codeSet // ignore: cast_nullable_to_non_nullable
as CodeSet?,alreadyPresent: null == alreadyPresent ? _self.alreadyPresent : alreadyPresent // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,rejected: freezed == rejected ? _self.rejected : rejected // ignore: cast_nullable_to_non_nullable
as CodeSetImport?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as DeviceFailure?,tested: freezed == tested ? _self.tested : tested // ignore: cast_nullable_to_non_nullable
as RemoteKey?,answer: freezed == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as TestAnswer?,choosingKind: null == choosingKind ? _self.choosingKind : choosingKind // ignore: cast_nullable_to_non_nullable
as bool,candidates: null == candidates ? _self._candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<CodeCandidate>,candidate: null == candidate ? _self.candidate : candidate // ignore: cast_nullable_to_non_nullable
as int,noMatch: null == noMatch ? _self.noMatch : noMatch // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
