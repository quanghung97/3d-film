// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_badge_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NotificationBadgeResponse {

/// Number of unread in-app notifications from the `unread_count` wire key.
@JsonKey(name: 'unread_count') int get unreadCount;
/// Create a copy of NotificationBadgeResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationBadgeResponseCopyWith<NotificationBadgeResponse> get copyWith => _$NotificationBadgeResponseCopyWithImpl<NotificationBadgeResponse>(this as NotificationBadgeResponse, _$identity);

  /// Serializes this NotificationBadgeResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationBadgeResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationBadgeResponse&&(identical(other.unreadCount, _this.unreadCount) || other.unreadCount == _this.unreadCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationBadgeResponse;
  return Object.hash(runtimeType,_this.unreadCount);
}

@override
String toString() {
  final _this = this as NotificationBadgeResponse;
  return 'NotificationBadgeResponse(unreadCount: ${_this.unreadCount})';
}


}

/// @nodoc
abstract mixin class $NotificationBadgeResponseCopyWith<$Res>  {
  factory $NotificationBadgeResponseCopyWith(NotificationBadgeResponse value, $Res Function(NotificationBadgeResponse) _then) = _$NotificationBadgeResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'unread_count') int unreadCount
});




}
/// @nodoc
class _$NotificationBadgeResponseCopyWithImpl<$Res>
    implements $NotificationBadgeResponseCopyWith<$Res> {
  _$NotificationBadgeResponseCopyWithImpl(this._self, this._then);

  final NotificationBadgeResponse _self;
  final $Res Function(NotificationBadgeResponse) _then;

/// Create a copy of NotificationBadgeResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? unreadCount = null,}) {
  return _then(NotificationBadgeResponse(
unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationBadgeResponse].
extension NotificationBadgeResponsePatterns on NotificationBadgeResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationBadgeResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationBadgeResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationBadgeResponse value)  $default,){
final _that = this;
switch (_that) {
case _NotificationBadgeResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationBadgeResponse value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationBadgeResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'unread_count')  int unreadCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationBadgeResponse() when $default != null:
return $default(_that.unreadCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'unread_count')  int unreadCount)  $default,) {final _that = this;
switch (_that) {
case _NotificationBadgeResponse():
return $default(_that.unreadCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'unread_count')  int unreadCount)?  $default,) {final _that = this;
switch (_that) {
case _NotificationBadgeResponse() when $default != null:
return $default(_that.unreadCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NotificationBadgeResponse implements NotificationBadgeResponse {
  const _NotificationBadgeResponse({@JsonKey(name: 'unread_count') required this.unreadCount});
  factory _NotificationBadgeResponse.fromJson(Map<String, dynamic> json) => _$NotificationBadgeResponseFromJson(json);

/// Number of unread in-app notifications from the `unread_count` wire key.
@override@JsonKey(name: 'unread_count') final  int unreadCount;

/// Create a copy of NotificationBadgeResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationBadgeResponseCopyWith<_NotificationBadgeResponse> get copyWith => __$NotificationBadgeResponseCopyWithImpl<_NotificationBadgeResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationBadgeResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationBadgeResponse&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,unreadCount);
}

@override
String toString() {
    return 'NotificationBadgeResponse(unreadCount: $unreadCount)';
}


}

/// @nodoc
abstract mixin class _$NotificationBadgeResponseCopyWith<$Res> implements $NotificationBadgeResponseCopyWith<$Res> {
  factory _$NotificationBadgeResponseCopyWith(_NotificationBadgeResponse value, $Res Function(_NotificationBadgeResponse) _then) = __$NotificationBadgeResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'unread_count') int unreadCount
});




}
/// @nodoc
class __$NotificationBadgeResponseCopyWithImpl<$Res>
    implements _$NotificationBadgeResponseCopyWith<$Res> {
  __$NotificationBadgeResponseCopyWithImpl(this._self, this._then);

  final _NotificationBadgeResponse _self;
  final $Res Function(_NotificationBadgeResponse) _then;

/// Create a copy of NotificationBadgeResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? unreadCount = null,}) {
  return _then(_NotificationBadgeResponse(
unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
