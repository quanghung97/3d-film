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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( JournalListStarted value)?  started,TResult Function( JournalListTabChanged value)?  tabChanged,TResult Function( JournalListRefreshed value)?  refreshed,TResult Function( JournalListLoadMoreRequested value)?  loadMoreRequested,TResult Function( JournalListCalendarMonthChanged value)?  calendarMonthChanged,TResult Function( JournalListCalendarDaySelected value)?  calendarDaySelected,TResult Function( JournalListUnlockAcknowledged value)?  unlockAcknowledged,required TResult orElse(),}){
final _that = this;
switch (_that) {
case JournalListStarted() when started != null:
return started(_that);case JournalListTabChanged() when tabChanged != null:
return tabChanged(_that);case JournalListRefreshed() when refreshed != null:
return refreshed(_that);case JournalListLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested(_that);case JournalListCalendarMonthChanged() when calendarMonthChanged != null:
return calendarMonthChanged(_that);case JournalListCalendarDaySelected() when calendarDaySelected != null:
return calendarDaySelected(_that);case JournalListUnlockAcknowledged() when unlockAcknowledged != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( JournalListStarted value)  started,required TResult Function( JournalListTabChanged value)  tabChanged,required TResult Function( JournalListRefreshed value)  refreshed,required TResult Function( JournalListLoadMoreRequested value)  loadMoreRequested,required TResult Function( JournalListCalendarMonthChanged value)  calendarMonthChanged,required TResult Function( JournalListCalendarDaySelected value)  calendarDaySelected,required TResult Function( JournalListUnlockAcknowledged value)  unlockAcknowledged,}){
final _that = this;
switch (_that) {
case JournalListStarted():
return started(_that);case JournalListTabChanged():
return tabChanged(_that);case JournalListRefreshed():
return refreshed(_that);case JournalListLoadMoreRequested():
return loadMoreRequested(_that);case JournalListCalendarMonthChanged():
return calendarMonthChanged(_that);case JournalListCalendarDaySelected():
return calendarDaySelected(_that);case JournalListUnlockAcknowledged():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( JournalListStarted value)?  started,TResult? Function( JournalListTabChanged value)?  tabChanged,TResult? Function( JournalListRefreshed value)?  refreshed,TResult? Function( JournalListLoadMoreRequested value)?  loadMoreRequested,TResult? Function( JournalListCalendarMonthChanged value)?  calendarMonthChanged,TResult? Function( JournalListCalendarDaySelected value)?  calendarDaySelected,TResult? Function( JournalListUnlockAcknowledged value)?  unlockAcknowledged,}){
final _that = this;
switch (_that) {
case JournalListStarted() when started != null:
return started(_that);case JournalListTabChanged() when tabChanged != null:
return tabChanged(_that);case JournalListRefreshed() when refreshed != null:
return refreshed(_that);case JournalListLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested(_that);case JournalListCalendarMonthChanged() when calendarMonthChanged != null:
return calendarMonthChanged(_that);case JournalListCalendarDaySelected() when calendarDaySelected != null:
return calendarDaySelected(_that);case JournalListUnlockAcknowledged() when unlockAcknowledged != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function( JournalListTab tab)?  tabChanged,TResult Function()?  refreshed,TResult Function()?  loadMoreRequested,TResult Function( int deltaMonths)?  calendarMonthChanged,TResult Function( DateTime day)?  calendarDaySelected,TResult Function()?  unlockAcknowledged,required TResult orElse(),}) {final _that = this;
switch (_that) {
case JournalListStarted() when started != null:
return started();case JournalListTabChanged() when tabChanged != null:
return tabChanged(_that.tab);case JournalListRefreshed() when refreshed != null:
return refreshed();case JournalListLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested();case JournalListCalendarMonthChanged() when calendarMonthChanged != null:
return calendarMonthChanged(_that.deltaMonths);case JournalListCalendarDaySelected() when calendarDaySelected != null:
return calendarDaySelected(_that.day);case JournalListUnlockAcknowledged() when unlockAcknowledged != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function( JournalListTab tab)  tabChanged,required TResult Function()  refreshed,required TResult Function()  loadMoreRequested,required TResult Function( int deltaMonths)  calendarMonthChanged,required TResult Function( DateTime day)  calendarDaySelected,required TResult Function()  unlockAcknowledged,}) {final _that = this;
switch (_that) {
case JournalListStarted():
return started();case JournalListTabChanged():
return tabChanged(_that.tab);case JournalListRefreshed():
return refreshed();case JournalListLoadMoreRequested():
return loadMoreRequested();case JournalListCalendarMonthChanged():
return calendarMonthChanged(_that.deltaMonths);case JournalListCalendarDaySelected():
return calendarDaySelected(_that.day);case JournalListUnlockAcknowledged():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function( JournalListTab tab)?  tabChanged,TResult? Function()?  refreshed,TResult? Function()?  loadMoreRequested,TResult? Function( int deltaMonths)?  calendarMonthChanged,TResult? Function( DateTime day)?  calendarDaySelected,TResult? Function()?  unlockAcknowledged,}) {final _that = this;
switch (_that) {
case JournalListStarted() when started != null:
return started();case JournalListTabChanged() when tabChanged != null:
return tabChanged(_that.tab);case JournalListRefreshed() when refreshed != null:
return refreshed();case JournalListLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested();case JournalListCalendarMonthChanged() when calendarMonthChanged != null:
return calendarMonthChanged(_that.deltaMonths);case JournalListCalendarDaySelected() when calendarDaySelected != null:
return calendarDaySelected(_that.day);case JournalListUnlockAcknowledged() when unlockAcknowledged != null:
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


class JournalListTabChanged implements JournalListEvent {
  const JournalListTabChanged(this.tab);
  

 final  JournalListTab tab;

/// Create a copy of JournalListEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalListTabChangedCopyWith<JournalListTabChanged> get copyWith => _$JournalListTabChangedCopyWithImpl<JournalListTabChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalListTabChanged&&(identical(other.tab, tab) || other.tab == tab));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tab);
}

@override
String toString() {
    return 'JournalListEvent.tabChanged(tab: $tab)';
}


}

/// @nodoc
abstract mixin class $JournalListTabChangedCopyWith<$Res> implements $JournalListEventCopyWith<$Res> {
  factory $JournalListTabChangedCopyWith(JournalListTabChanged value, $Res Function(JournalListTabChanged) _then) = _$JournalListTabChangedCopyWithImpl;
@useResult
$Res call({
 JournalListTab tab
});




}
/// @nodoc
class _$JournalListTabChangedCopyWithImpl<$Res>
    implements $JournalListTabChangedCopyWith<$Res> {
  _$JournalListTabChangedCopyWithImpl(this._self, this._then);

  final JournalListTabChanged _self;
  final $Res Function(JournalListTabChanged) _then;

/// Create a copy of JournalListEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? tab = null,}) {
  return _then(JournalListTabChanged(
null == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as JournalListTab,
  ));
}


}

