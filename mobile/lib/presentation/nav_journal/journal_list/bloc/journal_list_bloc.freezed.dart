// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal_list_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$JournalListEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalListEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'JournalListEvent()';
}


}

/// @nodoc
class $JournalListEventCopyWith<$Res>  {
$JournalListEventCopyWith(JournalListEvent _, $Res Function(JournalListEvent) __);
}


/// Adds pattern-matching-related methods to [JournalListEvent].
extension JournalListEventPatterns on JournalListEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( JournalListStarted value)?  started,TResult Function( JournalListRefreshed value)?  refreshed,TResult Function( JournalListVisitAccessChanged value)?  visitAccessChanged,TResult Function( JournalListLoadMoreRequested value)?  loadMoreRequested,TResult Function( JournalListCalendarMonthShown value)?  calendarMonthShown,TResult Function( JournalListCalendarDaySelected value)?  calendarDaySelected,TResult Function( JournalListCalendarDayCleared value)?  calendarDayCleared,TResult Function( JournalListUnlockAcknowledged value)?  unlockAcknowledged,required TResult orElse(),}){
final _that = this;
switch (_that) {
case JournalListStarted() when started != null:
return started(_that);case JournalListRefreshed() when refreshed != null:
return refreshed(_that);case JournalListVisitAccessChanged() when visitAccessChanged != null:
return visitAccessChanged(_that);case JournalListLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested(_that);case JournalListCalendarMonthShown() when calendarMonthShown != null:
return calendarMonthShown(_that);case JournalListCalendarDaySelected() when calendarDaySelected != null:
return calendarDaySelected(_that);case JournalListCalendarDayCleared() when calendarDayCleared != null:
return calendarDayCleared(_that);case JournalListUnlockAcknowledged() when unlockAcknowledged != null:
return unlockAcknowledged(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( JournalListStarted value)  started,required TResult Function( JournalListRefreshed value)  refreshed,required TResult Function( JournalListVisitAccessChanged value)  visitAccessChanged,required TResult Function( JournalListLoadMoreRequested value)  loadMoreRequested,required TResult Function( JournalListCalendarMonthShown value)  calendarMonthShown,required TResult Function( JournalListCalendarDaySelected value)  calendarDaySelected,required TResult Function( JournalListCalendarDayCleared value)  calendarDayCleared,required TResult Function( JournalListUnlockAcknowledged value)  unlockAcknowledged,}){
final _that = this;
switch (_that) {
case JournalListStarted():
return started(_that);case JournalListRefreshed():
return refreshed(_that);case JournalListVisitAccessChanged():
return visitAccessChanged(_that);case JournalListLoadMoreRequested():
return loadMoreRequested(_that);case JournalListCalendarMonthShown():
return calendarMonthShown(_that);case JournalListCalendarDaySelected():
return calendarDaySelected(_that);case JournalListCalendarDayCleared():
return calendarDayCleared(_that);case JournalListUnlockAcknowledged():
return unlockAcknowledged(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( JournalListStarted value)?  started,TResult? Function( JournalListRefreshed value)?  refreshed,TResult? Function( JournalListVisitAccessChanged value)?  visitAccessChanged,TResult? Function( JournalListLoadMoreRequested value)?  loadMoreRequested,TResult? Function( JournalListCalendarMonthShown value)?  calendarMonthShown,TResult? Function( JournalListCalendarDaySelected value)?  calendarDaySelected,TResult? Function( JournalListCalendarDayCleared value)?  calendarDayCleared,TResult? Function( JournalListUnlockAcknowledged value)?  unlockAcknowledged,}){
final _that = this;
switch (_that) {
case JournalListStarted() when started != null:
return started(_that);case JournalListRefreshed() when refreshed != null:
return refreshed(_that);case JournalListVisitAccessChanged() when visitAccessChanged != null:
return visitAccessChanged(_that);case JournalListLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested(_that);case JournalListCalendarMonthShown() when calendarMonthShown != null:
return calendarMonthShown(_that);case JournalListCalendarDaySelected() when calendarDaySelected != null:
return calendarDaySelected(_that);case JournalListCalendarDayCleared() when calendarDayCleared != null:
return calendarDayCleared(_that);case JournalListUnlockAcknowledged() when unlockAcknowledged != null:
return unlockAcknowledged(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function( int? accessVersion)?  refreshed,TResult Function( int accessVersion,  DateTime month,  bool refresh,  DateTime? selectedDay)?  visitAccessChanged,TResult Function()?  loadMoreRequested,TResult Function( DateTime month)?  calendarMonthShown,TResult Function( DateTime day)?  calendarDaySelected,TResult Function()?  calendarDayCleared,TResult Function()?  unlockAcknowledged,required TResult orElse(),}) {final _that = this;
switch (_that) {
case JournalListStarted() when started != null:
return started();case JournalListRefreshed() when refreshed != null:
return refreshed(_that.accessVersion);case JournalListVisitAccessChanged() when visitAccessChanged != null:
return visitAccessChanged(_that.accessVersion,_that.month,_that.refresh,_that.selectedDay);case JournalListLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested();case JournalListCalendarMonthShown() when calendarMonthShown != null:
return calendarMonthShown(_that.month);case JournalListCalendarDaySelected() when calendarDaySelected != null:
return calendarDaySelected(_that.day);case JournalListCalendarDayCleared() when calendarDayCleared != null:
return calendarDayCleared();case JournalListUnlockAcknowledged() when unlockAcknowledged != null:
return unlockAcknowledged();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function( int? accessVersion)  refreshed,required TResult Function( int accessVersion,  DateTime month,  bool refresh,  DateTime? selectedDay)  visitAccessChanged,required TResult Function()  loadMoreRequested,required TResult Function( DateTime month)  calendarMonthShown,required TResult Function( DateTime day)  calendarDaySelected,required TResult Function()  calendarDayCleared,required TResult Function()  unlockAcknowledged,}) {final _that = this;
switch (_that) {
case JournalListStarted():
return started();case JournalListRefreshed():
return refreshed(_that.accessVersion);case JournalListVisitAccessChanged():
return visitAccessChanged(_that.accessVersion,_that.month,_that.refresh,_that.selectedDay);case JournalListLoadMoreRequested():
return loadMoreRequested();case JournalListCalendarMonthShown():
return calendarMonthShown(_that.month);case JournalListCalendarDaySelected():
return calendarDaySelected(_that.day);case JournalListCalendarDayCleared():
return calendarDayCleared();case JournalListUnlockAcknowledged():
return unlockAcknowledged();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function( int? accessVersion)?  refreshed,TResult? Function( int accessVersion,  DateTime month,  bool refresh,  DateTime? selectedDay)?  visitAccessChanged,TResult? Function()?  loadMoreRequested,TResult? Function( DateTime month)?  calendarMonthShown,TResult? Function( DateTime day)?  calendarDaySelected,TResult? Function()?  calendarDayCleared,TResult? Function()?  unlockAcknowledged,}) {final _that = this;
switch (_that) {
case JournalListStarted() when started != null:
return started();case JournalListRefreshed() when refreshed != null:
return refreshed(_that.accessVersion);case JournalListVisitAccessChanged() when visitAccessChanged != null:
return visitAccessChanged(_that.accessVersion,_that.month,_that.refresh,_that.selectedDay);case JournalListLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested();case JournalListCalendarMonthShown() when calendarMonthShown != null:
return calendarMonthShown(_that.month);case JournalListCalendarDaySelected() when calendarDaySelected != null:
return calendarDaySelected(_that.day);case JournalListCalendarDayCleared() when calendarDayCleared != null:
return calendarDayCleared();case JournalListUnlockAcknowledged() when unlockAcknowledged != null:
return unlockAcknowledged();case _:
  return null;

}
}

}

/// @nodoc


class JournalListStarted implements JournalListEvent {
  const JournalListStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalListStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'JournalListEvent.started()';
}


}




/// @nodoc


class JournalListRefreshed implements JournalListEvent {
  const JournalListRefreshed({this.accessVersion});
  

