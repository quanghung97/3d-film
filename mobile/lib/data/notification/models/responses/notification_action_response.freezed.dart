// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_action_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NotificationActionResponse {

/// Action schema version; this client executes version 1 only.
 int get version;/// Prepared destination; newer types decode to a safe no-op.
@JsonKey(unknownEnumValue: NotificationActionType.unknown) NotificationActionType get type;/// Conversation associated with Letters; never opened on arrival.
 String? get conversationId;/// Synastry turn to focus in its Letters inbox, when supplied.
 String? get turnId;/// Localized, editable Dasha question; never automatically submitted.
 String? get question;/// Frozen Home card for the detail, independent of the current Home feed.
 UpcomingTransitCardResponse? get transitSnapshot;/// Astrology system used to prepare the snapshot and question.
@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) AstrologyMode? get mode;
/// Create a copy of NotificationActionResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationActionResponseCopyWith<NotificationActionResponse> get copyWith => _$NotificationActionResponseCopyWithImpl<NotificationActionResponse>(this as NotificationActionResponse, _$identity);

  /// Serializes this NotificationActionResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationActionResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationActionResponse&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.conversationId, _this.conversationId) || other.conversationId == _this.conversationId)&&(identical(other.turnId, _this.turnId) || other.turnId == _this.turnId)&&(identical(other.question, _this.question) || other.question == _this.question)&&(identical(other.transitSnapshot, _this.transitSnapshot) || other.transitSnapshot == _this.transitSnapshot)&&(identical(other.mode, _this.mode) || other.mode == _this.mode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationActionResponse;
  return Object.hash(runtimeType,_this.version,_this.type,_this.conversationId,_this.turnId,_this.question,_this.transitSnapshot,_this.mode);
}

@override
String toString() {
  final _this = this as NotificationActionResponse;
  return 'NotificationActionResponse(version: ${_this.version}, type: ${_this.type}, conversationId: ${_this.conversationId}, turnId: ${_this.turnId}, question: ${_this.question}, transitSnapshot: ${_this.transitSnapshot}, mode: ${_this.mode})';
}


}

/// @nodoc
abstract mixin class $NotificationActionResponseCopyWith<$Res>  {
  factory $NotificationActionResponseCopyWith(NotificationActionResponse value, $Res Function(NotificationActionResponse) _then) = _$NotificationActionResponseCopyWithImpl;
@useResult
$Res call({
 int version,@JsonKey(unknownEnumValue: NotificationActionType.unknown) NotificationActionType type, String? conversationId, String? turnId, String? question, UpcomingTransitCardResponse? transitSnapshot,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) AstrologyMode? mode
});


$UpcomingTransitCardResponseCopyWith<$Res>? get transitSnapshot;

}
/// @nodoc
class _$NotificationActionResponseCopyWithImpl<$Res>
    implements $NotificationActionResponseCopyWith<$Res> {
  _$NotificationActionResponseCopyWithImpl(this._self, this._then);

  final NotificationActionResponse _self;
  final $Res Function(NotificationActionResponse) _then;

/// Create a copy of NotificationActionResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? type = null,Object? conversationId = freezed,Object? turnId = freezed,Object? question = freezed,Object? transitSnapshot = freezed,Object? mode = freezed,}) {
  return _then(NotificationActionResponse(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as NotificationActionType,conversationId: freezed == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String?,turnId: freezed == turnId ? _self.turnId : turnId // ignore: cast_nullable_to_non_nullable
as String?,question: freezed == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String?,transitSnapshot: freezed == transitSnapshot ? _self.transitSnapshot : transitSnapshot // ignore: cast_nullable_to_non_nullable
as UpcomingTransitCardResponse?,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode?,
  ));
}
/// Create a copy of NotificationActionResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UpcomingTransitCardResponseCopyWith<$Res>? get transitSnapshot {
    if (_self.transitSnapshot == null) {
    return null;
  }

  return $UpcomingTransitCardResponseCopyWith<$Res>(_self.transitSnapshot!, (value) {
    return _then(_self.copyWith(transitSnapshot: value));
  });
}
}


