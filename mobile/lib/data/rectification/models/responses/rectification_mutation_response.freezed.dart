// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rectification_mutation_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RectificationMutationResponse {

/// Mutated session id under `sessionId`.
 String get sessionId;/// Post-mutation state under `status`; unknown state-machine values fail.
 RectificationStatus get status;
/// Create a copy of RectificationMutationResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationMutationResponseCopyWith<RectificationMutationResponse> get copyWith => _$RectificationMutationResponseCopyWithImpl<RectificationMutationResponse>(this as RectificationMutationResponse, _$identity);

  /// Serializes this RectificationMutationResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RectificationMutationResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationMutationResponse&&(identical(other.sessionId, _this.sessionId) || other.sessionId == _this.sessionId)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RectificationMutationResponse;
  return Object.hash(runtimeType,_this.sessionId,_this.status);
}

@override
String toString() {
  final _this = this as RectificationMutationResponse;
  return 'RectificationMutationResponse(sessionId: ${_this.sessionId}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $RectificationMutationResponseCopyWith<$Res>  {
  factory $RectificationMutationResponseCopyWith(RectificationMutationResponse value, $Res Function(RectificationMutationResponse) _then) = _$RectificationMutationResponseCopyWithImpl;
@useResult
$Res call({
 String sessionId, RectificationStatus status
});




}
/// @nodoc
class _$RectificationMutationResponseCopyWithImpl<$Res>
    implements $RectificationMutationResponseCopyWith<$Res> {
  _$RectificationMutationResponseCopyWithImpl(this._self, this._then);

  final RectificationMutationResponse _self;
  final $Res Function(RectificationMutationResponse) _then;

/// Create a copy of RectificationMutationResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sessionId = null,Object? status = null,}) {
  return _then(RectificationMutationResponse(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RectificationStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [RectificationMutationResponse].
extension RectificationMutationResponsePatterns on RectificationMutationResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RectificationMutationResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RectificationMutationResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RectificationMutationResponse value)  $default,){
final _that = this;
switch (_that) {
case _RectificationMutationResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RectificationMutationResponse value)?  $default,){
final _that = this;
switch (_that) {
case _RectificationMutationResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sessionId,  RectificationStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RectificationMutationResponse() when $default != null:
return $default(_that.sessionId,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sessionId,  RectificationStatus status)  $default,) {final _that = this;
switch (_that) {
case _RectificationMutationResponse():
return $default(_that.sessionId,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sessionId,  RectificationStatus status)?  $default,) {final _that = this;
switch (_that) {
case _RectificationMutationResponse() when $default != null:
return $default(_that.sessionId,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RectificationMutationResponse implements RectificationMutationResponse {
  const _RectificationMutationResponse({required this.sessionId, required this.status});
  factory _RectificationMutationResponse.fromJson(Map<String, dynamic> json) => _$RectificationMutationResponseFromJson(json);

/// Mutated session id under `sessionId`.
@override final  String sessionId;
/// Post-mutation state under `status`; unknown state-machine values fail.
@override final  RectificationStatus status;

/// Create a copy of RectificationMutationResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RectificationMutationResponseCopyWith<_RectificationMutationResponse> get copyWith => __$RectificationMutationResponseCopyWithImpl<_RectificationMutationResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RectificationMutationResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RectificationMutationResponse&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,sessionId,status);
}

@override
String toString() {
    return 'RectificationMutationResponse(sessionId: $sessionId, status: $status)';
}


}

/// @nodoc
abstract mixin class _$RectificationMutationResponseCopyWith<$Res> implements $RectificationMutationResponseCopyWith<$Res> {
  factory _$RectificationMutationResponseCopyWith(_RectificationMutationResponse value, $Res Function(_RectificationMutationResponse) _then) = __$RectificationMutationResponseCopyWithImpl;
@override @useResult
$Res call({
 String sessionId, RectificationStatus status
});




}
/// @nodoc
class __$RectificationMutationResponseCopyWithImpl<$Res>
    implements _$RectificationMutationResponseCopyWith<$Res> {
  __$RectificationMutationResponseCopyWithImpl(this._self, this._then);

  final _RectificationMutationResponse _self;
  final $Res Function(_RectificationMutationResponse) _then;

/// Create a copy of RectificationMutationResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sessionId = null,Object? status = null,}) {
  return _then(_RectificationMutationResponse(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RectificationStatus,
  ));
}


}

// dart format on
