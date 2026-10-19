// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'personalized_calendar_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PersonalizedCalendarResponse {

/// The requested range's days under `days`; absent days are simply absent.
 List<PersonalizedCalendarDayResponse> get days;
/// Create a copy of PersonalizedCalendarResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonalizedCalendarResponseCopyWith<PersonalizedCalendarResponse> get copyWith => _$PersonalizedCalendarResponseCopyWithImpl<PersonalizedCalendarResponse>(this as PersonalizedCalendarResponse, _$identity);

  /// Serializes this PersonalizedCalendarResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PersonalizedCalendarResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonalizedCalendarResponse&&const DeepCollectionEquality().equals(other.days, _this.days));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PersonalizedCalendarResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.days));
}

@override
String toString() {
  final _this = this as PersonalizedCalendarResponse;
  return 'PersonalizedCalendarResponse(days: ${_this.days})';
}


}

/// @nodoc
abstract mixin class $PersonalizedCalendarResponseCopyWith<$Res>  {
  factory $PersonalizedCalendarResponseCopyWith(PersonalizedCalendarResponse value, $Res Function(PersonalizedCalendarResponse) _then) = _$PersonalizedCalendarResponseCopyWithImpl;
@useResult
$Res call({
 List<PersonalizedCalendarDayResponse> days
});




}
/// @nodoc
class _$PersonalizedCalendarResponseCopyWithImpl<$Res>
    implements $PersonalizedCalendarResponseCopyWith<$Res> {
  _$PersonalizedCalendarResponseCopyWithImpl(this._self, this._then);

  final PersonalizedCalendarResponse _self;
  final $Res Function(PersonalizedCalendarResponse) _then;

/// Create a copy of PersonalizedCalendarResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? days = null,}) {
  return _then(PersonalizedCalendarResponse(
days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<PersonalizedCalendarDayResponse>,
  ));
}

}


/// Adds pattern-matching-related methods to [PersonalizedCalendarResponse].
extension PersonalizedCalendarResponsePatterns on PersonalizedCalendarResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PersonalizedCalendarResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PersonalizedCalendarResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PersonalizedCalendarResponse value)  $default,){
final _that = this;
switch (_that) {
case _PersonalizedCalendarResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PersonalizedCalendarResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PersonalizedCalendarResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PersonalizedCalendarDayResponse> days)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PersonalizedCalendarResponse() when $default != null:
return $default(_that.days);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PersonalizedCalendarDayResponse> days)  $default,) {final _that = this;
switch (_that) {
case _PersonalizedCalendarResponse():
return $default(_that.days);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PersonalizedCalendarDayResponse> days)?  $default,) {final _that = this;
switch (_that) {
case _PersonalizedCalendarResponse() when $default != null:
return $default(_that.days);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PersonalizedCalendarResponse implements PersonalizedCalendarResponse {
  const _PersonalizedCalendarResponse({ List<PersonalizedCalendarDayResponse> days = const <PersonalizedCalendarDayResponse>[]}): _days = days;
  factory _PersonalizedCalendarResponse.fromJson(Map<String, dynamic> json) => _$PersonalizedCalendarResponseFromJson(json);

/// The requested range's days under `days`; absent days are simply absent.
 final  List<PersonalizedCalendarDayResponse> _days;
/// The requested range's days under `days`; absent days are simply absent.
@override@JsonKey() List<PersonalizedCalendarDayResponse> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}


/// Create a copy of PersonalizedCalendarResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PersonalizedCalendarResponseCopyWith<_PersonalizedCalendarResponse> get copyWith => __$PersonalizedCalendarResponseCopyWithImpl<_PersonalizedCalendarResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PersonalizedCalendarResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PersonalizedCalendarResponse&&const DeepCollectionEquality().equals(other.days, _days));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_days));
}

@override
String toString() {
    return 'PersonalizedCalendarResponse(days: $days)';
}


}

