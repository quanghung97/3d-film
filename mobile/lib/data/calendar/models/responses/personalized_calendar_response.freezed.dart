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

/// Requested range's days under `days`, in response order.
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

@JsonSerializable(explicitToJson: true)
class _PersonalizedCalendarResponse implements PersonalizedCalendarResponse {
  const _PersonalizedCalendarResponse({required  List<PersonalizedCalendarDayResponse> days}): _days = days;
  factory _PersonalizedCalendarResponse.fromJson(Map<String, dynamic> json) => _$PersonalizedCalendarResponseFromJson(json);

/// Requested range's days under `days`, in response order.
 final  List<PersonalizedCalendarDayResponse> _days;
/// Requested range's days under `days`, in response order.
@override List<PersonalizedCalendarDayResponse> get days {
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

/// Calendar day under `date` as yyyy-MM-dd.
 String get date;/// Required one to three chronological representative phases under `dayTags`.
 List<CalendarDayTagPeriodResponse> get dayTags;/// Every original personal interval under `personalPeriods`.
 List<PersonalCalendarPeriodResponse> get personalPeriods;/// Planet positions calculated at this local date's midnight under `transits`.
 List<PersonalizedCalendarTransitResponse> get transits;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonalizedCalendarDayResponse&&(identical(other.date, _this.date) || other.date == _this.date)&&const DeepCollectionEquality().equals(other.dayTags, _this.dayTags)&&const DeepCollectionEquality().equals(other.personalPeriods, _this.personalPeriods)&&const DeepCollectionEquality().equals(other.transits, _this.transits));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PersonalizedCalendarDayResponse;
  return Object.hash(runtimeType,_this.date,const DeepCollectionEquality().hash(_this.dayTags),const DeepCollectionEquality().hash(_this.personalPeriods),const DeepCollectionEquality().hash(_this.transits));
}

@override
String toString() {
  final _this = this as PersonalizedCalendarDayResponse;
  return 'PersonalizedCalendarDayResponse(date: ${_this.date}, dayTags: ${_this.dayTags}, personalPeriods: ${_this.personalPeriods}, transits: ${_this.transits})';
}


}

/// @nodoc
abstract mixin class $PersonalizedCalendarDayResponseCopyWith<$Res>  {
  factory $PersonalizedCalendarDayResponseCopyWith(PersonalizedCalendarDayResponse value, $Res Function(PersonalizedCalendarDayResponse) _then) = _$PersonalizedCalendarDayResponseCopyWithImpl;
@useResult
$Res call({
 String date, List<CalendarDayTagPeriodResponse> dayTags, List<PersonalCalendarPeriodResponse> personalPeriods, List<PersonalizedCalendarTransitResponse> transits
});




}
/// @nodoc
class _$PersonalizedCalendarDayResponseCopyWithImpl<$Res>
    implements $PersonalizedCalendarDayResponseCopyWith<$Res> {
  _$PersonalizedCalendarDayResponseCopyWithImpl(this._self, this._then);

  final PersonalizedCalendarDayResponse _self;
  final $Res Function(PersonalizedCalendarDayResponse) _then;

/// Create a copy of PersonalizedCalendarDayResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? dayTags = null,Object? personalPeriods = null,Object? transits = null,}) {
  return _then(PersonalizedCalendarDayResponse(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,dayTags: null == dayTags ? _self.dayTags : dayTags // ignore: cast_nullable_to_non_nullable
as List<CalendarDayTagPeriodResponse>,personalPeriods: null == personalPeriods ? _self.personalPeriods : personalPeriods // ignore: cast_nullable_to_non_nullable
as List<PersonalCalendarPeriodResponse>,transits: null == transits ? _self.transits : transits // ignore: cast_nullable_to_non_nullable
as List<PersonalizedCalendarTransitResponse>,
  ));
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date,  List<CalendarDayTagPeriodResponse> dayTags,  List<PersonalCalendarPeriodResponse> personalPeriods,  List<PersonalizedCalendarTransitResponse> transits)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PersonalizedCalendarDayResponse() when $default != null:
return $default(_that.date,_that.dayTags,_that.personalPeriods,_that.transits);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date,  List<CalendarDayTagPeriodResponse> dayTags,  List<PersonalCalendarPeriodResponse> personalPeriods,  List<PersonalizedCalendarTransitResponse> transits)  $default,) {final _that = this;
switch (_that) {
case _PersonalizedCalendarDayResponse():
return $default(_that.date,_that.dayTags,_that.personalPeriods,_that.transits);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date,  List<CalendarDayTagPeriodResponse> dayTags,  List<PersonalCalendarPeriodResponse> personalPeriods,  List<PersonalizedCalendarTransitResponse> transits)?  $default,) {final _that = this;
switch (_that) {
case _PersonalizedCalendarDayResponse() when $default != null:
return $default(_that.date,_that.dayTags,_that.personalPeriods,_that.transits);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _PersonalizedCalendarDayResponse implements PersonalizedCalendarDayResponse {
  const _PersonalizedCalendarDayResponse({required this.date, required  List<CalendarDayTagPeriodResponse> dayTags, required  List<PersonalCalendarPeriodResponse> personalPeriods,  List<PersonalizedCalendarTransitResponse> transits = const <PersonalizedCalendarTransitResponse>[]}): _dayTags = dayTags,_personalPeriods = personalPeriods,_transits = transits;
  factory _PersonalizedCalendarDayResponse.fromJson(Map<String, dynamic> json) => _$PersonalizedCalendarDayResponseFromJson(json);

/// Calendar day under `date` as yyyy-MM-dd.
@override final  String date;
/// Required one to three chronological representative phases under `dayTags`.
 final  List<CalendarDayTagPeriodResponse> _dayTags;
/// Required one to three chronological representative phases under `dayTags`.
@override List<CalendarDayTagPeriodResponse> get dayTags {
  if (_dayTags is EqualUnmodifiableListView) return _dayTags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dayTags);
}

/// Every original personal interval under `personalPeriods`.
 final  List<PersonalCalendarPeriodResponse> _personalPeriods;
/// Every original personal interval under `personalPeriods`.
@override List<PersonalCalendarPeriodResponse> get personalPeriods {
  if (_personalPeriods is EqualUnmodifiableListView) return _personalPeriods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_personalPeriods);
}

/// Planet positions calculated at this local date's midnight under `transits`.
 final  List<PersonalizedCalendarTransitResponse> _transits;
/// Planet positions calculated at this local date's midnight under `transits`.
@override@JsonKey() List<PersonalizedCalendarTransitResponse> get transits {
  if (_transits is EqualUnmodifiableListView) return _transits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_transits);
}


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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PersonalizedCalendarDayResponse&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other.dayTags, _dayTags)&&const DeepCollectionEquality().equals(other.personalPeriods, _personalPeriods)&&const DeepCollectionEquality().equals(other.transits, _transits));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,const DeepCollectionEquality().hash(_dayTags),const DeepCollectionEquality().hash(_personalPeriods),const DeepCollectionEquality().hash(_transits));
}

