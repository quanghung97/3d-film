// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_list_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConversationListEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationListEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ConversationListEvent()';
}


}

/// @nodoc
class $ConversationListEventCopyWith<$Res>  {
$ConversationListEventCopyWith(ConversationListEvent _, $Res Function(ConversationListEvent) __);
}


/// Adds pattern-matching-related methods to [ConversationListEvent].
extension ConversationListEventPatterns on ConversationListEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ConversationListStarted value)?  started,TResult Function( ConversationListRefreshed value)?  refreshed,TResult Function( ConversationListLoadMoreRequested value)?  loadMoreRequested,TResult Function( ConversationListSummaryUpdated value)?  summaryUpdated,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ConversationListStarted() when started != null:
return started(_that);case ConversationListRefreshed() when refreshed != null:
return refreshed(_that);case ConversationListLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested(_that);case ConversationListSummaryUpdated() when summaryUpdated != null:
return summaryUpdated(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ConversationListStarted value)  started,required TResult Function( ConversationListRefreshed value)  refreshed,required TResult Function( ConversationListLoadMoreRequested value)  loadMoreRequested,required TResult Function( ConversationListSummaryUpdated value)  summaryUpdated,}){
final _that = this;
switch (_that) {
case ConversationListStarted():
return started(_that);case ConversationListRefreshed():
return refreshed(_that);case ConversationListLoadMoreRequested():
return loadMoreRequested(_that);case ConversationListSummaryUpdated():
return summaryUpdated(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ConversationListStarted value)?  started,TResult? Function( ConversationListRefreshed value)?  refreshed,TResult? Function( ConversationListLoadMoreRequested value)?  loadMoreRequested,TResult? Function( ConversationListSummaryUpdated value)?  summaryUpdated,}){
final _that = this;
switch (_that) {
case ConversationListStarted() when started != null:
return started(_that);case ConversationListRefreshed() when refreshed != null:
return refreshed(_that);case ConversationListLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested(_that);case ConversationListSummaryUpdated() when summaryUpdated != null:
return summaryUpdated(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function( Completer<void>? completion)?  refreshed,TResult Function()?  loadMoreRequested,TResult Function( ConversationSummary summary)?  summaryUpdated,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ConversationListStarted() when started != null:
return started();case ConversationListRefreshed() when refreshed != null:
return refreshed(_that.completion);case ConversationListLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested();case ConversationListSummaryUpdated() when summaryUpdated != null:
return summaryUpdated(_that.summary);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function( Completer<void>? completion)  refreshed,required TResult Function()  loadMoreRequested,required TResult Function( ConversationSummary summary)  summaryUpdated,}) {final _that = this;
switch (_that) {
case ConversationListStarted():
return started();case ConversationListRefreshed():
return refreshed(_that.completion);case ConversationListLoadMoreRequested():
return loadMoreRequested();case ConversationListSummaryUpdated():
return summaryUpdated(_that.summary);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function( Completer<void>? completion)?  refreshed,TResult? Function()?  loadMoreRequested,TResult? Function( ConversationSummary summary)?  summaryUpdated,}) {final _that = this;
switch (_that) {
case ConversationListStarted() when started != null:
return started();case ConversationListRefreshed() when refreshed != null:
return refreshed(_that.completion);case ConversationListLoadMoreRequested() when loadMoreRequested != null:
return loadMoreRequested();case ConversationListSummaryUpdated() when summaryUpdated != null:
return summaryUpdated(_that.summary);case _:
  return null;

}
}

}

/// @nodoc


class ConversationListStarted implements ConversationListEvent {
  const ConversationListStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationListStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ConversationListEvent.started()';
}


}




/// @nodoc


class ConversationListRefreshed implements ConversationListEvent {
  const ConversationListRefreshed({this.completion});
  

 final  Completer<void>? completion;

/// Create a copy of ConversationListEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationListRefreshedCopyWith<ConversationListRefreshed> get copyWith => _$ConversationListRefreshedCopyWithImpl<ConversationListRefreshed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationListRefreshed&&(identical(other.completion, completion) || other.completion == completion));
}


@override
int get hashCode {
    return Object.hash(runtimeType,completion);
}

@override
String toString() {
    return 'ConversationListEvent.refreshed(completion: $completion)';
}


}

