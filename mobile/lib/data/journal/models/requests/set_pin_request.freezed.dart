// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'set_pin_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SetPinRequest {

/// New 6-digit numeric journal PIN under `pin`.
 String get pin;/// Re-entered PIN under `confirmPin`; must match [pin] or the backend
/// rejects the request with `VAL-001`.
 String get confirmPin;
/// Create a copy of SetPinRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetPinRequestCopyWith<SetPinRequest> get copyWith => _$SetPinRequestCopyWithImpl<SetPinRequest>(this as SetPinRequest, _$identity);

  /// Serializes this SetPinRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SetPinRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SetPinRequest&&(identical(other.pin, _this.pin) || other.pin == _this.pin)&&(identical(other.confirmPin, _this.confirmPin) || other.confirmPin == _this.confirmPin));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SetPinRequest;
  return Object.hash(runtimeType,_this.pin,_this.confirmPin);
}

@override
String toString() {
  final _this = this as SetPinRequest;
  return 'SetPinRequest(pin: ${_this.pin}, confirmPin: ${_this.confirmPin})';
}


}

/// @nodoc
abstract mixin class $SetPinRequestCopyWith<$Res>  {
  factory $SetPinRequestCopyWith(SetPinRequest value, $Res Function(SetPinRequest) _then) = _$SetPinRequestCopyWithImpl;
@useResult
$Res call({
 String pin, String confirmPin
});




}
/// @nodoc
class _$SetPinRequestCopyWithImpl<$Res>
    implements $SetPinRequestCopyWith<$Res> {
  _$SetPinRequestCopyWithImpl(this._self, this._then);

  final SetPinRequest _self;
  final $Res Function(SetPinRequest) _then;

/// Create a copy of SetPinRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pin = null,Object? confirmPin = null,}) {
  return _then(SetPinRequest(
pin: null == pin ? _self.pin : pin // ignore: cast_nullable_to_non_nullable
as String,confirmPin: null == confirmPin ? _self.confirmPin : confirmPin // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SetPinRequest].
extension SetPinRequestPatterns on SetPinRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SetPinRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SetPinRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SetPinRequest value)  $default,){
final _that = this;
switch (_that) {
case _SetPinRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SetPinRequest value)?  $default,){
final _that = this;
switch (_that) {
case _SetPinRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String pin,  String confirmPin)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SetPinRequest() when $default != null:
return $default(_that.pin,_that.confirmPin);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String pin,  String confirmPin)  $default,) {final _that = this;
switch (_that) {
case _SetPinRequest():
return $default(_that.pin,_that.confirmPin);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String pin,  String confirmPin)?  $default,) {final _that = this;
switch (_that) {
case _SetPinRequest() when $default != null:
return $default(_that.pin,_that.confirmPin);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SetPinRequest implements SetPinRequest {
  const _SetPinRequest({required this.pin, required this.confirmPin});
  factory _SetPinRequest.fromJson(Map<String, dynamic> json) => _$SetPinRequestFromJson(json);

/// New 6-digit numeric journal PIN under `pin`.
@override final  String pin;
/// Re-entered PIN under `confirmPin`; must match [pin] or the backend
/// rejects the request with `VAL-001`.
@override final  String confirmPin;

/// Create a copy of SetPinRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SetPinRequestCopyWith<_SetPinRequest> get copyWith => __$SetPinRequestCopyWithImpl<_SetPinRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SetPinRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SetPinRequest&&(identical(other.pin, pin) || other.pin == pin)&&(identical(other.confirmPin, confirmPin) || other.confirmPin == confirmPin));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,pin,confirmPin);
}

@override
String toString() {
    return 'SetPinRequest(pin: $pin, confirmPin: $confirmPin)';
}


}

/// @nodoc
abstract mixin class _$SetPinRequestCopyWith<$Res> implements $SetPinRequestCopyWith<$Res> {
  factory _$SetPinRequestCopyWith(_SetPinRequest value, $Res Function(_SetPinRequest) _then) = __$SetPinRequestCopyWithImpl;
@override @useResult
$Res call({
 String pin, String confirmPin
});




}
/// @nodoc
class __$SetPinRequestCopyWithImpl<$Res>
    implements _$SetPinRequestCopyWith<$Res> {
  __$SetPinRequestCopyWithImpl(this._self, this._then);

  final _SetPinRequest _self;
  final $Res Function(_SetPinRequest) _then;

/// Create a copy of SetPinRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pin = null,Object? confirmPin = null,}) {
  return _then(_SetPinRequest(
pin: null == pin ? _self.pin : pin // ignore: cast_nullable_to_non_nullable
as String,confirmPin: null == confirmPin ? _self.confirmPin : confirmPin // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
