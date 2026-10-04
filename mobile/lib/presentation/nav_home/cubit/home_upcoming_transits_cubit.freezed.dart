// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_upcoming_transits_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HomeUpcomingTransitsState implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'HomeUpcomingTransitsState'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeUpcomingTransitsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'HomeUpcomingTransitsState()';
}


}

/// @nodoc
class $HomeUpcomingTransitsStateCopyWith<$Res>  {
$HomeUpcomingTransitsStateCopyWith(HomeUpcomingTransitsState _, $Res Function(HomeUpcomingTransitsState) __);
}


/// Adds pattern-matching-related methods to [HomeUpcomingTransitsState].
extension HomeUpcomingTransitsStatePatterns on HomeUpcomingTransitsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( HomeUpcomingTransitsInitial value)?  initial,TResult Function( HomeUpcomingTransitsLoading value)?  loading,TResult Function( HomeUpcomingTransitsSuccess value)?  success,TResult Function( HomeUpcomingTransitsEmpty value)?  empty,TResult Function( HomeUpcomingTransitsFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case HomeUpcomingTransitsInitial() when initial != null:
return initial(_that);case HomeUpcomingTransitsLoading() when loading != null:
return loading(_that);case HomeUpcomingTransitsSuccess() when success != null:
return success(_that);case HomeUpcomingTransitsEmpty() when empty != null:
return empty(_that);case HomeUpcomingTransitsFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( HomeUpcomingTransitsInitial value)  initial,required TResult Function( HomeUpcomingTransitsLoading value)  loading,required TResult Function( HomeUpcomingTransitsSuccess value)  success,required TResult Function( HomeUpcomingTransitsEmpty value)  empty,required TResult Function( HomeUpcomingTransitsFailure value)  failure,}){
final _that = this;
switch (_that) {
case HomeUpcomingTransitsInitial():
return initial(_that);case HomeUpcomingTransitsLoading():
return loading(_that);case HomeUpcomingTransitsSuccess():
return success(_that);case HomeUpcomingTransitsEmpty():
return empty(_that);case HomeUpcomingTransitsFailure():
return failure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( HomeUpcomingTransitsInitial value)?  initial,TResult? Function( HomeUpcomingTransitsLoading value)?  loading,TResult? Function( HomeUpcomingTransitsSuccess value)?  success,TResult? Function( HomeUpcomingTransitsEmpty value)?  empty,TResult? Function( HomeUpcomingTransitsFailure value)?  failure,}){
final _that = this;
switch (_that) {
case HomeUpcomingTransitsInitial() when initial != null:
return initial(_that);case HomeUpcomingTransitsLoading() when loading != null:
return loading(_that);case HomeUpcomingTransitsSuccess() when success != null:
return success(_that);case HomeUpcomingTransitsEmpty() when empty != null:
return empty(_that);case HomeUpcomingTransitsFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<TransitEvent> transits)?  success,TResult Function()?  empty,TResult Function()?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case HomeUpcomingTransitsInitial() when initial != null:
return initial();case HomeUpcomingTransitsLoading() when loading != null:
return loading();case HomeUpcomingTransitsSuccess() when success != null:
return success(_that.transits);case HomeUpcomingTransitsEmpty() when empty != null:
return empty();case HomeUpcomingTransitsFailure() when failure != null:
return failure();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<TransitEvent> transits)  success,required TResult Function()  empty,required TResult Function()  failure,}) {final _that = this;
switch (_that) {
case HomeUpcomingTransitsInitial():
return initial();case HomeUpcomingTransitsLoading():
return loading();case HomeUpcomingTransitsSuccess():
return success(_that.transits);case HomeUpcomingTransitsEmpty():
return empty();case HomeUpcomingTransitsFailure():
return failure();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<TransitEvent> transits)?  success,TResult? Function()?  empty,TResult? Function()?  failure,}) {final _that = this;
switch (_that) {
case HomeUpcomingTransitsInitial() when initial != null:
return initial();case HomeUpcomingTransitsLoading() when loading != null:
return loading();case HomeUpcomingTransitsSuccess() when success != null:
return success(_that.transits);case HomeUpcomingTransitsEmpty() when empty != null:
return empty();case HomeUpcomingTransitsFailure() when failure != null:
return failure();case _:
  return null;

}
}

}

