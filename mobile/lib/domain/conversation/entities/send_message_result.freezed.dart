// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'send_message_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SendMessageResult {

/// Conversation identifier assigned under `conversationId`.
 String get conversationId;/// User message identifier assigned under `userMessageId`.
 String get userMessageId;/// Assistant message identifier assigned under `assistantMessageId`.
 String get assistantMessageId;/// Generation lifecycle returned under `generationStatus`.
 ConversationGenerationStatus get generationStatus;/// Last persisted stream sequence returned under `latestEventSequence`.
 int get latestEventSequence;
/// Create a copy of SendMessageResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SendMessageResultCopyWith<SendMessageResult> get copyWith => _$SendMessageResultCopyWithImpl<SendMessageResult>(this as SendMessageResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SendMessageResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SendMessageResult&&(identical(other.conversationId, _this.conversationId) || other.conversationId == _this.conversationId)&&(identical(other.userMessageId, _this.userMessageId) || other.userMessageId == _this.userMessageId)&&(identical(other.assistantMessageId, _this.assistantMessageId) || other.assistantMessageId == _this.assistantMessageId)&&(identical(other.generationStatus, _this.generationStatus) || other.generationStatus == _this.generationStatus)&&(identical(other.latestEventSequence, _this.latestEventSequence) || other.latestEventSequence == _this.latestEventSequence));
}


@override
int get hashCode {
  final _this = this as SendMessageResult;
  return Object.hash(runtimeType,_this.conversationId,_this.userMessageId,_this.assistantMessageId,_this.generationStatus,_this.latestEventSequence);
}

@override
String toString() {
  final _this = this as SendMessageResult;
  return 'SendMessageResult(conversationId: ${_this.conversationId}, userMessageId: ${_this.userMessageId}, assistantMessageId: ${_this.assistantMessageId}, generationStatus: ${_this.generationStatus}, latestEventSequence: ${_this.latestEventSequence})';
}


}

/// @nodoc
abstract mixin class $SendMessageResultCopyWith<$Res>  {
  factory $SendMessageResultCopyWith(SendMessageResult value, $Res Function(SendMessageResult) _then) = _$SendMessageResultCopyWithImpl;
@useResult
$Res call({
 String conversationId, String userMessageId, String assistantMessageId, ConversationGenerationStatus generationStatus, int latestEventSequence
});




}
/// @nodoc
class _$SendMessageResultCopyWithImpl<$Res>
    implements $SendMessageResultCopyWith<$Res> {
  _$SendMessageResultCopyWithImpl(this._self, this._then);

  final SendMessageResult _self;
  final $Res Function(SendMessageResult) _then;

/// Create a copy of SendMessageResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? conversationId = null,Object? userMessageId = null,Object? assistantMessageId = null,Object? generationStatus = null,Object? latestEventSequence = null,}) {
  return _then(SendMessageResult(
conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,userMessageId: null == userMessageId ? _self.userMessageId : userMessageId // ignore: cast_nullable_to_non_nullable
as String,assistantMessageId: null == assistantMessageId ? _self.assistantMessageId : assistantMessageId // ignore: cast_nullable_to_non_nullable
as String,generationStatus: null == generationStatus ? _self.generationStatus : generationStatus // ignore: cast_nullable_to_non_nullable
as ConversationGenerationStatus,latestEventSequence: null == latestEventSequence ? _self.latestEventSequence : latestEventSequence // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SendMessageResult].
extension SendMessageResultPatterns on SendMessageResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SendMessageResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SendMessageResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SendMessageResult value)  $default,){
final _that = this;
switch (_that) {
case _SendMessageResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SendMessageResult value)?  $default,){
final _that = this;
switch (_that) {
case _SendMessageResult() when $default != null:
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
case _SendMessageResult() when $default != null:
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
case _SendMessageResult():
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
case _SendMessageResult() when $default != null:
return $default(_that.conversationId,_that.userMessageId,_that.assistantMessageId,_that.generationStatus,_that.latestEventSequence);case _:
  return null;

}
}

}

/// @nodoc


class _SendMessageResult implements SendMessageResult {
  const _SendMessageResult({required this.conversationId, required this.userMessageId, required this.assistantMessageId, required this.generationStatus, required this.latestEventSequence});
  

/// Conversation identifier assigned under `conversationId`.
@override final  String conversationId;
/// User message identifier assigned under `userMessageId`.
@override final  String userMessageId;
/// Assistant message identifier assigned under `assistantMessageId`.
@override final  String assistantMessageId;
/// Generation lifecycle returned under `generationStatus`.
@override final  ConversationGenerationStatus generationStatus;
/// Last persisted stream sequence returned under `latestEventSequence`.
@override final  int latestEventSequence;

/// Create a copy of SendMessageResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SendMessageResultCopyWith<_SendMessageResult> get copyWith => __$SendMessageResultCopyWithImpl<_SendMessageResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SendMessageResult&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId)&&(identical(other.userMessageId, userMessageId) || other.userMessageId == userMessageId)&&(identical(other.assistantMessageId, assistantMessageId) || other.assistantMessageId == assistantMessageId)&&(identical(other.generationStatus, generationStatus) || other.generationStatus == generationStatus)&&(identical(other.latestEventSequence, latestEventSequence) || other.latestEventSequence == latestEventSequence));
}


@override
int get hashCode {
    return Object.hash(runtimeType,conversationId,userMessageId,assistantMessageId,generationStatus,latestEventSequence);
}

@override
String toString() {
    return 'SendMessageResult(conversationId: $conversationId, userMessageId: $userMessageId, assistantMessageId: $assistantMessageId, generationStatus: $generationStatus, latestEventSequence: $latestEventSequence)';
}


}

/// @nodoc
abstract mixin class _$SendMessageResultCopyWith<$Res> implements $SendMessageResultCopyWith<$Res> {
  factory _$SendMessageResultCopyWith(_SendMessageResult value, $Res Function(_SendMessageResult) _then) = __$SendMessageResultCopyWithImpl;
@override @useResult
$Res call({
 String conversationId, String userMessageId, String assistantMessageId, ConversationGenerationStatus generationStatus, int latestEventSequence
});




}
/// @nodoc
class __$SendMessageResultCopyWithImpl<$Res>
    implements _$SendMessageResultCopyWith<$Res> {
  __$SendMessageResultCopyWithImpl(this._self, this._then);

  final _SendMessageResult _self;
  final $Res Function(_SendMessageResult) _then;

/// Create a copy of SendMessageResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? conversationId = null,Object? userMessageId = null,Object? assistantMessageId = null,Object? generationStatus = null,Object? latestEventSequence = null,}) {
  return _then(_SendMessageResult(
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
