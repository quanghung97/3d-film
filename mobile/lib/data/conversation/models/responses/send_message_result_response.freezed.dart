// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'send_message_result_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SendMessageResultResponse {

/// Conversation identifier assigned under `conversationId`.
 String get conversationId;/// User message identifier assigned under `userMessageId`.
 String get userMessageId;/// Assistant message identifier assigned under `assistantMessageId`.
 String get assistantMessageId;/// Generation lifecycle (`queued`, `generating`, `completed`, or `failed`);
/// unknown state-machine values fail fast.
 ConversationGenerationStatus get generationStatus;/// Latest persisted event sequence under `latestEventSequence`.
 int get latestEventSequence;
/// Create a copy of SendMessageResultResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SendMessageResultResponseCopyWith<SendMessageResultResponse> get copyWith => _$SendMessageResultResponseCopyWithImpl<SendMessageResultResponse>(this as SendMessageResultResponse, _$identity);

  /// Serializes this SendMessageResultResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SendMessageResultResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SendMessageResultResponse&&(identical(other.conversationId, _this.conversationId) || other.conversationId == _this.conversationId)&&(identical(other.userMessageId, _this.userMessageId) || other.userMessageId == _this.userMessageId)&&(identical(other.assistantMessageId, _this.assistantMessageId) || other.assistantMessageId == _this.assistantMessageId)&&(identical(other.generationStatus, _this.generationStatus) || other.generationStatus == _this.generationStatus)&&(identical(other.latestEventSequence, _this.latestEventSequence) || other.latestEventSequence == _this.latestEventSequence));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SendMessageResultResponse;
  return Object.hash(runtimeType,_this.conversationId,_this.userMessageId,_this.assistantMessageId,_this.generationStatus,_this.latestEventSequence);
}

@override
String toString() {
  final _this = this as SendMessageResultResponse;
  return 'SendMessageResultResponse(conversationId: ${_this.conversationId}, userMessageId: ${_this.userMessageId}, assistantMessageId: ${_this.assistantMessageId}, generationStatus: ${_this.generationStatus}, latestEventSequence: ${_this.latestEventSequence})';
}


}

