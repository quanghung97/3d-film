// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ask_turn_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AskTurnResponse {

/// Stable Ask turn identifier returned under the `id` wire key.
 String get id;/// Server-assigned daily session identifier returned under `sessionId`.
 String get sessionId;/// Original user inquiry returned under `question`.
 String get question;/// Server lifecycle value under `status`.
 AskTurnStatus get status;/// Astrology system under `mode`.
 AskMode get mode;/// Server creation timestamp under `createdAt` in ISO-8601 form.
 DateTime get createdAt;/// Revealed reply text under `answer`; absent until an envelope is opened.
 String? get answer;/// Truncated Markdown reply under `answerPreview` from the paginated list.
 String? get answerPreview;/// Nullable server timestamp under `envelopeOpenedAt` marking an opened letter.
 DateTime? get envelopeOpenedAt;/// Nullable server timestamp under `answeredAt` when a reply was generated.
 DateTime? get answeredAt;
/// Create a copy of AskTurnResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AskTurnResponseCopyWith<AskTurnResponse> get copyWith => _$AskTurnResponseCopyWithImpl<AskTurnResponse>(this as AskTurnResponse, _$identity);

  /// Serializes this AskTurnResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AskTurnResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AskTurnResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.sessionId, _this.sessionId) || other.sessionId == _this.sessionId)&&(identical(other.question, _this.question) || other.question == _this.question)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.answer, _this.answer) || other.answer == _this.answer)&&(identical(other.answerPreview, _this.answerPreview) || other.answerPreview == _this.answerPreview)&&(identical(other.envelopeOpenedAt, _this.envelopeOpenedAt) || other.envelopeOpenedAt == _this.envelopeOpenedAt)&&(identical(other.answeredAt, _this.answeredAt) || other.answeredAt == _this.answeredAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AskTurnResponse;
  return Object.hash(runtimeType,_this.id,_this.sessionId,_this.question,_this.status,_this.mode,_this.createdAt,_this.answer,_this.answerPreview,_this.envelopeOpenedAt,_this.answeredAt);
}

@override
String toString() {
  final _this = this as AskTurnResponse;
  return 'AskTurnResponse(id: ${_this.id}, sessionId: ${_this.sessionId}, question: ${_this.question}, status: ${_this.status}, mode: ${_this.mode}, createdAt: ${_this.createdAt}, answer: ${_this.answer}, answerPreview: ${_this.answerPreview}, envelopeOpenedAt: ${_this.envelopeOpenedAt}, answeredAt: ${_this.answeredAt})';
}


}

