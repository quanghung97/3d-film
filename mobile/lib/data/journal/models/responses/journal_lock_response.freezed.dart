// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal_lock_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JournalLockResponse {

/// True when this lease was successfully re-locked.
 bool get locked;
/// Create a copy of JournalLockResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalLockResponseCopyWith<JournalLockResponse> get copyWith => _$JournalLockResponseCopyWithImpl<JournalLockResponse>(this as JournalLockResponse, _$identity);

  /// Serializes this JournalLockResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as JournalLockResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalLockResponse&&(identical(other.locked, _this.locked) || other.locked == _this.locked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalLockResponse;
  return Object.hash(runtimeType,_this.locked);
}

@override
String toString() {
  final _this = this as JournalLockResponse;
  return 'JournalLockResponse(locked: ${_this.locked})';
}


}

/// @nodoc
abstract mixin class $JournalLockResponseCopyWith<$Res>  {
  factory $JournalLockResponseCopyWith(JournalLockResponse value, $Res Function(JournalLockResponse) _then) = _$JournalLockResponseCopyWithImpl;
@useResult
$Res call({
 bool locked
});




}
/// @nodoc
class _$JournalLockResponseCopyWithImpl<$Res>
    implements $JournalLockResponseCopyWith<$Res> {
  _$JournalLockResponseCopyWithImpl(this._self, this._then);

  final JournalLockResponse _self;
  final $Res Function(JournalLockResponse) _then;

/// Create a copy of JournalLockResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? locked = null,}) {
  return _then(JournalLockResponse(
locked: null == locked ? _self.locked : locked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalLockResponse].
extension JournalLockResponsePatterns on JournalLockResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalLockResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalLockResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalLockResponse value)  $default,){
final _that = this;
switch (_that) {
case _JournalLockResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalLockResponse value)?  $default,){
final _that = this;
switch (_that) {
case _JournalLockResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool locked)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalLockResponse() when $default != null:
return $default(_that.locked);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool locked)  $default,) {final _that = this;
switch (_that) {
case _JournalLockResponse():
return $default(_that.locked);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool locked)?  $default,) {final _that = this;
switch (_that) {
case _JournalLockResponse() when $default != null:
return $default(_that.locked);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JournalLockResponse implements JournalLockResponse {
  const _JournalLockResponse({required this.locked});
  factory _JournalLockResponse.fromJson(Map<String, dynamic> json) => _$JournalLockResponseFromJson(json);

/// True when this lease was successfully re-locked.
@override final  bool locked;

/// Create a copy of JournalLockResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalLockResponseCopyWith<_JournalLockResponse> get copyWith => __$JournalLockResponseCopyWithImpl<_JournalLockResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JournalLockResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalLockResponse&&(identical(other.locked, locked) || other.locked == locked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,locked);
}

@override
String toString() {
    return 'JournalLockResponse(locked: $locked)';
}


}

/// @nodoc
abstract mixin class _$JournalLockResponseCopyWith<$Res> implements $JournalLockResponseCopyWith<$Res> {
  factory _$JournalLockResponseCopyWith(_JournalLockResponse value, $Res Function(_JournalLockResponse) _then) = __$JournalLockResponseCopyWithImpl;
@override @useResult
$Res call({
 bool locked
});




}
/// @nodoc
class __$JournalLockResponseCopyWithImpl<$Res>
    implements _$JournalLockResponseCopyWith<$Res> {
  __$JournalLockResponseCopyWithImpl(this._self, this._then);

  final _JournalLockResponse _self;
  final $Res Function(_JournalLockResponse) _then;

/// Create a copy of JournalLockResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? locked = null,}) {
  return _then(_JournalLockResponse(
locked: null == locked ? _self.locked : locked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
