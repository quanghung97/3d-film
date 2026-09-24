// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'synastry_letters_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SynastryLettersEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryLettersEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SynastryLettersEvent()';
}


}

/// @nodoc
class $SynastryLettersEventCopyWith<$Res>  {
$SynastryLettersEventCopyWith(SynastryLettersEvent _, $Res Function(SynastryLettersEvent) __);
}


/// Adds pattern-matching-related methods to [SynastryLettersEvent].
extension SynastryLettersEventPatterns on SynastryLettersEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SynastryLettersStarted value)?  started,TResult Function( SynastryLettersRefreshed value)?  refreshed,TResult Function( SynastryLettersLoadMoreRequested value)?  loadMoreRequested,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SynastryLettersStarted() when started != null:
return started(_that);case SynastryLettersRefreshed() when refreshed != null:
return refreshed(_that);case SynastryLettersLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SynastryLettersStarted value)  started,required TResult Function( SynastryLettersRefreshed value)  refreshed,required TResult Function( SynastryLettersLoadMoreRequested value)  loadMoreRequested,}){
final _that = this;
switch (_that) {
case SynastryLettersStarted():
return started(_that);case SynastryLettersRefreshed():
return refreshed(_that);case SynastryLettersLoadMoreRequested():
return loadMoreRequested(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SynastryLettersStarted value)?  started,TResult? Function( SynastryLettersRefreshed value)?  refreshed,TResult? Function( SynastryLettersLoadMoreRequested value)?  loadMoreRequested,}){
final _that = this;
switch (_that) {
case SynastryLettersStarted() when started != null:
return started(_that);case SynastryLettersRefreshed() when refreshed != null:
return refreshed(_that);case SynastryLettersLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String? turnId)?  started,TResult Function()?  refreshed,TResult Function()?  loadMoreRequested,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SynastryLettersStarted() when started != null:
return started(_that.turnId);case SynastryLettersRefreshed() when refreshed != null:
return refreshed();case SynastryLettersLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String? turnId)  started,required TResult Function()  refreshed,required TResult Function()  loadMoreRequested,}) {final _that = this;
switch (_that) {
case SynastryLettersStarted():
return started(_that.turnId);case SynastryLettersRefreshed():
return refreshed();case SynastryLettersLoadMoreRequested():
return loadMoreRequested();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String? turnId)?  started,TResult? Function()?  refreshed,TResult? Function()?  loadMoreRequested,}) {final _that = this;
switch (_that) {
case SynastryLettersStarted() when started != null:
return started(_that.turnId);case SynastryLettersRefreshed() when refreshed != null:
return refreshed();case SynastryLettersLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested();case _:
  return null;

}
}

}

/// @nodoc


class SynastryLettersStarted implements SynastryLettersEvent {
  const SynastryLettersStarted({this.turnId});
  

 final  String? turnId;

/// Create a copy of SynastryLettersEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryLettersStartedCopyWith<SynastryLettersStarted> get copyWith => _$SynastryLettersStartedCopyWithImpl<SynastryLettersStarted>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryLettersStarted&&(identical(other.turnId, turnId) || other.turnId == turnId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,turnId);
}

@override
String toString() {
    return 'SynastryLettersEvent.started(turnId: $turnId)';
}


}

