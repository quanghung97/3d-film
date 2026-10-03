// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_message_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ConversationMessageResponse {

/// Stable backend message identifier.
 String get id;/// Message role from the closed Conversation contract; unknown values
/// fail fast rather than changing authorship.
 ConversationMessageRole get role;/// Plain user text or markdown assistant content.
 String get content;/// Assistant lifecycle status; unknown values fail fast rather than
/// inventing a terminal or retryable state.
 ConversationMessageStatus get status;/// Authoritative completion flag; never infer this from [content].
 bool get isComplete;/// Server-created message timestamp.
 DateTime get createdAt;/// Last durable stream sequence represented by this message.
 int get latestEventSequence;/// Optional backend failure code.
 String? get failureCode;/// Optional parent user message identifier.
 String? get replyToMessageId;/// Optional client id used for idempotency reconciliation.
 String? get clientMessageId;/// The passage a user message quotes from a transit's reading, under
/// `quote`; null otherwise.
 String? get quote;
/// Create a copy of ConversationMessageResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationMessageResponseCopyWith<ConversationMessageResponse> get copyWith => _$ConversationMessageResponseCopyWithImpl<ConversationMessageResponse>(this as ConversationMessageResponse, _$identity);

  /// Serializes this ConversationMessageResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ConversationMessageResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationMessageResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.isComplete, _this.isComplete) || other.isComplete == _this.isComplete)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.latestEventSequence, _this.latestEventSequence) || other.latestEventSequence == _this.latestEventSequence)&&(identical(other.failureCode, _this.failureCode) || other.failureCode == _this.failureCode)&&(identical(other.replyToMessageId, _this.replyToMessageId) || other.replyToMessageId == _this.replyToMessageId)&&(identical(other.clientMessageId, _this.clientMessageId) || other.clientMessageId == _this.clientMessageId)&&(identical(other.quote, _this.quote) || other.quote == _this.quote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ConversationMessageResponse;
  return Object.hash(runtimeType,_this.id,_this.role,_this.content,_this.status,_this.isComplete,_this.createdAt,_this.latestEventSequence,_this.failureCode,_this.replyToMessageId,_this.clientMessageId,_this.quote);
}

@override
String toString() {
  final _this = this as ConversationMessageResponse;
  return 'ConversationMessageResponse(id: ${_this.id}, role: ${_this.role}, content: ${_this.content}, status: ${_this.status}, isComplete: ${_this.isComplete}, createdAt: ${_this.createdAt}, latestEventSequence: ${_this.latestEventSequence}, failureCode: ${_this.failureCode}, replyToMessageId: ${_this.replyToMessageId}, clientMessageId: ${_this.clientMessageId}, quote: ${_this.quote})';
}


}