 final  int? accessVersion;

/// Create a copy of JournalListEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalListRefreshedCopyWith<JournalListRefreshed> get copyWith => _$JournalListRefreshedCopyWithImpl<JournalListRefreshed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalListRefreshed&&(identical(other.accessVersion, accessVersion) || other.accessVersion == accessVersion));
}


@override
int get hashCode {
    return Object.hash(runtimeType,accessVersion);
}

@override
String toString() {
    return 'JournalListEvent.refreshed(accessVersion: $accessVersion)';
}


}

/// @nodoc
abstract mixin class $JournalListRefreshedCopyWith<$Res> implements $JournalListEventCopyWith<$Res> {
  factory $JournalListRefreshedCopyWith(JournalListRefreshed value, $Res Function(JournalListRefreshed) _then) = _$JournalListRefreshedCopyWithImpl;
@useResult
$Res call({
 int? accessVersion
});




}
/// @nodoc
class _$JournalListRefreshedCopyWithImpl<$Res>
    implements $JournalListRefreshedCopyWith<$Res> {
  _$JournalListRefreshedCopyWithImpl(this._self, this._then);

  final JournalListRefreshed _self;
  final $Res Function(JournalListRefreshed) _then;

/// Create a copy of JournalListEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? accessVersion = freezed,}) {
  return _then(JournalListRefreshed(
accessVersion: freezed == accessVersion ? _self.accessVersion : accessVersion // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc


class JournalListVisitAccessChanged implements JournalListEvent {
  const JournalListVisitAccessChanged({required this.accessVersion, required this.month, required this.refresh, this.selectedDay});
  

/// Ignores normalization queued before a newer access transition.
 final  int accessVersion;
/// The Calendar's currently displayed month.
 final  DateTime month;
/// Whether this grant must reload the displayed journal surfaces.
 final  bool refresh;
/// Null shows all entries instead of one selected calendar day.
 final  DateTime? selectedDay;

/// Create a copy of JournalListEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalListVisitAccessChangedCopyWith<JournalListVisitAccessChanged> get copyWith => _$JournalListVisitAccessChangedCopyWithImpl<JournalListVisitAccessChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalListVisitAccessChanged&&(identical(other.accessVersion, accessVersion) || other.accessVersion == accessVersion)&&(identical(other.month, month) || other.month == month)&&(identical(other.refresh, refresh) || other.refresh == refresh)&&(identical(other.selectedDay, selectedDay) || other.selectedDay == selectedDay));
}


@override
int get hashCode {
    return Object.hash(runtimeType,accessVersion,month,refresh,selectedDay);
}

@override
String toString() {
    return 'JournalListEvent.visitAccessChanged(accessVersion: $accessVersion, month: $month, refresh: $refresh, selectedDay: $selectedDay)';
}


}

/// @nodoc
abstract mixin class $JournalListVisitAccessChangedCopyWith<$Res> implements $JournalListEventCopyWith<$Res> {
  factory $JournalListVisitAccessChangedCopyWith(JournalListVisitAccessChanged value, $Res Function(JournalListVisitAccessChanged) _then) = _$JournalListVisitAccessChangedCopyWithImpl;
@useResult
$Res call({
 int accessVersion, DateTime month, bool refresh, DateTime? selectedDay
});




}
/// @nodoc
class _$JournalListVisitAccessChangedCopyWithImpl<$Res>
    implements $JournalListVisitAccessChangedCopyWith<$Res> {
  _$JournalListVisitAccessChangedCopyWithImpl(this._self, this._then);

  final JournalListVisitAccessChanged _self;
  final $Res Function(JournalListVisitAccessChanged) _then;

/// Create a copy of JournalListEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? accessVersion = null,Object? month = null,Object? refresh = null,Object? selectedDay = freezed,}) {
  return _then(JournalListVisitAccessChanged(
accessVersion: null == accessVersion ? _self.accessVersion : accessVersion // ignore: cast_nullable_to_non_nullable
as int,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as DateTime,refresh: null == refresh ? _self.refresh : refresh // ignore: cast_nullable_to_non_nullable
as bool,selectedDay: freezed == selectedDay ? _self.selectedDay : selectedDay // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc


class JournalListLoadMoreRequested implements JournalListEvent {
  const JournalListLoadMoreRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalListLoadMoreRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'JournalListEvent.loadMoreRequested()';
}


}




/// @nodoc


class JournalListCalendarMonthShown implements JournalListEvent {
  const JournalListCalendarMonthShown(this.month);
  

 final  DateTime month;

/// Create a copy of JournalListEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalListCalendarMonthShownCopyWith<JournalListCalendarMonthShown> get copyWith => _$JournalListCalendarMonthShownCopyWithImpl<JournalListCalendarMonthShown>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalListCalendarMonthShown&&(identical(other.month, month) || other.month == month));
}


@override
int get hashCode {
    return Object.hash(runtimeType,month);
}

@override
String toString() {
    return 'JournalListEvent.calendarMonthShown(month: $month)';
}


}

/// @nodoc
abstract mixin class $JournalListCalendarMonthShownCopyWith<$Res> implements $JournalListEventCopyWith<$Res> {
  factory $JournalListCalendarMonthShownCopyWith(JournalListCalendarMonthShown value, $Res Function(JournalListCalendarMonthShown) _then) = _$JournalListCalendarMonthShownCopyWithImpl;
@useResult
$Res call({
 DateTime month
});




}
/// @nodoc
class _$JournalListCalendarMonthShownCopyWithImpl<$Res>
    implements $JournalListCalendarMonthShownCopyWith<$Res> {
  _$JournalListCalendarMonthShownCopyWithImpl(this._self, this._then);

  final JournalListCalendarMonthShown _self;
  final $Res Function(JournalListCalendarMonthShown) _then;

/// Create a copy of JournalListEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? month = null,}) {
  return _then(JournalListCalendarMonthShown(
null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc


class JournalListCalendarDaySelected implements JournalListEvent {
  const JournalListCalendarDaySelected(this.day);
  

 final  DateTime day;

/// Create a copy of JournalListEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalListCalendarDaySelectedCopyWith<JournalListCalendarDaySelected> get copyWith => _$JournalListCalendarDaySelectedCopyWithImpl<JournalListCalendarDaySelected>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalListCalendarDaySelected&&(identical(other.day, day) || other.day == day));
}


@override
int get hashCode {
    return Object.hash(runtimeType,day);
}

@override
String toString() {
    return 'JournalListEvent.calendarDaySelected(day: $day)';
}


}

/// @nodoc
abstract mixin class $JournalListCalendarDaySelectedCopyWith<$Res> implements $JournalListEventCopyWith<$Res> {
  factory $JournalListCalendarDaySelectedCopyWith(JournalListCalendarDaySelected value, $Res Function(JournalListCalendarDaySelected) _then) = _$JournalListCalendarDaySelectedCopyWithImpl;
@useResult
$Res call({
 DateTime day
});




}
/// @nodoc
class _$JournalListCalendarDaySelectedCopyWithImpl<$Res>
    implements $JournalListCalendarDaySelectedCopyWith<$Res> {
  _$JournalListCalendarDaySelectedCopyWithImpl(this._self, this._then);

  final JournalListCalendarDaySelected _self;
  final $Res Function(JournalListCalendarDaySelected) _then;

/// Create a copy of JournalListEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? day = null,}) {
  return _then(JournalListCalendarDaySelected(
null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc


class JournalListCalendarDayCleared implements JournalListEvent {
  const JournalListCalendarDayCleared();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalListCalendarDayCleared);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'JournalListEvent.calendarDayCleared()';
}


}




/// @nodoc


class JournalListUnlockAcknowledged implements JournalListEvent {
  const JournalListUnlockAcknowledged();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalListUnlockAcknowledged);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'JournalListEvent.unlockAcknowledged()';
}


}




/// @nodoc
mixin _$JournalListState {

/// First-of-month, normalized to local midnight.
 DateTime get month; AppBlocStatus get status; List<JournalEntry> get entries; int get page; bool get hasNextPage; bool get isLoadingMore; AppFailure? get error; AppBlocStatus get calendarStatus; List<JournalCalendarDay> get calendarDays; AppFailure? get calendarError; DateTime? get selectedDay; AppBlocStatus get dayEntriesStatus; List<JournalEntry> get dayEntries; AppFailure? get dayEntriesError;/// True while an idle re-lock (`AUTH-013` / `VAL-001
/// journal_pin_required`) is pending acknowledgement. Mirrors
/// [JournalComposeState.unlockRequired]: the screen reacts by pushing
/// `Routes.journalPin` and clears it via `unlockAcknowledged` on return.
///
/// Deliberately NOT a `status.failure` — a re-lock is recoverable and has
/// its own exit, whereas a failure renders the error block.
 bool get unlockRequired;
/// Create a copy of JournalListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalListStateCopyWith<JournalListState> get copyWith => _$JournalListStateCopyWithImpl<JournalListState>(this as JournalListState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JournalListState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalListState&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.entries, _this.entries)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.hasNextPage, _this.hasNextPage) || other.hasNextPage == _this.hasNextPage)&&(identical(other.isLoadingMore, _this.isLoadingMore) || other.isLoadingMore == _this.isLoadingMore)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.calendarStatus, _this.calendarStatus) || other.calendarStatus == _this.calendarStatus)&&const DeepCollectionEquality().equals(other.calendarDays, _this.calendarDays)&&(identical(other.calendarError, _this.calendarError) || other.calendarError == _this.calendarError)&&(identical(other.selectedDay, _this.selectedDay) || other.selectedDay == _this.selectedDay)&&(identical(other.dayEntriesStatus, _this.dayEntriesStatus) || other.dayEntriesStatus == _this.dayEntriesStatus)&&const DeepCollectionEquality().equals(other.dayEntries, _this.dayEntries)&&(identical(other.dayEntriesError, _this.dayEntriesError) || other.dayEntriesError == _this.dayEntriesError)&&(identical(other.unlockRequired, _this.unlockRequired) || other.unlockRequired == _this.unlockRequired));
}


@override
int get hashCode {
  final _this = this as JournalListState;
  return Object.hash(runtimeType,_this.month,_this.status,const DeepCollectionEquality().hash(_this.entries),_this.page,_this.hasNextPage,_this.isLoadingMore,_this.error,_this.calendarStatus,const DeepCollectionEquality().hash(_this.calendarDays),_this.calendarError,_this.selectedDay,_this.dayEntriesStatus,const DeepCollectionEquality().hash(_this.dayEntries),_this.dayEntriesError,_this.unlockRequired);
}

@override
String toString() {
  final _this = this as JournalListState;
  return 'JournalListState(month: ${_this.month}, status: ${_this.status}, entries: ${_this.entries}, page: ${_this.page}, hasNextPage: ${_this.hasNextPage}, isLoadingMore: ${_this.isLoadingMore}, error: ${_this.error}, calendarStatus: ${_this.calendarStatus}, calendarDays: ${_this.calendarDays}, calendarError: ${_this.calendarError}, selectedDay: ${_this.selectedDay}, dayEntriesStatus: ${_this.dayEntriesStatus}, dayEntries: ${_this.dayEntries}, dayEntriesError: ${_this.dayEntriesError}, unlockRequired: ${_this.unlockRequired})';
}


}

/// @nodoc
abstract mixin class $JournalListStateCopyWith<$Res>  {
  factory $JournalListStateCopyWith(JournalListState value, $Res Function(JournalListState) _then) = _$JournalListStateCopyWithImpl;
@useResult
$Res call({
 DateTime month, AppBlocStatus status, List<JournalEntry> entries, int page, bool hasNextPage, bool isLoadingMore, AppFailure? error, AppBlocStatus calendarStatus, List<JournalCalendarDay> calendarDays, AppFailure? calendarError, DateTime? selectedDay, AppBlocStatus dayEntriesStatus, List<JournalEntry> dayEntries, AppFailure? dayEntriesError, bool unlockRequired
});




}
/// @nodoc
class _$JournalListStateCopyWithImpl<$Res>
    implements $JournalListStateCopyWith<$Res> {
  _$JournalListStateCopyWithImpl(this._self, this._then);

  final JournalListState _self;
  final $Res Function(JournalListState) _then;

/// Create a copy of JournalListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? month = null,Object? status = null,Object? entries = null,Object? page = null,Object? hasNextPage = null,Object? isLoadingMore = null,Object? error = freezed,Object? calendarStatus = null,Object? calendarDays = null,Object? calendarError = freezed,Object? selectedDay = freezed,Object? dayEntriesStatus = null,Object? dayEntries = null,Object? dayEntriesError = freezed,Object? unlockRequired = null,}) {
  return _then(JournalListState(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<JournalEntry>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasNextPage: null == hasNextPage ? _self.hasNextPage : hasNextPage // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppFailure?,calendarStatus: null == calendarStatus ? _self.calendarStatus : calendarStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,calendarDays: null == calendarDays ? _self.calendarDays : calendarDays // ignore: cast_nullable_to_non_nullable
as List<JournalCalendarDay>,calendarError: freezed == calendarError ? _self.calendarError : calendarError // ignore: cast_nullable_to_non_nullable
as AppFailure?,selectedDay: freezed == selectedDay ? _self.selectedDay : selectedDay // ignore: cast_nullable_to_non_nullable
as DateTime?,dayEntriesStatus: null == dayEntriesStatus ? _self.dayEntriesStatus : dayEntriesStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,dayEntries: null == dayEntries ? _self.dayEntries : dayEntries // ignore: cast_nullable_to_non_nullable
as List<JournalEntry>,dayEntriesError: freezed == dayEntriesError ? _self.dayEntriesError : dayEntriesError // ignore: cast_nullable_to_non_nullable
as AppFailure?,unlockRequired: null == unlockRequired ? _self.unlockRequired : unlockRequired // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalListState].
extension JournalListStatePatterns on JournalListState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalListState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalListState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalListState value)  $default,){
final _that = this;
switch (_that) {
case _JournalListState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalListState value)?  $default,){
final _that = this;
switch (_that) {
case _JournalListState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime month,  AppBlocStatus status,  List<JournalEntry> entries,  int page,  bool hasNextPage,  bool isLoadingMore,  AppFailure? error,  AppBlocStatus calendarStatus,  List<JournalCalendarDay> calendarDays,  AppFailure? calendarError,  DateTime? selectedDay,  AppBlocStatus dayEntriesStatus,  List<JournalEntry> dayEntries,  AppFailure? dayEntriesError,  bool unlockRequired)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalListState() when $default != null:
return $default(_that.month,_that.status,_that.entries,_that.page,_that.hasNextPage,_that.isLoadingMore,_that.error,_that.calendarStatus,_that.calendarDays,_that.calendarError,_that.selectedDay,_that.dayEntriesStatus,_that.dayEntries,_that.dayEntriesError,_that.unlockRequired);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime month,  AppBlocStatus status,  List<JournalEntry> entries,  int page,  bool hasNextPage,  bool isLoadingMore,  AppFailure? error,  AppBlocStatus calendarStatus,  List<JournalCalendarDay> calendarDays,  AppFailure? calendarError,  DateTime? selectedDay,  AppBlocStatus dayEntriesStatus,  List<JournalEntry> dayEntries,  AppFailure? dayEntriesError,  bool unlockRequired)  $default,) {final _that = this;
switch (_that) {
case _JournalListState():
return $default(_that.month,_that.status,_that.entries,_that.page,_that.hasNextPage,_that.isLoadingMore,_that.error,_that.calendarStatus,_that.calendarDays,_that.calendarError,_that.selectedDay,_that.dayEntriesStatus,_that.dayEntries,_that.dayEntriesError,_that.unlockRequired);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime month,  AppBlocStatus status,  List<JournalEntry> entries,  int page,  bool hasNextPage,  bool isLoadingMore,  AppFailure? error,  AppBlocStatus calendarStatus,  List<JournalCalendarDay> calendarDays,  AppFailure? calendarError,  DateTime? selectedDay,  AppBlocStatus dayEntriesStatus,  List<JournalEntry> dayEntries,  AppFailure? dayEntriesError,  bool unlockRequired)?  $default,) {final _that = this;
switch (_that) {
case _JournalListState() when $default != null:
return $default(_that.month,_that.status,_that.entries,_that.page,_that.hasNextPage,_that.isLoadingMore,_that.error,_that.calendarStatus,_that.calendarDays,_that.calendarError,_that.selectedDay,_that.dayEntriesStatus,_that.dayEntries,_that.dayEntriesError,_that.unlockRequired);case _:
  return null;

}
}

}

/// @nodoc


class _JournalListState implements JournalListState {
  const _JournalListState({required this.month, this.status = AppBlocStatus.initial,  List<JournalEntry> entries = const <JournalEntry>[], this.page = 1, this.hasNextPage = false, this.isLoadingMore = false, this.error, this.calendarStatus = AppBlocStatus.initial,  List<JournalCalendarDay> calendarDays = const <JournalCalendarDay>[], this.calendarError, this.selectedDay, this.dayEntriesStatus = AppBlocStatus.initial,  List<JournalEntry> dayEntries = const <JournalEntry>[], this.dayEntriesError, this.unlockRequired = false}): _entries = entries,_calendarDays = calendarDays,_dayEntries = dayEntries;
  

/// First-of-month, normalized to local midnight.
@override final  DateTime month;
@override@JsonKey() final  AppBlocStatus status;
 final  List<JournalEntry> _entries;
@override@JsonKey() List<JournalEntry> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

@override@JsonKey() final  int page;
@override@JsonKey() final  bool hasNextPage;
@override@JsonKey() final  bool isLoadingMore;
@override final  AppFailure? error;
@override@JsonKey() final  AppBlocStatus calendarStatus;
 final  List<JournalCalendarDay> _calendarDays;
@override@JsonKey() List<JournalCalendarDay> get calendarDays {
  if (_calendarDays is EqualUnmodifiableListView) return _calendarDays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_calendarDays);
}

@override final  AppFailure? calendarError;
@override final  DateTime? selectedDay;
@override@JsonKey() final  AppBlocStatus dayEntriesStatus;
 final  List<JournalEntry> _dayEntries;
@override@JsonKey() List<JournalEntry> get dayEntries {
  if (_dayEntries is EqualUnmodifiableListView) return _dayEntries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dayEntries);
}

@override final  AppFailure? dayEntriesError;
/// True while an idle re-lock (`AUTH-013` / `VAL-001
/// journal_pin_required`) is pending acknowledgement. Mirrors
/// [JournalComposeState.unlockRequired]: the screen reacts by pushing
/// `Routes.journalPin` and clears it via `unlockAcknowledged` on return.
///
/// Deliberately NOT a `status.failure` — a re-lock is recoverable and has
/// its own exit, whereas a failure renders the error block.
@override@JsonKey() final  bool unlockRequired;

/// Create a copy of JournalListState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalListStateCopyWith<_JournalListState> get copyWith => __$JournalListStateCopyWithImpl<_JournalListState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalListState&&(identical(other.month, month) || other.month == month)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.entries, _entries)&&(identical(other.page, page) || other.page == page)&&(identical(other.hasNextPage, hasNextPage) || other.hasNextPage == hasNextPage)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.error, error) || other.error == error)&&(identical(other.calendarStatus, calendarStatus) || other.calendarStatus == calendarStatus)&&const DeepCollectionEquality().equals(other.calendarDays, _calendarDays)&&(identical(other.calendarError, calendarError) || other.calendarError == calendarError)&&(identical(other.selectedDay, selectedDay) || other.selectedDay == selectedDay)&&(identical(other.dayEntriesStatus, dayEntriesStatus) || other.dayEntriesStatus == dayEntriesStatus)&&const DeepCollectionEquality().equals(other.dayEntries, _dayEntries)&&(identical(other.dayEntriesError, dayEntriesError) || other.dayEntriesError == dayEntriesError)&&(identical(other.unlockRequired, unlockRequired) || other.unlockRequired == unlockRequired));
}