/// @nodoc
abstract mixin class _$PersonalizedCalendarResponseCopyWith<$Res> implements $PersonalizedCalendarResponseCopyWith<$Res> {
  factory _$PersonalizedCalendarResponseCopyWith(_PersonalizedCalendarResponse value, $Res Function(_PersonalizedCalendarResponse) _then) = __$PersonalizedCalendarResponseCopyWithImpl;
@override @useResult
$Res call({
 List<PersonalizedCalendarDayResponse> days
});




}
/// @nodoc
class __$PersonalizedCalendarResponseCopyWithImpl<$Res>
    implements _$PersonalizedCalendarResponseCopyWith<$Res> {
  __$PersonalizedCalendarResponseCopyWithImpl(this._self, this._then);

  final _PersonalizedCalendarResponse _self;
  final $Res Function(_PersonalizedCalendarResponse) _then;

/// Create a copy of PersonalizedCalendarResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? days = null,}) {
  return _then(_PersonalizedCalendarResponse(
days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<PersonalizedCalendarDayResponse>,
  ));
}


}


/// @nodoc
mixin _$PersonalizedCalendarDayResponse {

/// The day under `date` as `yyyy-MM-dd`.
 String get date;/// The reader-specific part of the day under `personal`; null or absent
/// when the engine had no personal factors.
 PersonalizedCalendarPersonalResponse? get personal;
/// Create a copy of PersonalizedCalendarDayResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonalizedCalendarDayResponseCopyWith<PersonalizedCalendarDayResponse> get copyWith => _$PersonalizedCalendarDayResponseCopyWithImpl<PersonalizedCalendarDayResponse>(this as PersonalizedCalendarDayResponse, _$identity);

  /// Serializes this PersonalizedCalendarDayResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PersonalizedCalendarDayResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonalizedCalendarDayResponse&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.personal, _this.personal) || other.personal == _this.personal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PersonalizedCalendarDayResponse;
  return Object.hash(runtimeType,_this.date,_this.personal);
}

@override
String toString() {
  final _this = this as PersonalizedCalendarDayResponse;
  return 'PersonalizedCalendarDayResponse(date: ${_this.date}, personal: ${_this.personal})';
}


}

/// @nodoc
abstract mixin class $PersonalizedCalendarDayResponseCopyWith<$Res>  {
  factory $PersonalizedCalendarDayResponseCopyWith(PersonalizedCalendarDayResponse value, $Res Function(PersonalizedCalendarDayResponse) _then) = _$PersonalizedCalendarDayResponseCopyWithImpl;
@useResult
$Res call({
 String date, PersonalizedCalendarPersonalResponse? personal
});


$PersonalizedCalendarPersonalResponseCopyWith<$Res>? get personal;

}
/// @nodoc
class _$PersonalizedCalendarDayResponseCopyWithImpl<$Res>
    implements $PersonalizedCalendarDayResponseCopyWith<$Res> {
  _$PersonalizedCalendarDayResponseCopyWithImpl(this._self, this._then);

  final PersonalizedCalendarDayResponse _self;
  final $Res Function(PersonalizedCalendarDayResponse) _then;

/// Create a copy of PersonalizedCalendarDayResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? personal = freezed,}) {
  return _then(PersonalizedCalendarDayResponse(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,personal: freezed == personal ? _self.personal : personal // ignore: cast_nullable_to_non_nullable
as PersonalizedCalendarPersonalResponse?,
  ));
}
/// Create a copy of PersonalizedCalendarDayResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonalizedCalendarPersonalResponseCopyWith<$Res>? get personal {
    if (_self.personal == null) {
    return null;
  }

  return $PersonalizedCalendarPersonalResponseCopyWith<$Res>(_self.personal!, (value) {
    return _then(_self.copyWith(personal: value));
  });
}
}


