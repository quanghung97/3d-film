// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_list_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotificationListEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationListEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationListEvent()';
}


}

/// @nodoc
class $NotificationListEventCopyWith<$Res>  {
$NotificationListEventCopyWith(NotificationListEvent _, $Res Function(NotificationListEvent) __);
}


/// Adds pattern-matching-related methods to [NotificationListEvent].
extension NotificationListEventPatterns on NotificationListEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NotificationListStarted value)?  started,TResult Function( NotificationListRefreshed value)?  refreshed,TResult Function( NotificationListLoadMoreRequested value)?  loadMoreRequested,TResult Function( NotificationListReadRequested value)?  readRequested,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NotificationListStarted() when started != null:
return started(_that);case NotificationListRefreshed() when refreshed != null:
return refreshed(_that);case NotificationListLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested(_that);case NotificationListReadRequested() when readRequested != null:
return readRequested(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NotificationListStarted value)  started,required TResult Function( NotificationListRefreshed value)  refreshed,required TResult Function( NotificationListLoadMoreRequested value)  loadMoreRequested,required TResult Function( NotificationListReadRequested value)  readRequested,}){
final _that = this;
switch (_that) {
case NotificationListStarted():
return started(_that);case NotificationListRefreshed():
return refreshed(_that);case NotificationListLoadMoreRequested():
return loadMoreRequested(_that);case NotificationListReadRequested():
return readRequested(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NotificationListStarted value)?  started,TResult? Function( NotificationListRefreshed value)?  refreshed,TResult? Function( NotificationListLoadMoreRequested value)?  loadMoreRequested,TResult? Function( NotificationListReadRequested value)?  readRequested,}){
final _that = this;
switch (_that) {
case NotificationListStarted() when started != null:
return started(_that);case NotificationListRefreshed() when refreshed != null:
return refreshed(_that);case NotificationListLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested(_that);case NotificationListReadRequested() when readRequested != null:
return readRequested(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  refreshed,TResult Function()?  loadMoreRequested,TResult Function( String notificationId)?  readRequested,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NotificationListStarted() when started != null:
return started();case NotificationListRefreshed() when refreshed != null:
return refreshed();case NotificationListLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested();case NotificationListReadRequested() when readRequested != null:
return readRequested(_that.notificationId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  refreshed,required TResult Function()  loadMoreRequested,required TResult Function( String notificationId)  readRequested,}) {final _that = this;
switch (_that) {
case NotificationListStarted():
return started();case NotificationListRefreshed():
return refreshed();case NotificationListLoadMoreRequested():
return loadMoreRequested();case NotificationListReadRequested():
return readRequested(_that.notificationId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  refreshed,TResult? Function()?  loadMoreRequested,TResult? Function( String notificationId)?  readRequested,}) {final _that = this;
switch (_that) {
case NotificationListStarted() when started != null:
return started();case NotificationListRefreshed() when refreshed != null:
return refreshed();case NotificationListLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested();case NotificationListReadRequested() when readRequested != null:
return readRequested(_that.notificationId);case _:
  return null;

}
}

}

/// @nodoc


class NotificationListStarted implements NotificationListEvent {
  const NotificationListStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationListStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationListEvent.started()';
}


}




/// @nodoc


class NotificationListRefreshed implements NotificationListEvent {
  const NotificationListRefreshed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationListRefreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationListEvent.refreshed()';
}


}




/// @nodoc


class NotificationListLoadMoreRequested implements NotificationListEvent {
  const NotificationListLoadMoreRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationListLoadMoreRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotificationListEvent.loadMoreRequested()';
}


}




/// @nodoc


class NotificationListReadRequested implements NotificationListEvent {
  const NotificationListReadRequested(this.notificationId);
  

 final  String notificationId;

/// Create a copy of NotificationListEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationListReadRequestedCopyWith<NotificationListReadRequested> get copyWith => _$NotificationListReadRequestedCopyWithImpl<NotificationListReadRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationListReadRequested&&(identical(other.notificationId, notificationId) || other.notificationId == notificationId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,notificationId);
}

@override
String toString() {
    return 'NotificationListEvent.readRequested(notificationId: $notificationId)';
}


}