/// @nodoc
abstract mixin class $ConversationListRefreshedCopyWith<$Res> implements $ConversationListEventCopyWith<$Res> {
  factory $ConversationListRefreshedCopyWith(ConversationListRefreshed value, $Res Function(ConversationListRefreshed) _then) = _$ConversationListRefreshedCopyWithImpl;
@useResult
$Res call({
 Completer<void>? completion
});




}
/// @nodoc
class _$ConversationListRefreshedCopyWithImpl<$Res>
    implements $ConversationListRefreshedCopyWith<$Res> {
  _$ConversationListRefreshedCopyWithImpl(this._self, this._then);

  final ConversationListRefreshed _self;
  final $Res Function(ConversationListRefreshed) _then;

/// Create a copy of ConversationListEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? completion = freezed,}) {
  return _then(ConversationListRefreshed(
completion: freezed == completion ? _self.completion : completion // ignore: cast_nullable_to_non_nullable
as Completer<void>?,
  ));
}


}

/// @nodoc


class ConversationListLoadMoreRequested implements ConversationListEvent {
  const ConversationListLoadMoreRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationListLoadMoreRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ConversationListEvent.loadMoreRequested()';
}


}




/// @nodoc


class ConversationListSummaryUpdated implements ConversationListEvent {
  const ConversationListSummaryUpdated(this.summary);
  

 final  ConversationSummary summary;

/// Create a copy of ConversationListEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationListSummaryUpdatedCopyWith<ConversationListSummaryUpdated> get copyWith => _$ConversationListSummaryUpdatedCopyWithImpl<ConversationListSummaryUpdated>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationListSummaryUpdated&&(identical(other.summary, summary) || other.summary == summary));
}


@override
int get hashCode {
    return Object.hash(runtimeType,summary);
}

@override
String toString() {
    return 'ConversationListEvent.summaryUpdated(summary: $summary)';
}


}

