// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_preferences_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NotificationPreferencesResponse {

/// Whether backend FCM delivery is enabled for the account.
@JsonKey(name: 'push_notifications_enabled') bool get pushNotificationsEnabled;
/// Create a copy of NotificationPreferencesResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationPreferencesResponseCopyWith<NotificationPreferencesResponse> get copyWith => _$NotificationPreferencesResponseCopyWithImpl<NotificationPreferencesResponse>(this as NotificationPreferencesResponse, _$identity);

  /// Serializes this NotificationPreferencesResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationPreferencesResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationPreferencesResponse&&(identical(other.pushNotificationsEnabled, _this.pushNotificationsEnabled) || other.pushNotificationsEnabled == _this.pushNotificationsEnabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationPreferencesResponse;
  return Object.hash(runtimeType,_this.pushNotificationsEnabled);
}

@override
String toString() {
  final _this = this as NotificationPreferencesResponse;
  return 'NotificationPreferencesResponse(pushNotificationsEnabled: ${_this.pushNotificationsEnabled})';
}


}

/// @nodoc
abstract mixin class $NotificationPreferencesResponseCopyWith<$Res>  {
  factory $NotificationPreferencesResponseCopyWith(NotificationPreferencesResponse value, $Res Function(NotificationPreferencesResponse) _then) = _$NotificationPreferencesResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'push_notifications_enabled') bool pushNotificationsEnabled
});




}
/// @nodoc
class _$NotificationPreferencesResponseCopyWithImpl<$Res>
    implements $NotificationPreferencesResponseCopyWith<$Res> {
  _$NotificationPreferencesResponseCopyWithImpl(this._self, this._then);

  final NotificationPreferencesResponse _self;
  final $Res Function(NotificationPreferencesResponse) _then;

/// Create a copy of NotificationPreferencesResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pushNotificationsEnabled = null,}) {
  return _then(NotificationPreferencesResponse(
pushNotificationsEnabled: null == pushNotificationsEnabled ? _self.pushNotificationsEnabled : pushNotificationsEnabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationPreferencesResponse].
extension NotificationPreferencesResponsePatterns on NotificationPreferencesResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationPreferencesResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationPreferencesResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationPreferencesResponse value)  $default,){
final _that = this;
switch (_that) {
case _NotificationPreferencesResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationPreferencesResponse value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationPreferencesResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'push_notifications_enabled')  bool pushNotificationsEnabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationPreferencesResponse() when $default != null:
return $default(_that.pushNotificationsEnabled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'push_notifications_enabled')  bool pushNotificationsEnabled)  $default,) {final _that = this;
switch (_that) {
case _NotificationPreferencesResponse():
return $default(_that.pushNotificationsEnabled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'push_notifications_enabled')  bool pushNotificationsEnabled)?  $default,) {final _that = this;
switch (_that) {
case _NotificationPreferencesResponse() when $default != null:
return $default(_that.pushNotificationsEnabled);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NotificationPreferencesResponse implements NotificationPreferencesResponse {
  const _NotificationPreferencesResponse({@JsonKey(name: 'push_notifications_enabled') required this.pushNotificationsEnabled});
  factory _NotificationPreferencesResponse.fromJson(Map<String, dynamic> json) => _$NotificationPreferencesResponseFromJson(json);

/// Whether backend FCM delivery is enabled for the account.
@override@JsonKey(name: 'push_notifications_enabled') final  bool pushNotificationsEnabled;

/// Create a copy of NotificationPreferencesResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationPreferencesResponseCopyWith<_NotificationPreferencesResponse> get copyWith => __$NotificationPreferencesResponseCopyWithImpl<_NotificationPreferencesResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationPreferencesResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationPreferencesResponse&&(identical(other.pushNotificationsEnabled, pushNotificationsEnabled) || other.pushNotificationsEnabled == pushNotificationsEnabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,pushNotificationsEnabled);
}

@override
String toString() {
    return 'NotificationPreferencesResponse(pushNotificationsEnabled: $pushNotificationsEnabled)';
}


}

/// @nodoc
abstract mixin class _$NotificationPreferencesResponseCopyWith<$Res> implements $NotificationPreferencesResponseCopyWith<$Res> {
  factory _$NotificationPreferencesResponseCopyWith(_NotificationPreferencesResponse value, $Res Function(_NotificationPreferencesResponse) _then) = __$NotificationPreferencesResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'push_notifications_enabled') bool pushNotificationsEnabled
});




}
/// @nodoc
class __$NotificationPreferencesResponseCopyWithImpl<$Res>
    implements _$NotificationPreferencesResponseCopyWith<$Res> {
  __$NotificationPreferencesResponseCopyWithImpl(this._self, this._then);

  final _NotificationPreferencesResponse _self;
  final $Res Function(_NotificationPreferencesResponse) _then;

/// Create a copy of NotificationPreferencesResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pushNotificationsEnabled = null,}) {
  return _then(_NotificationPreferencesResponse(
pushNotificationsEnabled: null == pushNotificationsEnabled ? _self.pushNotificationsEnabled : pushNotificationsEnabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