/// @nodoc
abstract mixin class $SynastryLettersStartedCopyWith<$Res> implements $SynastryLettersEventCopyWith<$Res> {
  factory $SynastryLettersStartedCopyWith(SynastryLettersStarted value, $Res Function(SynastryLettersStarted) _then) = _$SynastryLettersStartedCopyWithImpl;
@useResult
$Res call({
 String? turnId
});




}
/// @nodoc
class _$SynastryLettersStartedCopyWithImpl<$Res>
    implements $SynastryLettersStartedCopyWith<$Res> {
  _$SynastryLettersStartedCopyWithImpl(this._self, this._then);

  final SynastryLettersStarted _self;
  final $Res Function(SynastryLettersStarted) _then;

/// Create a copy of SynastryLettersEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? turnId = freezed,}) {
  return _then(SynastryLettersStarted(
turnId: freezed == turnId ? _self.turnId : turnId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class SynastryLettersRefreshed implements SynastryLettersEvent {
  const SynastryLettersRefreshed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryLettersRefreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SynastryLettersEvent.refreshed()';
}


}




/// @nodoc


class SynastryLettersLoadMoreRequested implements SynastryLettersEvent {
  const SynastryLettersLoadMoreRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryLettersLoadMoreRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SynastryLettersEvent.loadMoreRequested()';
}


}




/// @nodoc
mixin _$SynastryLettersState {

 AppBlocStatus get status; List<SynastryTurn> get turns; Map<String, SynastryProfile> get profilesById; int get page; bool get hasNextPage; bool get isLoadingMore;/// The notified turn to scroll to and highlight, once found in [turns].
/// Null when no notification launched this screen, or the requested
/// turn was not found within the bounded search.
 String? get focusedTurnId; ApiException? get error;
/// Create a copy of SynastryLettersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryLettersStateCopyWith<SynastryLettersState> get copyWith => _$SynastryLettersStateCopyWithImpl<SynastryLettersState>(this as SynastryLettersState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SynastryLettersState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryLettersState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.turns, _this.turns)&&const DeepCollectionEquality().equals(other.profilesById, _this.profilesById)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.hasNextPage, _this.hasNextPage) || other.hasNextPage == _this.hasNextPage)&&(identical(other.isLoadingMore, _this.isLoadingMore) || other.isLoadingMore == _this.isLoadingMore)&&(identical(other.focusedTurnId, _this.focusedTurnId) || other.focusedTurnId == _this.focusedTurnId)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as SynastryLettersState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.turns),const DeepCollectionEquality().hash(_this.profilesById),_this.page,_this.hasNextPage,_this.isLoadingMore,_this.focusedTurnId,_this.error);
}

@override
String toString() {
  final _this = this as SynastryLettersState;
  return 'SynastryLettersState(status: ${_this.status}, turns: ${_this.turns}, profilesById: ${_this.profilesById}, page: ${_this.page}, hasNextPage: ${_this.hasNextPage}, isLoadingMore: ${_this.isLoadingMore}, focusedTurnId: ${_this.focusedTurnId}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $SynastryLettersStateCopyWith<$Res>  {
  factory $SynastryLettersStateCopyWith(SynastryLettersState value, $Res Function(SynastryLettersState) _then) = _$SynastryLettersStateCopyWithImpl;
@useResult
$Res call({
 AppBlocStatus status, List<SynastryTurn> turns, Map<String, SynastryProfile> profilesById, int page, bool hasNextPage, bool isLoadingMore, String? focusedTurnId, ApiException? error
});




}
/// @nodoc
class _$SynastryLettersStateCopyWithImpl<$Res>
    implements $SynastryLettersStateCopyWith<$Res> {
  _$SynastryLettersStateCopyWithImpl(this._self, this._then);

  final SynastryLettersState _self;
  final $Res Function(SynastryLettersState) _then;

/// Create a copy of SynastryLettersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? turns = null,Object? profilesById = null,Object? page = null,Object? hasNextPage = null,Object? isLoadingMore = null,Object? focusedTurnId = freezed,Object? error = freezed,}) {
  return _then(SynastryLettersState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,turns: null == turns ? _self.turns : turns // ignore: cast_nullable_to_non_nullable
as List<SynastryTurn>,profilesById: null == profilesById ? _self.profilesById : profilesById // ignore: cast_nullable_to_non_nullable
as Map<String, SynastryProfile>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasNextPage: null == hasNextPage ? _self.hasNextPage : hasNextPage // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,focusedTurnId: freezed == focusedTurnId ? _self.focusedTurnId : focusedTurnId // ignore: cast_nullable_to_non_nullable
as String?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}

}


/// Adds pattern-matching-related methods to [SynastryLettersState].
extension SynastryLettersStatePatterns on SynastryLettersState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryLettersState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryLettersState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryLettersState value)  $default,){
final _that = this;
switch (_that) {
case _SynastryLettersState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryLettersState value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryLettersState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppBlocStatus status,  List<SynastryTurn> turns,  Map<String, SynastryProfile> profilesById,  int page,  bool hasNextPage,  bool isLoadingMore,  String? focusedTurnId,  ApiException? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryLettersState() when $default != null:
return $default(_that.status,_that.turns,_that.profilesById,_that.page,_that.hasNextPage,_that.isLoadingMore,_that.focusedTurnId,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppBlocStatus status,  List<SynastryTurn> turns,  Map<String, SynastryProfile> profilesById,  int page,  bool hasNextPage,  bool isLoadingMore,  String? focusedTurnId,  ApiException? error)  $default,) {final _that = this;
switch (_that) {
case _SynastryLettersState():
return $default(_that.status,_that.turns,_that.profilesById,_that.page,_that.hasNextPage,_that.isLoadingMore,_that.focusedTurnId,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppBlocStatus status,  List<SynastryTurn> turns,  Map<String, SynastryProfile> profilesById,  int page,  bool hasNextPage,  bool isLoadingMore,  String? focusedTurnId,  ApiException? error)?  $default,) {final _that = this;
switch (_that) {
case _SynastryLettersState() when $default != null:
return $default(_that.status,_that.turns,_that.profilesById,_that.page,_that.hasNextPage,_that.isLoadingMore,_that.focusedTurnId,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _SynastryLettersState implements SynastryLettersState {
  const _SynastryLettersState({this.status = AppBlocStatus.initial,  List<SynastryTurn> turns = const <SynastryTurn>[],  Map<String, SynastryProfile> profilesById = const <String, SynastryProfile>{}, this.page = 1, this.hasNextPage = false, this.isLoadingMore = false, this.focusedTurnId, this.error}): _turns = turns,_profilesById = profilesById;
  

@override@JsonKey() final  AppBlocStatus status;
 final  List<SynastryTurn> _turns;
@override@JsonKey() List<SynastryTurn> get turns {
  if (_turns is EqualUnmodifiableListView) return _turns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_turns);
}

 final  Map<String, SynastryProfile> _profilesById;
@override@JsonKey() Map<String, SynastryProfile> get profilesById {
  if (_profilesById is EqualUnmodifiableMapView) return _profilesById;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_profilesById);
}

@override@JsonKey() final  int page;
@override@JsonKey() final  bool hasNextPage;
@override@JsonKey() final  bool isLoadingMore;
/// The notified turn to scroll to and highlight, once found in [turns].
/// Null when no notification launched this screen, or the requested
/// turn was not found within the bounded search.
@override final  String? focusedTurnId;
@override final  ApiException? error;

/// Create a copy of SynastryLettersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryLettersStateCopyWith<_SynastryLettersState> get copyWith => __$SynastryLettersStateCopyWithImpl<_SynastryLettersState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryLettersState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.turns, _turns)&&const DeepCollectionEquality().equals(other.profilesById, _profilesById)&&(identical(other.page, page) || other.page == page)&&(identical(other.hasNextPage, hasNextPage) || other.hasNextPage == hasNextPage)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.focusedTurnId, focusedTurnId) || other.focusedTurnId == focusedTurnId)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_turns),const DeepCollectionEquality().hash(_profilesById),page,hasNextPage,isLoadingMore,focusedTurnId,error);
}

@override
String toString() {
    return 'SynastryLettersState(status: $status, turns: $turns, profilesById: $profilesById, page: $page, hasNextPage: $hasNextPage, isLoadingMore: $isLoadingMore, focusedTurnId: $focusedTurnId, error: $error)';
}


}

/// @nodoc
abstract mixin class _$SynastryLettersStateCopyWith<$Res> implements $SynastryLettersStateCopyWith<$Res> {
  factory _$SynastryLettersStateCopyWith(_SynastryLettersState value, $Res Function(_SynastryLettersState) _then) = __$SynastryLettersStateCopyWithImpl;
@override @useResult
$Res call({
 AppBlocStatus status, List<SynastryTurn> turns, Map<String, SynastryProfile> profilesById, int page, bool hasNextPage, bool isLoadingMore, String? focusedTurnId, ApiException? error
});




}
/// @nodoc
class __$SynastryLettersStateCopyWithImpl<$Res>
    implements _$SynastryLettersStateCopyWith<$Res> {
  __$SynastryLettersStateCopyWithImpl(this._self, this._then);

  final _SynastryLettersState _self;
  final $Res Function(_SynastryLettersState) _then;

/// Create a copy of SynastryLettersState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? turns = null,Object? profilesById = null,Object? page = null,Object? hasNextPage = null,Object? isLoadingMore = null,Object? focusedTurnId = freezed,Object? error = freezed,}) {
  return _then(_SynastryLettersState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,turns: null == turns ? _self._turns : turns // ignore: cast_nullable_to_non_nullable
as List<SynastryTurn>,profilesById: null == profilesById ? _self._profilesById : profilesById // ignore: cast_nullable_to_non_nullable
as Map<String, SynastryProfile>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasNextPage: null == hasNextPage ? _self.hasNextPage : hasNextPage // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,focusedTurnId: freezed == focusedTurnId ? _self.focusedTurnId : focusedTurnId // ignore: cast_nullable_to_non_nullable
as String?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}


}

// dart format on
