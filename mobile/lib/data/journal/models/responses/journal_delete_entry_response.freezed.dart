// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal_delete_entry_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JournalDeleteEntryResponse {

/// Always `true` on a 200 response under `deleted`; a missing entry
/// never reaches this shape (`RES-001` 404 instead).
 bool get deleted;
/// Create a copy of JournalDeleteEntryResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalDeleteEntryResponseCopyWith<JournalDeleteEntryResponse> get copyWith => _$JournalDeleteEntryResponseCopyWithImpl<JournalDeleteEntryResponse>(this as JournalDeleteEntryResponse, _$identity);

  /// Serializes this JournalDeleteEntryResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as JournalDeleteEntryResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalDeleteEntryResponse&&(identical(other.deleted, _this.deleted) || other.deleted == _this.deleted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalDeleteEntryResponse;
  return Object.hash(runtimeType,_this.deleted);
}

@override
String toString() {
  final _this = this as JournalDeleteEntryResponse;
  return 'JournalDeleteEntryResponse(deleted: ${_this.deleted})';
}


}

/// @nodoc
abstract mixin class $JournalDeleteEntryResponseCopyWith<$Res>  {
  factory $JournalDeleteEntryResponseCopyWith(JournalDeleteEntryResponse value, $Res Function(JournalDeleteEntryResponse) _then) = _$JournalDeleteEntryResponseCopyWithImpl;
@useResult
$Res call({
 bool deleted
});




}
/// @nodoc
class _$JournalDeleteEntryResponseCopyWithImpl<$Res>
    implements $JournalDeleteEntryResponseCopyWith<$Res> {
  _$JournalDeleteEntryResponseCopyWithImpl(this._self, this._then);

  final JournalDeleteEntryResponse _self;
  final $Res Function(JournalDeleteEntryResponse) _then;

/// Create a copy of JournalDeleteEntryResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? deleted = null,}) {
  return _then(JournalDeleteEntryResponse(
deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalDeleteEntryResponse].
extension JournalDeleteEntryResponsePatterns on JournalDeleteEntryResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalDeleteEntryResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalDeleteEntryResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalDeleteEntryResponse value)  $default,){
final _that = this;
switch (_that) {
case _JournalDeleteEntryResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalDeleteEntryResponse value)?  $default,){
final _that = this;
switch (_that) {
case _JournalDeleteEntryResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool deleted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalDeleteEntryResponse() when $default != null:
return $default(_that.deleted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool deleted)  $default,) {final _that = this;
switch (_that) {
case _JournalDeleteEntryResponse():
return $default(_that.deleted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool deleted)?  $default,) {final _that = this;
switch (_that) {
case _JournalDeleteEntryResponse() when $default != null:
return $default(_that.deleted);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JournalDeleteEntryResponse implements JournalDeleteEntryResponse {
  const _JournalDeleteEntryResponse({required this.deleted});
  factory _JournalDeleteEntryResponse.fromJson(Map<String, dynamic> json) => _$JournalDeleteEntryResponseFromJson(json);

/// Always `true` on a 200 response under `deleted`; a missing entry
/// never reaches this shape (`RES-001` 404 instead).
@override final  bool deleted;

/// Create a copy of JournalDeleteEntryResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalDeleteEntryResponseCopyWith<_JournalDeleteEntryResponse> get copyWith => __$JournalDeleteEntryResponseCopyWithImpl<_JournalDeleteEntryResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JournalDeleteEntryResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalDeleteEntryResponse&&(identical(other.deleted, deleted) || other.deleted == deleted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,deleted);
}

@override
String toString() {
    return 'JournalDeleteEntryResponse(deleted: $deleted)';
}


}

/// @nodoc
abstract mixin class _$JournalDeleteEntryResponseCopyWith<$Res> implements $JournalDeleteEntryResponseCopyWith<$Res> {
  factory _$JournalDeleteEntryResponseCopyWith(_JournalDeleteEntryResponse value, $Res Function(_JournalDeleteEntryResponse) _then) = __$JournalDeleteEntryResponseCopyWithImpl;
@override @useResult
$Res call({
 bool deleted
});




}
/// @nodoc
class __$JournalDeleteEntryResponseCopyWithImpl<$Res>
    implements _$JournalDeleteEntryResponseCopyWith<$Res> {
  __$JournalDeleteEntryResponseCopyWithImpl(this._self, this._then);

  final _JournalDeleteEntryResponse _self;
  final $Res Function(_JournalDeleteEntryResponse) _then;

/// Create a copy of JournalDeleteEntryResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? deleted = null,}) {
  return _then(_JournalDeleteEntryResponse(
deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