/// Adds pattern-matching-related methods to [PersonalizedCalendarDayResponse].
extension PersonalizedCalendarDayResponsePatterns on PersonalizedCalendarDayResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PersonalizedCalendarDayResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PersonalizedCalendarDayResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PersonalizedCalendarDayResponse value)  $default,){
final _that = this;
switch (_that) {
case _PersonalizedCalendarDayResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PersonalizedCalendarDayResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PersonalizedCalendarDayResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date,  PersonalizedCalendarPersonalResponse? personal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PersonalizedCalendarDayResponse() when $default != null:
return $default(_that.date,_that.personal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date,  PersonalizedCalendarPersonalResponse? personal)  $default,) {final _that = this;
switch (_that) {
case _PersonalizedCalendarDayResponse():
return $default(_that.date,_that.personal);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date,  PersonalizedCalendarPersonalResponse? personal)?  $default,) {final _that = this;
switch (_that) {
case _PersonalizedCalendarDayResponse() when $default != null:
return $default(_that.date,_that.personal);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PersonalizedCalendarDayResponse implements PersonalizedCalendarDayResponse {
  const _PersonalizedCalendarDayResponse({required this.date, this.personal});
  factory _PersonalizedCalendarDayResponse.fromJson(Map<String, dynamic> json) => _$PersonalizedCalendarDayResponseFromJson(json);

/// The day under `date` as `yyyy-MM-dd`.
@override final  String date;
/// The reader-specific part of the day under `personal`; null or absent
/// when the engine had no personal factors.
@override final  PersonalizedCalendarPersonalResponse? personal;

/// Create a copy of PersonalizedCalendarDayResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PersonalizedCalendarDayResponseCopyWith<_PersonalizedCalendarDayResponse> get copyWith => __$PersonalizedCalendarDayResponseCopyWithImpl<_PersonalizedCalendarDayResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PersonalizedCalendarDayResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PersonalizedCalendarDayResponse&&(identical(other.date, date) || other.date == date)&&(identical(other.personal, personal) || other.personal == personal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,personal);
}

@override
String toString() {
    return 'PersonalizedCalendarDayResponse(date: $date, personal: $personal)';
}


}

/// @nodoc
abstract mixin class _$PersonalizedCalendarDayResponseCopyWith<$Res> implements $PersonalizedCalendarDayResponseCopyWith<$Res> {
  factory _$PersonalizedCalendarDayResponseCopyWith(_PersonalizedCalendarDayResponse value, $Res Function(_PersonalizedCalendarDayResponse) _then) = __$PersonalizedCalendarDayResponseCopyWithImpl;
@override @useResult
$Res call({
 String date, PersonalizedCalendarPersonalResponse? personal
});


@override $PersonalizedCalendarPersonalResponseCopyWith<$Res>? get personal;

}
/// @nodoc
class __$PersonalizedCalendarDayResponseCopyWithImpl<$Res>
    implements _$PersonalizedCalendarDayResponseCopyWith<$Res> {
  __$PersonalizedCalendarDayResponseCopyWithImpl(this._self, this._then);

  final _PersonalizedCalendarDayResponse _self;
  final $Res Function(_PersonalizedCalendarDayResponse) _then;

/// Create a copy of PersonalizedCalendarDayResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? personal = freezed,}) {
  return _then(_PersonalizedCalendarDayResponse(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,personal: freezed == personal ? _self.personal : personal // ignore: cast_nullable_to_non_nullable
as PersonalizedCalendarPersonalResponse?,
  ));
}

/// Create a copy of PersonalizedCalendarDayResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonalizedCalendarPersonalResponseCopyWith<$Res>? get personal {
    if (_self.personal == null) {
    return null;
  }

  return $PersonalizedCalendarPersonalResponseCopyWith<$Res>(_self.personal!, (value) {
    return _then(_self.copyWith(personal: value));
  });
}
}


