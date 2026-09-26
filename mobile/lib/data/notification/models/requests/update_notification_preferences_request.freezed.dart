// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_notification_preferences_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateNotificationPreferencesRequest {

/// App-level push opt-in sent under `push_notifications_enabled`.
@JsonKey(name: 'push_notifications_enabled') bool get pushNotificationsEnabled;
/// Create a copy of UpdateNotificationPreferencesRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateNotificationPreferencesRequestCopyWith<UpdateNotificationPreferencesRequest> get copyWith => _$UpdateNotificationPreferencesRequestCopyWithImpl<UpdateNotificationPreferencesRequest>(this as UpdateNotificationPreferencesRequest, _$identity);

  /// Serializes this UpdateNotificationPreferencesRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpdateNotificationPreferencesRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateNotificationPreferencesRequest&&(identical(other.pushNotificationsEnabled, _this.pushNotificationsEnabled) || other.pushNotificationsEnabled == _this.pushNotificationsEnabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpdateNotificationPreferencesRequest;
  return Object.hash(runtimeType,_this.pushNotificationsEnabled);
}

@override
String toString() {
  final _this = this as UpdateNotificationPreferencesRequest;
  return 'UpdateNotificationPreferencesRequest(pushNotificationsEnabled: ${_this.pushNotificationsEnabled})';
}


}

/// @nodoc
abstract mixin class $UpdateNotificationPreferencesRequestCopyWith<$Res>  {
  factory $UpdateNotificationPreferencesRequestCopyWith(UpdateNotificationPreferencesRequest value, $Res Function(UpdateNotificationPreferencesRequest) _then) = _$UpdateNotificationPreferencesRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'push_notifications_enabled') bool pushNotificationsEnabled
});




}
/// @nodoc
class _$UpdateNotificationPreferencesRequestCopyWithImpl<$Res>
    implements $UpdateNotificationPreferencesRequestCopyWith<$Res> {
  _$UpdateNotificationPreferencesRequestCopyWithImpl(this._self, this._then);

  final UpdateNotificationPreferencesRequest _self;
  final $Res Function(UpdateNotificationPreferencesRequest) _then;

/// Create a copy of UpdateNotificationPreferencesRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pushNotificationsEnabled = null,}) {
  return _then(UpdateNotificationPreferencesRequest(
pushNotificationsEnabled: null == pushNotificationsEnabled ? _self.pushNotificationsEnabled : pushNotificationsEnabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [UpdateNotificationPreferencesRequest].
extension UpdateNotificationPreferencesRequestPatterns on UpdateNotificationPreferencesRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateNotificationPreferencesRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateNotificationPreferencesRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateNotificationPreferencesRequest value)  $default,){
final _that = this;
switch (_that) {
case _UpdateNotificationPreferencesRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateNotificationPreferencesRequest value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateNotificationPreferencesRequest() when $default != null:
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
case _UpdateNotificationPreferencesRequest() when $default != null:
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
case _UpdateNotificationPreferencesRequest():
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
case _UpdateNotificationPreferencesRequest() when $default != null:
return $default(_that.pushNotificationsEnabled);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpdateNotificationPreferencesRequest implements UpdateNotificationPreferencesRequest {
  const _UpdateNotificationPreferencesRequest({@JsonKey(name: 'push_notifications_enabled') required this.pushNotificationsEnabled});
  factory _UpdateNotificationPreferencesRequest.fromJson(Map<String, dynamic> json) => _$UpdateNotificationPreferencesRequestFromJson(json);

/// App-level push opt-in sent under `push_notifications_enabled`.
@override@JsonKey(name: 'push_notifications_enabled') final  bool pushNotificationsEnabled;

/// Create a copy of UpdateNotificationPreferencesRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateNotificationPreferencesRequestCopyWith<_UpdateNotificationPreferencesRequest> get copyWith => __$UpdateNotificationPreferencesRequestCopyWithImpl<_UpdateNotificationPreferencesRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateNotificationPreferencesRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateNotificationPreferencesRequest&&(identical(other.pushNotificationsEnabled, pushNotificationsEnabled) || other.pushNotificationsEnabled == pushNotificationsEnabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,pushNotificationsEnabled);
}

@override
String toString() {
    return 'UpdateNotificationPreferencesRequest(pushNotificationsEnabled: $pushNotificationsEnabled)';
}


}

/// @nodoc
abstract mixin class _$UpdateNotificationPreferencesRequestCopyWith<$Res> implements $UpdateNotificationPreferencesRequestCopyWith<$Res> {
  factory _$UpdateNotificationPreferencesRequestCopyWith(_UpdateNotificationPreferencesRequest value, $Res Function(_UpdateNotificationPreferencesRequest) _then) = __$UpdateNotificationPreferencesRequestCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'push_notifications_enabled') bool pushNotificationsEnabled
});




}
/// @nodoc
class __$UpdateNotificationPreferencesRequestCopyWithImpl<$Res>
    implements _$UpdateNotificationPreferencesRequestCopyWith<$Res> {
  __$UpdateNotificationPreferencesRequestCopyWithImpl(this._self, this._then);

  final _UpdateNotificationPreferencesRequest _self;
  final $Res Function(_UpdateNotificationPreferencesRequest) _then;

/// Create a copy of UpdateNotificationPreferencesRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pushNotificationsEnabled = null,}) {
  return _then(_UpdateNotificationPreferencesRequest(
pushNotificationsEnabled: null == pushNotificationsEnabled ? _self.pushNotificationsEnabled : pushNotificationsEnabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
