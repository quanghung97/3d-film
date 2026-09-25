// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal_calendar_day_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JournalCalendarDayResponse {

/// Date-only, `YYYY-MM-DD`, under `day`.
 String get day;/// Whether at least one entry exists for [day], under `hasJournal`.
 bool get hasJournal;/// Whether a life event falls on [day], under `hasEvent`. Defaults to
/// false when absent so an older backend still parses.
 bool get hasEvent;
/// Create a copy of JournalCalendarDayResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalCalendarDayResponseCopyWith<JournalCalendarDayResponse> get copyWith => _$JournalCalendarDayResponseCopyWithImpl<JournalCalendarDayResponse>(this as JournalCalendarDayResponse, _$identity);

  /// Serializes this JournalCalendarDayResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as JournalCalendarDayResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalCalendarDayResponse&&(identical(other.day, _this.day) || other.day == _this.day)&&(identical(other.hasJournal, _this.hasJournal) || other.hasJournal == _this.hasJournal)&&(identical(other.hasEvent, _this.hasEvent) || other.hasEvent == _this.hasEvent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalCalendarDayResponse;
  return Object.hash(runtimeType,_this.day,_this.hasJournal,_this.hasEvent);
}

@override
String toString() {
  final _this = this as JournalCalendarDayResponse;
  return 'JournalCalendarDayResponse(day: ${_this.day}, hasJournal: ${_this.hasJournal}, hasEvent: ${_this.hasEvent})';
}


}

/// @nodoc
abstract mixin class $JournalCalendarDayResponseCopyWith<$Res>  {
  factory $JournalCalendarDayResponseCopyWith(JournalCalendarDayResponse value, $Res Function(JournalCalendarDayResponse) _then) = _$JournalCalendarDayResponseCopyWithImpl;
@useResult
$Res call({
 String day, bool hasJournal, bool hasEvent
});




}
/// @nodoc
class _$JournalCalendarDayResponseCopyWithImpl<$Res>
    implements $JournalCalendarDayResponseCopyWith<$Res> {
  _$JournalCalendarDayResponseCopyWithImpl(this._self, this._then);

  final JournalCalendarDayResponse _self;
  final $Res Function(JournalCalendarDayResponse) _then;

/// Create a copy of JournalCalendarDayResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? hasJournal = null,Object? hasEvent = null,}) {
  return _then(JournalCalendarDayResponse(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as String,hasJournal: null == hasJournal ? _self.hasJournal : hasJournal // ignore: cast_nullable_to_non_nullable
as bool,hasEvent: null == hasEvent ? _self.hasEvent : hasEvent // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalCalendarDayResponse].
extension JournalCalendarDayResponsePatterns on JournalCalendarDayResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalCalendarDayResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalCalendarDayResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalCalendarDayResponse value)  $default,){
final _that = this;
switch (_that) {
case _JournalCalendarDayResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalCalendarDayResponse value)?  $default,){
final _that = this;
switch (_that) {
case _JournalCalendarDayResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String day,  bool hasJournal,  bool hasEvent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalCalendarDayResponse() when $default != null:
return $default(_that.day,_that.hasJournal,_that.hasEvent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String day,  bool hasJournal,  bool hasEvent)  $default,) {final _that = this;
switch (_that) {
case _JournalCalendarDayResponse():
return $default(_that.day,_that.hasJournal,_that.hasEvent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String day,  bool hasJournal,  bool hasEvent)?  $default,) {final _that = this;
switch (_that) {
case _JournalCalendarDayResponse() when $default != null:
return $default(_that.day,_that.hasJournal,_that.hasEvent);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JournalCalendarDayResponse implements JournalCalendarDayResponse {
  const _JournalCalendarDayResponse({required this.day, required this.hasJournal, this.hasEvent = false});
  factory _JournalCalendarDayResponse.fromJson(Map<String, dynamic> json) => _$JournalCalendarDayResponseFromJson(json);

/// Date-only, `YYYY-MM-DD`, under `day`.
@override final  String day;
/// Whether at least one entry exists for [day], under `hasJournal`.
@override final  bool hasJournal;
/// Whether a life event falls on [day], under `hasEvent`. Defaults to
/// false when absent so an older backend still parses.
@override@JsonKey() final  bool hasEvent;

/// Create a copy of JournalCalendarDayResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalCalendarDayResponseCopyWith<_JournalCalendarDayResponse> get copyWith => __$JournalCalendarDayResponseCopyWithImpl<_JournalCalendarDayResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JournalCalendarDayResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalCalendarDayResponse&&(identical(other.day, day) || other.day == day)&&(identical(other.hasJournal, hasJournal) || other.hasJournal == hasJournal)&&(identical(other.hasEvent, hasEvent) || other.hasEvent == hasEvent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,day,hasJournal,hasEvent);
}

@override
String toString() {
    return 'JournalCalendarDayResponse(day: $day, hasJournal: $hasJournal, hasEvent: $hasEvent)';
}


}

/// @nodoc
abstract mixin class _$JournalCalendarDayResponseCopyWith<$Res> implements $JournalCalendarDayResponseCopyWith<$Res> {
  factory _$JournalCalendarDayResponseCopyWith(_JournalCalendarDayResponse value, $Res Function(_JournalCalendarDayResponse) _then) = __$JournalCalendarDayResponseCopyWithImpl;
@override @useResult
$Res call({
 String day, bool hasJournal, bool hasEvent
});




}
/// @nodoc
class __$JournalCalendarDayResponseCopyWithImpl<$Res>
    implements _$JournalCalendarDayResponseCopyWith<$Res> {
  __$JournalCalendarDayResponseCopyWithImpl(this._self, this._then);

  final _JournalCalendarDayResponse _self;
  final $Res Function(_JournalCalendarDayResponse) _then;

/// Create a copy of JournalCalendarDayResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? day = null,Object? hasJournal = null,Object? hasEvent = null,}) {
  return _then(_JournalCalendarDayResponse(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as String,hasJournal: null == hasJournal ? _self.hasJournal : hasJournal // ignore: cast_nullable_to_non_nullable
as bool,hasEvent: null == hasEvent ? _self.hasEvent : hasEvent // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
