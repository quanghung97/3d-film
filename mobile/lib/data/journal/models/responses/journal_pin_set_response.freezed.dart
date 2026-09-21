// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal_pin_set_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JournalPinSetResponse {

/// Always `true` on a 200 response under `set`; a failed set never
/// reaches this shape (the envelope's `success` is false instead).
 bool get set;
/// Create a copy of JournalPinSetResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalPinSetResponseCopyWith<JournalPinSetResponse> get copyWith => _$JournalPinSetResponseCopyWithImpl<JournalPinSetResponse>(this as JournalPinSetResponse, _$identity);

  /// Serializes this JournalPinSetResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as JournalPinSetResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalPinSetResponse&&(identical(other.set, _this.set) || other.set == _this.set));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalPinSetResponse;
  return Object.hash(runtimeType,_this.set);
}

@override
String toString() {
  final _this = this as JournalPinSetResponse;
  return 'JournalPinSetResponse(set: ${_this.set})';
}


}

/// @nodoc
abstract mixin class $JournalPinSetResponseCopyWith<$Res>  {
  factory $JournalPinSetResponseCopyWith(JournalPinSetResponse value, $Res Function(JournalPinSetResponse) _then) = _$JournalPinSetResponseCopyWithImpl;
@useResult
$Res call({
 bool set
});




}
/// @nodoc
class _$JournalPinSetResponseCopyWithImpl<$Res>
    implements $JournalPinSetResponseCopyWith<$Res> {
  _$JournalPinSetResponseCopyWithImpl(this._self, this._then);

  final JournalPinSetResponse _self;
  final $Res Function(JournalPinSetResponse) _then;

/// Create a copy of JournalPinSetResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? set = null,}) {
  return _then(JournalPinSetResponse(
set: null == set ? _self.set : set // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalPinSetResponse].
extension JournalPinSetResponsePatterns on JournalPinSetResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalPinSetResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalPinSetResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalPinSetResponse value)  $default,){
final _that = this;
switch (_that) {
case _JournalPinSetResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalPinSetResponse value)?  $default,){
final _that = this;
switch (_that) {
case _JournalPinSetResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool set)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalPinSetResponse() when $default != null:
return $default(_that.set);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool set)  $default,) {final _that = this;
switch (_that) {
case _JournalPinSetResponse():
return $default(_that.set);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool set)?  $default,) {final _that = this;
switch (_that) {
case _JournalPinSetResponse() when $default != null:
return $default(_that.set);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JournalPinSetResponse implements JournalPinSetResponse {
  const _JournalPinSetResponse({required this.set});
  factory _JournalPinSetResponse.fromJson(Map<String, dynamic> json) => _$JournalPinSetResponseFromJson(json);

/// Always `true` on a 200 response under `set`; a failed set never
/// reaches this shape (the envelope's `success` is false instead).
@override final  bool set;

/// Create a copy of JournalPinSetResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalPinSetResponseCopyWith<_JournalPinSetResponse> get copyWith => __$JournalPinSetResponseCopyWithImpl<_JournalPinSetResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JournalPinSetResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalPinSetResponse&&(identical(other.set, set) || other.set == set));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,set);
}

@override
String toString() {
    return 'JournalPinSetResponse(set: $set)';
}


}

/// @nodoc
abstract mixin class _$JournalPinSetResponseCopyWith<$Res> implements $JournalPinSetResponseCopyWith<$Res> {
  factory _$JournalPinSetResponseCopyWith(_JournalPinSetResponse value, $Res Function(_JournalPinSetResponse) _then) = __$JournalPinSetResponseCopyWithImpl;
@override @useResult
$Res call({
 bool set
});




}
/// @nodoc
class __$JournalPinSetResponseCopyWithImpl<$Res>
    implements _$JournalPinSetResponseCopyWith<$Res> {
  __$JournalPinSetResponseCopyWithImpl(this._self, this._then);

  final _JournalPinSetResponse _self;
  final $Res Function(_JournalPinSetResponse) _then;

/// Create a copy of JournalPinSetResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? set = null,}) {
  return _then(_JournalPinSetResponse(
set: null == set ? _self.set : set // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