/// @nodoc
mixin _$PersonalizedCalendarPersonalResponse {

/// Optional server reading, used only when guidance arrays are unavailable.
/// Known `tag` values are `supportive`, `neutral` and `caution`.
@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) AstrologyTag? get tag;/// Favorable signals under `supportive`; an empty list means no signals.
/// Null or absent means the server did not supply this guidance array.
 List<String>? get supportive;/// Cautionary signals under `cautions`; an empty list means no signals.
/// Null or absent means the server did not supply this guidance array.
 List<String>? get cautions;
/// Create a copy of PersonalizedCalendarPersonalResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonalizedCalendarPersonalResponseCopyWith<PersonalizedCalendarPersonalResponse> get copyWith => _$PersonalizedCalendarPersonalResponseCopyWithImpl<PersonalizedCalendarPersonalResponse>(this as PersonalizedCalendarPersonalResponse, _$identity);

  /// Serializes this PersonalizedCalendarPersonalResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PersonalizedCalendarPersonalResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonalizedCalendarPersonalResponse&&(identical(other.tag, _this.tag) || other.tag == _this.tag)&&const DeepCollectionEquality().equals(other.supportive, _this.supportive)&&const DeepCollectionEquality().equals(other.cautions, _this.cautions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PersonalizedCalendarPersonalResponse;
  return Object.hash(runtimeType,_this.tag,const DeepCollectionEquality().hash(_this.supportive),const DeepCollectionEquality().hash(_this.cautions));
}

@override
String toString() {
  final _this = this as PersonalizedCalendarPersonalResponse;
  return 'PersonalizedCalendarPersonalResponse(tag: ${_this.tag}, supportive: ${_this.supportive}, cautions: ${_this.cautions})';
}


}