/// @nodoc


class JournalListRefreshed implements JournalListEvent {
  const JournalListRefreshed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalListRefreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'JournalListEvent.refreshed()';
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


class JournalListCalendarMonthChanged implements JournalListEvent {
  const JournalListCalendarMonthChanged(this.deltaMonths);
  

 final  int deltaMonths;

/// Create a copy of JournalListEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalListCalendarMonthChangedCopyWith<JournalListCalendarMonthChanged> get copyWith => _$JournalListCalendarMonthChangedCopyWithImpl<JournalListCalendarMonthChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalListCalendarMonthChanged&&(identical(other.deltaMonths, deltaMonths) || other.deltaMonths == deltaMonths));
}


@override
int get hashCode {
    return Object.hash(runtimeType,deltaMonths);
}

@override
String toString() {
    return 'JournalListEvent.calendarMonthChanged(deltaMonths: $deltaMonths)';
}


}

/// @nodoc
abstract mixin class $JournalListCalendarMonthChangedCopyWith<$Res> implements $JournalListEventCopyWith<$Res> {
  factory $JournalListCalendarMonthChangedCopyWith(JournalListCalendarMonthChanged value, $Res Function(JournalListCalendarMonthChanged) _then) = _$JournalListCalendarMonthChangedCopyWithImpl;
@useResult
$Res call({
 int deltaMonths
});




}
/// @nodoc
class _$JournalListCalendarMonthChangedCopyWithImpl<$Res>
    implements $JournalListCalendarMonthChangedCopyWith<$Res> {
  _$JournalListCalendarMonthChangedCopyWithImpl(this._self, this._then);

  final JournalListCalendarMonthChanged _self;
  final $Res Function(JournalListCalendarMonthChanged) _then;

/// Create a copy of JournalListEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? deltaMonths = null,}) {
  return _then(JournalListCalendarMonthChanged(
null == deltaMonths ? _self.deltaMonths : deltaMonths // ignore: cast_nullable_to_non_nullable
as int,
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
 DateTime get month; JournalListTab get tab; AppBlocStatus get status; List<JournalEntry> get entries; int get page; bool get hasNextPage; bool get isLoadingMore; ApiException? get error; AppBlocStatus get calendarStatus; List<JournalCalendarDay> get calendarDays; ApiException? get calendarError; DateTime? get selectedDay; AppBlocStatus get dayEntriesStatus; List<JournalEntry> get dayEntries; ApiException? get dayEntriesError;/// True while an idle re-lock (`AUTH-013` / `VAL-001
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalListState&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.tab, _this.tab) || other.tab == _this.tab)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.entries, _this.entries)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.hasNextPage, _this.hasNextPage) || other.hasNextPage == _this.hasNextPage)&&(identical(other.isLoadingMore, _this.isLoadingMore) || other.isLoadingMore == _this.isLoadingMore)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.calendarStatus, _this.calendarStatus) || other.calendarStatus == _this.calendarStatus)&&const DeepCollectionEquality().equals(other.calendarDays, _this.calendarDays)&&(identical(other.calendarError, _this.calendarError) || other.calendarError == _this.calendarError)&&(identical(other.selectedDay, _this.selectedDay) || other.selectedDay == _this.selectedDay)&&(identical(other.dayEntriesStatus, _this.dayEntriesStatus) || other.dayEntriesStatus == _this.dayEntriesStatus)&&const DeepCollectionEquality().equals(other.dayEntries, _this.dayEntries)&&(identical(other.dayEntriesError, _this.dayEntriesError) || other.dayEntriesError == _this.dayEntriesError)&&(identical(other.unlockRequired, _this.unlockRequired) || other.unlockRequired == _this.unlockRequired));
}