@override
String toString() {
    return 'PersonalizedCalendarDayResponse(date: $date, dayTags: $dayTags, personalPeriods: $personalPeriods, transits: $transits)';
}


}

/// @nodoc
abstract mixin class _$PersonalizedCalendarDayResponseCopyWith<$Res> implements $PersonalizedCalendarDayResponseCopyWith<$Res> {
  factory _$PersonalizedCalendarDayResponseCopyWith(_PersonalizedCalendarDayResponse value, $Res Function(_PersonalizedCalendarDayResponse) _then) = __$PersonalizedCalendarDayResponseCopyWithImpl;
@override @useResult
$Res call({
 String date, List<CalendarDayTagPeriodResponse> dayTags, List<PersonalCalendarPeriodResponse> personalPeriods, List<PersonalizedCalendarTransitResponse> transits
});




}
/// @nodoc
class __$PersonalizedCalendarDayResponseCopyWithImpl<$Res>
    implements _$PersonalizedCalendarDayResponseCopyWith<$Res> {
  __$PersonalizedCalendarDayResponseCopyWithImpl(this._self, this._then);

  final _PersonalizedCalendarDayResponse _self;
  final $Res Function(_PersonalizedCalendarDayResponse) _then;

/// Create a copy of PersonalizedCalendarDayResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? dayTags = null,Object? personalPeriods = null,Object? transits = null,}) {
  return _then(_PersonalizedCalendarDayResponse(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,dayTags: null == dayTags ? _self._dayTags : dayTags // ignore: cast_nullable_to_non_nullable
as List<CalendarDayTagPeriodResponse>,personalPeriods: null == personalPeriods ? _self._personalPeriods : personalPeriods // ignore: cast_nullable_to_non_nullable
as List<PersonalCalendarPeriodResponse>,transits: null == transits ? _self._transits : transits // ignore: cast_nullable_to_non_nullable
as List<PersonalizedCalendarTransitResponse>,
  ));
}


}


/// @nodoc
mixin _$CalendarDayTagPeriodResponse {

/// Canonical required `tag`: supportive, neutral or caution.
 AstrologyTag get tag;/// Inclusive local `startTime`, HH:mm:ss.
 String get startTime;/// Exclusive local `endTime`, HH:mm:ss; final phase ends at 24:00:00.
 String get endTime;/// Inclusive offset-bearing ISO `startAt`, retained verbatim.
 String get startAt;/// Exclusive offset-bearing ISO `endAt`, retained verbatim.
 String get endAt;
/// Create a copy of CalendarDayTagPeriodResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CalendarDayTagPeriodResponseCopyWith<CalendarDayTagPeriodResponse> get copyWith => _$CalendarDayTagPeriodResponseCopyWithImpl<CalendarDayTagPeriodResponse>(this as CalendarDayTagPeriodResponse, _$identity);

  /// Serializes this CalendarDayTagPeriodResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CalendarDayTagPeriodResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CalendarDayTagPeriodResponse&&(identical(other.tag, _this.tag) || other.tag == _this.tag)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.startAt, _this.startAt) || other.startAt == _this.startAt)&&(identical(other.endAt, _this.endAt) || other.endAt == _this.endAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CalendarDayTagPeriodResponse;
  return Object.hash(runtimeType,_this.tag,_this.startTime,_this.endTime,_this.startAt,_this.endAt);
}

@override
String toString() {
  final _this = this as CalendarDayTagPeriodResponse;
  return 'CalendarDayTagPeriodResponse(tag: ${_this.tag}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, startAt: ${_this.startAt}, endAt: ${_this.endAt})';
}


}

