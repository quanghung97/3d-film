// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal_ai_optin_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JournalAiOptinResponse {

/// The user's new AI journal read opt-in value under `journalAiOptin`
/// (the endpoint flips the stored value; this is the value after the
/// flip, not an echo of the request).
 bool get journalAiOptin;
/// Create a copy of JournalAiOptinResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalAiOptinResponseCopyWith<JournalAiOptinResponse> get copyWith => _$JournalAiOptinResponseCopyWithImpl<JournalAiOptinResponse>(this as JournalAiOptinResponse, _$identity);

  /// Serializes this JournalAiOptinResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as JournalAiOptinResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalAiOptinResponse&&(identical(other.journalAiOptin, _this.journalAiOptin) || other.journalAiOptin == _this.journalAiOptin));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalAiOptinResponse;
  return Object.hash(runtimeType,_this.journalAiOptin);
}

@override
String toString() {
  final _this = this as JournalAiOptinResponse;
  return 'JournalAiOptinResponse(journalAiOptin: ${_this.journalAiOptin})';
}


}

/// @nodoc
abstract mixin class $JournalAiOptinResponseCopyWith<$Res>  {
  factory $JournalAiOptinResponseCopyWith(JournalAiOptinResponse value, $Res Function(JournalAiOptinResponse) _then) = _$JournalAiOptinResponseCopyWithImpl;
@useResult
$Res call({
 bool journalAiOptin
});




}
/// @nodoc
class _$JournalAiOptinResponseCopyWithImpl<$Res>
    implements $JournalAiOptinResponseCopyWith<$Res> {
  _$JournalAiOptinResponseCopyWithImpl(this._self, this._then);

  final JournalAiOptinResponse _self;
  final $Res Function(JournalAiOptinResponse) _then;

/// Create a copy of JournalAiOptinResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? journalAiOptin = null,}) {
  return _then(JournalAiOptinResponse(
journalAiOptin: null == journalAiOptin ? _self.journalAiOptin : journalAiOptin // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalAiOptinResponse].
extension JournalAiOptinResponsePatterns on JournalAiOptinResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalAiOptinResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalAiOptinResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalAiOptinResponse value)  $default,){
final _that = this;
switch (_that) {
case _JournalAiOptinResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalAiOptinResponse value)?  $default,){
final _that = this;
switch (_that) {
case _JournalAiOptinResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool journalAiOptin)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalAiOptinResponse() when $default != null:
return $default(_that.journalAiOptin);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool journalAiOptin)  $default,) {final _that = this;
switch (_that) {
case _JournalAiOptinResponse():
return $default(_that.journalAiOptin);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool journalAiOptin)?  $default,) {final _that = this;
switch (_that) {
case _JournalAiOptinResponse() when $default != null:
return $default(_that.journalAiOptin);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JournalAiOptinResponse implements JournalAiOptinResponse {
  const _JournalAiOptinResponse({required this.journalAiOptin});
  factory _JournalAiOptinResponse.fromJson(Map<String, dynamic> json) => _$JournalAiOptinResponseFromJson(json);

/// The user's new AI journal read opt-in value under `journalAiOptin`
/// (the endpoint flips the stored value; this is the value after the
/// flip, not an echo of the request).
@override final  bool journalAiOptin;

/// Create a copy of JournalAiOptinResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalAiOptinResponseCopyWith<_JournalAiOptinResponse> get copyWith => __$JournalAiOptinResponseCopyWithImpl<_JournalAiOptinResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JournalAiOptinResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalAiOptinResponse&&(identical(other.journalAiOptin, journalAiOptin) || other.journalAiOptin == journalAiOptin));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,journalAiOptin);
}

@override
String toString() {
    return 'JournalAiOptinResponse(journalAiOptin: $journalAiOptin)';
}


}

/// @nodoc
abstract mixin class _$JournalAiOptinResponseCopyWith<$Res> implements $JournalAiOptinResponseCopyWith<$Res> {
  factory _$JournalAiOptinResponseCopyWith(_JournalAiOptinResponse value, $Res Function(_JournalAiOptinResponse) _then) = __$JournalAiOptinResponseCopyWithImpl;
@override @useResult
$Res call({
 bool journalAiOptin
});




}
/// @nodoc
class __$JournalAiOptinResponseCopyWithImpl<$Res>
    implements _$JournalAiOptinResponseCopyWith<$Res> {
  __$JournalAiOptinResponseCopyWithImpl(this._self, this._then);

  final _JournalAiOptinResponse _self;
  final $Res Function(_JournalAiOptinResponse) _then;

/// Create a copy of JournalAiOptinResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? journalAiOptin = null,}) {
  return _then(_JournalAiOptinResponse(
journalAiOptin: null == journalAiOptin ? _self.journalAiOptin : journalAiOptin // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
