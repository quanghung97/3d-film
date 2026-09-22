// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal_pin_reauth_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JournalPinReauthResponse {

/// One-use proof for PIN reset; expires after five minutes and is never persisted.
 String get resetToken;
/// Create a copy of JournalPinReauthResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalPinReauthResponseCopyWith<JournalPinReauthResponse> get copyWith => _$JournalPinReauthResponseCopyWithImpl<JournalPinReauthResponse>(this as JournalPinReauthResponse, _$identity);

  /// Serializes this JournalPinReauthResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as JournalPinReauthResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalPinReauthResponse&&(identical(other.resetToken, _this.resetToken) || other.resetToken == _this.resetToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalPinReauthResponse;
  return Object.hash(runtimeType,_this.resetToken);
}

@override
String toString() {
  final _this = this as JournalPinReauthResponse;
  return 'JournalPinReauthResponse(resetToken: ${_this.resetToken})';
}


}

/// @nodoc
abstract mixin class $JournalPinReauthResponseCopyWith<$Res>  {
  factory $JournalPinReauthResponseCopyWith(JournalPinReauthResponse value, $Res Function(JournalPinReauthResponse) _then) = _$JournalPinReauthResponseCopyWithImpl;
@useResult
$Res call({
 String resetToken
});




}
/// @nodoc
class _$JournalPinReauthResponseCopyWithImpl<$Res>
    implements $JournalPinReauthResponseCopyWith<$Res> {
  _$JournalPinReauthResponseCopyWithImpl(this._self, this._then);

  final JournalPinReauthResponse _self;
  final $Res Function(JournalPinReauthResponse) _then;

/// Create a copy of JournalPinReauthResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? resetToken = null,}) {
  return _then(JournalPinReauthResponse(
resetToken: null == resetToken ? _self.resetToken : resetToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalPinReauthResponse].
extension JournalPinReauthResponsePatterns on JournalPinReauthResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalPinReauthResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalPinReauthResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalPinReauthResponse value)  $default,){
final _that = this;
switch (_that) {
case _JournalPinReauthResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalPinReauthResponse value)?  $default,){
final _that = this;
switch (_that) {
case _JournalPinReauthResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String resetToken)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalPinReauthResponse() when $default != null:
return $default(_that.resetToken);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String resetToken)  $default,) {final _that = this;
switch (_that) {
case _JournalPinReauthResponse():
return $default(_that.resetToken);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String resetToken)?  $default,) {final _that = this;
switch (_that) {
case _JournalPinReauthResponse() when $default != null:
return $default(_that.resetToken);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JournalPinReauthResponse implements JournalPinReauthResponse {
  const _JournalPinReauthResponse({required this.resetToken});
  factory _JournalPinReauthResponse.fromJson(Map<String, dynamic> json) => _$JournalPinReauthResponseFromJson(json);

/// One-use proof for PIN reset; expires after five minutes and is never persisted.
@override final  String resetToken;

/// Create a copy of JournalPinReauthResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalPinReauthResponseCopyWith<_JournalPinReauthResponse> get copyWith => __$JournalPinReauthResponseCopyWithImpl<_JournalPinReauthResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JournalPinReauthResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalPinReauthResponse&&(identical(other.resetToken, resetToken) || other.resetToken == resetToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,resetToken);
}

@override
String toString() {
    return 'JournalPinReauthResponse(resetToken: $resetToken)';
}


}

/// @nodoc
abstract mixin class _$JournalPinReauthResponseCopyWith<$Res> implements $JournalPinReauthResponseCopyWith<$Res> {
  factory _$JournalPinReauthResponseCopyWith(_JournalPinReauthResponse value, $Res Function(_JournalPinReauthResponse) _then) = __$JournalPinReauthResponseCopyWithImpl;
@override @useResult
$Res call({
 String resetToken
});




}
/// @nodoc
class __$JournalPinReauthResponseCopyWithImpl<$Res>
    implements _$JournalPinReauthResponseCopyWith<$Res> {
  __$JournalPinReauthResponseCopyWithImpl(this._self, this._then);

  final _JournalPinReauthResponse _self;
  final $Res Function(_JournalPinReauthResponse) _then;

/// Create a copy of JournalPinReauthResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? resetToken = null,}) {
  return _then(_JournalPinReauthResponse(
resetToken: null == resetToken ? _self.resetToken : resetToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