/// @nodoc
abstract mixin class $CalendarDayTagPeriodResponseCopyWith<$Res>  {
  factory $CalendarDayTagPeriodResponseCopyWith(CalendarDayTagPeriodResponse value, $Res Function(CalendarDayTagPeriodResponse) _then) = _$CalendarDayTagPeriodResponseCopyWithImpl;
@useResult
$Res call({
 AstrologyTag tag, String startTime, String endTime, String startAt, String endAt
});




}
/// @nodoc
class _$CalendarDayTagPeriodResponseCopyWithImpl<$Res>
    implements $CalendarDayTagPeriodResponseCopyWith<$Res> {
  _$CalendarDayTagPeriodResponseCopyWithImpl(this._self, this._then);

  final CalendarDayTagPeriodResponse _self;
  final $Res Function(CalendarDayTagPeriodResponse) _then;

/// Create a copy of CalendarDayTagPeriodResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tag = null,Object? startTime = null,Object? endTime = null,Object? startAt = null,Object? endAt = null,}) {
  return _then(CalendarDayTagPeriodResponse(
tag: null == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as AstrologyTag,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,startAt: null == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as String,endAt: null == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CalendarDayTagPeriodResponse].
extension CalendarDayTagPeriodResponsePatterns on CalendarDayTagPeriodResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CalendarDayTagPeriodResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CalendarDayTagPeriodResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CalendarDayTagPeriodResponse value)  $default,){
final _that = this;
switch (_that) {
case _CalendarDayTagPeriodResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CalendarDayTagPeriodResponse value)?  $default,){
final _that = this;
switch (_that) {
case _CalendarDayTagPeriodResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AstrologyTag tag,  String startTime,  String endTime,  String startAt,  String endAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CalendarDayTagPeriodResponse() when $default != null:
return $default(_that.tag,_that.startTime,_that.endTime,_that.startAt,_that.endAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AstrologyTag tag,  String startTime,  String endTime,  String startAt,  String endAt)  $default,) {final _that = this;
switch (_that) {
case _CalendarDayTagPeriodResponse():
return $default(_that.tag,_that.startTime,_that.endTime,_that.startAt,_that.endAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AstrologyTag tag,  String startTime,  String endTime,  String startAt,  String endAt)?  $default,) {final _that = this;
switch (_that) {
case _CalendarDayTagPeriodResponse() when $default != null:
return $default(_that.tag,_that.startTime,_that.endTime,_that.startAt,_that.endAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CalendarDayTagPeriodResponse implements CalendarDayTagPeriodResponse {
  const _CalendarDayTagPeriodResponse({required this.tag, required this.startTime, required this.endTime, required this.startAt, required this.endAt});
  factory _CalendarDayTagPeriodResponse.fromJson(Map<String, dynamic> json) => _$CalendarDayTagPeriodResponseFromJson(json);

/// Canonical required `tag`: supportive, neutral or caution.
@override final  AstrologyTag tag;
/// Inclusive local `startTime`, HH:mm:ss.
@override final  String startTime;
/// Exclusive local `endTime`, HH:mm:ss; final phase ends at 24:00:00.
@override final  String endTime;
/// Inclusive offset-bearing ISO `startAt`, retained verbatim.
@override final  String startAt;
/// Exclusive offset-bearing ISO `endAt`, retained verbatim.
@override final  String endAt;

/// Create a copy of CalendarDayTagPeriodResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CalendarDayTagPeriodResponseCopyWith<_CalendarDayTagPeriodResponse> get copyWith => __$CalendarDayTagPeriodResponseCopyWithImpl<_CalendarDayTagPeriodResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CalendarDayTagPeriodResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CalendarDayTagPeriodResponse&&(identical(other.tag, tag) || other.tag == tag)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.startAt, startAt) || other.startAt == startAt)&&(identical(other.endAt, endAt) || other.endAt == endAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tag,startTime,endTime,startAt,endAt);
}

@override
String toString() {
    return 'CalendarDayTagPeriodResponse(tag: $tag, startTime: $startTime, endTime: $endTime, startAt: $startAt, endAt: $endAt)';
}


}

/// @nodoc
abstract mixin class _$CalendarDayTagPeriodResponseCopyWith<$Res> implements $CalendarDayTagPeriodResponseCopyWith<$Res> {
  factory _$CalendarDayTagPeriodResponseCopyWith(_CalendarDayTagPeriodResponse value, $Res Function(_CalendarDayTagPeriodResponse) _then) = __$CalendarDayTagPeriodResponseCopyWithImpl;
@override @useResult
$Res call({
 AstrologyTag tag, String startTime, String endTime, String startAt, String endAt
});




}
/// @nodoc
class __$CalendarDayTagPeriodResponseCopyWithImpl<$Res>
    implements _$CalendarDayTagPeriodResponseCopyWith<$Res> {
  __$CalendarDayTagPeriodResponseCopyWithImpl(this._self, this._then);

  final _CalendarDayTagPeriodResponse _self;
  final $Res Function(_CalendarDayTagPeriodResponse) _then;

/// Create a copy of CalendarDayTagPeriodResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tag = null,Object? startTime = null,Object? endTime = null,Object? startAt = null,Object? endAt = null,}) {
  return _then(_CalendarDayTagPeriodResponse(
tag: null == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as AstrologyTag,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,startAt: null == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as String,endAt: null == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PersonalCalendarPeriodResponse {

/// Canonical required `tag`, independent of translated reason counts.
 AstrologyTag get tag;/// Inclusive local `startTime`, HH:mm:ss.
 String get startTime;/// Exclusive local `endTime`, HH:mm:ss; final interval ends at 24:00:00.
 String get endTime;/// Canonical zodiac sign under `moonSign`.
 String get moonSign;/// Vedic `nakshatra`; empty in Western mode.
 String get nakshatra;/// Vedic `nakshatraLord`; empty in Western mode.
 String get nakshatraLord;/// Western `lunarMansion`; empty in Vedic mode.
 String get lunarMansion;/// Western `mansionLord`; empty in Vedic mode.
 String get mansionLord;/// Complete factors and localized guidance under `personal`.
 CalendarPersonalFactorsResponse get personal;
/// Create a copy of PersonalCalendarPeriodResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonalCalendarPeriodResponseCopyWith<PersonalCalendarPeriodResponse> get copyWith => _$PersonalCalendarPeriodResponseCopyWithImpl<PersonalCalendarPeriodResponse>(this as PersonalCalendarPeriodResponse, _$identity);

  /// Serializes this PersonalCalendarPeriodResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PersonalCalendarPeriodResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonalCalendarPeriodResponse&&(identical(other.tag, _this.tag) || other.tag == _this.tag)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.moonSign, _this.moonSign) || other.moonSign == _this.moonSign)&&(identical(other.nakshatra, _this.nakshatra) || other.nakshatra == _this.nakshatra)&&(identical(other.nakshatraLord, _this.nakshatraLord) || other.nakshatraLord == _this.nakshatraLord)&&(identical(other.lunarMansion, _this.lunarMansion) || other.lunarMansion == _this.lunarMansion)&&(identical(other.mansionLord, _this.mansionLord) || other.mansionLord == _this.mansionLord)&&(identical(other.personal, _this.personal) || other.personal == _this.personal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PersonalCalendarPeriodResponse;
  return Object.hash(runtimeType,_this.tag,_this.startTime,_this.endTime,_this.moonSign,_this.nakshatra,_this.nakshatraLord,_this.lunarMansion,_this.mansionLord,_this.personal);
}

@override
String toString() {
  final _this = this as PersonalCalendarPeriodResponse;
  return 'PersonalCalendarPeriodResponse(tag: ${_this.tag}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, moonSign: ${_this.moonSign}, nakshatra: ${_this.nakshatra}, nakshatraLord: ${_this.nakshatraLord}, lunarMansion: ${_this.lunarMansion}, mansionLord: ${_this.mansionLord}, personal: ${_this.personal})';
}


}

/// @nodoc
abstract mixin class $PersonalCalendarPeriodResponseCopyWith<$Res>  {
  factory $PersonalCalendarPeriodResponseCopyWith(PersonalCalendarPeriodResponse value, $Res Function(PersonalCalendarPeriodResponse) _then) = _$PersonalCalendarPeriodResponseCopyWithImpl;
@useResult
$Res call({
 AstrologyTag tag, String startTime, String endTime, String moonSign, String nakshatra, String nakshatraLord, String lunarMansion, String mansionLord, CalendarPersonalFactorsResponse personal
});


$CalendarPersonalFactorsResponseCopyWith<$Res> get personal;

}
/// @nodoc
class _$PersonalCalendarPeriodResponseCopyWithImpl<$Res>
    implements $PersonalCalendarPeriodResponseCopyWith<$Res> {
  _$PersonalCalendarPeriodResponseCopyWithImpl(this._self, this._then);

  final PersonalCalendarPeriodResponse _self;
  final $Res Function(PersonalCalendarPeriodResponse) _then;

/// Create a copy of PersonalCalendarPeriodResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tag = null,Object? startTime = null,Object? endTime = null,Object? moonSign = null,Object? nakshatra = null,Object? nakshatraLord = null,Object? lunarMansion = null,Object? mansionLord = null,Object? personal = null,}) {
  return _then(PersonalCalendarPeriodResponse(
tag: null == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as AstrologyTag,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,moonSign: null == moonSign ? _self.moonSign : moonSign // ignore: cast_nullable_to_non_nullable
as String,nakshatra: null == nakshatra ? _self.nakshatra : nakshatra // ignore: cast_nullable_to_non_nullable
as String,nakshatraLord: null == nakshatraLord ? _self.nakshatraLord : nakshatraLord // ignore: cast_nullable_to_non_nullable
as String,lunarMansion: null == lunarMansion ? _self.lunarMansion : lunarMansion // ignore: cast_nullable_to_non_nullable
as String,mansionLord: null == mansionLord ? _self.mansionLord : mansionLord // ignore: cast_nullable_to_non_nullable
as String,personal: null == personal ? _self.personal : personal // ignore: cast_nullable_to_non_nullable
as CalendarPersonalFactorsResponse,
  ));
}
/// Create a copy of PersonalCalendarPeriodResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CalendarPersonalFactorsResponseCopyWith<$Res> get personal {
  
  return $CalendarPersonalFactorsResponseCopyWith<$Res>(_self.personal, (value) {
    return _then(_self.copyWith(personal: value));
  });
}
}


/// Adds pattern-matching-related methods to [PersonalCalendarPeriodResponse].
extension PersonalCalendarPeriodResponsePatterns on PersonalCalendarPeriodResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PersonalCalendarPeriodResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PersonalCalendarPeriodResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PersonalCalendarPeriodResponse value)  $default,){
final _that = this;
switch (_that) {
case _PersonalCalendarPeriodResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PersonalCalendarPeriodResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PersonalCalendarPeriodResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AstrologyTag tag,  String startTime,  String endTime,  String moonSign,  String nakshatra,  String nakshatraLord,  String lunarMansion,  String mansionLord,  CalendarPersonalFactorsResponse personal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PersonalCalendarPeriodResponse() when $default != null:
return $default(_that.tag,_that.startTime,_that.endTime,_that.moonSign,_that.nakshatra,_that.nakshatraLord,_that.lunarMansion,_that.mansionLord,_that.personal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AstrologyTag tag,  String startTime,  String endTime,  String moonSign,  String nakshatra,  String nakshatraLord,  String lunarMansion,  String mansionLord,  CalendarPersonalFactorsResponse personal)  $default,) {final _that = this;
switch (_that) {
case _PersonalCalendarPeriodResponse():
return $default(_that.tag,_that.startTime,_that.endTime,_that.moonSign,_that.nakshatra,_that.nakshatraLord,_that.lunarMansion,_that.mansionLord,_that.personal);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AstrologyTag tag,  String startTime,  String endTime,  String moonSign,  String nakshatra,  String nakshatraLord,  String lunarMansion,  String mansionLord,  CalendarPersonalFactorsResponse personal)?  $default,) {final _that = this;
switch (_that) {
case _PersonalCalendarPeriodResponse() when $default != null:
return $default(_that.tag,_that.startTime,_that.endTime,_that.moonSign,_that.nakshatra,_that.nakshatraLord,_that.lunarMansion,_that.mansionLord,_that.personal);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _PersonalCalendarPeriodResponse implements PersonalCalendarPeriodResponse {
  const _PersonalCalendarPeriodResponse({required this.tag, required this.startTime, required this.endTime, required this.moonSign, required this.nakshatra, required this.nakshatraLord, required this.lunarMansion, required this.mansionLord, required this.personal});
  factory _PersonalCalendarPeriodResponse.fromJson(Map<String, dynamic> json) => _$PersonalCalendarPeriodResponseFromJson(json);

/// Canonical required `tag`, independent of translated reason counts.
@override final  AstrologyTag tag;
/// Inclusive local `startTime`, HH:mm:ss.
@override final  String startTime;
/// Exclusive local `endTime`, HH:mm:ss; final interval ends at 24:00:00.
@override final  String endTime;
/// Canonical zodiac sign under `moonSign`.
@override final  String moonSign;
/// Vedic `nakshatra`; empty in Western mode.
@override final  String nakshatra;
/// Vedic `nakshatraLord`; empty in Western mode.
@override final  String nakshatraLord;
/// Western `lunarMansion`; empty in Vedic mode.
@override final  String lunarMansion;
/// Western `mansionLord`; empty in Vedic mode.
@override final  String mansionLord;
/// Complete factors and localized guidance under `personal`.
@override final  CalendarPersonalFactorsResponse personal;

/// Create a copy of PersonalCalendarPeriodResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PersonalCalendarPeriodResponseCopyWith<_PersonalCalendarPeriodResponse> get copyWith => __$PersonalCalendarPeriodResponseCopyWithImpl<_PersonalCalendarPeriodResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PersonalCalendarPeriodResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PersonalCalendarPeriodResponse&&(identical(other.tag, tag) || other.tag == tag)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.moonSign, moonSign) || other.moonSign == moonSign)&&(identical(other.nakshatra, nakshatra) || other.nakshatra == nakshatra)&&(identical(other.nakshatraLord, nakshatraLord) || other.nakshatraLord == nakshatraLord)&&(identical(other.lunarMansion, lunarMansion) || other.lunarMansion == lunarMansion)&&(identical(other.mansionLord, mansionLord) || other.mansionLord == mansionLord)&&(identical(other.personal, personal) || other.personal == personal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tag,startTime,endTime,moonSign,nakshatra,nakshatraLord,lunarMansion,mansionLord,personal);
}

@override
String toString() {
    return 'PersonalCalendarPeriodResponse(tag: $tag, startTime: $startTime, endTime: $endTime, moonSign: $moonSign, nakshatra: $nakshatra, nakshatraLord: $nakshatraLord, lunarMansion: $lunarMansion, mansionLord: $mansionLord, personal: $personal)';
}


}

/// @nodoc
abstract mixin class _$PersonalCalendarPeriodResponseCopyWith<$Res> implements $PersonalCalendarPeriodResponseCopyWith<$Res> {
  factory _$PersonalCalendarPeriodResponseCopyWith(_PersonalCalendarPeriodResponse value, $Res Function(_PersonalCalendarPeriodResponse) _then) = __$PersonalCalendarPeriodResponseCopyWithImpl;
@override @useResult
$Res call({
 AstrologyTag tag, String startTime, String endTime, String moonSign, String nakshatra, String nakshatraLord, String lunarMansion, String mansionLord, CalendarPersonalFactorsResponse personal
});


@override $CalendarPersonalFactorsResponseCopyWith<$Res> get personal;

}
/// @nodoc
class __$PersonalCalendarPeriodResponseCopyWithImpl<$Res>
    implements _$PersonalCalendarPeriodResponseCopyWith<$Res> {
  __$PersonalCalendarPeriodResponseCopyWithImpl(this._self, this._then);

  final _PersonalCalendarPeriodResponse _self;
  final $Res Function(_PersonalCalendarPeriodResponse) _then;

/// Create a copy of PersonalCalendarPeriodResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tag = null,Object? startTime = null,Object? endTime = null,Object? moonSign = null,Object? nakshatra = null,Object? nakshatraLord = null,Object? lunarMansion = null,Object? mansionLord = null,Object? personal = null,}) {
  return _then(_PersonalCalendarPeriodResponse(
tag: null == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as AstrologyTag,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,moonSign: null == moonSign ? _self.moonSign : moonSign // ignore: cast_nullable_to_non_nullable
as String,nakshatra: null == nakshatra ? _self.nakshatra : nakshatra // ignore: cast_nullable_to_non_nullable
as String,nakshatraLord: null == nakshatraLord ? _self.nakshatraLord : nakshatraLord // ignore: cast_nullable_to_non_nullable
as String,lunarMansion: null == lunarMansion ? _self.lunarMansion : lunarMansion // ignore: cast_nullable_to_non_nullable
as String,mansionLord: null == mansionLord ? _self.mansionLord : mansionLord // ignore: cast_nullable_to_non_nullable
as String,personal: null == personal ? _self.personal : personal // ignore: cast_nullable_to_non_nullable
as CalendarPersonalFactorsResponse,
  ));
}

/// Create a copy of PersonalCalendarPeriodResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CalendarPersonalFactorsResponseCopyWith<$Res> get personal {
  
  return $CalendarPersonalFactorsResponseCopyWith<$Res>(_self.personal, (value) {
    return _then(_self.copyWith(personal: value));
  });
}
}


/// @nodoc
mixin _$CalendarPersonalFactorsResponse {

/// Required Tara Bala under `taraBala`.
 CalendarTaraBalaResponse get taraBala;/// Required Chandra Bala under `chandraBala`.
 CalendarChandraBalaResponse get chandraBala;/// Every localized supportive reason under `supportive`, preserving repeats.
 List<String> get supportive;/// Every localized cautionary reason under `cautions`, preserving repeats.
 List<String> get cautions;/// Complete localized guidance under `explanation`.
 String get explanation;
/// Create a copy of CalendarPersonalFactorsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CalendarPersonalFactorsResponseCopyWith<CalendarPersonalFactorsResponse> get copyWith => _$CalendarPersonalFactorsResponseCopyWithImpl<CalendarPersonalFactorsResponse>(this as CalendarPersonalFactorsResponse, _$identity);

  /// Serializes this CalendarPersonalFactorsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CalendarPersonalFactorsResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CalendarPersonalFactorsResponse&&(identical(other.taraBala, _this.taraBala) || other.taraBala == _this.taraBala)&&(identical(other.chandraBala, _this.chandraBala) || other.chandraBala == _this.chandraBala)&&const DeepCollectionEquality().equals(other.supportive, _this.supportive)&&const DeepCollectionEquality().equals(other.cautions, _this.cautions)&&(identical(other.explanation, _this.explanation) || other.explanation == _this.explanation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CalendarPersonalFactorsResponse;
  return Object.hash(runtimeType,_this.taraBala,_this.chandraBala,const DeepCollectionEquality().hash(_this.supportive),const DeepCollectionEquality().hash(_this.cautions),_this.explanation);
}

@override
String toString() {
  final _this = this as CalendarPersonalFactorsResponse;
  return 'CalendarPersonalFactorsResponse(taraBala: ${_this.taraBala}, chandraBala: ${_this.chandraBala}, supportive: ${_this.supportive}, cautions: ${_this.cautions}, explanation: ${_this.explanation})';
}


}

/// @nodoc
abstract mixin class $CalendarPersonalFactorsResponseCopyWith<$Res>  {
  factory $CalendarPersonalFactorsResponseCopyWith(CalendarPersonalFactorsResponse value, $Res Function(CalendarPersonalFactorsResponse) _then) = _$CalendarPersonalFactorsResponseCopyWithImpl;
@useResult
$Res call({
 CalendarTaraBalaResponse taraBala, CalendarChandraBalaResponse chandraBala, List<String> supportive, List<String> cautions, String explanation
});


$CalendarTaraBalaResponseCopyWith<$Res> get taraBala;$CalendarChandraBalaResponseCopyWith<$Res> get chandraBala;

}
/// @nodoc
class _$CalendarPersonalFactorsResponseCopyWithImpl<$Res>
    implements $CalendarPersonalFactorsResponseCopyWith<$Res> {
  _$CalendarPersonalFactorsResponseCopyWithImpl(this._self, this._then);

  final CalendarPersonalFactorsResponse _self;
  final $Res Function(CalendarPersonalFactorsResponse) _then;

/// Create a copy of CalendarPersonalFactorsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? taraBala = null,Object? chandraBala = null,Object? supportive = null,Object? cautions = null,Object? explanation = null,}) {
  return _then(CalendarPersonalFactorsResponse(
taraBala: null == taraBala ? _self.taraBala : taraBala // ignore: cast_nullable_to_non_nullable
as CalendarTaraBalaResponse,chandraBala: null == chandraBala ? _self.chandraBala : chandraBala // ignore: cast_nullable_to_non_nullable
as CalendarChandraBalaResponse,supportive: null == supportive ? _self.supportive : supportive // ignore: cast_nullable_to_non_nullable
as List<String>,cautions: null == cautions ? _self.cautions : cautions // ignore: cast_nullable_to_non_nullable
as List<String>,explanation: null == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of CalendarPersonalFactorsResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CalendarTaraBalaResponseCopyWith<$Res> get taraBala {
  
  return $CalendarTaraBalaResponseCopyWith<$Res>(_self.taraBala, (value) {
    return _then(_self.copyWith(taraBala: value));
  });
}/// Create a copy of CalendarPersonalFactorsResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CalendarChandraBalaResponseCopyWith<$Res> get chandraBala {
  
  return $CalendarChandraBalaResponseCopyWith<$Res>(_self.chandraBala, (value) {
    return _then(_self.copyWith(chandraBala: value));
  });
}
}


/// Adds pattern-matching-related methods to [CalendarPersonalFactorsResponse].
extension CalendarPersonalFactorsResponsePatterns on CalendarPersonalFactorsResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CalendarPersonalFactorsResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CalendarPersonalFactorsResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CalendarPersonalFactorsResponse value)  $default,){
final _that = this;
switch (_that) {
case _CalendarPersonalFactorsResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CalendarPersonalFactorsResponse value)?  $default,){
final _that = this;
switch (_that) {
case _CalendarPersonalFactorsResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CalendarTaraBalaResponse taraBala,  CalendarChandraBalaResponse chandraBala,  List<String> supportive,  List<String> cautions,  String explanation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CalendarPersonalFactorsResponse() when $default != null:
return $default(_that.taraBala,_that.chandraBala,_that.supportive,_that.cautions,_that.explanation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CalendarTaraBalaResponse taraBala,  CalendarChandraBalaResponse chandraBala,  List<String> supportive,  List<String> cautions,  String explanation)  $default,) {final _that = this;
switch (_that) {
case _CalendarPersonalFactorsResponse():
return $default(_that.taraBala,_that.chandraBala,_that.supportive,_that.cautions,_that.explanation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CalendarTaraBalaResponse taraBala,  CalendarChandraBalaResponse chandraBala,  List<String> supportive,  List<String> cautions,  String explanation)?  $default,) {final _that = this;
switch (_that) {
case _CalendarPersonalFactorsResponse() when $default != null:
return $default(_that.taraBala,_that.chandraBala,_that.supportive,_that.cautions,_that.explanation);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _CalendarPersonalFactorsResponse implements CalendarPersonalFactorsResponse {
  const _CalendarPersonalFactorsResponse({required this.taraBala, required this.chandraBala, required  List<String> supportive, required  List<String> cautions, required this.explanation}): _supportive = supportive,_cautions = cautions;
  factory _CalendarPersonalFactorsResponse.fromJson(Map<String, dynamic> json) => _$CalendarPersonalFactorsResponseFromJson(json);

/// Required Tara Bala under `taraBala`.
@override final  CalendarTaraBalaResponse taraBala;
/// Required Chandra Bala under `chandraBala`.
@override final  CalendarChandraBalaResponse chandraBala;
/// Every localized supportive reason under `supportive`, preserving repeats.
 final  List<String> _supportive;
/// Every localized supportive reason under `supportive`, preserving repeats.
@override List<String> get supportive {
  if (_supportive is EqualUnmodifiableListView) return _supportive;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_supportive);
}

/// Every localized cautionary reason under `cautions`, preserving repeats.
 final  List<String> _cautions;
/// Every localized cautionary reason under `cautions`, preserving repeats.
@override List<String> get cautions {
  if (_cautions is EqualUnmodifiableListView) return _cautions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cautions);
}

/// Complete localized guidance under `explanation`.
@override final  String explanation;

/// Create a copy of CalendarPersonalFactorsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CalendarPersonalFactorsResponseCopyWith<_CalendarPersonalFactorsResponse> get copyWith => __$CalendarPersonalFactorsResponseCopyWithImpl<_CalendarPersonalFactorsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CalendarPersonalFactorsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CalendarPersonalFactorsResponse&&(identical(other.taraBala, taraBala) || other.taraBala == taraBala)&&(identical(other.chandraBala, chandraBala) || other.chandraBala == chandraBala)&&const DeepCollectionEquality().equals(other.supportive, _supportive)&&const DeepCollectionEquality().equals(other.cautions, _cautions)&&(identical(other.explanation, explanation) || other.explanation == explanation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,taraBala,chandraBala,const DeepCollectionEquality().hash(_supportive),const DeepCollectionEquality().hash(_cautions),explanation);
}

@override
String toString() {
    return 'CalendarPersonalFactorsResponse(taraBala: $taraBala, chandraBala: $chandraBala, supportive: $supportive, cautions: $cautions, explanation: $explanation)';
}


}

/// @nodoc
abstract mixin class _$CalendarPersonalFactorsResponseCopyWith<$Res> implements $CalendarPersonalFactorsResponseCopyWith<$Res> {
  factory _$CalendarPersonalFactorsResponseCopyWith(_CalendarPersonalFactorsResponse value, $Res Function(_CalendarPersonalFactorsResponse) _then) = __$CalendarPersonalFactorsResponseCopyWithImpl;
@override @useResult
$Res call({
 CalendarTaraBalaResponse taraBala, CalendarChandraBalaResponse chandraBala, List<String> supportive, List<String> cautions, String explanation
});


@override $CalendarTaraBalaResponseCopyWith<$Res> get taraBala;@override $CalendarChandraBalaResponseCopyWith<$Res> get chandraBala;

}
/// @nodoc
class __$CalendarPersonalFactorsResponseCopyWithImpl<$Res>
    implements _$CalendarPersonalFactorsResponseCopyWith<$Res> {
  __$CalendarPersonalFactorsResponseCopyWithImpl(this._self, this._then);

  final _CalendarPersonalFactorsResponse _self;
  final $Res Function(_CalendarPersonalFactorsResponse) _then;

/// Create a copy of CalendarPersonalFactorsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? taraBala = null,Object? chandraBala = null,Object? supportive = null,Object? cautions = null,Object? explanation = null,}) {
  return _then(_CalendarPersonalFactorsResponse(
taraBala: null == taraBala ? _self.taraBala : taraBala // ignore: cast_nullable_to_non_nullable
as CalendarTaraBalaResponse,chandraBala: null == chandraBala ? _self.chandraBala : chandraBala // ignore: cast_nullable_to_non_nullable
as CalendarChandraBalaResponse,supportive: null == supportive ? _self._supportive : supportive // ignore: cast_nullable_to_non_nullable
as List<String>,cautions: null == cautions ? _self._cautions : cautions // ignore: cast_nullable_to_non_nullable
as List<String>,explanation: null == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of CalendarPersonalFactorsResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CalendarTaraBalaResponseCopyWith<$Res> get taraBala {
  
  return $CalendarTaraBalaResponseCopyWith<$Res>(_self.taraBala, (value) {
    return _then(_self.copyWith(taraBala: value));
  });
}/// Create a copy of CalendarPersonalFactorsResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CalendarChandraBalaResponseCopyWith<$Res> get chandraBala {
  
  return $CalendarChandraBalaResponseCopyWith<$Res>(_self.chandraBala, (value) {
    return _then(_self.copyWith(chandraBala: value));
  });
}
}


/// @nodoc
mixin _$CalendarTaraBalaResponse {

/// Canonical Tara name under `taraName`.
 String get taraName;/// Required `nature`: favorable, unfavorable or neutral.
 TaraNature get nature;
/// Create a copy of CalendarTaraBalaResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CalendarTaraBalaResponseCopyWith<CalendarTaraBalaResponse> get copyWith => _$CalendarTaraBalaResponseCopyWithImpl<CalendarTaraBalaResponse>(this as CalendarTaraBalaResponse, _$identity);

  /// Serializes this CalendarTaraBalaResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CalendarTaraBalaResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CalendarTaraBalaResponse&&(identical(other.taraName, _this.taraName) || other.taraName == _this.taraName)&&(identical(other.nature, _this.nature) || other.nature == _this.nature));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CalendarTaraBalaResponse;
  return Object.hash(runtimeType,_this.taraName,_this.nature);
}

@override
String toString() {
  final _this = this as CalendarTaraBalaResponse;
  return 'CalendarTaraBalaResponse(taraName: ${_this.taraName}, nature: ${_this.nature})';
}


}

/// @nodoc
abstract mixin class $CalendarTaraBalaResponseCopyWith<$Res>  {
  factory $CalendarTaraBalaResponseCopyWith(CalendarTaraBalaResponse value, $Res Function(CalendarTaraBalaResponse) _then) = _$CalendarTaraBalaResponseCopyWithImpl;
@useResult
$Res call({
 String taraName, TaraNature nature
});




}
/// @nodoc
class _$CalendarTaraBalaResponseCopyWithImpl<$Res>
    implements $CalendarTaraBalaResponseCopyWith<$Res> {
  _$CalendarTaraBalaResponseCopyWithImpl(this._self, this._then);

  final CalendarTaraBalaResponse _self;
  final $Res Function(CalendarTaraBalaResponse) _then;

/// Create a copy of CalendarTaraBalaResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? taraName = null,Object? nature = null,}) {
  return _then(CalendarTaraBalaResponse(
taraName: null == taraName ? _self.taraName : taraName // ignore: cast_nullable_to_non_nullable
as String,nature: null == nature ? _self.nature : nature // ignore: cast_nullable_to_non_nullable
as TaraNature,
  ));
}

}


