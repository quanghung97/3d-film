// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal_pin_status_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JournalPinStatusResponse {

/// Whether the authenticated account has a journal PIN configured.
 bool get set;/// Whether the authenticated account's journal unlock window is active.
 bool get unlocked;/// Opaque active journal lease ID, or null while locked. Optional for older servers.
 String? get leaseId;/// Lease expiry in ISO-8601 form, or null while locked. Optional for older servers.
 DateTime? get unlockedUntil;/// Lockout deadline under `lockedUntil`, or `null` when not locked out.
 DateTime? get lockedUntil;
/// Create a copy of JournalPinStatusResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalPinStatusResponseCopyWith<JournalPinStatusResponse> get copyWith => _$JournalPinStatusResponseCopyWithImpl<JournalPinStatusResponse>(this as JournalPinStatusResponse, _$identity);

  /// Serializes this JournalPinStatusResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as JournalPinStatusResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalPinStatusResponse&&(identical(other.set, _this.set) || other.set == _this.set)&&(identical(other.unlocked, _this.unlocked) || other.unlocked == _this.unlocked)&&(identical(other.leaseId, _this.leaseId) || other.leaseId == _this.leaseId)&&(identical(other.unlockedUntil, _this.unlockedUntil) || other.unlockedUntil == _this.unlockedUntil)&&(identical(other.lockedUntil, _this.lockedUntil) || other.lockedUntil == _this.lockedUntil));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalPinStatusResponse;
  return Object.hash(runtimeType,_this.set,_this.unlocked,_this.leaseId,_this.unlockedUntil,_this.lockedUntil);
}

@override
String toString() {
  final _this = this as JournalPinStatusResponse;
  return 'JournalPinStatusResponse(set: ${_this.set}, unlocked: ${_this.unlocked}, leaseId: ${_this.leaseId}, unlockedUntil: ${_this.unlockedUntil}, lockedUntil: ${_this.lockedUntil})';
}


}

