// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transit_narrative_window_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TransitNarrativeWindowResponse {

/// Reading window start as ISO-8601 UTC; absent for incomplete windows.
 String? get startAtUtc;/// Partner-local start including its offset, retained as supplied.
 String? get startAtLocal;/// Reading window end as ISO-8601 UTC; absent for a point or incomplete window.
 String? get endAtUtc;/// Partner-local end including its offset; absent when no end exists.
 String? get endAtLocal;/// Open partner metadata, currently computed-transition, projected-snapshot
/// or incomplete; unknown future values are retained.
 String? get precision;/// Open partner metadata, currently transition, trigger or background.
 String? get role;
/// Create a copy of TransitNarrativeWindowResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitNarrativeWindowResponseCopyWith<TransitNarrativeWindowResponse> get copyWith => _$TransitNarrativeWindowResponseCopyWithImpl<TransitNarrativeWindowResponse>(this as TransitNarrativeWindowResponse, _$identity);

  /// Serializes this TransitNarrativeWindowResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TransitNarrativeWindowResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitNarrativeWindowResponse&&(identical(other.startAtUtc, _this.startAtUtc) || other.startAtUtc == _this.startAtUtc)&&(identical(other.startAtLocal, _this.startAtLocal) || other.startAtLocal == _this.startAtLocal)&&(identical(other.endAtUtc, _this.endAtUtc) || other.endAtUtc == _this.endAtUtc)&&(identical(other.endAtLocal, _this.endAtLocal) || other.endAtLocal == _this.endAtLocal)&&(identical(other.precision, _this.precision) || other.precision == _this.precision)&&(identical(other.role, _this.role) || other.role == _this.role));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TransitNarrativeWindowResponse;
  return Object.hash(runtimeType,_this.startAtUtc,_this.startAtLocal,_this.endAtUtc,_this.endAtLocal,_this.precision,_this.role);
}

@override
String toString() {
  final _this = this as TransitNarrativeWindowResponse;
  return 'TransitNarrativeWindowResponse(startAtUtc: ${_this.startAtUtc}, startAtLocal: ${_this.startAtLocal}, endAtUtc: ${_this.endAtUtc}, endAtLocal: ${_this.endAtLocal}, precision: ${_this.precision}, role: ${_this.role})';
}


}