/// Adds pattern-matching-related methods to [CalendarTaraBalaResponse].
extension CalendarTaraBalaResponsePatterns on CalendarTaraBalaResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CalendarTaraBalaResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CalendarTaraBalaResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CalendarTaraBalaResponse value)  $default,){
final _that = this;
switch (_that) {
case _CalendarTaraBalaResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CalendarTaraBalaResponse value)?  $default,){
final _that = this;
switch (_that) {
case _CalendarTaraBalaResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String taraName,  TaraNature nature)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CalendarTaraBalaResponse() when $default != null:
return $default(_that.taraName,_that.nature);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String taraName,  TaraNature nature)  $default,) {final _that = this;
switch (_that) {
case _CalendarTaraBalaResponse():
return $default(_that.taraName,_that.nature);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String taraName,  TaraNature nature)?  $default,) {final _that = this;
switch (_that) {
case _CalendarTaraBalaResponse() when $default != null:
return $default(_that.taraName,_that.nature);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CalendarTaraBalaResponse implements CalendarTaraBalaResponse {
  const _CalendarTaraBalaResponse({required this.taraName, required this.nature});
  factory _CalendarTaraBalaResponse.fromJson(Map<String, dynamic> json) => _$CalendarTaraBalaResponseFromJson(json);

/// Canonical Tara name under `taraName`.
@override final  String taraName;
/// Required `nature`: favorable, unfavorable or neutral.
@override final  TaraNature nature;

/// Create a copy of CalendarTaraBalaResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CalendarTaraBalaResponseCopyWith<_CalendarTaraBalaResponse> get copyWith => __$CalendarTaraBalaResponseCopyWithImpl<_CalendarTaraBalaResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CalendarTaraBalaResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CalendarTaraBalaResponse&&(identical(other.taraName, taraName) || other.taraName == taraName)&&(identical(other.nature, nature) || other.nature == nature));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,taraName,nature);
}

@override
String toString() {
    return 'CalendarTaraBalaResponse(taraName: $taraName, nature: $nature)';
}


}

/// @nodoc
abstract mixin class _$CalendarTaraBalaResponseCopyWith<$Res> implements $CalendarTaraBalaResponseCopyWith<$Res> {
  factory _$CalendarTaraBalaResponseCopyWith(_CalendarTaraBalaResponse value, $Res Function(_CalendarTaraBalaResponse) _then) = __$CalendarTaraBalaResponseCopyWithImpl;
@override @useResult
$Res call({
 String taraName, TaraNature nature
});




}
/// @nodoc
class __$CalendarTaraBalaResponseCopyWithImpl<$Res>
    implements _$CalendarTaraBalaResponseCopyWith<$Res> {
  __$CalendarTaraBalaResponseCopyWithImpl(this._self, this._then);

  final _CalendarTaraBalaResponse _self;
  final $Res Function(_CalendarTaraBalaResponse) _then;

/// Create a copy of CalendarTaraBalaResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? taraName = null,Object? nature = null,}) {
  return _then(_CalendarTaraBalaResponse(
taraName: null == taraName ? _self.taraName : taraName // ignore: cast_nullable_to_non_nullable
as String,nature: null == nature ? _self.nature : nature // ignore: cast_nullable_to_non_nullable
as TaraNature,
  ));
}


}


