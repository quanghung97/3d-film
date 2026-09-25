// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NotificationResponse {

/// Stable notification identifier returned under the `id` wire key.
 String get id;/// Notification category returned under the `type` wire key; an
/// unrecognised value decodes to [NotificationType.unknown] instead of
/// throwing.
@JsonKey(unknownEnumValue: NotificationType.unknown) NotificationType get type;/// Notification headline returned under the `title` wire key.
 String get title;/// Notification body text returned under the `body` wire key.
 String get body;/// Creation timestamp returned under the `created_at` wire key.
@JsonKey(name: 'created_at') DateTime get createdAt;/// Arbitrary payload returned under the `data` wire key; absent for most
/// notifications.
 Map<String, dynamic>? get data;/// Read timestamp returned under the `read_at` wire key; null until the
/// user marks the notification read.
@JsonKey(name: 'read_at') DateTime? get readAt;/// Delivery timestamp returned under the `sent_at` wire key; null if not
/// yet sent.
@JsonKey(name: 'sent_at') DateTime? get sentAt;
/// Create a copy of NotificationResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationResponseCopyWith<NotificationResponse> get copyWith => _$NotificationResponseCopyWithImpl<NotificationResponse>(this as NotificationResponse, _$identity);

  /// Serializes this NotificationResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&const DeepCollectionEquality().equals(other.data, _this.data)&&(identical(other.readAt, _this.readAt) || other.readAt == _this.readAt)&&(identical(other.sentAt, _this.sentAt) || other.sentAt == _this.sentAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationResponse;
  return Object.hash(runtimeType,_this.id,_this.type,_this.title,_this.body,_this.createdAt,const DeepCollectionEquality().hash(_this.data),_this.readAt,_this.sentAt);
}

@override
String toString() {
  final _this = this as NotificationResponse;
  return 'NotificationResponse(id: ${_this.id}, type: ${_this.type}, title: ${_this.title}, body: ${_this.body}, createdAt: ${_this.createdAt}, data: ${_this.data}, readAt: ${_this.readAt}, sentAt: ${_this.sentAt})';
}


}

