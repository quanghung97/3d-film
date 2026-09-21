// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_message_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReportMessageRequest {

/// User-authored report reason.
 String get reason;
/// Create a copy of ReportMessageRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportMessageRequestCopyWith<ReportMessageRequest> get copyWith => _$ReportMessageRequestCopyWithImpl<ReportMessageRequest>(this as ReportMessageRequest, _$identity);

  /// Serializes this ReportMessageRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReportMessageRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportMessageRequest&&(identical(other.reason, _this.reason) || other.reason == _this.reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReportMessageRequest;
  return Object.hash(runtimeType,_this.reason);
}

@override
String toString() {
  final _this = this as ReportMessageRequest;
  return 'ReportMessageRequest(reason: ${_this.reason})';
}


}

/// @nodoc
abstract mixin class $ReportMessageRequestCopyWith<$Res>  {
  factory $ReportMessageRequestCopyWith(ReportMessageRequest value, $Res Function(ReportMessageRequest) _then) = _$ReportMessageRequestCopyWithImpl;
@useResult
$Res call({
 String reason
});




}
/// @nodoc
class _$ReportMessageRequestCopyWithImpl<$Res>
    implements $ReportMessageRequestCopyWith<$Res> {
  _$ReportMessageRequestCopyWithImpl(this._self, this._then);

  final ReportMessageRequest _self;
  final $Res Function(ReportMessageRequest) _then;

/// Create a copy of ReportMessageRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reason = null,}) {
  return _then(ReportMessageRequest(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReportMessageRequest].
extension ReportMessageRequestPatterns on ReportMessageRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportMessageRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportMessageRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportMessageRequest value)  $default,){
final _that = this;
switch (_that) {
case _ReportMessageRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportMessageRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ReportMessageRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportMessageRequest() when $default != null:
return $default(_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String reason)  $default,) {final _that = this;
switch (_that) {
case _ReportMessageRequest():
return $default(_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String reason)?  $default,) {final _that = this;
switch (_that) {
case _ReportMessageRequest() when $default != null:
return $default(_that.reason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReportMessageRequest implements ReportMessageRequest {
  const _ReportMessageRequest({required this.reason});
  factory _ReportMessageRequest.fromJson(Map<String, dynamic> json) => _$ReportMessageRequestFromJson(json);

/// User-authored report reason.
@override final  String reason;

/// Create a copy of ReportMessageRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportMessageRequestCopyWith<_ReportMessageRequest> get copyWith => __$ReportMessageRequestCopyWithImpl<_ReportMessageRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReportMessageRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportMessageRequest&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'ReportMessageRequest(reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$ReportMessageRequestCopyWith<$Res> implements $ReportMessageRequestCopyWith<$Res> {
  factory _$ReportMessageRequestCopyWith(_ReportMessageRequest value, $Res Function(_ReportMessageRequest) _then) = __$ReportMessageRequestCopyWithImpl;
@override @useResult
$Res call({
 String reason
});




}
/// @nodoc
class __$ReportMessageRequestCopyWithImpl<$Res>
    implements _$ReportMessageRequestCopyWith<$Res> {
  __$ReportMessageRequestCopyWithImpl(this._self, this._then);

  final _ReportMessageRequest _self;
  final $Res Function(_ReportMessageRequest) _then;

/// Create a copy of ReportMessageRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(_ReportMessageRequest(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