/// @nodoc
mixin _$CalendarChandraBalaResponse {

/// Transit Moon's whole-sign house from natal Moon, under `houseFromNatalMoon`.
 int get houseFromNatalMoon;/// Canonical favorable flag under `favorable`.
 bool get favorable;
/// Create a copy of CalendarChandraBalaResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CalendarChandraBalaResponseCopyWith<CalendarChandraBalaResponse> get copyWith => _$CalendarChandraBalaResponseCopyWithImpl<CalendarChandraBalaResponse>(this as CalendarChandraBalaResponse, _$identity);

  /// Serializes this CalendarChandraBalaResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CalendarChandraBalaResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CalendarChandraBalaResponse&&(identical(other.houseFromNatalMoon, _this.houseFromNatalMoon) || other.houseFromNatalMoon == _this.houseFromNatalMoon)&&(identical(other.favorable, _this.favorable) || other.favorable == _this.favorable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CalendarChandraBalaResponse;
  return Object.hash(runtimeType,_this.houseFromNatalMoon,_this.favorable);
}

@override
String toString() {
  final _this = this as CalendarChandraBalaResponse;
  return 'CalendarChandraBalaResponse(houseFromNatalMoon: ${_this.houseFromNatalMoon}, favorable: ${_this.favorable})';
}


}