/// @nodoc
abstract mixin class $ConversationListSummaryUpdatedCopyWith<$Res> implements $ConversationListEventCopyWith<$Res> {
  factory $ConversationListSummaryUpdatedCopyWith(ConversationListSummaryUpdated value, $Res Function(ConversationListSummaryUpdated) _then) = _$ConversationListSummaryUpdatedCopyWithImpl;
@useResult
$Res call({
 ConversationSummary summary
});


$ConversationSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class _$ConversationListSummaryUpdatedCopyWithImpl<$Res>
    implements $ConversationListSummaryUpdatedCopyWith<$Res> {
  _$ConversationListSummaryUpdatedCopyWithImpl(this._self, this._then);

  final ConversationListSummaryUpdated _self;
  final $Res Function(ConversationListSummaryUpdated) _then;

/// Create a copy of ConversationListEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? summary = null,}) {
  return _then(ConversationListSummaryUpdated(
null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as ConversationSummary,
  ));
}

/// Create a copy of ConversationListEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationSummaryCopyWith<$Res> get summary {
  
  return $ConversationSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

/// @nodoc
mixin _$ConversationListState {

 AppBlocStatus get status; List<ConversationSummary> get conversations; String? get endCursor; bool get hasNextPage; bool get isLoadingMore; AppFailure? get error;
/// Create a copy of ConversationListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationListStateCopyWith<ConversationListState> get copyWith => _$ConversationListStateCopyWithImpl<ConversationListState>(this as ConversationListState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ConversationListState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationListState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.conversations, _this.conversations)&&(identical(other.endCursor, _this.endCursor) || other.endCursor == _this.endCursor)&&(identical(other.hasNextPage, _this.hasNextPage) || other.hasNextPage == _this.hasNextPage)&&(identical(other.isLoadingMore, _this.isLoadingMore) || other.isLoadingMore == _this.isLoadingMore)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as ConversationListState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.conversations),_this.endCursor,_this.hasNextPage,_this.isLoadingMore,_this.error);
}

@override
String toString() {
  final _this = this as ConversationListState;
  return 'ConversationListState(status: ${_this.status}, conversations: ${_this.conversations}, endCursor: ${_this.endCursor}, hasNextPage: ${_this.hasNextPage}, isLoadingMore: ${_this.isLoadingMore}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $ConversationListStateCopyWith<$Res>  {
  factory $ConversationListStateCopyWith(ConversationListState value, $Res Function(ConversationListState) _then) = _$ConversationListStateCopyWithImpl;
@useResult
$Res call({
 AppBlocStatus status, List<ConversationSummary> conversations, String? endCursor, bool hasNextPage, bool isLoadingMore, AppFailure? error
});




}
/// @nodoc
class _$ConversationListStateCopyWithImpl<$Res>
    implements $ConversationListStateCopyWith<$Res> {
  _$ConversationListStateCopyWithImpl(this._self, this._then);

  final ConversationListState _self;
  final $Res Function(ConversationListState) _then;

/// Create a copy of ConversationListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? conversations = null,Object? endCursor = freezed,Object? hasNextPage = null,Object? isLoadingMore = null,Object? error = freezed,}) {
  return _then(ConversationListState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,conversations: null == conversations ? _self.conversations : conversations // ignore: cast_nullable_to_non_nullable
as List<ConversationSummary>,endCursor: freezed == endCursor ? _self.endCursor : endCursor // ignore: cast_nullable_to_non_nullable
as String?,hasNextPage: null == hasNextPage ? _self.hasNextPage : hasNextPage // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

}


/// Adds pattern-matching-related methods to [ConversationListState].
extension ConversationListStatePatterns on ConversationListState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationListState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationListState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationListState value)  $default,){
final _that = this;
switch (_that) {
case _ConversationListState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationListState value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationListState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppBlocStatus status,  List<ConversationSummary> conversations,  String? endCursor,  bool hasNextPage,  bool isLoadingMore,  AppFailure? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationListState() when $default != null:
return $default(_that.status,_that.conversations,_that.endCursor,_that.hasNextPage,_that.isLoadingMore,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppBlocStatus status,  List<ConversationSummary> conversations,  String? endCursor,  bool hasNextPage,  bool isLoadingMore,  AppFailure? error)  $default,) {final _that = this;
switch (_that) {
case _ConversationListState():
return $default(_that.status,_that.conversations,_that.endCursor,_that.hasNextPage,_that.isLoadingMore,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppBlocStatus status,  List<ConversationSummary> conversations,  String? endCursor,  bool hasNextPage,  bool isLoadingMore,  AppFailure? error)?  $default,) {final _that = this;
switch (_that) {
case _ConversationListState() when $default != null:
return $default(_that.status,_that.conversations,_that.endCursor,_that.hasNextPage,_that.isLoadingMore,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _ConversationListState implements ConversationListState {
  const _ConversationListState({this.status = AppBlocStatus.initial,  List<ConversationSummary> conversations = const <ConversationSummary>[], this.endCursor, this.hasNextPage = false, this.isLoadingMore = false, this.error}): _conversations = conversations;
  

@override@JsonKey() final  AppBlocStatus status;
 final  List<ConversationSummary> _conversations;
@override@JsonKey() List<ConversationSummary> get conversations {
  if (_conversations is EqualUnmodifiableListView) return _conversations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conversations);
}

@override final  String? endCursor;
@override@JsonKey() final  bool hasNextPage;
@override@JsonKey() final  bool isLoadingMore;
@override final  AppFailure? error;

/// Create a copy of ConversationListState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationListStateCopyWith<_ConversationListState> get copyWith => __$ConversationListStateCopyWithImpl<_ConversationListState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationListState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.conversations, _conversations)&&(identical(other.endCursor, endCursor) || other.endCursor == endCursor)&&(identical(other.hasNextPage, hasNextPage) || other.hasNextPage == hasNextPage)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_conversations),endCursor,hasNextPage,isLoadingMore,error);
}

@override
String toString() {
    return 'ConversationListState(status: $status, conversations: $conversations, endCursor: $endCursor, hasNextPage: $hasNextPage, isLoadingMore: $isLoadingMore, error: $error)';
}


}

/// @nodoc
abstract mixin class _$ConversationListStateCopyWith<$Res> implements $ConversationListStateCopyWith<$Res> {
  factory _$ConversationListStateCopyWith(_ConversationListState value, $Res Function(_ConversationListState) _then) = __$ConversationListStateCopyWithImpl;
@override @useResult
$Res call({
 AppBlocStatus status, List<ConversationSummary> conversations, String? endCursor, bool hasNextPage, bool isLoadingMore, AppFailure? error
});




}
/// @nodoc
class __$ConversationListStateCopyWithImpl<$Res>
    implements _$ConversationListStateCopyWith<$Res> {
  __$ConversationListStateCopyWithImpl(this._self, this._then);

  final _ConversationListState _self;
  final $Res Function(_ConversationListState) _then;

/// Create a copy of ConversationListState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? conversations = null,Object? endCursor = freezed,Object? hasNextPage = null,Object? isLoadingMore = null,Object? error = freezed,}) {
  return _then(_ConversationListState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,conversations: null == conversations ? _self._conversations : conversations // ignore: cast_nullable_to_non_nullable
as List<ConversationSummary>,endCursor: freezed == endCursor ? _self.endCursor : endCursor // ignore: cast_nullable_to_non_nullable
as String?,hasNextPage: null == hasNextPage ? _self.hasNextPage : hasNextPage // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

// dart format on