/// @nodoc
abstract mixin class $AskTurnResponseCopyWith<$Res>  {
  factory $AskTurnResponseCopyWith(AskTurnResponse value, $Res Function(AskTurnResponse) _then) = _$AskTurnResponseCopyWithImpl;
@useResult
$Res call({
 String id, String sessionId, String question, AskTurnStatus status, AskMode mode, DateTime createdAt, String? answer, String? answerPreview, DateTime? envelopeOpenedAt, DateTime? answeredAt
});




}
/// @nodoc
class _$AskTurnResponseCopyWithImpl<$Res>
    implements $AskTurnResponseCopyWith<$Res> {
  _$AskTurnResponseCopyWithImpl(this._self, this._then);

  final AskTurnResponse _self;
  final $Res Function(AskTurnResponse) _then;

/// Create a copy of AskTurnResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sessionId = null,Object? question = null,Object? status = null,Object? mode = null,Object? createdAt = null,Object? answer = freezed,Object? answerPreview = freezed,Object? envelopeOpenedAt = freezed,Object? answeredAt = freezed,}) {
  return _then(AskTurnResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AskTurnStatus,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AskMode,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,answer: freezed == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as String?,answerPreview: freezed == answerPreview ? _self.answerPreview : answerPreview // ignore: cast_nullable_to_non_nullable
as String?,envelopeOpenedAt: freezed == envelopeOpenedAt ? _self.envelopeOpenedAt : envelopeOpenedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,answeredAt: freezed == answeredAt ? _self.answeredAt : answeredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AskTurnResponse].
extension AskTurnResponsePatterns on AskTurnResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AskTurnResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AskTurnResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AskTurnResponse value)  $default,){
final _that = this;
switch (_that) {
case _AskTurnResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AskTurnResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AskTurnResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String sessionId,  String question,  AskTurnStatus status,  AskMode mode,  DateTime createdAt,  String? answer,  String? answerPreview,  DateTime? envelopeOpenedAt,  DateTime? answeredAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AskTurnResponse() when $default != null:
return $default(_that.id,_that.sessionId,_that.question,_that.status,_that.mode,_that.createdAt,_that.answer,_that.answerPreview,_that.envelopeOpenedAt,_that.answeredAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String sessionId,  String question,  AskTurnStatus status,  AskMode mode,  DateTime createdAt,  String? answer,  String? answerPreview,  DateTime? envelopeOpenedAt,  DateTime? answeredAt)  $default,) {final _that = this;
switch (_that) {
case _AskTurnResponse():
return $default(_that.id,_that.sessionId,_that.question,_that.status,_that.mode,_that.createdAt,_that.answer,_that.answerPreview,_that.envelopeOpenedAt,_that.answeredAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String sessionId,  String question,  AskTurnStatus status,  AskMode mode,  DateTime createdAt,  String? answer,  String? answerPreview,  DateTime? envelopeOpenedAt,  DateTime? answeredAt)?  $default,) {final _that = this;
switch (_that) {
case _AskTurnResponse() when $default != null:
return $default(_that.id,_that.sessionId,_that.question,_that.status,_that.mode,_that.createdAt,_that.answer,_that.answerPreview,_that.envelopeOpenedAt,_that.answeredAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AskTurnResponse implements AskTurnResponse {
  const _AskTurnResponse({required this.id, required this.sessionId, required this.question, required this.status, required this.mode, required this.createdAt, this.answer, this.answerPreview, this.envelopeOpenedAt, this.answeredAt});
  factory _AskTurnResponse.fromJson(Map<String, dynamic> json) => _$AskTurnResponseFromJson(json);

/// Stable Ask turn identifier returned under the `id` wire key.
@override final  String id;
/// Server-assigned daily session identifier returned under `sessionId`.
@override final  String sessionId;
/// Original user inquiry returned under `question`.
@override final  String question;
/// Server lifecycle value under `status`.
@override final  AskTurnStatus status;
/// Astrology system under `mode`.
@override final  AskMode mode;
/// Server creation timestamp under `createdAt` in ISO-8601 form.
@override final  DateTime createdAt;
/// Revealed reply text under `answer`; absent until an envelope is opened.
@override final  String? answer;
/// Truncated Markdown reply under `answerPreview` from the paginated list.
@override final  String? answerPreview;
/// Nullable server timestamp under `envelopeOpenedAt` marking an opened letter.
@override final  DateTime? envelopeOpenedAt;
/// Nullable server timestamp under `answeredAt` when a reply was generated.
@override final  DateTime? answeredAt;

/// Create a copy of AskTurnResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AskTurnResponseCopyWith<_AskTurnResponse> get copyWith => __$AskTurnResponseCopyWithImpl<_AskTurnResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AskTurnResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AskTurnResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.question, question) || other.question == question)&&(identical(other.status, status) || other.status == status)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.answer, answer) || other.answer == answer)&&(identical(other.answerPreview, answerPreview) || other.answerPreview == answerPreview)&&(identical(other.envelopeOpenedAt, envelopeOpenedAt) || other.envelopeOpenedAt == envelopeOpenedAt)&&(identical(other.answeredAt, answeredAt) || other.answeredAt == answeredAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,sessionId,question,status,mode,createdAt,answer,answerPreview,envelopeOpenedAt,answeredAt);
}

@override
String toString() {
    return 'AskTurnResponse(id: $id, sessionId: $sessionId, question: $question, status: $status, mode: $mode, createdAt: $createdAt, answer: $answer, answerPreview: $answerPreview, envelopeOpenedAt: $envelopeOpenedAt, answeredAt: $answeredAt)';
}


}

/// @nodoc
abstract mixin class _$AskTurnResponseCopyWith<$Res> implements $AskTurnResponseCopyWith<$Res> {
  factory _$AskTurnResponseCopyWith(_AskTurnResponse value, $Res Function(_AskTurnResponse) _then) = __$AskTurnResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String sessionId, String question, AskTurnStatus status, AskMode mode, DateTime createdAt, String? answer, String? answerPreview, DateTime? envelopeOpenedAt, DateTime? answeredAt
});




}
/// @nodoc
class __$AskTurnResponseCopyWithImpl<$Res>
    implements _$AskTurnResponseCopyWith<$Res> {
  __$AskTurnResponseCopyWithImpl(this._self, this._then);

  final _AskTurnResponse _self;
  final $Res Function(_AskTurnResponse) _then;

/// Create a copy of AskTurnResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sessionId = null,Object? question = null,Object? status = null,Object? mode = null,Object? createdAt = null,Object? answer = freezed,Object? answerPreview = freezed,Object? envelopeOpenedAt = freezed,Object? answeredAt = freezed,}) {
  return _then(_AskTurnResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AskTurnStatus,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AskMode,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,answer: freezed == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as String?,answerPreview: freezed == answerPreview ? _self.answerPreview : answerPreview // ignore: cast_nullable_to_non_nullable
as String?,envelopeOpenedAt: freezed == envelopeOpenedAt ? _self.envelopeOpenedAt : envelopeOpenedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,answeredAt: freezed == answeredAt ? _self.answeredAt : answeredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