/// @nodoc
abstract mixin class $CalendarChandraBalaResponseCopyWith<$Res>  {
  factory $CalendarChandraBalaResponseCopyWith(CalendarChandraBalaResponse value, $Res Function(CalendarChandraBalaResponse) _then) = _$CalendarChandraBalaResponseCopyWithImpl;
@useResult
$Res call({
 int houseFromNatalMoon, bool favorable
});




}
/// @nodoc
class _$CalendarChandraBalaResponseCopyWithImpl<$Res>
    implements $CalendarChandraBalaResponseCopyWith<$Res> {
  _$CalendarChandraBalaResponseCopyWithImpl(this._self, this._then);

  final CalendarChandraBalaResponse _self;
  final $Res Function(CalendarChandraBalaResponse) _then;

/// Create a copy of CalendarChandraBalaResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? houseFromNatalMoon = null,Object? favorable = null,}) {
  return _then(CalendarChandraBalaResponse(
houseFromNatalMoon: null == houseFromNatalMoon ? _self.houseFromNatalMoon : houseFromNatalMoon // ignore: cast_nullable_to_non_nullable
as int,favorable: null == favorable ? _self.favorable : favorable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CalendarChandraBalaResponse].
extension CalendarChandraBalaResponsePatterns on CalendarChandraBalaResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CalendarChandraBalaResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CalendarChandraBalaResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CalendarChandraBalaResponse value)  $default,){
final _that = this;
switch (_that) {
case _CalendarChandraBalaResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CalendarChandraBalaResponse value)?  $default,){
final _that = this;
switch (_that) {
case _CalendarChandraBalaResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int houseFromNatalMoon,  bool favorable)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CalendarChandraBalaResponse() when $default != null:
return $default(_that.houseFromNatalMoon,_that.favorable);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int houseFromNatalMoon,  bool favorable)  $default,) {final _that = this;
switch (_that) {
case _CalendarChandraBalaResponse():
return $default(_that.houseFromNatalMoon,_that.favorable);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int houseFromNatalMoon,  bool favorable)?  $default,) {final _that = this;
switch (_that) {
case _CalendarChandraBalaResponse() when $default != null:
return $default(_that.houseFromNatalMoon,_that.favorable);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CalendarChandraBalaResponse implements CalendarChandraBalaResponse {
  const _CalendarChandraBalaResponse({required this.houseFromNatalMoon, required this.favorable});
  factory _CalendarChandraBalaResponse.fromJson(Map<String, dynamic> json) => _$CalendarChandraBalaResponseFromJson(json);

/// Transit Moon's whole-sign house from natal Moon, under `houseFromNatalMoon`.
@override final  int houseFromNatalMoon;
/// Canonical favorable flag under `favorable`.
@override final  bool favorable;

/// Create a copy of CalendarChandraBalaResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CalendarChandraBalaResponseCopyWith<_CalendarChandraBalaResponse> get copyWith => __$CalendarChandraBalaResponseCopyWithImpl<_CalendarChandraBalaResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CalendarChandraBalaResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CalendarChandraBalaResponse&&(identical(other.houseFromNatalMoon, houseFromNatalMoon) || other.houseFromNatalMoon == houseFromNatalMoon)&&(identical(other.favorable, favorable) || other.favorable == favorable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,houseFromNatalMoon,favorable);
}

@override
String toString() {
    return 'CalendarChandraBalaResponse(houseFromNatalMoon: $houseFromNatalMoon, favorable: $favorable)';
}


}

/// @nodoc
abstract mixin class _$CalendarChandraBalaResponseCopyWith<$Res> implements $CalendarChandraBalaResponseCopyWith<$Res> {
  factory _$CalendarChandraBalaResponseCopyWith(_CalendarChandraBalaResponse value, $Res Function(_CalendarChandraBalaResponse) _then) = __$CalendarChandraBalaResponseCopyWithImpl;
@override @useResult
$Res call({
 int houseFromNatalMoon, bool favorable
});




}
/// @nodoc
class __$CalendarChandraBalaResponseCopyWithImpl<$Res>
    implements _$CalendarChandraBalaResponseCopyWith<$Res> {
  __$CalendarChandraBalaResponseCopyWithImpl(this._self, this._then);

  final _CalendarChandraBalaResponse _self;
  final $Res Function(_CalendarChandraBalaResponse) _then;

/// Create a copy of CalendarChandraBalaResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? houseFromNatalMoon = null,Object? favorable = null,}) {
  return _then(_CalendarChandraBalaResponse(
houseFromNatalMoon: null == houseFromNatalMoon ? _self.houseFromNatalMoon : houseFromNatalMoon // ignore: cast_nullable_to_non_nullable
as int,favorable: null == favorable ? _self.favorable : favorable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
