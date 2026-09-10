// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'address_search_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AddressSearchEvent implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'AddressSearchEvent'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddressSearchEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'AddressSearchEvent()';
}


}

/// @nodoc
class $AddressSearchEventCopyWith<$Res>  {
$AddressSearchEventCopyWith(AddressSearchEvent _, $Res Function(AddressSearchEvent) __);
}


/// Adds pattern-matching-related methods to [AddressSearchEvent].
extension AddressSearchEventPatterns on AddressSearchEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AddressSearchQueryChanged value)?  queryChanged,TResult Function( AddressSearchCleared value)?  cleared,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AddressSearchQueryChanged() when queryChanged != null:
return queryChanged(_that);case AddressSearchCleared() when cleared != null:
return cleared(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AddressSearchQueryChanged value)  queryChanged,required TResult Function( AddressSearchCleared value)  cleared,}){
final _that = this;
switch (_that) {
case AddressSearchQueryChanged():
return queryChanged(_that);case AddressSearchCleared():
return cleared(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AddressSearchQueryChanged value)?  queryChanged,TResult? Function( AddressSearchCleared value)?  cleared,}){
final _that = this;
switch (_that) {
case AddressSearchQueryChanged() when queryChanged != null:
return queryChanged(_that);case AddressSearchCleared() when cleared != null:
return cleared(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String query)?  queryChanged,TResult Function()?  cleared,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AddressSearchQueryChanged() when queryChanged != null:
return queryChanged(_that.query);case AddressSearchCleared() when cleared != null:
return cleared();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String query)  queryChanged,required TResult Function()  cleared,}) {final _that = this;
switch (_that) {
case AddressSearchQueryChanged():
return queryChanged(_that.query);case AddressSearchCleared():
return cleared();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String query)?  queryChanged,TResult? Function()?  cleared,}) {final _that = this;
switch (_that) {
case AddressSearchQueryChanged() when queryChanged != null:
return queryChanged(_that.query);case AddressSearchCleared() when cleared != null:
return cleared();case _:
  return null;

}
}

}

/// @nodoc


class AddressSearchQueryChanged with DiagnosticableTreeMixin implements AddressSearchEvent {
  const AddressSearchQueryChanged(this.query);
  

 final  String query;

/// Create a copy of AddressSearchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddressSearchQueryChangedCopyWith<AddressSearchQueryChanged> get copyWith => _$AddressSearchQueryChangedCopyWithImpl<AddressSearchQueryChanged>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'AddressSearchEvent.queryChanged'))
    ..add(DiagnosticsProperty('query', query));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddressSearchQueryChanged&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode => Object.hash(runtimeType,query);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'AddressSearchEvent.queryChanged(query: $query)';
}


}

/// @nodoc
abstract mixin class $AddressSearchQueryChangedCopyWith<$Res> implements $AddressSearchEventCopyWith<$Res> {
  factory $AddressSearchQueryChangedCopyWith(AddressSearchQueryChanged value, $Res Function(AddressSearchQueryChanged) _then) = _$AddressSearchQueryChangedCopyWithImpl;
@useResult
$Res call({
 String query
});




}
/// @nodoc
class _$AddressSearchQueryChangedCopyWithImpl<$Res>
    implements $AddressSearchQueryChangedCopyWith<$Res> {
  _$AddressSearchQueryChangedCopyWithImpl(this._self, this._then);

  final AddressSearchQueryChanged _self;
  final $Res Function(AddressSearchQueryChanged) _then;

/// Create a copy of AddressSearchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(AddressSearchQueryChanged(
null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AddressSearchCleared with DiagnosticableTreeMixin implements AddressSearchEvent {
  const AddressSearchCleared();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'AddressSearchEvent.cleared'))
    ;
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddressSearchCleared);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'AddressSearchEvent.cleared()';
}


}




/// @nodoc
mixin _$AddressSearchState implements DiagnosticableTreeMixin {

 String get query; AddressSearchStatus get status; List<BirthPlaceEntity> get results; AddressSearchFailure? get failure;
/// Create a copy of AddressSearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddressSearchStateCopyWith<AddressSearchState> get copyWith => _$AddressSearchStateCopyWithImpl<AddressSearchState>(this as AddressSearchState, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'AddressSearchState'))
    ..add(DiagnosticsProperty('query', query))..add(DiagnosticsProperty('status', status))..add(DiagnosticsProperty('results', results))..add(DiagnosticsProperty('failure', failure));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddressSearchState&&(identical(other.query, query) || other.query == query)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.results, results)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,query,status,const DeepCollectionEquality().hash(results),failure);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'AddressSearchState(query: $query, status: $status, results: $results, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $AddressSearchStateCopyWith<$Res>  {
  factory $AddressSearchStateCopyWith(AddressSearchState value, $Res Function(AddressSearchState) _then) = _$AddressSearchStateCopyWithImpl;
