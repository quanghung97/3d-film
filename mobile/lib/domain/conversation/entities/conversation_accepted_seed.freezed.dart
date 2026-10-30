// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_accepted_seed.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConversationAcceptedSeed {

/// Conversation assigned by the backend.
 String get conversationId;/// User message assigned by the backend.
 String get userMessageId;/// Assistant placeholder assigned by the backend.
 String get assistantMessageId;/// Client id retained for request reconciliation.
 String get clientMessageId;/// Submitted user text shown while the first detail snapshot loads.
 String get userMessage;/// Initial assistant lifecycle state.
 ConversationGenerationStatus get generationStatus;/// Watermark returned with the accepted command.
 int get latestEventSequence;/// The passage the submitted question quotes, if any.
 String? get userQuote;
/// Create a copy of ConversationAcceptedSeed
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationAcceptedSeedCopyWith<ConversationAcceptedSeed> get copyWith => _$ConversationAcceptedSeedCopyWithImpl<ConversationAcceptedSeed>(this as ConversationAcceptedSeed, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ConversationAcceptedSeed;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationAcceptedSeed&&(identical(other.conversationId, _this.conversationId) || other.conversationId == _this.conversationId)&&(identical(other.userMessageId, _this.userMessageId) || other.userMessageId == _this.userMessageId)&&(identical(other.assistantMessageId, _this.assistantMessageId) || other.assistantMessageId == _this.assistantMessageId)&&(identical(other.clientMessageId, _this.clientMessageId) || other.clientMessageId == _this.clientMessageId)&&(identical(other.userMessage, _this.userMessage) || other.userMessage == _this.userMessage)&&(identical(other.generationStatus, _this.generationStatus) || other.generationStatus == _this.generationStatus)&&(identical(other.latestEventSequence, _this.latestEventSequence) || other.latestEventSequence == _this.latestEventSequence)&&(identical(other.userQuote, _this.userQuote) || other.userQuote == _this.userQuote));
}


@override
int get hashCode {
  final _this = this as ConversationAcceptedSeed;
  return Object.hash(runtimeType,_this.conversationId,_this.userMessageId,_this.assistantMessageId,_this.clientMessageId,_this.userMessage,_this.generationStatus,_this.latestEventSequence,_this.userQuote);
}

@override
String toString() {
  final _this = this as ConversationAcceptedSeed;
  return 'ConversationAcceptedSeed(conversationId: ${_this.conversationId}, userMessageId: ${_this.userMessageId}, assistantMessageId: ${_this.assistantMessageId}, clientMessageId: ${_this.clientMessageId}, userMessage: ${_this.userMessage}, generationStatus: ${_this.generationStatus}, latestEventSequence: ${_this.latestEventSequence}, userQuote: ${_this.userQuote})';
}


}

/// @nodoc
abstract mixin class $ConversationAcceptedSeedCopyWith<$Res>  {
  factory $ConversationAcceptedSeedCopyWith(ConversationAcceptedSeed value, $Res Function(ConversationAcceptedSeed) _then) = _$ConversationAcceptedSeedCopyWithImpl;
@useResult
$Res call({
 String conversationId, String userMessageId, String assistantMessageId, String clientMessageId, String userMessage, ConversationGenerationStatus generationStatus, int latestEventSequence, String? userQuote
});




}
/// @nodoc
class _$ConversationAcceptedSeedCopyWithImpl<$Res>
    implements $ConversationAcceptedSeedCopyWith<$Res> {
  _$ConversationAcceptedSeedCopyWithImpl(this._self, this._then);

  final ConversationAcceptedSeed _self;
  final $Res Function(ConversationAcceptedSeed) _then;

/// Create a copy of ConversationAcceptedSeed
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? conversationId = null,Object? userMessageId = null,Object? assistantMessageId = null,Object? clientMessageId = null,Object? userMessage = null,Object? generationStatus = null,Object? latestEventSequence = null,Object? userQuote = freezed,}) {
  return _then(ConversationAcceptedSeed(
conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,userMessageId: null == userMessageId ? _self.userMessageId : userMessageId // ignore: cast_nullable_to_non_nullable
as String,assistantMessageId: null == assistantMessageId ? _self.assistantMessageId : assistantMessageId // ignore: cast_nullable_to_non_nullable
as String,clientMessageId: null == clientMessageId ? _self.clientMessageId : clientMessageId // ignore: cast_nullable_to_non_nullable
as String,userMessage: null == userMessage ? _self.userMessage : userMessage // ignore: cast_nullable_to_non_nullable
as String,generationStatus: null == generationStatus ? _self.generationStatus : generationStatus // ignore: cast_nullable_to_non_nullable
as ConversationGenerationStatus,latestEventSequence: null == latestEventSequence ? _self.latestEventSequence : latestEventSequence // ignore: cast_nullable_to_non_nullable
as int,userQuote: freezed == userQuote ? _self.userQuote : userQuote // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ConversationAcceptedSeed].
extension ConversationAcceptedSeedPatterns on ConversationAcceptedSeed {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationAcceptedSeed value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationAcceptedSeed() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationAcceptedSeed value)  $default,){
final _that = this;
switch (_that) {
case _ConversationAcceptedSeed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationAcceptedSeed value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationAcceptedSeed() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String conversationId,  String userMessageId,  String assistantMessageId,  String clientMessageId,  String userMessage,  ConversationGenerationStatus generationStatus,  int latestEventSequence,  String? userQuote)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationAcceptedSeed() when $default != null:
return $default(_that.conversationId,_that.userMessageId,_that.assistantMessageId,_that.clientMessageId,_that.userMessage,_that.generationStatus,_that.latestEventSequence,_that.userQuote);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String conversationId,  String userMessageId,  String assistantMessageId,  String clientMessageId,  String userMessage,  ConversationGenerationStatus generationStatus,  int latestEventSequence,  String? userQuote)  $default,) {final _that = this;
switch (_that) {
case _ConversationAcceptedSeed():
return $default(_that.conversationId,_that.userMessageId,_that.assistantMessageId,_that.clientMessageId,_that.userMessage,_that.generationStatus,_that.latestEventSequence,_that.userQuote);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String conversationId,  String userMessageId,  String assistantMessageId,  String clientMessageId,  String userMessage,  ConversationGenerationStatus generationStatus,  int latestEventSequence,  String? userQuote)?  $default,) {final _that = this;
switch (_that) {
case _ConversationAcceptedSeed() when $default != null:
return $default(_that.conversationId,_that.userMessageId,_that.assistantMessageId,_that.clientMessageId,_that.userMessage,_that.generationStatus,_that.latestEventSequence,_that.userQuote);case _:
  return null;

}
}

}

