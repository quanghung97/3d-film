// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'unlock_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UnlockRequest {

/// 6-digit numeric journal PIN under `pin`.
 String get pin;
/// Create a copy of UnlockRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnlockRequestCopyWith<UnlockRequest> get copyWith => _$UnlockRequestCopyWithImpl<UnlockRequest>(this as UnlockRequest, _$identity);

  /// Serializes this UnlockRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UnlockRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnlockRequest&&(identical(other.pin, _this.pin) || other.pin == _this.pin));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UnlockRequest;
  return Object.hash(runtimeType,_this.pin);
}

@override
String toString() {
  final _this = this as UnlockRequest;
  return 'UnlockRequest(pin: ${_this.pin})';
}


}

/// @nodoc
abstract mixin class $UnlockRequestCopyWith<$Res>  {
  factory $UnlockRequestCopyWith(UnlockRequest value, $Res Function(UnlockRequest) _then) = _$UnlockRequestCopyWithImpl;
@useResult
$Res call({
 String pin
});




}
/// @nodoc
class _$UnlockRequestCopyWithImpl<$Res>
    implements $UnlockRequestCopyWith<$Res> {
  _$UnlockRequestCopyWithImpl(this._self, this._then);

  final UnlockRequest _self;
  final $Res Function(UnlockRequest) _then;

/// Create a copy of UnlockRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pin = null,}) {
  return _then(UnlockRequest(
pin: null == pin ? _self.pin : pin // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [UnlockRequest].
extension UnlockRequestPatterns on UnlockRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UnlockRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UnlockRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UnlockRequest value)  $default,){
final _that = this;
switch (_that) {
case _UnlockRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UnlockRequest value)?  $default,){
final _that = this;
switch (_that) {
case _UnlockRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String pin)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UnlockRequest() when $default != null:
return $default(_that.pin);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String pin)  $default,) {final _that = this;
switch (_that) {
case _UnlockRequest():
return $default(_that.pin);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String pin)?  $default,) {final _that = this;
switch (_that) {
case _UnlockRequest() when $default != null:
return $default(_that.pin);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UnlockRequest implements UnlockRequest {
  const _UnlockRequest({required this.pin});
  factory _UnlockRequest.fromJson(Map<String, dynamic> json) => _$UnlockRequestFromJson(json);

/// 6-digit numeric journal PIN under `pin`.
@override final  String pin;

/// Create a copy of UnlockRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UnlockRequestCopyWith<_UnlockRequest> get copyWith => __$UnlockRequestCopyWithImpl<_UnlockRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UnlockRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UnlockRequest&&(identical(other.pin, pin) || other.pin == pin));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,pin);
}

@override
String toString() {
    return 'UnlockRequest(pin: $pin)';
}


}

/// @nodoc
abstract mixin class _$UnlockRequestCopyWith<$Res> implements $UnlockRequestCopyWith<$Res> {
  factory _$UnlockRequestCopyWith(_UnlockRequest value, $Res Function(_UnlockRequest) _then) = __$UnlockRequestCopyWithImpl;
@override @useResult
$Res call({
 String pin
});




}
/// @nodoc
class __$UnlockRequestCopyWithImpl<$Res>
    implements _$UnlockRequestCopyWith<$Res> {
  __$UnlockRequestCopyWithImpl(this._self, this._then);

  final _UnlockRequest _self;
  final $Res Function(_UnlockRequest) _then;

/// Create a copy of UnlockRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pin = null,}) {
  return _then(_UnlockRequest(
pin: null == pin ? _self.pin : pin // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
