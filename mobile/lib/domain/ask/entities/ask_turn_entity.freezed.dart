// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ask_turn_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AskTurnEntity {

 String get id; String get sessionId; String get question; AskTurnStatus get status; AskMode get mode; DateTime get createdAt; String? get answer; DateTime? get envelopeOpenedAt; DateTime? get answeredAt;
/// Create a copy of AskTurnEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AskTurnEntityCopyWith<AskTurnEntity> get copyWith => _$AskTurnEntityCopyWithImpl<AskTurnEntity>(this as AskTurnEntity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AskTurnEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AskTurnEntity&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.sessionId, _this.sessionId) || other.sessionId == _this.sessionId)&&(identical(other.question, _this.question) || other.question == _this.question)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.answer, _this.answer) || other.answer == _this.answer)&&(identical(other.envelopeOpenedAt, _this.envelopeOpenedAt) || other.envelopeOpenedAt == _this.envelopeOpenedAt)&&(identical(other.answeredAt, _this.answeredAt) || other.answeredAt == _this.answeredAt));
}


@override
int get hashCode {
  final _this = this as AskTurnEntity;
  return Object.hash(runtimeType,_this.id,_this.sessionId,_this.question,_this.status,_this.mode,_this.createdAt,_this.answer,_this.envelopeOpenedAt,_this.answeredAt);
}

@override
String toString() {
  final _this = this as AskTurnEntity;
  return 'AskTurnEntity(id: ${_this.id}, sessionId: ${_this.sessionId}, question: ${_this.question}, status: ${_this.status}, mode: ${_this.mode}, createdAt: ${_this.createdAt}, answer: ${_this.answer}, envelopeOpenedAt: ${_this.envelopeOpenedAt}, answeredAt: ${_this.answeredAt})';
}


}

/// @nodoc
abstract mixin class $AskTurnEntityCopyWith<$Res>  {
  factory $AskTurnEntityCopyWith(AskTurnEntity value, $Res Function(AskTurnEntity) _then) = _$AskTurnEntityCopyWithImpl;
@useResult
$Res call({
 String id, String sessionId, String question, AskTurnStatus status, AskMode mode, DateTime createdAt, String? answer, DateTime? envelopeOpenedAt, DateTime? answeredAt
});




}
/// @nodoc
class _$AskTurnEntityCopyWithImpl<$Res>
    implements $AskTurnEntityCopyWith<$Res> {
  _$AskTurnEntityCopyWithImpl(this._self, this._then);

  final AskTurnEntity _self;
  final $Res Function(AskTurnEntity) _then;

/// Create a copy of AskTurnEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sessionId = null,Object? question = null,Object? status = null,Object? mode = null,Object? createdAt = null,Object? answer = freezed,Object? envelopeOpenedAt = freezed,Object? answeredAt = freezed,}) {
  return _then(AskTurnEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AskTurnStatus,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AskMode,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,answer: freezed == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as String?,envelopeOpenedAt: freezed == envelopeOpenedAt ? _self.envelopeOpenedAt : envelopeOpenedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,answeredAt: freezed == answeredAt ? _self.answeredAt : answeredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AskTurnEntity].
extension AskTurnEntityPatterns on AskTurnEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AskTurnEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AskTurnEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AskTurnEntity value)  $default,){
final _that = this;
switch (_that) {
case _AskTurnEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AskTurnEntity value)?  $default,){
final _that = this;
switch (_that) {
case _AskTurnEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String sessionId,  String question,  AskTurnStatus status,  AskMode mode,  DateTime createdAt,  String? answer,  DateTime? envelopeOpenedAt,  DateTime? answeredAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AskTurnEntity() when $default != null:
return $default(_that.id,_that.sessionId,_that.question,_that.status,_that.mode,_that.createdAt,_that.answer,_that.envelopeOpenedAt,_that.answeredAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String sessionId,  String question,  AskTurnStatus status,  AskMode mode,  DateTime createdAt,  String? answer,  DateTime? envelopeOpenedAt,  DateTime? answeredAt)  $default,) {final _that = this;
switch (_that) {
case _AskTurnEntity():
return $default(_that.id,_that.sessionId,_that.question,_that.status,_that.mode,_that.createdAt,_that.answer,_that.envelopeOpenedAt,_that.answeredAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String sessionId,  String question,  AskTurnStatus status,  AskMode mode,  DateTime createdAt,  String? answer,  DateTime? envelopeOpenedAt,  DateTime? answeredAt)?  $default,) {final _that = this;
switch (_that) {
case _AskTurnEntity() when $default != null:
return $default(_that.id,_that.sessionId,_that.question,_that.status,_that.mode,_that.createdAt,_that.answer,_that.envelopeOpenedAt,_that.answeredAt);case _:
  return null;

}
}

}

/// @nodoc


class _AskTurnEntity implements AskTurnEntity {
  const _AskTurnEntity({required this.id, required this.sessionId, required this.question, required this.status, required this.mode, required this.createdAt, this.answer, this.envelopeOpenedAt, this.answeredAt});
  

@override final  String id;
@override final  String sessionId;
@override final  String question;
@override final  AskTurnStatus status;
@override final  AskMode mode;
@override final  DateTime createdAt;
@override final  String? answer;
@override final  DateTime? envelopeOpenedAt;
@override final  DateTime? answeredAt;

/// Create a copy of AskTurnEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AskTurnEntityCopyWith<_AskTurnEntity> get copyWith => __$AskTurnEntityCopyWithImpl<_AskTurnEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AskTurnEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.question, question) || other.question == question)&&(identical(other.status, status) || other.status == status)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.answer, answer) || other.answer == answer)&&(identical(other.envelopeOpenedAt, envelopeOpenedAt) || other.envelopeOpenedAt == envelopeOpenedAt)&&(identical(other.answeredAt, answeredAt) || other.answeredAt == answeredAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,sessionId,question,status,mode,createdAt,answer,envelopeOpenedAt,answeredAt);
}

@override
String toString() {
    return 'AskTurnEntity(id: $id, sessionId: $sessionId, question: $question, status: $status, mode: $mode, createdAt: $createdAt, answer: $answer, envelopeOpenedAt: $envelopeOpenedAt, answeredAt: $answeredAt)';
}


}

/// @nodoc
abstract mixin class _$AskTurnEntityCopyWith<$Res> implements $AskTurnEntityCopyWith<$Res> {
  factory _$AskTurnEntityCopyWith(_AskTurnEntity value, $Res Function(_AskTurnEntity) _then) = __$AskTurnEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String sessionId, String question, AskTurnStatus status, AskMode mode, DateTime createdAt, String? answer, DateTime? envelopeOpenedAt, DateTime? answeredAt
});




}
/// @nodoc
class __$AskTurnEntityCopyWithImpl<$Res>
    implements _$AskTurnEntityCopyWith<$Res> {
  __$AskTurnEntityCopyWithImpl(this._self, this._then);

  final _AskTurnEntity _self;
  final $Res Function(_AskTurnEntity) _then;

/// Create a copy of AskTurnEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sessionId = null,Object? question = null,Object? status = null,Object? mode = null,Object? createdAt = null,Object? answer = freezed,Object? envelopeOpenedAt = freezed,Object? answeredAt = freezed,}) {
  return _then(_AskTurnEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AskTurnStatus,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AskMode,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,answer: freezed == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as String?,envelopeOpenedAt: freezed == envelopeOpenedAt ? _self.envelopeOpenedAt : envelopeOpenedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,answeredAt: freezed == answeredAt ? _self.answeredAt : answeredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
