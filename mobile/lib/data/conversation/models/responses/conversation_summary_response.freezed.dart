// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_summary_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ConversationSummaryResponse {

/// Stable conversation identifier returned under `id`.
 String get id;/// User-visible conversation title returned under `title`.
 String get title;/// Latest message preview returned under `latestMessagePreview`.
 String get latestMessagePreview;/// Latest generation lifecycle (`queued`, `generating`, `completed`, or
/// `failed`); unknown state-machine values fail fast.
 ConversationGenerationStatus get latestGenerationStatus;/// Whether the latest assistant reply is unread under `hasUnreadReply`.
 bool get hasUnreadReply;/// Latest message timestamp in ISO-8601 form under `lastMessageAt`.
 DateTime get lastMessageAt;/// Conversation creation timestamp in ISO-8601 form under `createdAt`.
 DateTime get createdAt;
/// Create a copy of ConversationSummaryResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationSummaryResponseCopyWith<ConversationSummaryResponse> get copyWith => _$ConversationSummaryResponseCopyWithImpl<ConversationSummaryResponse>(this as ConversationSummaryResponse, _$identity);

  /// Serializes this ConversationSummaryResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ConversationSummaryResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationSummaryResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.latestMessagePreview, _this.latestMessagePreview) || other.latestMessagePreview == _this.latestMessagePreview)&&(identical(other.latestGenerationStatus, _this.latestGenerationStatus) || other.latestGenerationStatus == _this.latestGenerationStatus)&&(identical(other.hasUnreadReply, _this.hasUnreadReply) || other.hasUnreadReply == _this.hasUnreadReply)&&(identical(other.lastMessageAt, _this.lastMessageAt) || other.lastMessageAt == _this.lastMessageAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ConversationSummaryResponse;
  return Object.hash(runtimeType,_this.id,_this.title,_this.latestMessagePreview,_this.latestGenerationStatus,_this.hasUnreadReply,_this.lastMessageAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as ConversationSummaryResponse;
  return 'ConversationSummaryResponse(id: ${_this.id}, title: ${_this.title}, latestMessagePreview: ${_this.latestMessagePreview}, latestGenerationStatus: ${_this.latestGenerationStatus}, hasUnreadReply: ${_this.hasUnreadReply}, lastMessageAt: ${_this.lastMessageAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ConversationSummaryResponseCopyWith<$Res>  {
  factory $ConversationSummaryResponseCopyWith(ConversationSummaryResponse value, $Res Function(ConversationSummaryResponse) _then) = _$ConversationSummaryResponseCopyWithImpl;
@useResult
$Res call({
 String id, String title, String latestMessagePreview, ConversationGenerationStatus latestGenerationStatus, bool hasUnreadReply, DateTime lastMessageAt, DateTime createdAt
});




}
/// @nodoc
class _$ConversationSummaryResponseCopyWithImpl<$Res>
    implements $ConversationSummaryResponseCopyWith<$Res> {
  _$ConversationSummaryResponseCopyWithImpl(this._self, this._then);

  final ConversationSummaryResponse _self;
  final $Res Function(ConversationSummaryResponse) _then;

/// Create a copy of ConversationSummaryResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? latestMessagePreview = null,Object? latestGenerationStatus = null,Object? hasUnreadReply = null,Object? lastMessageAt = null,Object? createdAt = null,}) {
  return _then(ConversationSummaryResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,latestMessagePreview: null == latestMessagePreview ? _self.latestMessagePreview : latestMessagePreview // ignore: cast_nullable_to_non_nullable
as String,latestGenerationStatus: null == latestGenerationStatus ? _self.latestGenerationStatus : latestGenerationStatus // ignore: cast_nullable_to_non_nullable
as ConversationGenerationStatus,hasUnreadReply: null == hasUnreadReply ? _self.hasUnreadReply : hasUnreadReply // ignore: cast_nullable_to_non_nullable
as bool,lastMessageAt: null == lastMessageAt ? _self.lastMessageAt : lastMessageAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ConversationSummaryResponse].
extension ConversationSummaryResponsePatterns on ConversationSummaryResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationSummaryResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationSummaryResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationSummaryResponse value)  $default,){
final _that = this;
switch (_that) {
case _ConversationSummaryResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationSummaryResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationSummaryResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String latestMessagePreview,  ConversationGenerationStatus latestGenerationStatus,  bool hasUnreadReply,  DateTime lastMessageAt,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationSummaryResponse() when $default != null:
return $default(_that.id,_that.title,_that.latestMessagePreview,_that.latestGenerationStatus,_that.hasUnreadReply,_that.lastMessageAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String latestMessagePreview,  ConversationGenerationStatus latestGenerationStatus,  bool hasUnreadReply,  DateTime lastMessageAt,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _ConversationSummaryResponse():
return $default(_that.id,_that.title,_that.latestMessagePreview,_that.latestGenerationStatus,_that.hasUnreadReply,_that.lastMessageAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String latestMessagePreview,  ConversationGenerationStatus latestGenerationStatus,  bool hasUnreadReply,  DateTime lastMessageAt,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _ConversationSummaryResponse() when $default != null:
return $default(_that.id,_that.title,_that.latestMessagePreview,_that.latestGenerationStatus,_that.hasUnreadReply,_that.lastMessageAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ConversationSummaryResponse implements ConversationSummaryResponse {
  const _ConversationSummaryResponse({required this.id, required this.title, required this.latestMessagePreview, required this.latestGenerationStatus, required this.hasUnreadReply, required this.lastMessageAt, required this.createdAt});
  factory _ConversationSummaryResponse.fromJson(Map<String, dynamic> json) => _$ConversationSummaryResponseFromJson(json);

/// Stable conversation identifier returned under `id`.
@override final  String id;
/// User-visible conversation title returned under `title`.
@override final  String title;
/// Latest message preview returned under `latestMessagePreview`.
@override final  String latestMessagePreview;
/// Latest generation lifecycle (`queued`, `generating`, `completed`, or
/// `failed`); unknown state-machine values fail fast.
@override final  ConversationGenerationStatus latestGenerationStatus;
/// Whether the latest assistant reply is unread under `hasUnreadReply`.
@override final  bool hasUnreadReply;
/// Latest message timestamp in ISO-8601 form under `lastMessageAt`.
@override final  DateTime lastMessageAt;
/// Conversation creation timestamp in ISO-8601 form under `createdAt`.
@override final  DateTime createdAt;

/// Create a copy of ConversationSummaryResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationSummaryResponseCopyWith<_ConversationSummaryResponse> get copyWith => __$ConversationSummaryResponseCopyWithImpl<_ConversationSummaryResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConversationSummaryResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationSummaryResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.latestMessagePreview, latestMessagePreview) || other.latestMessagePreview == latestMessagePreview)&&(identical(other.latestGenerationStatus, latestGenerationStatus) || other.latestGenerationStatus == latestGenerationStatus)&&(identical(other.hasUnreadReply, hasUnreadReply) || other.hasUnreadReply == hasUnreadReply)&&(identical(other.lastMessageAt, lastMessageAt) || other.lastMessageAt == lastMessageAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,latestMessagePreview,latestGenerationStatus,hasUnreadReply,lastMessageAt,createdAt);
}

@override
String toString() {
    return 'ConversationSummaryResponse(id: $id, title: $title, latestMessagePreview: $latestMessagePreview, latestGenerationStatus: $latestGenerationStatus, hasUnreadReply: $hasUnreadReply, lastMessageAt: $lastMessageAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ConversationSummaryResponseCopyWith<$Res> implements $ConversationSummaryResponseCopyWith<$Res> {
  factory _$ConversationSummaryResponseCopyWith(_ConversationSummaryResponse value, $Res Function(_ConversationSummaryResponse) _then) = __$ConversationSummaryResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String latestMessagePreview, ConversationGenerationStatus latestGenerationStatus, bool hasUnreadReply, DateTime lastMessageAt, DateTime createdAt
});




}
/// @nodoc
class __$ConversationSummaryResponseCopyWithImpl<$Res>
    implements _$ConversationSummaryResponseCopyWith<$Res> {
  __$ConversationSummaryResponseCopyWithImpl(this._self, this._then);

  final _ConversationSummaryResponse _self;
  final $Res Function(_ConversationSummaryResponse) _then;

/// Create a copy of ConversationSummaryResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? latestMessagePreview = null,Object? latestGenerationStatus = null,Object? hasUnreadReply = null,Object? lastMessageAt = null,Object? createdAt = null,}) {
  return _then(_ConversationSummaryResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,latestMessagePreview: null == latestMessagePreview ? _self.latestMessagePreview : latestMessagePreview // ignore: cast_nullable_to_non_nullable
as String,latestGenerationStatus: null == latestGenerationStatus ? _self.latestGenerationStatus : latestGenerationStatus // ignore: cast_nullable_to_non_nullable
as ConversationGenerationStatus,hasUnreadReply: null == hasUnreadReply ? _self.hasUnreadReply : hasUnreadReply // ignore: cast_nullable_to_non_nullable
as bool,lastMessageAt: null == lastMessageAt ? _self.lastMessageAt : lastMessageAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
