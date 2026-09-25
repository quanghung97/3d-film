// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal_lease_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JournalLeaseRequest {

/// Opaque UUID identifying the current journal unlock window.
 String get leaseId;
/// Create a copy of JournalLeaseRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalLeaseRequestCopyWith<JournalLeaseRequest> get copyWith => _$JournalLeaseRequestCopyWithImpl<JournalLeaseRequest>(this as JournalLeaseRequest, _$identity);

  /// Serializes this JournalLeaseRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as JournalLeaseRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalLeaseRequest&&(identical(other.leaseId, _this.leaseId) || other.leaseId == _this.leaseId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalLeaseRequest;
  return Object.hash(runtimeType,_this.leaseId);
}

@override
String toString() {
  final _this = this as JournalLeaseRequest;
  return 'JournalLeaseRequest(leaseId: ${_this.leaseId})';
}


}

/// @nodoc
abstract mixin class $JournalLeaseRequestCopyWith<$Res>  {
  factory $JournalLeaseRequestCopyWith(JournalLeaseRequest value, $Res Function(JournalLeaseRequest) _then) = _$JournalLeaseRequestCopyWithImpl;
@useResult
$Res call({
 String leaseId
});




}
/// @nodoc
class _$JournalLeaseRequestCopyWithImpl<$Res>
    implements $JournalLeaseRequestCopyWith<$Res> {
  _$JournalLeaseRequestCopyWithImpl(this._self, this._then);

  final JournalLeaseRequest _self;
  final $Res Function(JournalLeaseRequest) _then;

/// Create a copy of JournalLeaseRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? leaseId = null,}) {
  return _then(JournalLeaseRequest(
leaseId: null == leaseId ? _self.leaseId : leaseId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalLeaseRequest].
extension JournalLeaseRequestPatterns on JournalLeaseRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalLeaseRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalLeaseRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalLeaseRequest value)  $default,){
final _that = this;
switch (_that) {
case _JournalLeaseRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalLeaseRequest value)?  $default,){
final _that = this;
switch (_that) {
case _JournalLeaseRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String leaseId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalLeaseRequest() when $default != null:
return $default(_that.leaseId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String leaseId)  $default,) {final _that = this;
switch (_that) {
case _JournalLeaseRequest():
return $default(_that.leaseId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String leaseId)?  $default,) {final _that = this;
switch (_that) {
case _JournalLeaseRequest() when $default != null:
return $default(_that.leaseId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JournalLeaseRequest implements JournalLeaseRequest {
  const _JournalLeaseRequest({required this.leaseId});
  factory _JournalLeaseRequest.fromJson(Map<String, dynamic> json) => _$JournalLeaseRequestFromJson(json);

/// Opaque UUID identifying the current journal unlock window.
@override final  String leaseId;

/// Create a copy of JournalLeaseRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalLeaseRequestCopyWith<_JournalLeaseRequest> get copyWith => __$JournalLeaseRequestCopyWithImpl<_JournalLeaseRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JournalLeaseRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalLeaseRequest&&(identical(other.leaseId, leaseId) || other.leaseId == leaseId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,leaseId);
}

@override
String toString() {
    return 'JournalLeaseRequest(leaseId: $leaseId)';
}


}

/// @nodoc
abstract mixin class _$JournalLeaseRequestCopyWith<$Res> implements $JournalLeaseRequestCopyWith<$Res> {
  factory _$JournalLeaseRequestCopyWith(_JournalLeaseRequest value, $Res Function(_JournalLeaseRequest) _then) = __$JournalLeaseRequestCopyWithImpl;
@override @useResult
$Res call({
 String leaseId
});




}
/// @nodoc
class __$JournalLeaseRequestCopyWithImpl<$Res>
    implements _$JournalLeaseRequestCopyWith<$Res> {
  __$JournalLeaseRequestCopyWithImpl(this._self, this._then);

  final _JournalLeaseRequest _self;
  final $Res Function(_JournalLeaseRequest) _then;

/// Create a copy of JournalLeaseRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? leaseId = null,}) {
  return _then(_JournalLeaseRequest(
leaseId: null == leaseId ? _self.leaseId : leaseId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
