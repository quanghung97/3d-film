// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_unread_status_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ConversationUnreadStatusResponse {

/// Whether any conversation's latest eligible completed reply is unread.
/// Required and non-null; false includes empty and fully read histories.
 bool get hasUnreadReply;
/// Create a copy of ConversationUnreadStatusResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationUnreadStatusResponseCopyWith<ConversationUnreadStatusResponse> get copyWith => _$ConversationUnreadStatusResponseCopyWithImpl<ConversationUnreadStatusResponse>(this as ConversationUnreadStatusResponse, _$identity);

  /// Serializes this ConversationUnreadStatusResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ConversationUnreadStatusResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationUnreadStatusResponse&&(identical(other.hasUnreadReply, _this.hasUnreadReply) || other.hasUnreadReply == _this.hasUnreadReply));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ConversationUnreadStatusResponse;
  return Object.hash(runtimeType,_this.hasUnreadReply);
}

@override
String toString() {
  final _this = this as ConversationUnreadStatusResponse;
  return 'ConversationUnreadStatusResponse(hasUnreadReply: ${_this.hasUnreadReply})';
}


}

/// @nodoc
abstract mixin class $ConversationUnreadStatusResponseCopyWith<$Res>  {
  factory $ConversationUnreadStatusResponseCopyWith(ConversationUnreadStatusResponse value, $Res Function(ConversationUnreadStatusResponse) _then) = _$ConversationUnreadStatusResponseCopyWithImpl;
@useResult
$Res call({
 bool hasUnreadReply
});




}
/// @nodoc
class _$ConversationUnreadStatusResponseCopyWithImpl<$Res>
    implements $ConversationUnreadStatusResponseCopyWith<$Res> {
  _$ConversationUnreadStatusResponseCopyWithImpl(this._self, this._then);

  final ConversationUnreadStatusResponse _self;
  final $Res Function(ConversationUnreadStatusResponse) _then;

/// Create a copy of ConversationUnreadStatusResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? hasUnreadReply = null,}) {
  return _then(ConversationUnreadStatusResponse(
hasUnreadReply: null == hasUnreadReply ? _self.hasUnreadReply : hasUnreadReply // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ConversationUnreadStatusResponse].
extension ConversationUnreadStatusResponsePatterns on ConversationUnreadStatusResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationUnreadStatusResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationUnreadStatusResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationUnreadStatusResponse value)  $default,){
final _that = this;
switch (_that) {
case _ConversationUnreadStatusResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationUnreadStatusResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationUnreadStatusResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool hasUnreadReply)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationUnreadStatusResponse() when $default != null:
return $default(_that.hasUnreadReply);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool hasUnreadReply)  $default,) {final _that = this;
switch (_that) {
case _ConversationUnreadStatusResponse():
return $default(_that.hasUnreadReply);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool hasUnreadReply)?  $default,) {final _that = this;
switch (_that) {
case _ConversationUnreadStatusResponse() when $default != null:
return $default(_that.hasUnreadReply);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ConversationUnreadStatusResponse implements ConversationUnreadStatusResponse {
  const _ConversationUnreadStatusResponse({required this.hasUnreadReply});
  factory _ConversationUnreadStatusResponse.fromJson(Map<String, dynamic> json) => _$ConversationUnreadStatusResponseFromJson(json);

/// Whether any conversation's latest eligible completed reply is unread.
/// Required and non-null; false includes empty and fully read histories.
@override final  bool hasUnreadReply;

/// Create a copy of ConversationUnreadStatusResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationUnreadStatusResponseCopyWith<_ConversationUnreadStatusResponse> get copyWith => __$ConversationUnreadStatusResponseCopyWithImpl<_ConversationUnreadStatusResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConversationUnreadStatusResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationUnreadStatusResponse&&(identical(other.hasUnreadReply, hasUnreadReply) || other.hasUnreadReply == hasUnreadReply));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,hasUnreadReply);
}

@override
String toString() {
    return 'ConversationUnreadStatusResponse(hasUnreadReply: $hasUnreadReply)';
}


}

/// @nodoc
abstract mixin class _$ConversationUnreadStatusResponseCopyWith<$Res> implements $ConversationUnreadStatusResponseCopyWith<$Res> {
  factory _$ConversationUnreadStatusResponseCopyWith(_ConversationUnreadStatusResponse value, $Res Function(_ConversationUnreadStatusResponse) _then) = __$ConversationUnreadStatusResponseCopyWithImpl;
@override @useResult
$Res call({
 bool hasUnreadReply
});




}
/// @nodoc
class __$ConversationUnreadStatusResponseCopyWithImpl<$Res>
    implements _$ConversationUnreadStatusResponseCopyWith<$Res> {
  __$ConversationUnreadStatusResponseCopyWithImpl(this._self, this._then);

  final _ConversationUnreadStatusResponse _self;
  final $Res Function(_ConversationUnreadStatusResponse) _then;

/// Create a copy of ConversationUnreadStatusResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hasUnreadReply = null,}) {
  return _then(_ConversationUnreadStatusResponse(
hasUnreadReply: null == hasUnreadReply ? _self.hasUnreadReply : hasUnreadReply // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
