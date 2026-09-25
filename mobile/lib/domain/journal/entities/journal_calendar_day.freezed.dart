// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal_calendar_day.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$JournalCalendarDay {

/// Date-only, `YYYY-MM-DD`, resolved server-side in the user's timezone.
 String get day;/// Whether at least one journal entry exists for [day].
 bool get hasJournal;/// Whether a life event falls on [day] (UC-JOUR-S-02 — journal and events
/// share one axis).
///
/// NOT RENDERED YET, on purpose. Two things are missing and neither is
/// this layer's to invent:
///  - no marker design exists (Figma `341:10344` draws only the journal
///    star), so there is nothing to draw;
///  - the backend never writes `calendar_days.has_event`, so it is always
///    `false` today.
/// Parsed now so the contract is honoured and the day cell can render it
/// the moment either gap closes.
 bool get hasEvent;
/// Create a copy of JournalCalendarDay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalCalendarDayCopyWith<JournalCalendarDay> get copyWith => _$JournalCalendarDayCopyWithImpl<JournalCalendarDay>(this as JournalCalendarDay, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JournalCalendarDay;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalCalendarDay&&(identical(other.day, _this.day) || other.day == _this.day)&&(identical(other.hasJournal, _this.hasJournal) || other.hasJournal == _this.hasJournal)&&(identical(other.hasEvent, _this.hasEvent) || other.hasEvent == _this.hasEvent));
}


@override
int get hashCode {
  final _this = this as JournalCalendarDay;
  return Object.hash(runtimeType,_this.day,_this.hasJournal,_this.hasEvent);
}

@override
String toString() {
  final _this = this as JournalCalendarDay;
  return 'JournalCalendarDay(day: ${_this.day}, hasJournal: ${_this.hasJournal}, hasEvent: ${_this.hasEvent})';
}


}

/// @nodoc
abstract mixin class $JournalCalendarDayCopyWith<$Res>  {
  factory $JournalCalendarDayCopyWith(JournalCalendarDay value, $Res Function(JournalCalendarDay) _then) = _$JournalCalendarDayCopyWithImpl;
@useResult
$Res call({
 String day, bool hasJournal, bool hasEvent
});




}
/// @nodoc
class _$JournalCalendarDayCopyWithImpl<$Res>
    implements $JournalCalendarDayCopyWith<$Res> {
  _$JournalCalendarDayCopyWithImpl(this._self, this._then);

  final JournalCalendarDay _self;
  final $Res Function(JournalCalendarDay) _then;

/// Create a copy of JournalCalendarDay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? hasJournal = null,Object? hasEvent = null,}) {
  return _then(JournalCalendarDay(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as String,hasJournal: null == hasJournal ? _self.hasJournal : hasJournal // ignore: cast_nullable_to_non_nullable
as bool,hasEvent: null == hasEvent ? _self.hasEvent : hasEvent // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalCalendarDay].
extension JournalCalendarDayPatterns on JournalCalendarDay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalCalendarDay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalCalendarDay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalCalendarDay value)  $default,){
final _that = this;
switch (_that) {
case _JournalCalendarDay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalCalendarDay value)?  $default,){
final _that = this;
switch (_that) {
case _JournalCalendarDay() when $default != null:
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
case _JournalCalendarDay() when $default != null:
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
case _JournalCalendarDay():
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
case _JournalCalendarDay() when $default != null:
return $default(_that.day,_that.hasJournal,_that.hasEvent);case _:
  return null;

}
}

}

/// @nodoc


class _JournalCalendarDay implements JournalCalendarDay {
  const _JournalCalendarDay({required this.day, required this.hasJournal, this.hasEvent = false});
  

/// Date-only, `YYYY-MM-DD`, resolved server-side in the user's timezone.
@override final  String day;
/// Whether at least one journal entry exists for [day].
@override final  bool hasJournal;
/// Whether a life event falls on [day] (UC-JOUR-S-02 — journal and events
/// share one axis).
///
/// NOT RENDERED YET, on purpose. Two things are missing and neither is
/// this layer's to invent:
///  - no marker design exists (Figma `341:10344` draws only the journal
///    star), so there is nothing to draw;
///  - the backend never writes `calendar_days.has_event`, so it is always
///    `false` today.
/// Parsed now so the contract is honoured and the day cell can render it
/// the moment either gap closes.
@override@JsonKey() final  bool hasEvent;

/// Create a copy of JournalCalendarDay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalCalendarDayCopyWith<_JournalCalendarDay> get copyWith => __$JournalCalendarDayCopyWithImpl<_JournalCalendarDay>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalCalendarDay&&(identical(other.day, day) || other.day == day)&&(identical(other.hasJournal, hasJournal) || other.hasJournal == hasJournal)&&(identical(other.hasEvent, hasEvent) || other.hasEvent == hasEvent));
}


@override
int get hashCode {
    return Object.hash(runtimeType,day,hasJournal,hasEvent);
}

@override
String toString() {
    return 'JournalCalendarDay(day: $day, hasJournal: $hasJournal, hasEvent: $hasEvent)';
}


}

/// @nodoc
abstract mixin class _$JournalCalendarDayCopyWith<$Res> implements $JournalCalendarDayCopyWith<$Res> {
  factory _$JournalCalendarDayCopyWith(_JournalCalendarDay value, $Res Function(_JournalCalendarDay) _then) = __$JournalCalendarDayCopyWithImpl;
@override @useResult
$Res call({
 String day, bool hasJournal, bool hasEvent
});




}
/// @nodoc
class __$JournalCalendarDayCopyWithImpl<$Res>
    implements _$JournalCalendarDayCopyWith<$Res> {
  __$JournalCalendarDayCopyWithImpl(this._self, this._then);

  final _JournalCalendarDay _self;
  final $Res Function(_JournalCalendarDay) _then;

/// Create a copy of JournalCalendarDay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? day = null,Object? hasJournal = null,Object? hasEvent = null,}) {
  return _then(_JournalCalendarDay(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as String,hasJournal: null == hasJournal ? _self.hasJournal : hasJournal // ignore: cast_nullable_to_non_nullable
as bool,hasEvent: null == hasEvent ? _self.hasEvent : hasEvent // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
