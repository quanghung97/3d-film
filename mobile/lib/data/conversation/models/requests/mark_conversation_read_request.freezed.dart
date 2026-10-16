// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mark_conversation_read_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MarkConversationReadRequest {

/// Wire key `assistantMessageId`: UUID of the completed assistant message
/// the user has seen. The server advances the read marker to that
/// message's completion time, never to the request time. Always sent.
 String get assistantMessageId;
/// Create a copy of MarkConversationReadRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MarkConversationReadRequestCopyWith<MarkConversationReadRequest> get copyWith => _$MarkConversationReadRequestCopyWithImpl<MarkConversationReadRequest>(this as MarkConversationReadRequest, _$identity);

  /// Serializes this MarkConversationReadRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MarkConversationReadRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MarkConversationReadRequest&&(identical(other.assistantMessageId, _this.assistantMessageId) || other.assistantMessageId == _this.assistantMessageId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MarkConversationReadRequest;
  return Object.hash(runtimeType,_this.assistantMessageId);
}

@override
String toString() {
  final _this = this as MarkConversationReadRequest;
  return 'MarkConversationReadRequest(assistantMessageId: ${_this.assistantMessageId})';
}


}

/// @nodoc
abstract mixin class $MarkConversationReadRequestCopyWith<$Res>  {
  factory $MarkConversationReadRequestCopyWith(MarkConversationReadRequest value, $Res Function(MarkConversationReadRequest) _then) = _$MarkConversationReadRequestCopyWithImpl;
@useResult
$Res call({
 String assistantMessageId
});




}
/// @nodoc
class _$MarkConversationReadRequestCopyWithImpl<$Res>
    implements $MarkConversationReadRequestCopyWith<$Res> {
  _$MarkConversationReadRequestCopyWithImpl(this._self, this._then);

  final MarkConversationReadRequest _self;
  final $Res Function(MarkConversationReadRequest) _then;

/// Create a copy of MarkConversationReadRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? assistantMessageId = null,}) {
  return _then(MarkConversationReadRequest(
assistantMessageId: null == assistantMessageId ? _self.assistantMessageId : assistantMessageId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MarkConversationReadRequest].
extension MarkConversationReadRequestPatterns on MarkConversationReadRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MarkConversationReadRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MarkConversationReadRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MarkConversationReadRequest value)  $default,){
final _that = this;
switch (_that) {
case _MarkConversationReadRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MarkConversationReadRequest value)?  $default,){
final _that = this;
switch (_that) {
case _MarkConversationReadRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String assistantMessageId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MarkConversationReadRequest() when $default != null:
return $default(_that.assistantMessageId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String assistantMessageId)  $default,) {final _that = this;
switch (_that) {
case _MarkConversationReadRequest():
return $default(_that.assistantMessageId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String assistantMessageId)?  $default,) {final _that = this;
switch (_that) {
case _MarkConversationReadRequest() when $default != null:
return $default(_that.assistantMessageId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MarkConversationReadRequest implements MarkConversationReadRequest {
  const _MarkConversationReadRequest({required this.assistantMessageId});
  factory _MarkConversationReadRequest.fromJson(Map<String, dynamic> json) => _$MarkConversationReadRequestFromJson(json);

/// Wire key `assistantMessageId`: UUID of the completed assistant message
/// the user has seen. The server advances the read marker to that
/// message's completion time, never to the request time. Always sent.
@override final  String assistantMessageId;

/// Create a copy of MarkConversationReadRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MarkConversationReadRequestCopyWith<_MarkConversationReadRequest> get copyWith => __$MarkConversationReadRequestCopyWithImpl<_MarkConversationReadRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MarkConversationReadRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MarkConversationReadRequest&&(identical(other.assistantMessageId, assistantMessageId) || other.assistantMessageId == assistantMessageId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,assistantMessageId);
}

@override
String toString() {
    return 'MarkConversationReadRequest(assistantMessageId: $assistantMessageId)';
}


}

/// @nodoc
abstract mixin class _$MarkConversationReadRequestCopyWith<$Res> implements $MarkConversationReadRequestCopyWith<$Res> {
  factory _$MarkConversationReadRequestCopyWith(_MarkConversationReadRequest value, $Res Function(_MarkConversationReadRequest) _then) = __$MarkConversationReadRequestCopyWithImpl;
@override @useResult
$Res call({
 String assistantMessageId
});




}
/// @nodoc
class __$MarkConversationReadRequestCopyWithImpl<$Res>
    implements _$MarkConversationReadRequestCopyWith<$Res> {
  __$MarkConversationReadRequestCopyWithImpl(this._self, this._then);

  final _MarkConversationReadRequest _self;
  final $Res Function(_MarkConversationReadRequest) _then;

/// Create a copy of MarkConversationReadRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? assistantMessageId = null,}) {
  return _then(_MarkConversationReadRequest(
assistantMessageId: null == assistantMessageId ? _self.assistantMessageId : assistantMessageId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