/// @nodoc
abstract mixin class $NotificationListReadRequestedCopyWith<$Res> implements $NotificationListEventCopyWith<$Res> {
  factory $NotificationListReadRequestedCopyWith(NotificationListReadRequested value, $Res Function(NotificationListReadRequested) _then) = _$NotificationListReadRequestedCopyWithImpl;
@useResult
$Res call({
 String notificationId
});




}
/// @nodoc
class _$NotificationListReadRequestedCopyWithImpl<$Res>
    implements $NotificationListReadRequestedCopyWith<$Res> {
  _$NotificationListReadRequestedCopyWithImpl(this._self, this._then);

  final NotificationListReadRequested _self;
  final $Res Function(NotificationListReadRequested) _then;

/// Create a copy of NotificationListEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? notificationId = null,}) {
  return _then(NotificationListReadRequested(
null == notificationId ? _self.notificationId : notificationId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$NotificationListState {

 AppBlocStatus get status; List<NotificationEntity> get notifications; int get page; bool get hasNextPage; bool get isLoadingMore; ApiException? get error;
/// Create a copy of NotificationListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationListStateCopyWith<NotificationListState> get copyWith => _$NotificationListStateCopyWithImpl<NotificationListState>(this as NotificationListState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NotificationListState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationListState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.notifications, _this.notifications)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.hasNextPage, _this.hasNextPage) || other.hasNextPage == _this.hasNextPage)&&(identical(other.isLoadingMore, _this.isLoadingMore) || other.isLoadingMore == _this.isLoadingMore)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as NotificationListState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.notifications),_this.page,_this.hasNextPage,_this.isLoadingMore,_this.error);
}

@override
String toString() {
  final _this = this as NotificationListState;
  return 'NotificationListState(status: ${_this.status}, notifications: ${_this.notifications}, page: ${_this.page}, hasNextPage: ${_this.hasNextPage}, isLoadingMore: ${_this.isLoadingMore}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $NotificationListStateCopyWith<$Res>  {
  factory $NotificationListStateCopyWith(NotificationListState value, $Res Function(NotificationListState) _then) = _$NotificationListStateCopyWithImpl;
@useResult
$Res call({
 AppBlocStatus status, List<NotificationEntity> notifications, int page, bool hasNextPage, bool isLoadingMore, ApiException? error
});




}
/// @nodoc
class _$NotificationListStateCopyWithImpl<$Res>
    implements $NotificationListStateCopyWith<$Res> {
  _$NotificationListStateCopyWithImpl(this._self, this._then);

  final NotificationListState _self;
  final $Res Function(NotificationListState) _then;

/// Create a copy of NotificationListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? notifications = null,Object? page = null,Object? hasNextPage = null,Object? isLoadingMore = null,Object? error = freezed,}) {
  return _then(NotificationListState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,notifications: null == notifications ? _self.notifications : notifications // ignore: cast_nullable_to_non_nullable
as List<NotificationEntity>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasNextPage: null == hasNextPage ? _self.hasNextPage : hasNextPage // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationListState].
extension NotificationListStatePatterns on NotificationListState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationListState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationListState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationListState value)  $default,){
final _that = this;
switch (_that) {
case _NotificationListState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationListState value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationListState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppBlocStatus status,  List<NotificationEntity> notifications,  int page,  bool hasNextPage,  bool isLoadingMore,  ApiException? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationListState() when $default != null:
return $default(_that.status,_that.notifications,_that.page,_that.hasNextPage,_that.isLoadingMore,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppBlocStatus status,  List<NotificationEntity> notifications,  int page,  bool hasNextPage,  bool isLoadingMore,  ApiException? error)  $default,) {final _that = this;
switch (_that) {
case _NotificationListState():
return $default(_that.status,_that.notifications,_that.page,_that.hasNextPage,_that.isLoadingMore,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppBlocStatus status,  List<NotificationEntity> notifications,  int page,  bool hasNextPage,  bool isLoadingMore,  ApiException? error)?  $default,) {final _that = this;
switch (_that) {
case _NotificationListState() when $default != null:
return $default(_that.status,_that.notifications,_that.page,_that.hasNextPage,_that.isLoadingMore,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _NotificationListState implements NotificationListState {
  const _NotificationListState({this.status = AppBlocStatus.initial,  List<NotificationEntity> notifications = const <NotificationEntity>[], this.page = 1, this.hasNextPage = false, this.isLoadingMore = false, this.error}): _notifications = notifications;
  

@override@JsonKey() final  AppBlocStatus status;
 final  List<NotificationEntity> _notifications;
@override@JsonKey() List<NotificationEntity> get notifications {
  if (_notifications is EqualUnmodifiableListView) return _notifications;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notifications);
}

@override@JsonKey() final  int page;
@override@JsonKey() final  bool hasNextPage;
@override@JsonKey() final  bool isLoadingMore;
@override final  ApiException? error;

/// Create a copy of NotificationListState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationListStateCopyWith<_NotificationListState> get copyWith => __$NotificationListStateCopyWithImpl<_NotificationListState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationListState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.notifications, _notifications)&&(identical(other.page, page) || other.page == page)&&(identical(other.hasNextPage, hasNextPage) || other.hasNextPage == hasNextPage)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_notifications),page,hasNextPage,isLoadingMore,error);
}

@override
String toString() {
    return 'NotificationListState(status: $status, notifications: $notifications, page: $page, hasNextPage: $hasNextPage, isLoadingMore: $isLoadingMore, error: $error)';
}


}

/// @nodoc
abstract mixin class _$NotificationListStateCopyWith<$Res> implements $NotificationListStateCopyWith<$Res> {
  factory _$NotificationListStateCopyWith(_NotificationListState value, $Res Function(_NotificationListState) _then) = __$NotificationListStateCopyWithImpl;
@override @useResult
$Res call({
 AppBlocStatus status, List<NotificationEntity> notifications, int page, bool hasNextPage, bool isLoadingMore, ApiException? error
});




}
/// @nodoc
class __$NotificationListStateCopyWithImpl<$Res>
    implements _$NotificationListStateCopyWith<$Res> {
  __$NotificationListStateCopyWithImpl(this._self, this._then);

  final _NotificationListState _self;
  final $Res Function(_NotificationListState) _then;

/// Create a copy of NotificationListState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? notifications = null,Object? page = null,Object? hasNextPage = null,Object? isLoadingMore = null,Object? error = freezed,}) {
  return _then(_NotificationListState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,notifications: null == notifications ? _self._notifications : notifications // ignore: cast_nullable_to_non_nullable
as List<NotificationEntity>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasNextPage: null == hasNextPage ? _self.hasNextPage : hasNextPage // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}


}

// dart format on
