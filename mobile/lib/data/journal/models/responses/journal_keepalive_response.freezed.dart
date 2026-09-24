// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal_keepalive_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JournalKeepaliveResponse {

/// Server's new sliding lease deadline in ISO-8601 form.
 DateTime get unlockedUntil;
/// Create a copy of JournalKeepaliveResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalKeepaliveResponseCopyWith<JournalKeepaliveResponse> get copyWith => _$JournalKeepaliveResponseCopyWithImpl<JournalKeepaliveResponse>(this as JournalKeepaliveResponse, _$identity);

  /// Serializes this JournalKeepaliveResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as JournalKeepaliveResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalKeepaliveResponse&&(identical(other.unlockedUntil, _this.unlockedUntil) || other.unlockedUntil == _this.unlockedUntil));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalKeepaliveResponse;
  return Object.hash(runtimeType,_this.unlockedUntil);
}

@override
String toString() {
  final _this = this as JournalKeepaliveResponse;
  return 'JournalKeepaliveResponse(unlockedUntil: ${_this.unlockedUntil})';
}


}

/// @nodoc
abstract mixin class $JournalKeepaliveResponseCopyWith<$Res>  {
  factory $JournalKeepaliveResponseCopyWith(JournalKeepaliveResponse value, $Res Function(JournalKeepaliveResponse) _then) = _$JournalKeepaliveResponseCopyWithImpl;
@useResult
$Res call({
 DateTime unlockedUntil
});




}
/// @nodoc
class _$JournalKeepaliveResponseCopyWithImpl<$Res>
    implements $JournalKeepaliveResponseCopyWith<$Res> {
  _$JournalKeepaliveResponseCopyWithImpl(this._self, this._then);

  final JournalKeepaliveResponse _self;
  final $Res Function(JournalKeepaliveResponse) _then;

/// Create a copy of JournalKeepaliveResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? unlockedUntil = null,}) {
  return _then(JournalKeepaliveResponse(
unlockedUntil: null == unlockedUntil ? _self.unlockedUntil : unlockedUntil // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalKeepaliveResponse].
extension JournalKeepaliveResponsePatterns on JournalKeepaliveResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalKeepaliveResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalKeepaliveResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalKeepaliveResponse value)  $default,){
final _that = this;
switch (_that) {
case _JournalKeepaliveResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalKeepaliveResponse value)?  $default,){
final _that = this;
switch (_that) {
case _JournalKeepaliveResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime unlockedUntil)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalKeepaliveResponse() when $default != null:
return $default(_that.unlockedUntil);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime unlockedUntil)  $default,) {final _that = this;
switch (_that) {
case _JournalKeepaliveResponse():
return $default(_that.unlockedUntil);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime unlockedUntil)?  $default,) {final _that = this;
switch (_that) {
case _JournalKeepaliveResponse() when $default != null:
return $default(_that.unlockedUntil);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JournalKeepaliveResponse implements JournalKeepaliveResponse {
  const _JournalKeepaliveResponse({required this.unlockedUntil});
  factory _JournalKeepaliveResponse.fromJson(Map<String, dynamic> json) => _$JournalKeepaliveResponseFromJson(json);

/// Server's new sliding lease deadline in ISO-8601 form.
@override final  DateTime unlockedUntil;

/// Create a copy of JournalKeepaliveResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalKeepaliveResponseCopyWith<_JournalKeepaliveResponse> get copyWith => __$JournalKeepaliveResponseCopyWithImpl<_JournalKeepaliveResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JournalKeepaliveResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalKeepaliveResponse&&(identical(other.unlockedUntil, unlockedUntil) || other.unlockedUntil == unlockedUntil));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,unlockedUntil);
}

@override
String toString() {
    return 'JournalKeepaliveResponse(unlockedUntil: $unlockedUntil)';
}


}

/// @nodoc
abstract mixin class _$JournalKeepaliveResponseCopyWith<$Res> implements $JournalKeepaliveResponseCopyWith<$Res> {
  factory _$JournalKeepaliveResponseCopyWith(_JournalKeepaliveResponse value, $Res Function(_JournalKeepaliveResponse) _then) = __$JournalKeepaliveResponseCopyWithImpl;
@override @useResult
$Res call({
 DateTime unlockedUntil
});




}
/// @nodoc
class __$JournalKeepaliveResponseCopyWithImpl<$Res>
    implements _$JournalKeepaliveResponseCopyWith<$Res> {
  __$JournalKeepaliveResponseCopyWithImpl(this._self, this._then);

  final _JournalKeepaliveResponse _self;
  final $Res Function(_JournalKeepaliveResponse) _then;

/// Create a copy of JournalKeepaliveResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? unlockedUntil = null,}) {
  return _then(_JournalKeepaliveResponse(
unlockedUntil: null == unlockedUntil ? _self.unlockedUntil : unlockedUntil // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
