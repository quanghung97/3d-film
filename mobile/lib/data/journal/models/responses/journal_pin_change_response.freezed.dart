// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal_pin_change_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JournalPinChangeResponse {

/// Always `true` on a 200 response under `changed`; a wrong current PIN or
/// a locked journal never reaches this shape (the envelope's `success` is
/// false instead).
 bool get changed;
/// Create a copy of JournalPinChangeResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalPinChangeResponseCopyWith<JournalPinChangeResponse> get copyWith => _$JournalPinChangeResponseCopyWithImpl<JournalPinChangeResponse>(this as JournalPinChangeResponse, _$identity);

  /// Serializes this JournalPinChangeResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as JournalPinChangeResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalPinChangeResponse&&(identical(other.changed, _this.changed) || other.changed == _this.changed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalPinChangeResponse;
  return Object.hash(runtimeType,_this.changed);
}

@override
String toString() {
  final _this = this as JournalPinChangeResponse;
  return 'JournalPinChangeResponse(changed: ${_this.changed})';
}


}

/// @nodoc
abstract mixin class $JournalPinChangeResponseCopyWith<$Res>  {
  factory $JournalPinChangeResponseCopyWith(JournalPinChangeResponse value, $Res Function(JournalPinChangeResponse) _then) = _$JournalPinChangeResponseCopyWithImpl;
@useResult
$Res call({
 bool changed
});




}
/// @nodoc
class _$JournalPinChangeResponseCopyWithImpl<$Res>
    implements $JournalPinChangeResponseCopyWith<$Res> {
  _$JournalPinChangeResponseCopyWithImpl(this._self, this._then);

  final JournalPinChangeResponse _self;
  final $Res Function(JournalPinChangeResponse) _then;

/// Create a copy of JournalPinChangeResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? changed = null,}) {
  return _then(JournalPinChangeResponse(
changed: null == changed ? _self.changed : changed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalPinChangeResponse].
extension JournalPinChangeResponsePatterns on JournalPinChangeResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalPinChangeResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalPinChangeResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalPinChangeResponse value)  $default,){
final _that = this;
switch (_that) {
case _JournalPinChangeResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalPinChangeResponse value)?  $default,){
final _that = this;
switch (_that) {
case _JournalPinChangeResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool changed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalPinChangeResponse() when $default != null:
return $default(_that.changed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool changed)  $default,) {final _that = this;
switch (_that) {
case _JournalPinChangeResponse():
return $default(_that.changed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool changed)?  $default,) {final _that = this;
switch (_that) {
case _JournalPinChangeResponse() when $default != null:
return $default(_that.changed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JournalPinChangeResponse implements JournalPinChangeResponse {
  const _JournalPinChangeResponse({required this.changed});
  factory _JournalPinChangeResponse.fromJson(Map<String, dynamic> json) => _$JournalPinChangeResponseFromJson(json);

/// Always `true` on a 200 response under `changed`; a wrong current PIN or
/// a locked journal never reaches this shape (the envelope's `success` is
/// false instead).
@override final  bool changed;

/// Create a copy of JournalPinChangeResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalPinChangeResponseCopyWith<_JournalPinChangeResponse> get copyWith => __$JournalPinChangeResponseCopyWithImpl<_JournalPinChangeResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JournalPinChangeResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalPinChangeResponse&&(identical(other.changed, changed) || other.changed == changed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,changed);
}

@override
String toString() {
    return 'JournalPinChangeResponse(changed: $changed)';
}


}

/// @nodoc
abstract mixin class _$JournalPinChangeResponseCopyWith<$Res> implements $JournalPinChangeResponseCopyWith<$Res> {
  factory _$JournalPinChangeResponseCopyWith(_JournalPinChangeResponse value, $Res Function(_JournalPinChangeResponse) _then) = __$JournalPinChangeResponseCopyWithImpl;
@override @useResult
$Res call({
 bool changed
});




}
/// @nodoc
class __$JournalPinChangeResponseCopyWithImpl<$Res>
    implements _$JournalPinChangeResponseCopyWith<$Res> {
  __$JournalPinChangeResponseCopyWithImpl(this._self, this._then);

  final _JournalPinChangeResponse _self;
  final $Res Function(_JournalPinChangeResponse) _then;

/// Create a copy of JournalPinChangeResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? changed = null,}) {
  return _then(_JournalPinChangeResponse(
changed: null == changed ? _self.changed : changed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
