// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'set_ai_optin_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SetAiOptinRequest {

/// Whether The Priest may read journal entries for context, under
/// `enabled`. Required — the backend rejects an absent value with 400
/// rather than treating it as a no-op.
 bool get enabled;
/// Create a copy of SetAiOptinRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetAiOptinRequestCopyWith<SetAiOptinRequest> get copyWith => _$SetAiOptinRequestCopyWithImpl<SetAiOptinRequest>(this as SetAiOptinRequest, _$identity);

  /// Serializes this SetAiOptinRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SetAiOptinRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SetAiOptinRequest&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SetAiOptinRequest;
  return Object.hash(runtimeType,_this.enabled);
}

@override
String toString() {
  final _this = this as SetAiOptinRequest;
  return 'SetAiOptinRequest(enabled: ${_this.enabled})';
}


}

/// @nodoc
abstract mixin class $SetAiOptinRequestCopyWith<$Res>  {
  factory $SetAiOptinRequestCopyWith(SetAiOptinRequest value, $Res Function(SetAiOptinRequest) _then) = _$SetAiOptinRequestCopyWithImpl;
@useResult
$Res call({
 bool enabled
});




}
/// @nodoc
class _$SetAiOptinRequestCopyWithImpl<$Res>
    implements $SetAiOptinRequestCopyWith<$Res> {
  _$SetAiOptinRequestCopyWithImpl(this._self, this._then);

  final SetAiOptinRequest _self;
  final $Res Function(SetAiOptinRequest) _then;

/// Create a copy of SetAiOptinRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,}) {
  return _then(SetAiOptinRequest(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SetAiOptinRequest].
extension SetAiOptinRequestPatterns on SetAiOptinRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SetAiOptinRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SetAiOptinRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SetAiOptinRequest value)  $default,){
final _that = this;
switch (_that) {
case _SetAiOptinRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SetAiOptinRequest value)?  $default,){
final _that = this;
switch (_that) {
case _SetAiOptinRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SetAiOptinRequest() when $default != null:
return $default(_that.enabled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled)  $default,) {final _that = this;
switch (_that) {
case _SetAiOptinRequest():
return $default(_that.enabled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled)?  $default,) {final _that = this;
switch (_that) {
case _SetAiOptinRequest() when $default != null:
return $default(_that.enabled);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SetAiOptinRequest implements SetAiOptinRequest {
  const _SetAiOptinRequest({required this.enabled});
  factory _SetAiOptinRequest.fromJson(Map<String, dynamic> json) => _$SetAiOptinRequestFromJson(json);

/// Whether The Priest may read journal entries for context, under
/// `enabled`. Required — the backend rejects an absent value with 400
/// rather than treating it as a no-op.
@override final  bool enabled;

/// Create a copy of SetAiOptinRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SetAiOptinRequestCopyWith<_SetAiOptinRequest> get copyWith => __$SetAiOptinRequestCopyWithImpl<_SetAiOptinRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SetAiOptinRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SetAiOptinRequest&&(identical(other.enabled, enabled) || other.enabled == enabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled);
}

@override
String toString() {
    return 'SetAiOptinRequest(enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class _$SetAiOptinRequestCopyWith<$Res> implements $SetAiOptinRequestCopyWith<$Res> {
  factory _$SetAiOptinRequestCopyWith(_SetAiOptinRequest value, $Res Function(_SetAiOptinRequest) _then) = __$SetAiOptinRequestCopyWithImpl;
@override @useResult
$Res call({
 bool enabled
});




}
/// @nodoc
class __$SetAiOptinRequestCopyWithImpl<$Res>
    implements _$SetAiOptinRequestCopyWith<$Res> {
  __$SetAiOptinRequestCopyWithImpl(this._self, this._then);

  final _SetAiOptinRequest _self;
  final $Res Function(_SetAiOptinRequest) _then;

/// Create a copy of SetAiOptinRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,}) {
  return _then(_SetAiOptinRequest(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
