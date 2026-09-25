// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_message_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateMessageRequest {

/// Client-generated idempotency key.
 String get clientMessageId;/// Non-blank follow-up text.
 String get message;
/// Create a copy of CreateMessageRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateMessageRequestCopyWith<CreateMessageRequest> get copyWith => _$CreateMessageRequestCopyWithImpl<CreateMessageRequest>(this as CreateMessageRequest, _$identity);

  /// Serializes this CreateMessageRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CreateMessageRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateMessageRequest&&(identical(other.clientMessageId, _this.clientMessageId) || other.clientMessageId == _this.clientMessageId)&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CreateMessageRequest;
  return Object.hash(runtimeType,_this.clientMessageId,_this.message);
}

@override
String toString() {
  final _this = this as CreateMessageRequest;
  return 'CreateMessageRequest(clientMessageId: ${_this.clientMessageId}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $CreateMessageRequestCopyWith<$Res>  {
  factory $CreateMessageRequestCopyWith(CreateMessageRequest value, $Res Function(CreateMessageRequest) _then) = _$CreateMessageRequestCopyWithImpl;
@useResult
$Res call({
 String clientMessageId, String message
});




}
/// @nodoc
class _$CreateMessageRequestCopyWithImpl<$Res>
    implements $CreateMessageRequestCopyWith<$Res> {
  _$CreateMessageRequestCopyWithImpl(this._self, this._then);

  final CreateMessageRequest _self;
  final $Res Function(CreateMessageRequest) _then;

/// Create a copy of CreateMessageRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clientMessageId = null,Object? message = null,}) {
  return _then(CreateMessageRequest(
clientMessageId: null == clientMessageId ? _self.clientMessageId : clientMessageId // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateMessageRequest].
extension CreateMessageRequestPatterns on CreateMessageRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateMessageRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateMessageRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateMessageRequest value)  $default,){
final _that = this;
switch (_that) {
case _CreateMessageRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateMessageRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CreateMessageRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String clientMessageId,  String message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateMessageRequest() when $default != null:
return $default(_that.clientMessageId,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String clientMessageId,  String message)  $default,) {final _that = this;
switch (_that) {
case _CreateMessageRequest():
return $default(_that.clientMessageId,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String clientMessageId,  String message)?  $default,) {final _that = this;
switch (_that) {
case _CreateMessageRequest() when $default != null:
return $default(_that.clientMessageId,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateMessageRequest implements CreateMessageRequest {
  const _CreateMessageRequest({required this.clientMessageId, required this.message});
  factory _CreateMessageRequest.fromJson(Map<String, dynamic> json) => _$CreateMessageRequestFromJson(json);

/// Client-generated idempotency key.
@override final  String clientMessageId;
/// Non-blank follow-up text.
@override final  String message;

/// Create a copy of CreateMessageRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateMessageRequestCopyWith<_CreateMessageRequest> get copyWith => __$CreateMessageRequestCopyWithImpl<_CreateMessageRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateMessageRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateMessageRequest&&(identical(other.clientMessageId, clientMessageId) || other.clientMessageId == clientMessageId)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,clientMessageId,message);
}

@override
String toString() {
    return 'CreateMessageRequest(clientMessageId: $clientMessageId, message: $message)';
}


}

/// @nodoc
abstract mixin class _$CreateMessageRequestCopyWith<$Res> implements $CreateMessageRequestCopyWith<$Res> {
  factory _$CreateMessageRequestCopyWith(_CreateMessageRequest value, $Res Function(_CreateMessageRequest) _then) = __$CreateMessageRequestCopyWithImpl;
@override @useResult
$Res call({
 String clientMessageId, String message
});




}
/// @nodoc
class __$CreateMessageRequestCopyWithImpl<$Res>
    implements _$CreateMessageRequestCopyWith<$Res> {
  __$CreateMessageRequestCopyWithImpl(this._self, this._then);

  final _CreateMessageRequest _self;
  final $Res Function(_CreateMessageRequest) _then;

/// Create a copy of CreateMessageRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clientMessageId = null,Object? message = null,}) {
  return _then(_CreateMessageRequest(
clientMessageId: null == clientMessageId ? _self.clientMessageId : clientMessageId // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
