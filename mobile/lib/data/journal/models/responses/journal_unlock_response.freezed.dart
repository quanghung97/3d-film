// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal_unlock_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JournalUnlockResponse {

/// Always `true` on a 200 response under `unlocked`; a wrong PIN or a
/// locked journal never reaches this shape.
 bool get unlocked;/// Opaque UUID for the newly granted journal lease; optional for older servers.
 String? get leaseId;
/// Create a copy of JournalUnlockResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalUnlockResponseCopyWith<JournalUnlockResponse> get copyWith => _$JournalUnlockResponseCopyWithImpl<JournalUnlockResponse>(this as JournalUnlockResponse, _$identity);

  /// Serializes this JournalUnlockResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as JournalUnlockResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalUnlockResponse&&(identical(other.unlocked, _this.unlocked) || other.unlocked == _this.unlocked)&&(identical(other.leaseId, _this.leaseId) || other.leaseId == _this.leaseId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalUnlockResponse;
  return Object.hash(runtimeType,_this.unlocked,_this.leaseId);
}

@override
String toString() {
  final _this = this as JournalUnlockResponse;
  return 'JournalUnlockResponse(unlocked: ${_this.unlocked}, leaseId: ${_this.leaseId})';
}


}

/// @nodoc
abstract mixin class $JournalUnlockResponseCopyWith<$Res>  {
  factory $JournalUnlockResponseCopyWith(JournalUnlockResponse value, $Res Function(JournalUnlockResponse) _then) = _$JournalUnlockResponseCopyWithImpl;
@useResult
$Res call({
 bool unlocked, String? leaseId
});




}
/// @nodoc
class _$JournalUnlockResponseCopyWithImpl<$Res>
    implements $JournalUnlockResponseCopyWith<$Res> {
  _$JournalUnlockResponseCopyWithImpl(this._self, this._then);

  final JournalUnlockResponse _self;
  final $Res Function(JournalUnlockResponse) _then;

/// Create a copy of JournalUnlockResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? unlocked = null,Object? leaseId = freezed,}) {
  return _then(JournalUnlockResponse(
unlocked: null == unlocked ? _self.unlocked : unlocked // ignore: cast_nullable_to_non_nullable
as bool,leaseId: freezed == leaseId ? _self.leaseId : leaseId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalUnlockResponse].
extension JournalUnlockResponsePatterns on JournalUnlockResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalUnlockResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalUnlockResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalUnlockResponse value)  $default,){
final _that = this;
switch (_that) {
case _JournalUnlockResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalUnlockResponse value)?  $default,){
final _that = this;
switch (_that) {
case _JournalUnlockResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool unlocked,  String? leaseId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalUnlockResponse() when $default != null:
return $default(_that.unlocked,_that.leaseId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool unlocked,  String? leaseId)  $default,) {final _that = this;
switch (_that) {
case _JournalUnlockResponse():
return $default(_that.unlocked,_that.leaseId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool unlocked,  String? leaseId)?  $default,) {final _that = this;
switch (_that) {
case _JournalUnlockResponse() when $default != null:
return $default(_that.unlocked,_that.leaseId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JournalUnlockResponse implements JournalUnlockResponse {
  const _JournalUnlockResponse({required this.unlocked, this.leaseId});
  factory _JournalUnlockResponse.fromJson(Map<String, dynamic> json) => _$JournalUnlockResponseFromJson(json);

/// Always `true` on a 200 response under `unlocked`; a wrong PIN or a
/// locked journal never reaches this shape.
@override final  bool unlocked;
/// Opaque UUID for the newly granted journal lease; optional for older servers.
@override final  String? leaseId;

/// Create a copy of JournalUnlockResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalUnlockResponseCopyWith<_JournalUnlockResponse> get copyWith => __$JournalUnlockResponseCopyWithImpl<_JournalUnlockResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JournalUnlockResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalUnlockResponse&&(identical(other.unlocked, unlocked) || other.unlocked == unlocked)&&(identical(other.leaseId, leaseId) || other.leaseId == leaseId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,unlocked,leaseId);
}

@override
String toString() {
    return 'JournalUnlockResponse(unlocked: $unlocked, leaseId: $leaseId)';
}


}

/// @nodoc
abstract mixin class _$JournalUnlockResponseCopyWith<$Res> implements $JournalUnlockResponseCopyWith<$Res> {
  factory _$JournalUnlockResponseCopyWith(_JournalUnlockResponse value, $Res Function(_JournalUnlockResponse) _then) = __$JournalUnlockResponseCopyWithImpl;
@override @useResult
$Res call({
 bool unlocked, String? leaseId
});




}
/// @nodoc
class __$JournalUnlockResponseCopyWithImpl<$Res>
    implements _$JournalUnlockResponseCopyWith<$Res> {
  __$JournalUnlockResponseCopyWithImpl(this._self, this._then);

  final _JournalUnlockResponse _self;
  final $Res Function(_JournalUnlockResponse) _then;

/// Create a copy of JournalUnlockResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? unlocked = null,Object? leaseId = freezed,}) {
  return _then(_JournalUnlockResponse(
unlocked: null == unlocked ? _self.unlocked : unlocked // ignore: cast_nullable_to_non_nullable
as bool,leaseId: freezed == leaseId ? _self.leaseId : leaseId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