@override
int get hashCode {
  final _this = this as JournalListState;
  return Object.hash(runtimeType,_this.month,_this.tab,_this.status,const DeepCollectionEquality().hash(_this.entries),_this.page,_this.hasNextPage,_this.isLoadingMore,_this.error,_this.calendarStatus,const DeepCollectionEquality().hash(_this.calendarDays),_this.calendarError,_this.selectedDay,_this.dayEntriesStatus,const DeepCollectionEquality().hash(_this.dayEntries),_this.dayEntriesError,_this.unlockRequired);
}

@override
String toString() {
  final _this = this as JournalListState;
  return 'JournalListState(month: ${_this.month}, tab: ${_this.tab}, status: ${_this.status}, entries: ${_this.entries}, page: ${_this.page}, hasNextPage: ${_this.hasNextPage}, isLoadingMore: ${_this.isLoadingMore}, error: ${_this.error}, calendarStatus: ${_this.calendarStatus}, calendarDays: ${_this.calendarDays}, calendarError: ${_this.calendarError}, selectedDay: ${_this.selectedDay}, dayEntriesStatus: ${_this.dayEntriesStatus}, dayEntries: ${_this.dayEntries}, dayEntriesError: ${_this.dayEntriesError}, unlockRequired: ${_this.unlockRequired})';
}


}