/// @nodoc
abstract mixin class $JournalPinStatusResponseCopyWith<$Res>  {
  factory $JournalPinStatusResponseCopyWith(JournalPinStatusResponse value, $Res Function(JournalPinStatusResponse) _then) = _$JournalPinStatusResponseCopyWithImpl;
@useResult
$Res call({
 bool set, bool unlocked, String? leaseId, DateTime? unlockedUntil, DateTime? lockedUntil
});




}
/// @nodoc
class _$JournalPinStatusResponseCopyWithImpl<$Res>
    implements $JournalPinStatusResponseCopyWith<$Res> {
  _$JournalPinStatusResponseCopyWithImpl(this._self, this._then);

  final JournalPinStatusResponse _self;
  final $Res Function(JournalPinStatusResponse) _then;

/// Create a copy of JournalPinStatusResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? set = null,Object? unlocked = null,Object? leaseId = freezed,Object? unlockedUntil = freezed,Object? lockedUntil = freezed,}) {
  return _then(JournalPinStatusResponse(
set: null == set ? _self.set : set // ignore: cast_nullable_to_non_nullable
as bool,unlocked: null == unlocked ? _self.unlocked : unlocked // ignore: cast_nullable_to_non_nullable
as bool,leaseId: freezed == leaseId ? _self.leaseId : leaseId // ignore: cast_nullable_to_non_nullable
as String?,unlockedUntil: freezed == unlockedUntil ? _self.unlockedUntil : unlockedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,lockedUntil: freezed == lockedUntil ? _self.lockedUntil : lockedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalPinStatusResponse].
extension JournalPinStatusResponsePatterns on JournalPinStatusResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalPinStatusResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalPinStatusResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalPinStatusResponse value)  $default,){
final _that = this;
switch (_that) {
case _JournalPinStatusResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalPinStatusResponse value)?  $default,){
final _that = this;
switch (_that) {
case _JournalPinStatusResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool set,  bool unlocked,  String? leaseId,  DateTime? unlockedUntil,  DateTime? lockedUntil)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalPinStatusResponse() when $default != null:
return $default(_that.set,_that.unlocked,_that.leaseId,_that.unlockedUntil,_that.lockedUntil);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool set,  bool unlocked,  String? leaseId,  DateTime? unlockedUntil,  DateTime? lockedUntil)  $default,) {final _that = this;
switch (_that) {
case _JournalPinStatusResponse():
return $default(_that.set,_that.unlocked,_that.leaseId,_that.unlockedUntil,_that.lockedUntil);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool set,  bool unlocked,  String? leaseId,  DateTime? unlockedUntil,  DateTime? lockedUntil)?  $default,) {final _that = this;
switch (_that) {
case _JournalPinStatusResponse() when $default != null:
return $default(_that.set,_that.unlocked,_that.leaseId,_that.unlockedUntil,_that.lockedUntil);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JournalPinStatusResponse implements JournalPinStatusResponse {
  const _JournalPinStatusResponse({required this.set, required this.unlocked, this.leaseId, this.unlockedUntil, this.lockedUntil});
  factory _JournalPinStatusResponse.fromJson(Map<String, dynamic> json) => _$JournalPinStatusResponseFromJson(json);

/// Whether the authenticated account has a journal PIN configured.
@override final  bool set;
/// Whether the authenticated account's journal unlock window is active.
@override final  bool unlocked;
/// Opaque active journal lease ID, or null while locked. Optional for older servers.
@override final  String? leaseId;
/// Lease expiry in ISO-8601 form, or null while locked. Optional for older servers.
@override final  DateTime? unlockedUntil;
/// Lockout deadline under `lockedUntil`, or `null` when not locked out.
@override final  DateTime? lockedUntil;

/// Create a copy of JournalPinStatusResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalPinStatusResponseCopyWith<_JournalPinStatusResponse> get copyWith => __$JournalPinStatusResponseCopyWithImpl<_JournalPinStatusResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JournalPinStatusResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalPinStatusResponse&&(identical(other.set, set) || other.set == set)&&(identical(other.unlocked, unlocked) || other.unlocked == unlocked)&&(identical(other.leaseId, leaseId) || other.leaseId == leaseId)&&(identical(other.unlockedUntil, unlockedUntil) || other.unlockedUntil == unlockedUntil)&&(identical(other.lockedUntil, lockedUntil) || other.lockedUntil == lockedUntil));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,set,unlocked,leaseId,unlockedUntil,lockedUntil);
}

@override
String toString() {
    return 'JournalPinStatusResponse(set: $set, unlocked: $unlocked, leaseId: $leaseId, unlockedUntil: $unlockedUntil, lockedUntil: $lockedUntil)';
}


}

/// @nodoc
abstract mixin class _$JournalPinStatusResponseCopyWith<$Res> implements $JournalPinStatusResponseCopyWith<$Res> {
  factory _$JournalPinStatusResponseCopyWith(_JournalPinStatusResponse value, $Res Function(_JournalPinStatusResponse) _then) = __$JournalPinStatusResponseCopyWithImpl;
@override @useResult
$Res call({
 bool set, bool unlocked, String? leaseId, DateTime? unlockedUntil, DateTime? lockedUntil
});




}
/// @nodoc
class __$JournalPinStatusResponseCopyWithImpl<$Res>
    implements _$JournalPinStatusResponseCopyWith<$Res> {
  __$JournalPinStatusResponseCopyWithImpl(this._self, this._then);

  final _JournalPinStatusResponse _self;
  final $Res Function(_JournalPinStatusResponse) _then;

/// Create a copy of JournalPinStatusResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? set = null,Object? unlocked = null,Object? leaseId = freezed,Object? unlockedUntil = freezed,Object? lockedUntil = freezed,}) {
  return _then(_JournalPinStatusResponse(
set: null == set ? _self.set : set // ignore: cast_nullable_to_non_nullable
as bool,unlocked: null == unlocked ? _self.unlocked : unlocked // ignore: cast_nullable_to_non_nullable
as bool,leaseId: freezed == leaseId ? _self.leaseId : leaseId // ignore: cast_nullable_to_non_nullable
as String?,unlockedUntil: freezed == unlockedUntil ? _self.unlockedUntil : unlockedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,lockedUntil: freezed == lockedUntil ? _self.lockedUntil : lockedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