/// @nodoc
abstract mixin class $SendMessageResultResponseCopyWith<$Res>  {
  factory $SendMessageResultResponseCopyWith(SendMessageResultResponse value, $Res Function(SendMessageResultResponse) _then) = _$SendMessageResultResponseCopyWithImpl;
@useResult
$Res call({
 String conversationId, String userMessageId, String assistantMessageId, ConversationGenerationStatus generationStatus, int latestEventSequence
});




}
/// @nodoc
class _$SendMessageResultResponseCopyWithImpl<$Res>
    implements $SendMessageResultResponseCopyWith<$Res> {
  _$SendMessageResultResponseCopyWithImpl(this._self, this._then);

  final SendMessageResultResponse _self;
  final $Res Function(SendMessageResultResponse) _then;

/// Create a copy of SendMessageResultResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? conversationId = null,Object? userMessageId = null,Object? assistantMessageId = null,Object? generationStatus = null,Object? latestEventSequence = null,}) {
  return _then(SendMessageResultResponse(
conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,userMessageId: null == userMessageId ? _self.userMessageId : userMessageId // ignore: cast_nullable_to_non_nullable
as String,assistantMessageId: null == assistantMessageId ? _self.assistantMessageId : assistantMessageId // ignore: cast_nullable_to_non_nullable
as String,generationStatus: null == generationStatus ? _self.generationStatus : generationStatus // ignore: cast_nullable_to_non_nullable
as ConversationGenerationStatus,latestEventSequence: null == latestEventSequence ? _self.latestEventSequence : latestEventSequence // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SendMessageResultResponse].
extension SendMessageResultResponsePatterns on SendMessageResultResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SendMessageResultResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SendMessageResultResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SendMessageResultResponse value)  $default,){
final _that = this;
switch (_that) {
case _SendMessageResultResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SendMessageResultResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SendMessageResultResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String conversationId,  String userMessageId,  String assistantMessageId,  ConversationGenerationStatus generationStatus,  int latestEventSequence)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SendMessageResultResponse() when $default != null:
return $default(_that.conversationId,_that.userMessageId,_that.assistantMessageId,_that.generationStatus,_that.latestEventSequence);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String conversationId,  String userMessageId,  String assistantMessageId,  ConversationGenerationStatus generationStatus,  int latestEventSequence)  $default,) {final _that = this;
switch (_that) {
case _SendMessageResultResponse():
return $default(_that.conversationId,_that.userMessageId,_that.assistantMessageId,_that.generationStatus,_that.latestEventSequence);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String conversationId,  String userMessageId,  String assistantMessageId,  ConversationGenerationStatus generationStatus,  int latestEventSequence)?  $default,) {final _that = this;
switch (_that) {
case _SendMessageResultResponse() when $default != null:
return $default(_that.conversationId,_that.userMessageId,_that.assistantMessageId,_that.generationStatus,_that.latestEventSequence);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SendMessageResultResponse implements SendMessageResultResponse {
  const _SendMessageResultResponse({required this.conversationId, required this.userMessageId, required this.assistantMessageId, required this.generationStatus, required this.latestEventSequence});
  factory _SendMessageResultResponse.fromJson(Map<String, dynamic> json) => _$SendMessageResultResponseFromJson(json);

/// Conversation identifier assigned under `conversationId`.
@override final  String conversationId;
/// User message identifier assigned under `userMessageId`.
@override final  String userMessageId;
/// Assistant message identifier assigned under `assistantMessageId`.
@override final  String assistantMessageId;
/// Generation lifecycle (`queued`, `generating`, `completed`, or `failed`);
/// unknown state-machine values fail fast.
@override final  ConversationGenerationStatus generationStatus;
/// Latest persisted event sequence under `latestEventSequence`.
@override final  int latestEventSequence;

/// Create a copy of SendMessageResultResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SendMessageResultResponseCopyWith<_SendMessageResultResponse> get copyWith => __$SendMessageResultResponseCopyWithImpl<_SendMessageResultResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SendMessageResultResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SendMessageResultResponse&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId)&&(identical(other.userMessageId, userMessageId) || other.userMessageId == userMessageId)&&(identical(other.assistantMessageId, assistantMessageId) || other.assistantMessageId == assistantMessageId)&&(identical(other.generationStatus, generationStatus) || other.generationStatus == generationStatus)&&(identical(other.latestEventSequence, latestEventSequence) || other.latestEventSequence == latestEventSequence));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,conversationId,userMessageId,assistantMessageId,generationStatus,latestEventSequence);
}

@override
String toString() {
    return 'SendMessageResultResponse(conversationId: $conversationId, userMessageId: $userMessageId, assistantMessageId: $assistantMessageId, generationStatus: $generationStatus, latestEventSequence: $latestEventSequence)';
}


}

/// @nodoc
abstract mixin class _$SendMessageResultResponseCopyWith<$Res> implements $SendMessageResultResponseCopyWith<$Res> {
  factory _$SendMessageResultResponseCopyWith(_SendMessageResultResponse value, $Res Function(_SendMessageResultResponse) _then) = __$SendMessageResultResponseCopyWithImpl;
@override @useResult
$Res call({
 String conversationId, String userMessageId, String assistantMessageId, ConversationGenerationStatus generationStatus, int latestEventSequence
});




}
/// @nodoc
class __$SendMessageResultResponseCopyWithImpl<$Res>
    implements _$SendMessageResultResponseCopyWith<$Res> {
  __$SendMessageResultResponseCopyWithImpl(this._self, this._then);

  final _SendMessageResultResponse _self;
  final $Res Function(_SendMessageResultResponse) _then;

/// Create a copy of SendMessageResultResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? conversationId = null,Object? userMessageId = null,Object? assistantMessageId = null,Object? generationStatus = null,Object? latestEventSequence = null,}) {
  return _then(_SendMessageResultResponse(
conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,userMessageId: null == userMessageId ? _self.userMessageId : userMessageId // ignore: cast_nullable_to_non_nullable
as String,assistantMessageId: null == assistantMessageId ? _self.assistantMessageId : assistantMessageId // ignore: cast_nullable_to_non_nullable
as String,generationStatus: null == generationStatus ? _self.generationStatus : generationStatus // ignore: cast_nullable_to_non_nullable
as ConversationGenerationStatus,latestEventSequence: null == latestEventSequence ? _self.latestEventSequence : latestEventSequence // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