/// @nodoc
abstract mixin class $JournalListStateCopyWith<$Res>  {
  factory $JournalListStateCopyWith(JournalListState value, $Res Function(JournalListState) _then) = _$JournalListStateCopyWithImpl;
@useResult
$Res call({
 DateTime month, JournalListTab tab, AppBlocStatus status, List<JournalEntry> entries, int page, bool hasNextPage, bool isLoadingMore, ApiException? error, AppBlocStatus calendarStatus, List<JournalCalendarDay> calendarDays, ApiException? calendarError, DateTime? selectedDay, AppBlocStatus dayEntriesStatus, List<JournalEntry> dayEntries, ApiException? dayEntriesError, bool unlockRequired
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
@pragma('vm:prefer-inline') @override $Res call({Object? month = null,Object? tab = null,Object? status = null,Object? entries = null,Object? page = null,Object? hasNextPage = null,Object? isLoadingMore = null,Object? error = freezed,Object? calendarStatus = null,Object? calendarDays = null,Object? calendarError = freezed,Object? selectedDay = freezed,Object? dayEntriesStatus = null,Object? dayEntries = null,Object? dayEntriesError = freezed,Object? unlockRequired = null,}) {
  return _then(JournalListState(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as DateTime,tab: null == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as JournalListTab,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<JournalEntry>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasNextPage: null == hasNextPage ? _self.hasNextPage : hasNextPage // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,calendarStatus: null == calendarStatus ? _self.calendarStatus : calendarStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,calendarDays: null == calendarDays ? _self.calendarDays : calendarDays // ignore: cast_nullable_to_non_nullable
as List<JournalCalendarDay>,calendarError: freezed == calendarError ? _self.calendarError : calendarError // ignore: cast_nullable_to_non_nullable
as ApiException?,selectedDay: freezed == selectedDay ? _self.selectedDay : selectedDay // ignore: cast_nullable_to_non_nullable
as DateTime?,dayEntriesStatus: null == dayEntriesStatus ? _self.dayEntriesStatus : dayEntriesStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,dayEntries: null == dayEntries ? _self.dayEntries : dayEntries // ignore: cast_nullable_to_non_nullable
as List<JournalEntry>,dayEntriesError: freezed == dayEntriesError ? _self.dayEntriesError : dayEntriesError // ignore: cast_nullable_to_non_nullable
as ApiException?,unlockRequired: null == unlockRequired ? _self.unlockRequired : unlockRequired // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime month,  JournalListTab tab,  AppBlocStatus status,  List<JournalEntry> entries,  int page,  bool hasNextPage,  bool isLoadingMore,  ApiException? error,  AppBlocStatus calendarStatus,  List<JournalCalendarDay> calendarDays,  ApiException? calendarError,  DateTime? selectedDay,  AppBlocStatus dayEntriesStatus,  List<JournalEntry> dayEntries,  ApiException? dayEntriesError,  bool unlockRequired)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalListState() when $default != null:
return $default(_that.month,_that.tab,_that.status,_that.entries,_that.page,_that.hasNextPage,_that.isLoadingMore,_that.error,_that.calendarStatus,_that.calendarDays,_that.calendarError,_that.selectedDay,_that.dayEntriesStatus,_that.dayEntries,_that.dayEntriesError,_that.unlockRequired);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime month,  JournalListTab tab,  AppBlocStatus status,  List<JournalEntry> entries,  int page,  bool hasNextPage,  bool isLoadingMore,  ApiException? error,  AppBlocStatus calendarStatus,  List<JournalCalendarDay> calendarDays,  ApiException? calendarError,  DateTime? selectedDay,  AppBlocStatus dayEntriesStatus,  List<JournalEntry> dayEntries,  ApiException? dayEntriesError,  bool unlockRequired)  $default,) {final _that = this;
switch (_that) {
case _JournalListState():
return $default(_that.month,_that.tab,_that.status,_that.entries,_that.page,_that.hasNextPage,_that.isLoadingMore,_that.error,_that.calendarStatus,_that.calendarDays,_that.calendarError,_that.selectedDay,_that.dayEntriesStatus,_that.dayEntries,_that.dayEntriesError,_that.unlockRequired);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime month,  JournalListTab tab,  AppBlocStatus status,  List<JournalEntry> entries,  int page,  bool hasNextPage,  bool isLoadingMore,  ApiException? error,  AppBlocStatus calendarStatus,  List<JournalCalendarDay> calendarDays,  ApiException? calendarError,  DateTime? selectedDay,  AppBlocStatus dayEntriesStatus,  List<JournalEntry> dayEntries,  ApiException? dayEntriesError,  bool unlockRequired)?  $default,) {final _that = this;
switch (_that) {
case _JournalListState() when $default != null:
return $default(_that.month,_that.tab,_that.status,_that.entries,_that.page,_that.hasNextPage,_that.isLoadingMore,_that.error,_that.calendarStatus,_that.calendarDays,_that.calendarError,_that.selectedDay,_that.dayEntriesStatus,_that.dayEntries,_that.dayEntriesError,_that.unlockRequired);case _:
  return null;

}
}

}

/// @nodoc


class _JournalListState implements JournalListState {
  const _JournalListState({required this.month, this.tab = JournalListTab.chronicle, this.status = AppBlocStatus.initial,  List<JournalEntry> entries = const <JournalEntry>[], this.page = 1, this.hasNextPage = false, this.isLoadingMore = false, this.error, this.calendarStatus = AppBlocStatus.initial,  List<JournalCalendarDay> calendarDays = const <JournalCalendarDay>[], this.calendarError, this.selectedDay, this.dayEntriesStatus = AppBlocStatus.initial,  List<JournalEntry> dayEntries = const <JournalEntry>[], this.dayEntriesError, this.unlockRequired = false}): _entries = entries,_calendarDays = calendarDays,_dayEntries = dayEntries;
  

/// First-of-month, normalized to local midnight.
@override final  DateTime month;
@override@JsonKey() final  JournalListTab tab;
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
@override final  ApiException? error;
@override@JsonKey() final  AppBlocStatus calendarStatus;
 final  List<JournalCalendarDay> _calendarDays;
@override@JsonKey() List<JournalCalendarDay> get calendarDays {
  if (_calendarDays is EqualUnmodifiableListView) return _calendarDays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_calendarDays);
}

@override final  ApiException? calendarError;
@override final  DateTime? selectedDay;
@override@JsonKey() final  AppBlocStatus dayEntriesStatus;
 final  List<JournalEntry> _dayEntries;
@override@JsonKey() List<JournalEntry> get dayEntries {
  if (_dayEntries is EqualUnmodifiableListView) return _dayEntries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dayEntries);
}

@override final  ApiException? dayEntriesError;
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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalListState&&(identical(other.month, month) || other.month == month)&&(identical(other.tab, tab) || other.tab == tab)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.entries, _entries)&&(identical(other.page, page) || other.page == page)&&(identical(other.hasNextPage, hasNextPage) || other.hasNextPage == hasNextPage)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.error, error) || other.error == error)&&(identical(other.calendarStatus, calendarStatus) || other.calendarStatus == calendarStatus)&&const DeepCollectionEquality().equals(other.calendarDays, _calendarDays)&&(identical(other.calendarError, calendarError) || other.calendarError == calendarError)&&(identical(other.selectedDay, selectedDay) || other.selectedDay == selectedDay)&&(identical(other.dayEntriesStatus, dayEntriesStatus) || other.dayEntriesStatus == dayEntriesStatus)&&const DeepCollectionEquality().equals(other.dayEntries, _dayEntries)&&(identical(other.dayEntriesError, dayEntriesError) || other.dayEntriesError == dayEntriesError)&&(identical(other.unlockRequired, unlockRequired) || other.unlockRequired == unlockRequired));
}