/// Adds pattern-matching-related methods to [NotificationActionResponse].
extension NotificationActionResponsePatterns on NotificationActionResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationActionResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationActionResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationActionResponse value)  $default,){
final _that = this;
switch (_that) {
case _NotificationActionResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationActionResponse value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationActionResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int version, @JsonKey(unknownEnumValue: NotificationActionType.unknown)  NotificationActionType type,  String? conversationId,  String? turnId,  String? question,  UpcomingTransitCardResponse? transitSnapshot, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  AstrologyMode? mode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationActionResponse() when $default != null:
return $default(_that.version,_that.type,_that.conversationId,_that.turnId,_that.question,_that.transitSnapshot,_that.mode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int version, @JsonKey(unknownEnumValue: NotificationActionType.unknown)  NotificationActionType type,  String? conversationId,  String? turnId,  String? question,  UpcomingTransitCardResponse? transitSnapshot, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  AstrologyMode? mode)  $default,) {final _that = this;
switch (_that) {
case _NotificationActionResponse():
return $default(_that.version,_that.type,_that.conversationId,_that.turnId,_that.question,_that.transitSnapshot,_that.mode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int version, @JsonKey(unknownEnumValue: NotificationActionType.unknown)  NotificationActionType type,  String? conversationId,  String? turnId,  String? question,  UpcomingTransitCardResponse? transitSnapshot, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  AstrologyMode? mode)?  $default,) {final _that = this;
switch (_that) {
case _NotificationActionResponse() when $default != null:
return $default(_that.version,_that.type,_that.conversationId,_that.turnId,_that.question,_that.transitSnapshot,_that.mode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NotificationActionResponse implements NotificationActionResponse {
  const _NotificationActionResponse({required this.version, @JsonKey(unknownEnumValue: NotificationActionType.unknown) required this.type, this.conversationId, this.turnId, this.question, this.transitSnapshot, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.mode});
  factory _NotificationActionResponse.fromJson(Map<String, dynamic> json) => _$NotificationActionResponseFromJson(json);

/// Action schema version; this client executes version 1 only.
@override final  int version;
/// Prepared destination; newer types decode to a safe no-op.
@override@JsonKey(unknownEnumValue: NotificationActionType.unknown) final  NotificationActionType type;
/// Conversation associated with Letters; never opened on arrival.
@override final  String? conversationId;
/// Synastry turn to focus in its Letters inbox, when supplied.
@override final  String? turnId;
/// Localized, editable Dasha question; never automatically submitted.
@override final  String? question;
/// Frozen Home card for the detail, independent of the current Home feed.
@override final  UpcomingTransitCardResponse? transitSnapshot;
/// Astrology system used to prepare the snapshot and question.
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  AstrologyMode? mode;

/// Create a copy of NotificationActionResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationActionResponseCopyWith<_NotificationActionResponse> get copyWith => __$NotificationActionResponseCopyWithImpl<_NotificationActionResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationActionResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationActionResponse&&(identical(other.version, version) || other.version == version)&&(identical(other.type, type) || other.type == type)&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId)&&(identical(other.turnId, turnId) || other.turnId == turnId)&&(identical(other.question, question) || other.question == question)&&(identical(other.transitSnapshot, transitSnapshot) || other.transitSnapshot == transitSnapshot)&&(identical(other.mode, mode) || other.mode == mode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,version,type,conversationId,turnId,question,transitSnapshot,mode);
}

@override
String toString() {
    return 'NotificationActionResponse(version: $version, type: $type, conversationId: $conversationId, turnId: $turnId, question: $question, transitSnapshot: $transitSnapshot, mode: $mode)';
}


}

/// @nodoc
abstract mixin class _$NotificationActionResponseCopyWith<$Res> implements $NotificationActionResponseCopyWith<$Res> {
  factory _$NotificationActionResponseCopyWith(_NotificationActionResponse value, $Res Function(_NotificationActionResponse) _then) = __$NotificationActionResponseCopyWithImpl;
@override @useResult
$Res call({
 int version,@JsonKey(unknownEnumValue: NotificationActionType.unknown) NotificationActionType type, String? conversationId, String? turnId, String? question, UpcomingTransitCardResponse? transitSnapshot,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) AstrologyMode? mode
});


@override $UpcomingTransitCardResponseCopyWith<$Res>? get transitSnapshot;

}
/// @nodoc
class __$NotificationActionResponseCopyWithImpl<$Res>
    implements _$NotificationActionResponseCopyWith<$Res> {
  __$NotificationActionResponseCopyWithImpl(this._self, this._then);

  final _NotificationActionResponse _self;
  final $Res Function(_NotificationActionResponse) _then;

/// Create a copy of NotificationActionResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? type = null,Object? conversationId = freezed,Object? turnId = freezed,Object? question = freezed,Object? transitSnapshot = freezed,Object? mode = freezed,}) {
  return _then(_NotificationActionResponse(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as NotificationActionType,conversationId: freezed == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String?,turnId: freezed == turnId ? _self.turnId : turnId // ignore: cast_nullable_to_non_nullable
as String?,question: freezed == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String?,transitSnapshot: freezed == transitSnapshot ? _self.transitSnapshot : transitSnapshot // ignore: cast_nullable_to_non_nullable
as UpcomingTransitCardResponse?,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode?,
  ));
}

/// Create a copy of NotificationActionResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UpcomingTransitCardResponseCopyWith<$Res>? get transitSnapshot {
    if (_self.transitSnapshot == null) {
    return null;
  }

  return $UpcomingTransitCardResponseCopyWith<$Res>(_self.transitSnapshot!, (value) {
    return _then(_self.copyWith(transitSnapshot: value));
  });
}
}

// dart format on