/// @nodoc
abstract mixin class $TransitNarrativeWindowResponseCopyWith<$Res>  {
  factory $TransitNarrativeWindowResponseCopyWith(TransitNarrativeWindowResponse value, $Res Function(TransitNarrativeWindowResponse) _then) = _$TransitNarrativeWindowResponseCopyWithImpl;
@useResult
$Res call({
 String? startAtUtc, String? startAtLocal, String? endAtUtc, String? endAtLocal, String? precision, String? role
});




}
/// @nodoc
class _$TransitNarrativeWindowResponseCopyWithImpl<$Res>
    implements $TransitNarrativeWindowResponseCopyWith<$Res> {
  _$TransitNarrativeWindowResponseCopyWithImpl(this._self, this._then);

  final TransitNarrativeWindowResponse _self;
  final $Res Function(TransitNarrativeWindowResponse) _then;

/// Create a copy of TransitNarrativeWindowResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? startAtUtc = freezed,Object? startAtLocal = freezed,Object? endAtUtc = freezed,Object? endAtLocal = freezed,Object? precision = freezed,Object? role = freezed,}) {
  return _then(TransitNarrativeWindowResponse(
startAtUtc: freezed == startAtUtc ? _self.startAtUtc : startAtUtc // ignore: cast_nullable_to_non_nullable
as String?,startAtLocal: freezed == startAtLocal ? _self.startAtLocal : startAtLocal // ignore: cast_nullable_to_non_nullable
as String?,endAtUtc: freezed == endAtUtc ? _self.endAtUtc : endAtUtc // ignore: cast_nullable_to_non_nullable
as String?,endAtLocal: freezed == endAtLocal ? _self.endAtLocal : endAtLocal // ignore: cast_nullable_to_non_nullable
as String?,precision: freezed == precision ? _self.precision : precision // ignore: cast_nullable_to_non_nullable
as String?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TransitNarrativeWindowResponse].
extension TransitNarrativeWindowResponsePatterns on TransitNarrativeWindowResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransitNarrativeWindowResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransitNarrativeWindowResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransitNarrativeWindowResponse value)  $default,){
final _that = this;
switch (_that) {
case _TransitNarrativeWindowResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransitNarrativeWindowResponse value)?  $default,){
final _that = this;
switch (_that) {
case _TransitNarrativeWindowResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? startAtUtc,  String? startAtLocal,  String? endAtUtc,  String? endAtLocal,  String? precision,  String? role)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransitNarrativeWindowResponse() when $default != null:
return $default(_that.startAtUtc,_that.startAtLocal,_that.endAtUtc,_that.endAtLocal,_that.precision,_that.role);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? startAtUtc,  String? startAtLocal,  String? endAtUtc,  String? endAtLocal,  String? precision,  String? role)  $default,) {final _that = this;
switch (_that) {
case _TransitNarrativeWindowResponse():
return $default(_that.startAtUtc,_that.startAtLocal,_that.endAtUtc,_that.endAtLocal,_that.precision,_that.role);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? startAtUtc,  String? startAtLocal,  String? endAtUtc,  String? endAtLocal,  String? precision,  String? role)?  $default,) {final _that = this;
switch (_that) {
case _TransitNarrativeWindowResponse() when $default != null:
return $default(_that.startAtUtc,_that.startAtLocal,_that.endAtUtc,_that.endAtLocal,_that.precision,_that.role);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TransitNarrativeWindowResponse implements TransitNarrativeWindowResponse {
  const _TransitNarrativeWindowResponse({this.startAtUtc, this.startAtLocal, this.endAtUtc, this.endAtLocal, this.precision, this.role});
  factory _TransitNarrativeWindowResponse.fromJson(Map<String, dynamic> json) => _$TransitNarrativeWindowResponseFromJson(json);

/// Reading window start as ISO-8601 UTC; absent for incomplete windows.
@override final  String? startAtUtc;
/// Partner-local start including its offset, retained as supplied.
@override final  String? startAtLocal;
/// Reading window end as ISO-8601 UTC; absent for a point or incomplete window.
@override final  String? endAtUtc;
/// Partner-local end including its offset; absent when no end exists.
@override final  String? endAtLocal;
/// Open partner metadata, currently computed-transition, projected-snapshot
/// or incomplete; unknown future values are retained.
@override final  String? precision;
/// Open partner metadata, currently transition, trigger or background.
@override final  String? role;

/// Create a copy of TransitNarrativeWindowResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransitNarrativeWindowResponseCopyWith<_TransitNarrativeWindowResponse> get copyWith => __$TransitNarrativeWindowResponseCopyWithImpl<_TransitNarrativeWindowResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransitNarrativeWindowResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitNarrativeWindowResponse&&(identical(other.startAtUtc, startAtUtc) || other.startAtUtc == startAtUtc)&&(identical(other.startAtLocal, startAtLocal) || other.startAtLocal == startAtLocal)&&(identical(other.endAtUtc, endAtUtc) || other.endAtUtc == endAtUtc)&&(identical(other.endAtLocal, endAtLocal) || other.endAtLocal == endAtLocal)&&(identical(other.precision, precision) || other.precision == precision)&&(identical(other.role, role) || other.role == role));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,startAtUtc,startAtLocal,endAtUtc,endAtLocal,precision,role);
}

@override
String toString() {
    return 'TransitNarrativeWindowResponse(startAtUtc: $startAtUtc, startAtLocal: $startAtLocal, endAtUtc: $endAtUtc, endAtLocal: $endAtLocal, precision: $precision, role: $role)';
}


}

/// @nodoc
abstract mixin class _$TransitNarrativeWindowResponseCopyWith<$Res> implements $TransitNarrativeWindowResponseCopyWith<$Res> {
  factory _$TransitNarrativeWindowResponseCopyWith(_TransitNarrativeWindowResponse value, $Res Function(_TransitNarrativeWindowResponse) _then) = __$TransitNarrativeWindowResponseCopyWithImpl;
@override @useResult
$Res call({
 String? startAtUtc, String? startAtLocal, String? endAtUtc, String? endAtLocal, String? precision, String? role
});




}
/// @nodoc
class __$TransitNarrativeWindowResponseCopyWithImpl<$Res>
    implements _$TransitNarrativeWindowResponseCopyWith<$Res> {
  __$TransitNarrativeWindowResponseCopyWithImpl(this._self, this._then);

  final _TransitNarrativeWindowResponse _self;
  final $Res Function(_TransitNarrativeWindowResponse) _then;

/// Create a copy of TransitNarrativeWindowResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? startAtUtc = freezed,Object? startAtLocal = freezed,Object? endAtUtc = freezed,Object? endAtLocal = freezed,Object? precision = freezed,Object? role = freezed,}) {
  return _then(_TransitNarrativeWindowResponse(
startAtUtc: freezed == startAtUtc ? _self.startAtUtc : startAtUtc // ignore: cast_nullable_to_non_nullable
as String?,startAtLocal: freezed == startAtLocal ? _self.startAtLocal : startAtLocal // ignore: cast_nullable_to_non_nullable
as String?,endAtUtc: freezed == endAtUtc ? _self.endAtUtc : endAtUtc // ignore: cast_nullable_to_non_nullable
as String?,endAtLocal: freezed == endAtLocal ? _self.endAtLocal : endAtLocal // ignore: cast_nullable_to_non_nullable
as String?,precision: freezed == precision ? _self.precision : precision // ignore: cast_nullable_to_non_nullable
as String?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