/// @nodoc
abstract mixin class $PersonalizedCalendarPersonalResponseCopyWith<$Res>  {
  factory $PersonalizedCalendarPersonalResponseCopyWith(PersonalizedCalendarPersonalResponse value, $Res Function(PersonalizedCalendarPersonalResponse) _then) = _$PersonalizedCalendarPersonalResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) AstrologyTag? tag, List<String>? supportive, List<String>? cautions
});




}
/// @nodoc
class _$PersonalizedCalendarPersonalResponseCopyWithImpl<$Res>
    implements $PersonalizedCalendarPersonalResponseCopyWith<$Res> {
  _$PersonalizedCalendarPersonalResponseCopyWithImpl(this._self, this._then);

  final PersonalizedCalendarPersonalResponse _self;
  final $Res Function(PersonalizedCalendarPersonalResponse) _then;

/// Create a copy of PersonalizedCalendarPersonalResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tag = freezed,Object? supportive = freezed,Object? cautions = freezed,}) {
  return _then(PersonalizedCalendarPersonalResponse(
tag: freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as AstrologyTag?,supportive: freezed == supportive ? _self.supportive : supportive // ignore: cast_nullable_to_non_nullable
as List<String>?,cautions: freezed == cautions ? _self.cautions : cautions // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}

}


/// Adds pattern-matching-related methods to [PersonalizedCalendarPersonalResponse].
extension PersonalizedCalendarPersonalResponsePatterns on PersonalizedCalendarPersonalResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PersonalizedCalendarPersonalResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PersonalizedCalendarPersonalResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PersonalizedCalendarPersonalResponse value)  $default,){
final _that = this;
switch (_that) {
case _PersonalizedCalendarPersonalResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PersonalizedCalendarPersonalResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PersonalizedCalendarPersonalResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  AstrologyTag? tag,  List<String>? supportive,  List<String>? cautions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PersonalizedCalendarPersonalResponse() when $default != null:
return $default(_that.tag,_that.supportive,_that.cautions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  AstrologyTag? tag,  List<String>? supportive,  List<String>? cautions)  $default,) {final _that = this;
switch (_that) {
case _PersonalizedCalendarPersonalResponse():
return $default(_that.tag,_that.supportive,_that.cautions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  AstrologyTag? tag,  List<String>? supportive,  List<String>? cautions)?  $default,) {final _that = this;
switch (_that) {
case _PersonalizedCalendarPersonalResponse() when $default != null:
return $default(_that.tag,_that.supportive,_that.cautions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PersonalizedCalendarPersonalResponse implements PersonalizedCalendarPersonalResponse {
  const _PersonalizedCalendarPersonalResponse({@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.tag,  List<String>? supportive,  List<String>? cautions}): _supportive = supportive,_cautions = cautions;
  factory _PersonalizedCalendarPersonalResponse.fromJson(Map<String, dynamic> json) => _$PersonalizedCalendarPersonalResponseFromJson(json);

/// Optional server reading, used only when guidance arrays are unavailable.
/// Known `tag` values are `supportive`, `neutral` and `caution`.
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  AstrologyTag? tag;
/// Favorable signals under `supportive`; an empty list means no signals.
/// Null or absent means the server did not supply this guidance array.
 final  List<String>? _supportive;
/// Favorable signals under `supportive`; an empty list means no signals.
/// Null or absent means the server did not supply this guidance array.
@override List<String>? get supportive {
  final value = _supportive;
  if (value == null) return null;
  if (_supportive is EqualUnmodifiableListView) return _supportive;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Cautionary signals under `cautions`; an empty list means no signals.
/// Null or absent means the server did not supply this guidance array.
 final  List<String>? _cautions;
/// Cautionary signals under `cautions`; an empty list means no signals.
/// Null or absent means the server did not supply this guidance array.
@override List<String>? get cautions {
  final value = _cautions;
  if (value == null) return null;
  if (_cautions is EqualUnmodifiableListView) return _cautions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of PersonalizedCalendarPersonalResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PersonalizedCalendarPersonalResponseCopyWith<_PersonalizedCalendarPersonalResponse> get copyWith => __$PersonalizedCalendarPersonalResponseCopyWithImpl<_PersonalizedCalendarPersonalResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PersonalizedCalendarPersonalResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PersonalizedCalendarPersonalResponse&&(identical(other.tag, tag) || other.tag == tag)&&const DeepCollectionEquality().equals(other.supportive, _supportive)&&const DeepCollectionEquality().equals(other.cautions, _cautions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tag,const DeepCollectionEquality().hash(_supportive),const DeepCollectionEquality().hash(_cautions));
}

@override
String toString() {
    return 'PersonalizedCalendarPersonalResponse(tag: $tag, supportive: $supportive, cautions: $cautions)';
}


}

/// @nodoc
abstract mixin class _$PersonalizedCalendarPersonalResponseCopyWith<$Res> implements $PersonalizedCalendarPersonalResponseCopyWith<$Res> {
  factory _$PersonalizedCalendarPersonalResponseCopyWith(_PersonalizedCalendarPersonalResponse value, $Res Function(_PersonalizedCalendarPersonalResponse) _then) = __$PersonalizedCalendarPersonalResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) AstrologyTag? tag, List<String>? supportive, List<String>? cautions
});




}
/// @nodoc
class __$PersonalizedCalendarPersonalResponseCopyWithImpl<$Res>
    implements _$PersonalizedCalendarPersonalResponseCopyWith<$Res> {
  __$PersonalizedCalendarPersonalResponseCopyWithImpl(this._self, this._then);

  final _PersonalizedCalendarPersonalResponse _self;
  final $Res Function(_PersonalizedCalendarPersonalResponse) _then;

/// Create a copy of PersonalizedCalendarPersonalResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tag = freezed,Object? supportive = freezed,Object? cautions = freezed,}) {
  return _then(_PersonalizedCalendarPersonalResponse(
tag: freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as AstrologyTag?,supportive: freezed == supportive ? _self._supportive : supportive // ignore: cast_nullable_to_non_nullable
as List<String>?,cautions: freezed == cautions ? _self._cautions : cautions // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}


}

// dart format on