@override
int get hashCode {
    return Object.hash(runtimeType,month,tab,status,const DeepCollectionEquality().hash(_entries),page,hasNextPage,isLoadingMore,error,calendarStatus,const DeepCollectionEquality().hash(_calendarDays),calendarError,selectedDay,dayEntriesStatus,const DeepCollectionEquality().hash(_dayEntries),dayEntriesError,unlockRequired);
}

@override
String toString() {
    return 'JournalListState(month: $month, tab: $tab, status: $status, entries: $entries, page: $page, hasNextPage: $hasNextPage, isLoadingMore: $isLoadingMore, error: $error, calendarStatus: $calendarStatus, calendarDays: $calendarDays, calendarError: $calendarError, selectedDay: $selectedDay, dayEntriesStatus: $dayEntriesStatus, dayEntries: $dayEntries, dayEntriesError: $dayEntriesError, unlockRequired: $unlockRequired)';
}


}

/// @nodoc
abstract mixin class _$JournalListStateCopyWith<$Res> implements $JournalListStateCopyWith<$Res> {
  factory _$JournalListStateCopyWith(_JournalListState value, $Res Function(_JournalListState) _then) = __$JournalListStateCopyWithImpl;
@override @useResult
$Res call({
 DateTime month, JournalListTab tab, AppBlocStatus status, List<JournalEntry> entries, int page, bool hasNextPage, bool isLoadingMore, ApiException? error, AppBlocStatus calendarStatus, List<JournalCalendarDay> calendarDays, ApiException? calendarError, DateTime? selectedDay, AppBlocStatus dayEntriesStatus, List<JournalEntry> dayEntries, ApiException? dayEntriesError, bool unlockRequired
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
@override @pragma('vm:prefer-inline') $Res call({Object? month = null,Object? tab = null,Object? status = null,Object? entries = null,Object? page = null,Object? hasNextPage = null,Object? isLoadingMore = null,Object? error = freezed,Object? calendarStatus = null,Object? calendarDays = null,Object? calendarError = freezed,Object? selectedDay = freezed,Object? dayEntriesStatus = null,Object? dayEntries = null,Object? dayEntriesError = freezed,Object? unlockRequired = null,}) {
  return _then(_JournalListState(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as DateTime,tab: null == tab ? _self.tab : tab // ignore: cast_nullable_to_non_nullable
as JournalListTab,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<JournalEntry>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasNextPage: null == hasNextPage ? _self.hasNextPage : hasNextPage // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,calendarStatus: null == calendarStatus ? _self.calendarStatus : calendarStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,calendarDays: null == calendarDays ? _self._calendarDays : calendarDays // ignore: cast_nullable_to_non_nullable
as List<JournalCalendarDay>,calendarError: freezed == calendarError ? _self.calendarError : calendarError // ignore: cast_nullable_to_non_nullable
as ApiException?,selectedDay: freezed == selectedDay ? _self.selectedDay : selectedDay // ignore: cast_nullable_to_non_nullable
as DateTime?,dayEntriesStatus: null == dayEntriesStatus ? _self.dayEntriesStatus : dayEntriesStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,dayEntries: null == dayEntries ? _self._dayEntries : dayEntries // ignore: cast_nullable_to_non_nullable
as List<JournalEntry>,dayEntriesError: freezed == dayEntriesError ? _self.dayEntriesError : dayEntriesError // ignore: cast_nullable_to_non_nullable
as ApiException?,unlockRequired: null == unlockRequired ? _self.unlockRequired : unlockRequired // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