/// @nodoc


class HomeUpcomingTransitsInitial with DiagnosticableTreeMixin implements HomeUpcomingTransitsState {
  const HomeUpcomingTransitsInitial();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'HomeUpcomingTransitsState.initial'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeUpcomingTransitsInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'HomeUpcomingTransitsState.initial()';
}


}




/// @nodoc


class HomeUpcomingTransitsLoading with DiagnosticableTreeMixin implements HomeUpcomingTransitsState {
  const HomeUpcomingTransitsLoading();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'HomeUpcomingTransitsState.loading'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeUpcomingTransitsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'HomeUpcomingTransitsState.loading()';
}


}




/// @nodoc


class HomeUpcomingTransitsSuccess with DiagnosticableTreeMixin implements HomeUpcomingTransitsState {
  const HomeUpcomingTransitsSuccess( List<TransitEvent> transits): _transits = transits;
  

 final  List<TransitEvent> _transits;
 List<TransitEvent> get transits {
  if (_transits is EqualUnmodifiableListView) return _transits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_transits);
}


/// Create a copy of HomeUpcomingTransitsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeUpcomingTransitsSuccessCopyWith<HomeUpcomingTransitsSuccess> get copyWith => _$HomeUpcomingTransitsSuccessCopyWithImpl<HomeUpcomingTransitsSuccess>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'HomeUpcomingTransitsState.success'))
    ..add(DiagnosticsProperty('transits', transits));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeUpcomingTransitsSuccess&&const DeepCollectionEquality().equals(other.transits, _transits));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_transits));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'HomeUpcomingTransitsState.success(transits: $transits)';
}


}

/// @nodoc
abstract mixin class $HomeUpcomingTransitsSuccessCopyWith<$Res> implements $HomeUpcomingTransitsStateCopyWith<$Res> {
  factory $HomeUpcomingTransitsSuccessCopyWith(HomeUpcomingTransitsSuccess value, $Res Function(HomeUpcomingTransitsSuccess) _then) = _$HomeUpcomingTransitsSuccessCopyWithImpl;
@useResult
$Res call({
 List<TransitEvent> transits
});




}
/// @nodoc
class _$HomeUpcomingTransitsSuccessCopyWithImpl<$Res>
    implements $HomeUpcomingTransitsSuccessCopyWith<$Res> {
  _$HomeUpcomingTransitsSuccessCopyWithImpl(this._self, this._then);

  final HomeUpcomingTransitsSuccess _self;
  final $Res Function(HomeUpcomingTransitsSuccess) _then;

/// Create a copy of HomeUpcomingTransitsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? transits = null,}) {
  return _then(HomeUpcomingTransitsSuccess(
null == transits ? _self._transits : transits // ignore: cast_nullable_to_non_nullable
as List<TransitEvent>,
  ));
}


}

/// @nodoc


class HomeUpcomingTransitsEmpty with DiagnosticableTreeMixin implements HomeUpcomingTransitsState {
  const HomeUpcomingTransitsEmpty();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'HomeUpcomingTransitsState.empty'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeUpcomingTransitsEmpty);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'HomeUpcomingTransitsState.empty()';
}


}




/// @nodoc


class HomeUpcomingTransitsFailure with DiagnosticableTreeMixin implements HomeUpcomingTransitsState {
  const HomeUpcomingTransitsFailure();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'HomeUpcomingTransitsState.failure'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeUpcomingTransitsFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'HomeUpcomingTransitsState.failure()';
}


}




// dart format on