@override
int get hashCode {
    return Object.hash(runtimeType,month,status,const DeepCollectionEquality().hash(_entries),page,hasNextPage,isLoadingMore,error,calendarStatus,const DeepCollectionEquality().hash(_calendarDays),calendarError,selectedDay,dayEntriesStatus,const DeepCollectionEquality().hash(_dayEntries),dayEntriesError,unlockRequired);
}

@override
String toString() {
    return 'JournalListState(month: $month, status: $status, entries: $entries, page: $page, hasNextPage: $hasNextPage, isLoadingMore: $isLoadingMore, error: $error, calendarStatus: $calendarStatus, calendarDays: $calendarDays, calendarError: $calendarError, selectedDay: $selectedDay, dayEntriesStatus: $dayEntriesStatus, dayEntries: $dayEntries, dayEntriesError: $dayEntriesError, unlockRequired: $unlockRequired)';
}


}

/// @nodoc
abstract mixin class _$JournalListStateCopyWith<$Res> implements $JournalListStateCopyWith<$Res> {
  factory _$JournalListStateCopyWith(_JournalListState value, $Res Function(_JournalListState) _then) = __$JournalListStateCopyWithImpl;
@override @useResult
$Res call({
 DateTime month, AppBlocStatus status, List<JournalEntry> entries, int page, bool hasNextPage, bool isLoadingMore, AppFailure? error, AppBlocStatus calendarStatus, List<JournalCalendarDay> calendarDays, AppFailure? calendarError, DateTime? selectedDay, AppBlocStatus dayEntriesStatus, List<JournalEntry> dayEntries, AppFailure? dayEntriesError, bool unlockRequired
});




}
/// @nodoc
class __$JournalListStateCopyWithImpl<$Res>
    implements _$JournalListStateCopyWith<$Res> {
  __$JournalListStateCopyWithImpl(this._self, this._then);

  final _JournalListState _self;
  final $Res Function(_JournalListState) _then;

/// Create a copy of JournalListState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? month = null,Object? status = null,Object? entries = null,Object? page = null,Object? hasNextPage = null,Object? isLoadingMore = null,Object? error = freezed,Object? calendarStatus = null,Object? calendarDays = null,Object? calendarError = freezed,Object? selectedDay = freezed,Object? dayEntriesStatus = null,Object? dayEntries = null,Object? dayEntriesError = freezed,Object? unlockRequired = null,}) {
  return _then(_JournalListState(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<JournalEntry>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasNextPage: null == hasNextPage ? _self.hasNextPage : hasNextPage // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppFailure?,calendarStatus: null == calendarStatus ? _self.calendarStatus : calendarStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,calendarDays: null == calendarDays ? _self._calendarDays : calendarDays // ignore: cast_nullable_to_non_nullable
as List<JournalCalendarDay>,calendarError: freezed == calendarError ? _self.calendarError : calendarError // ignore: cast_nullable_to_non_nullable
as AppFailure?,selectedDay: freezed == selectedDay ? _self.selectedDay : selectedDay // ignore: cast_nullable_to_non_nullable
as DateTime?,dayEntriesStatus: null == dayEntriesStatus ? _self.dayEntriesStatus : dayEntriesStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,dayEntries: null == dayEntries ? _self._dayEntries : dayEntries // ignore: cast_nullable_to_non_nullable
as List<JournalEntry>,dayEntriesError: freezed == dayEntriesError ? _self.dayEntriesError : dayEntriesError // ignore: cast_nullable_to_non_nullable
as AppFailure?,unlockRequired: null == unlockRequired ? _self.unlockRequired : unlockRequired // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
