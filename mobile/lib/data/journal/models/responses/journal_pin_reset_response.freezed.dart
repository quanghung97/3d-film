// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal_pin_reset_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JournalPinResetResponse {

/// Always `true` on a 200 response under `reset`; a locked journal
/// never reaches this shape (the envelope's `success` is false instead).
 bool get reset;/// Opaque UUID for the newly granted journal lease; optional for older servers.
 String? get leaseId;
/// Create a copy of JournalPinResetResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalPinResetResponseCopyWith<JournalPinResetResponse> get copyWith => _$JournalPinResetResponseCopyWithImpl<JournalPinResetResponse>(this as JournalPinResetResponse, _$identity);

  /// Serializes this JournalPinResetResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as JournalPinResetResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalPinResetResponse&&(identical(other.reset, _this.reset) || other.reset == _this.reset)&&(identical(other.leaseId, _this.leaseId) || other.leaseId == _this.leaseId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalPinResetResponse;
  return Object.hash(runtimeType,_this.reset,_this.leaseId);
}

@override
String toString() {
  final _this = this as JournalPinResetResponse;
  return 'JournalPinResetResponse(reset: ${_this.reset}, leaseId: ${_this.leaseId})';
}


}

/// @nodoc
abstract mixin class $JournalPinResetResponseCopyWith<$Res>  {
  factory $JournalPinResetResponseCopyWith(JournalPinResetResponse value, $Res Function(JournalPinResetResponse) _then) = _$JournalPinResetResponseCopyWithImpl;
@useResult
$Res call({
 bool reset, String? leaseId
});




}
/// @nodoc
class _$JournalPinResetResponseCopyWithImpl<$Res>
    implements $JournalPinResetResponseCopyWith<$Res> {
  _$JournalPinResetResponseCopyWithImpl(this._self, this._then);

  final JournalPinResetResponse _self;
  final $Res Function(JournalPinResetResponse) _then;

/// Create a copy of JournalPinResetResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reset = null,Object? leaseId = freezed,}) {
  return _then(JournalPinResetResponse(
reset: null == reset ? _self.reset : reset // ignore: cast_nullable_to_non_nullable
as bool,leaseId: freezed == leaseId ? _self.leaseId : leaseId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalPinResetResponse].
extension JournalPinResetResponsePatterns on JournalPinResetResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalPinResetResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalPinResetResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalPinResetResponse value)  $default,){
final _that = this;
switch (_that) {
case _JournalPinResetResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalPinResetResponse value)?  $default,){
final _that = this;
switch (_that) {
case _JournalPinResetResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool reset,  String? leaseId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalPinResetResponse() when $default != null:
return $default(_that.reset,_that.leaseId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool reset,  String? leaseId)  $default,) {final _that = this;
switch (_that) {
case _JournalPinResetResponse():
return $default(_that.reset,_that.leaseId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool reset,  String? leaseId)?  $default,) {final _that = this;
switch (_that) {
case _JournalPinResetResponse() when $default != null:
return $default(_that.reset,_that.leaseId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JournalPinResetResponse implements JournalPinResetResponse {
  const _JournalPinResetResponse({required this.reset, this.leaseId});
  factory _JournalPinResetResponse.fromJson(Map<String, dynamic> json) => _$JournalPinResetResponseFromJson(json);

/// Always `true` on a 200 response under `reset`; a locked journal
/// never reaches this shape (the envelope's `success` is false instead).
@override final  bool reset;
/// Opaque UUID for the newly granted journal lease; optional for older servers.
@override final  String? leaseId;

/// Create a copy of JournalPinResetResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalPinResetResponseCopyWith<_JournalPinResetResponse> get copyWith => __$JournalPinResetResponseCopyWithImpl<_JournalPinResetResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JournalPinResetResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalPinResetResponse&&(identical(other.reset, reset) || other.reset == reset)&&(identical(other.leaseId, leaseId) || other.leaseId == leaseId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,reset,leaseId);
}

@override
String toString() {
    return 'JournalPinResetResponse(reset: $reset, leaseId: $leaseId)';
}


}

/// @nodoc
abstract mixin class _$JournalPinResetResponseCopyWith<$Res> implements $JournalPinResetResponseCopyWith<$Res> {
  factory _$JournalPinResetResponseCopyWith(_JournalPinResetResponse value, $Res Function(_JournalPinResetResponse) _then) = __$JournalPinResetResponseCopyWithImpl;
@override @useResult
$Res call({
 bool reset, String? leaseId
});




}
/// @nodoc
class __$JournalPinResetResponseCopyWithImpl<$Res>
    implements _$JournalPinResetResponseCopyWith<$Res> {
  __$JournalPinResetResponseCopyWithImpl(this._self, this._then);

  final _JournalPinResetResponse _self;
  final $Res Function(_JournalPinResetResponse) _then;

/// Create a copy of JournalPinResetResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reset = null,Object? leaseId = freezed,}) {
  return _then(_JournalPinResetResponse(
reset: null == reset ? _self.reset : reset // ignore: cast_nullable_to_non_nullable
as bool,leaseId: freezed == leaseId ? _self.leaseId : leaseId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