/// @nodoc
abstract mixin class $NotificationResponseCopyWith<$Res>  {
  factory $NotificationResponseCopyWith(NotificationResponse value, $Res Function(NotificationResponse) _then) = _$NotificationResponseCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(unknownEnumValue: NotificationType.unknown) NotificationType type, String title, String body,@JsonKey(name: 'created_at') DateTime createdAt, Map<String, dynamic>? data,@JsonKey(name: 'read_at') DateTime? readAt,@JsonKey(name: 'sent_at') DateTime? sentAt
});




}
/// @nodoc
class _$NotificationResponseCopyWithImpl<$Res>
    implements $NotificationResponseCopyWith<$Res> {
  _$NotificationResponseCopyWithImpl(this._self, this._then);

  final NotificationResponse _self;
  final $Res Function(NotificationResponse) _then;

/// Create a copy of NotificationResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? title = null,Object? body = null,Object? createdAt = null,Object? data = freezed,Object? readAt = freezed,Object? sentAt = freezed,}) {
  return _then(NotificationResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as NotificationType,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,readAt: freezed == readAt ? _self.readAt : readAt // ignore: cast_nullable_to_non_nullable
as DateTime?,sentAt: freezed == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationResponse].
extension NotificationResponsePatterns on NotificationResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationResponse value)  $default,){
final _that = this;
switch (_that) {
case _NotificationResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationResponse value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(unknownEnumValue: NotificationType.unknown)  NotificationType type,  String title,  String body, @JsonKey(name: 'created_at')  DateTime createdAt,  Map<String, dynamic>? data, @JsonKey(name: 'read_at')  DateTime? readAt, @JsonKey(name: 'sent_at')  DateTime? sentAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationResponse() when $default != null:
return $default(_that.id,_that.type,_that.title,_that.body,_that.createdAt,_that.data,_that.readAt,_that.sentAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(unknownEnumValue: NotificationType.unknown)  NotificationType type,  String title,  String body, @JsonKey(name: 'created_at')  DateTime createdAt,  Map<String, dynamic>? data, @JsonKey(name: 'read_at')  DateTime? readAt, @JsonKey(name: 'sent_at')  DateTime? sentAt)  $default,) {final _that = this;
switch (_that) {
case _NotificationResponse():
return $default(_that.id,_that.type,_that.title,_that.body,_that.createdAt,_that.data,_that.readAt,_that.sentAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(unknownEnumValue: NotificationType.unknown)  NotificationType type,  String title,  String body, @JsonKey(name: 'created_at')  DateTime createdAt,  Map<String, dynamic>? data, @JsonKey(name: 'read_at')  DateTime? readAt, @JsonKey(name: 'sent_at')  DateTime? sentAt)?  $default,) {final _that = this;
switch (_that) {
case _NotificationResponse() when $default != null:
return $default(_that.id,_that.type,_that.title,_that.body,_that.createdAt,_that.data,_that.readAt,_that.sentAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NotificationResponse implements NotificationResponse {
  const _NotificationResponse({required this.id, @JsonKey(unknownEnumValue: NotificationType.unknown) required this.type, required this.title, required this.body, @JsonKey(name: 'created_at') required this.createdAt,  Map<String, dynamic>? data, @JsonKey(name: 'read_at') this.readAt, @JsonKey(name: 'sent_at') this.sentAt}): _data = data;
  factory _NotificationResponse.fromJson(Map<String, dynamic> json) => _$NotificationResponseFromJson(json);

/// Stable notification identifier returned under the `id` wire key.
@override final  String id;
/// Notification category returned under the `type` wire key; an
/// unrecognised value decodes to [NotificationType.unknown] instead of
/// throwing.
@override@JsonKey(unknownEnumValue: NotificationType.unknown) final  NotificationType type;
/// Notification headline returned under the `title` wire key.
@override final  String title;
/// Notification body text returned under the `body` wire key.
@override final  String body;
/// Creation timestamp returned under the `created_at` wire key.
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
/// Arbitrary payload returned under the `data` wire key; absent for most
/// notifications.
 final  Map<String, dynamic>? _data;
/// Arbitrary payload returned under the `data` wire key; absent for most
/// notifications.
@override Map<String, dynamic>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableMapView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

/// Read timestamp returned under the `read_at` wire key; null until the
/// user marks the notification read.
@override@JsonKey(name: 'read_at') final  DateTime? readAt;
/// Delivery timestamp returned under the `sent_at` wire key; null if not
/// yet sent.
@override@JsonKey(name: 'sent_at') final  DateTime? sentAt;

/// Create a copy of NotificationResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationResponseCopyWith<_NotificationResponse> get copyWith => __$NotificationResponseCopyWithImpl<_NotificationResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&const DeepCollectionEquality().equals(other.data, _data)&&(identical(other.readAt, readAt) || other.readAt == readAt)&&(identical(other.sentAt, sentAt) || other.sentAt == sentAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,title,body,createdAt,const DeepCollectionEquality().hash(_data),readAt,sentAt);
}

@override
String toString() {
    return 'NotificationResponse(id: $id, type: $type, title: $title, body: $body, createdAt: $createdAt, data: $data, readAt: $readAt, sentAt: $sentAt)';
}


}

/// @nodoc
abstract mixin class _$NotificationResponseCopyWith<$Res> implements $NotificationResponseCopyWith<$Res> {
  factory _$NotificationResponseCopyWith(_NotificationResponse value, $Res Function(_NotificationResponse) _then) = __$NotificationResponseCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(unknownEnumValue: NotificationType.unknown) NotificationType type, String title, String body,@JsonKey(name: 'created_at') DateTime createdAt, Map<String, dynamic>? data,@JsonKey(name: 'read_at') DateTime? readAt,@JsonKey(name: 'sent_at') DateTime? sentAt
});




}
/// @nodoc
class __$NotificationResponseCopyWithImpl<$Res>
    implements _$NotificationResponseCopyWith<$Res> {
  __$NotificationResponseCopyWithImpl(this._self, this._then);

  final _NotificationResponse _self;
  final $Res Function(_NotificationResponse) _then;

/// Create a copy of NotificationResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? title = null,Object? body = null,Object? createdAt = null,Object? data = freezed,Object? readAt = freezed,Object? sentAt = freezed,}) {
  return _then(_NotificationResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as NotificationType,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,readAt: freezed == readAt ? _self.readAt : readAt // ignore: cast_nullable_to_non_nullable
as DateTime?,sentAt: freezed == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