/// @nodoc
abstract mixin class $ConversationMessageResponseCopyWith<$Res>  {
  factory $ConversationMessageResponseCopyWith(ConversationMessageResponse value, $Res Function(ConversationMessageResponse) _then) = _$ConversationMessageResponseCopyWithImpl;
@useResult
$Res call({
 String id, ConversationMessageRole role, String content, ConversationMessageStatus status, bool isComplete, DateTime createdAt, int latestEventSequence, String? failureCode, String? replyToMessageId, String? clientMessageId, String? quote
});




}
/// @nodoc
class _$ConversationMessageResponseCopyWithImpl<$Res>
    implements $ConversationMessageResponseCopyWith<$Res> {
  _$ConversationMessageResponseCopyWithImpl(this._self, this._then);

  final ConversationMessageResponse _self;
  final $Res Function(ConversationMessageResponse) _then;

/// Create a copy of ConversationMessageResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? role = null,Object? content = null,Object? status = null,Object? isComplete = null,Object? createdAt = null,Object? latestEventSequence = null,Object? failureCode = freezed,Object? replyToMessageId = freezed,Object? clientMessageId = freezed,Object? quote = freezed,}) {
  return _then(ConversationMessageResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as ConversationMessageRole,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ConversationMessageStatus,isComplete: null == isComplete ? _self.isComplete : isComplete // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,latestEventSequence: null == latestEventSequence ? _self.latestEventSequence : latestEventSequence // ignore: cast_nullable_to_non_nullable
as int,failureCode: freezed == failureCode ? _self.failureCode : failureCode // ignore: cast_nullable_to_non_nullable
as String?,replyToMessageId: freezed == replyToMessageId ? _self.replyToMessageId : replyToMessageId // ignore: cast_nullable_to_non_nullable
as String?,clientMessageId: freezed == clientMessageId ? _self.clientMessageId : clientMessageId // ignore: cast_nullable_to_non_nullable
as String?,quote: freezed == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ConversationMessageResponse].
extension ConversationMessageResponsePatterns on ConversationMessageResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationMessageResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationMessageResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationMessageResponse value)  $default,){
final _that = this;
switch (_that) {
case _ConversationMessageResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationMessageResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationMessageResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ConversationMessageRole role,  String content,  ConversationMessageStatus status,  bool isComplete,  DateTime createdAt,  int latestEventSequence,  String? failureCode,  String? replyToMessageId,  String? clientMessageId,  String? quote)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationMessageResponse() when $default != null:
return $default(_that.id,_that.role,_that.content,_that.status,_that.isComplete,_that.createdAt,_that.latestEventSequence,_that.failureCode,_that.replyToMessageId,_that.clientMessageId,_that.quote);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ConversationMessageRole role,  String content,  ConversationMessageStatus status,  bool isComplete,  DateTime createdAt,  int latestEventSequence,  String? failureCode,  String? replyToMessageId,  String? clientMessageId,  String? quote)  $default,) {final _that = this;
switch (_that) {
case _ConversationMessageResponse():
return $default(_that.id,_that.role,_that.content,_that.status,_that.isComplete,_that.createdAt,_that.latestEventSequence,_that.failureCode,_that.replyToMessageId,_that.clientMessageId,_that.quote);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ConversationMessageRole role,  String content,  ConversationMessageStatus status,  bool isComplete,  DateTime createdAt,  int latestEventSequence,  String? failureCode,  String? replyToMessageId,  String? clientMessageId,  String? quote)?  $default,) {final _that = this;
switch (_that) {
case _ConversationMessageResponse() when $default != null:
return $default(_that.id,_that.role,_that.content,_that.status,_that.isComplete,_that.createdAt,_that.latestEventSequence,_that.failureCode,_that.replyToMessageId,_that.clientMessageId,_that.quote);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ConversationMessageResponse implements ConversationMessageResponse {
  const _ConversationMessageResponse({required this.id, required this.role, required this.content, required this.status, required this.isComplete, required this.createdAt, required this.latestEventSequence, this.failureCode, this.replyToMessageId, this.clientMessageId, this.quote});
  factory _ConversationMessageResponse.fromJson(Map<String, dynamic> json) => _$ConversationMessageResponseFromJson(json);

/// Stable backend message identifier.
@override final  String id;
/// Message role from the closed Conversation contract; unknown values
/// fail fast rather than changing authorship.
@override final  ConversationMessageRole role;
/// Plain user text or markdown assistant content.
@override final  String content;
/// Assistant lifecycle status; unknown values fail fast rather than
/// inventing a terminal or retryable state.
@override final  ConversationMessageStatus status;
/// Authoritative completion flag; never infer this from [content].
@override final  bool isComplete;
/// Server-created message timestamp.
@override final  DateTime createdAt;
/// Last durable stream sequence represented by this message.
@override final  int latestEventSequence;
/// Optional backend failure code.
@override final  String? failureCode;
/// Optional parent user message identifier.
@override final  String? replyToMessageId;
/// Optional client id used for idempotency reconciliation.
@override final  String? clientMessageId;
/// The passage a user message quotes from a transit's reading, under
/// `quote`; null otherwise.
@override final  String? quote;

/// Create a copy of ConversationMessageResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationMessageResponseCopyWith<_ConversationMessageResponse> get copyWith => __$ConversationMessageResponseCopyWithImpl<_ConversationMessageResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConversationMessageResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationMessageResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.role, role) || other.role == role)&&(identical(other.content, content) || other.content == content)&&(identical(other.status, status) || other.status == status)&&(identical(other.isComplete, isComplete) || other.isComplete == isComplete)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.latestEventSequence, latestEventSequence) || other.latestEventSequence == latestEventSequence)&&(identical(other.failureCode, failureCode) || other.failureCode == failureCode)&&(identical(other.replyToMessageId, replyToMessageId) || other.replyToMessageId == replyToMessageId)&&(identical(other.clientMessageId, clientMessageId) || other.clientMessageId == clientMessageId)&&(identical(other.quote, quote) || other.quote == quote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,role,content,status,isComplete,createdAt,latestEventSequence,failureCode,replyToMessageId,clientMessageId,quote);
}

@override
String toString() {
    return 'ConversationMessageResponse(id: $id, role: $role, content: $content, status: $status, isComplete: $isComplete, createdAt: $createdAt, latestEventSequence: $latestEventSequence, failureCode: $failureCode, replyToMessageId: $replyToMessageId, clientMessageId: $clientMessageId, quote: $quote)';
}


}

/// @nodoc
abstract mixin class _$ConversationMessageResponseCopyWith<$Res> implements $ConversationMessageResponseCopyWith<$Res> {
  factory _$ConversationMessageResponseCopyWith(_ConversationMessageResponse value, $Res Function(_ConversationMessageResponse) _then) = __$ConversationMessageResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, ConversationMessageRole role, String content, ConversationMessageStatus status, bool isComplete, DateTime createdAt, int latestEventSequence, String? failureCode, String? replyToMessageId, String? clientMessageId, String? quote
});




}
/// @nodoc
class __$ConversationMessageResponseCopyWithImpl<$Res>
    implements _$ConversationMessageResponseCopyWith<$Res> {
  __$ConversationMessageResponseCopyWithImpl(this._self, this._then);

  final _ConversationMessageResponse _self;
  final $Res Function(_ConversationMessageResponse) _then;

/// Create a copy of ConversationMessageResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? role = null,Object? content = null,Object? status = null,Object? isComplete = null,Object? createdAt = null,Object? latestEventSequence = null,Object? failureCode = freezed,Object? replyToMessageId = freezed,Object? clientMessageId = freezed,Object? quote = freezed,}) {
  return _then(_ConversationMessageResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as ConversationMessageRole,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ConversationMessageStatus,isComplete: null == isComplete ? _self.isComplete : isComplete // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,latestEventSequence: null == latestEventSequence ? _self.latestEventSequence : latestEventSequence // ignore: cast_nullable_to_non_nullable
as int,failureCode: freezed == failureCode ? _self.failureCode : failureCode // ignore: cast_nullable_to_non_nullable
as String?,replyToMessageId: freezed == replyToMessageId ? _self.replyToMessageId : replyToMessageId // ignore: cast_nullable_to_non_nullable
as String?,clientMessageId: freezed == clientMessageId ? _self.clientMessageId : clientMessageId // ignore: cast_nullable_to_non_nullable
as String?,quote: freezed == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