@useResult
$Res call({
 String query, AddressSearchStatus status, List<BirthPlaceEntity> results, AddressSearchFailure? failure
});




}
/// @nodoc
class _$AddressSearchStateCopyWithImpl<$Res>
    implements $AddressSearchStateCopyWith<$Res> {
  _$AddressSearchStateCopyWithImpl(this._self, this._then);

  final AddressSearchState _self;
  final $Res Function(AddressSearchState) _then;

/// Create a copy of AddressSearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,Object? status = null,Object? results = null,Object? failure = freezed,}) {
  return _then(_self.copyWith(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AddressSearchStatus,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as List<BirthPlaceEntity>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AddressSearchFailure?,
  ));
}

}


/// Adds pattern-matching-related methods to [AddressSearchState].
extension AddressSearchStatePatterns on AddressSearchState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddressSearchState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddressSearchState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddressSearchState value)  $default,){
final _that = this;
switch (_that) {
case _AddressSearchState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddressSearchState value)?  $default,){
final _that = this;
switch (_that) {
case _AddressSearchState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String query,  AddressSearchStatus status,  List<BirthPlaceEntity> results,  AddressSearchFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddressSearchState() when $default != null:
return $default(_that.query,_that.status,_that.results,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String query,  AddressSearchStatus status,  List<BirthPlaceEntity> results,  AddressSearchFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _AddressSearchState():
return $default(_that.query,_that.status,_that.results,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String query,  AddressSearchStatus status,  List<BirthPlaceEntity> results,  AddressSearchFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _AddressSearchState() when $default != null:
return $default(_that.query,_that.status,_that.results,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _AddressSearchState with DiagnosticableTreeMixin implements AddressSearchState {
  const _AddressSearchState({this.query = '', this.status = AddressSearchStatus.idle, final  List<BirthPlaceEntity> results = const <BirthPlaceEntity>[], this.failure}): _results = results;
  

@override@JsonKey() final  String query;
@override@JsonKey() final  AddressSearchStatus status;
 final  List<BirthPlaceEntity> _results;
@override@JsonKey() List<BirthPlaceEntity> get results {
  if (_results is EqualUnmodifiableListView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_results);
}

@override final  AddressSearchFailure? failure;

/// Create a copy of AddressSearchState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddressSearchStateCopyWith<_AddressSearchState> get copyWith => __$AddressSearchStateCopyWithImpl<_AddressSearchState>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'AddressSearchState'))
    ..add(DiagnosticsProperty('query', query))..add(DiagnosticsProperty('status', status))..add(DiagnosticsProperty('results', results))..add(DiagnosticsProperty('failure', failure));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddressSearchState&&(identical(other.query, query) || other.query == query)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._results, _results)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,query,status,const DeepCollectionEquality().hash(_results),failure);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'AddressSearchState(query: $query, status: $status, results: $results, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$AddressSearchStateCopyWith<$Res> implements $AddressSearchStateCopyWith<$Res> {
  factory _$AddressSearchStateCopyWith(_AddressSearchState value, $Res Function(_AddressSearchState) _then) = __$AddressSearchStateCopyWithImpl;
@override @useResult
$Res call({
 String query, AddressSearchStatus status, List<BirthPlaceEntity> results, AddressSearchFailure? failure
});




}
/// @nodoc
class __$AddressSearchStateCopyWithImpl<$Res>
    implements _$AddressSearchStateCopyWith<$Res> {
  __$AddressSearchStateCopyWithImpl(this._self, this._then);

  final _AddressSearchState _self;
  final $Res Function(_AddressSearchState) _then;

/// Create a copy of AddressSearchState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? status = null,Object? results = null,Object? failure = freezed,}) {
  return _then(_AddressSearchState(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AddressSearchStatus,results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as List<BirthPlaceEntity>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AddressSearchFailure?,
  ));
}


}

// dart format on