/// @nodoc


class _ConversationAcceptedSeed implements ConversationAcceptedSeed {
  const _ConversationAcceptedSeed({required this.conversationId, required this.userMessageId, required this.assistantMessageId, required this.clientMessageId, required this.userMessage, required this.generationStatus, required this.latestEventSequence, this.userQuote});
  

/// Conversation assigned by the backend.
@override final  String conversationId;
/// User message assigned by the backend.
@override final  String userMessageId;
/// Assistant placeholder assigned by the backend.
@override final  String assistantMessageId;
/// Client id retained for request reconciliation.
@override final  String clientMessageId;
/// Submitted user text shown while the first detail snapshot loads.
@override final  String userMessage;
/// Initial assistant lifecycle state.
@override final  ConversationGenerationStatus generationStatus;
/// Watermark returned with the accepted command.
@override final  int latestEventSequence;
/// The passage the submitted question quotes, if any.
@override final  String? userQuote;

/// Create a copy of ConversationAcceptedSeed
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationAcceptedSeedCopyWith<_ConversationAcceptedSeed> get copyWith => __$ConversationAcceptedSeedCopyWithImpl<_ConversationAcceptedSeed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationAcceptedSeed&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId)&&(identical(other.userMessageId, userMessageId) || other.userMessageId == userMessageId)&&(identical(other.assistantMessageId, assistantMessageId) || other.assistantMessageId == assistantMessageId)&&(identical(other.clientMessageId, clientMessageId) || other.clientMessageId == clientMessageId)&&(identical(other.userMessage, userMessage) || other.userMessage == userMessage)&&(identical(other.generationStatus, generationStatus) || other.generationStatus == generationStatus)&&(identical(other.latestEventSequence, latestEventSequence) || other.latestEventSequence == latestEventSequence)&&(identical(other.userQuote, userQuote) || other.userQuote == userQuote));
}


@override
int get hashCode {
    return Object.hash(runtimeType,conversationId,userMessageId,assistantMessageId,clientMessageId,userMessage,generationStatus,latestEventSequence,userQuote);
}

@override
String toString() {
    return 'ConversationAcceptedSeed(conversationId: $conversationId, userMessageId: $userMessageId, assistantMessageId: $assistantMessageId, clientMessageId: $clientMessageId, userMessage: $userMessage, generationStatus: $generationStatus, latestEventSequence: $latestEventSequence, userQuote: $userQuote)';
}


}

/// @nodoc
abstract mixin class _$ConversationAcceptedSeedCopyWith<$Res> implements $ConversationAcceptedSeedCopyWith<$Res> {
  factory _$ConversationAcceptedSeedCopyWith(_ConversationAcceptedSeed value, $Res Function(_ConversationAcceptedSeed) _then) = __$ConversationAcceptedSeedCopyWithImpl;
@override @useResult
$Res call({
 String conversationId, String userMessageId, String assistantMessageId, String clientMessageId, String userMessage, ConversationGenerationStatus generationStatus, int latestEventSequence, String? userQuote
});




}
/// @nodoc
class __$ConversationAcceptedSeedCopyWithImpl<$Res>
    implements _$ConversationAcceptedSeedCopyWith<$Res> {
  __$ConversationAcceptedSeedCopyWithImpl(this._self, this._then);

  final _ConversationAcceptedSeed _self;
  final $Res Function(_ConversationAcceptedSeed) _then;

/// Create a copy of ConversationAcceptedSeed
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? conversationId = null,Object? userMessageId = null,Object? assistantMessageId = null,Object? clientMessageId = null,Object? userMessage = null,Object? generationStatus = null,Object? latestEventSequence = null,Object? userQuote = freezed,}) {
  return _then(_ConversationAcceptedSeed(
conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,userMessageId: null == userMessageId ? _self.userMessageId : userMessageId // ignore: cast_nullable_to_non_nullable
as String,assistantMessageId: null == assistantMessageId ? _self.assistantMessageId : assistantMessageId // ignore: cast_nullable_to_non_nullable
as String,clientMessageId: null == clientMessageId ? _self.clientMessageId : clientMessageId // ignore: cast_nullable_to_non_nullable
as String,userMessage: null == userMessage ? _self.userMessage : userMessage // ignore: cast_nullable_to_non_nullable
as String,generationStatus: null == generationStatus ? _self.generationStatus : generationStatus // ignore: cast_nullable_to_non_nullable
as ConversationGenerationStatus,latestEventSequence: null == latestEventSequence ? _self.latestEventSequence : latestEventSequence // ignore: cast_nullable_to_non_nullable
as int,userQuote: freezed == userQuote ? _self.userQuote : userQuote // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
