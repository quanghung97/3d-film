// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reset_pin_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ResetPinRequest {

/// New 6-digit numeric journal PIN under `pin`.
 String get pin;/// Re-entered new PIN under `confirmPin`; must match [pin] or the
/// backend rejects the request with `VAL-001`.
 String get confirmPin;/// One-use proof from `/journal/pin/reauth`; never a session access token.
 String get resetToken;
/// Create a copy of ResetPinRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResetPinRequestCopyWith<ResetPinRequest> get copyWith => _$ResetPinRequestCopyWithImpl<ResetPinRequest>(this as ResetPinRequest, _$identity);

  /// Serializes this ResetPinRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ResetPinRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResetPinRequest&&(identical(other.pin, _this.pin) || other.pin == _this.pin)&&(identical(other.confirmPin, _this.confirmPin) || other.confirmPin == _this.confirmPin)&&(identical(other.resetToken, _this.resetToken) || other.resetToken == _this.resetToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ResetPinRequest;
  return Object.hash(runtimeType,_this.pin,_this.confirmPin,_this.resetToken);
}

@override
String toString() {
  final _this = this as ResetPinRequest;
  return 'ResetPinRequest(pin: ${_this.pin}, confirmPin: ${_this.confirmPin}, resetToken: ${_this.resetToken})';
}


}

/// @nodoc
abstract mixin class $ResetPinRequestCopyWith<$Res>  {
  factory $ResetPinRequestCopyWith(ResetPinRequest value, $Res Function(ResetPinRequest) _then) = _$ResetPinRequestCopyWithImpl;
@useResult
$Res call({
 String pin, String confirmPin, String resetToken
});




}
/// @nodoc
class _$ResetPinRequestCopyWithImpl<$Res>
    implements $ResetPinRequestCopyWith<$Res> {
  _$ResetPinRequestCopyWithImpl(this._self, this._then);

  final ResetPinRequest _self;
  final $Res Function(ResetPinRequest) _then;

/// Create a copy of ResetPinRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pin = null,Object? confirmPin = null,Object? resetToken = null,}) {
  return _then(ResetPinRequest(
pin: null == pin ? _self.pin : pin // ignore: cast_nullable_to_non_nullable
as String,confirmPin: null == confirmPin ? _self.confirmPin : confirmPin // ignore: cast_nullable_to_non_nullable
as String,resetToken: null == resetToken ? _self.resetToken : resetToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ResetPinRequest].
extension ResetPinRequestPatterns on ResetPinRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ResetPinRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ResetPinRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ResetPinRequest value)  $default,){
final _that = this;
switch (_that) {
case _ResetPinRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ResetPinRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ResetPinRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String pin,  String confirmPin,  String resetToken)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ResetPinRequest() when $default != null:
return $default(_that.pin,_that.confirmPin,_that.resetToken);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String pin,  String confirmPin,  String resetToken)  $default,) {final _that = this;
switch (_that) {
case _ResetPinRequest():
return $default(_that.pin,_that.confirmPin,_that.resetToken);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String pin,  String confirmPin,  String resetToken)?  $default,) {final _that = this;
switch (_that) {
case _ResetPinRequest() when $default != null:
return $default(_that.pin,_that.confirmPin,_that.resetToken);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ResetPinRequest implements ResetPinRequest {
  const _ResetPinRequest({required this.pin, required this.confirmPin, required this.resetToken});
  factory _ResetPinRequest.fromJson(Map<String, dynamic> json) => _$ResetPinRequestFromJson(json);

/// New 6-digit numeric journal PIN under `pin`.
@override final  String pin;
/// Re-entered new PIN under `confirmPin`; must match [pin] or the
/// backend rejects the request with `VAL-001`.
@override final  String confirmPin;
/// One-use proof from `/journal/pin/reauth`; never a session access token.
@override final  String resetToken;

/// Create a copy of ResetPinRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ResetPinRequestCopyWith<_ResetPinRequest> get copyWith => __$ResetPinRequestCopyWithImpl<_ResetPinRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ResetPinRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ResetPinRequest&&(identical(other.pin, pin) || other.pin == pin)&&(identical(other.confirmPin, confirmPin) || other.confirmPin == confirmPin)&&(identical(other.resetToken, resetToken) || other.resetToken == resetToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,pin,confirmPin,resetToken);
}

@override
String toString() {
    return 'ResetPinRequest(pin: $pin, confirmPin: $confirmPin, resetToken: $resetToken)';
}


}

/// @nodoc
abstract mixin class _$ResetPinRequestCopyWith<$Res> implements $ResetPinRequestCopyWith<$Res> {
  factory _$ResetPinRequestCopyWith(_ResetPinRequest value, $Res Function(_ResetPinRequest) _then) = __$ResetPinRequestCopyWithImpl;
@override @useResult
$Res call({
 String pin, String confirmPin, String resetToken
});




}
/// @nodoc
class __$ResetPinRequestCopyWithImpl<$Res>
    implements _$ResetPinRequestCopyWith<$Res> {
  __$ResetPinRequestCopyWithImpl(this._self, this._then);

  final _ResetPinRequest _self;
  final $Res Function(_ResetPinRequest) _then;

/// Create a copy of ResetPinRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pin = null,Object? confirmPin = null,Object? resetToken = null,}) {
  return _then(_ResetPinRequest(
pin: null == pin ? _self.pin : pin // ignore: cast_nullable_to_non_nullable
as String,confirmPin: null == confirmPin ? _self.confirmPin : confirmPin // ignore: cast_nullable_to_non_nullable
as String,resetToken: null == resetToken ? _self.resetToken : resetToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
