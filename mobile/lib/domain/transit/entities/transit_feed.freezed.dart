// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transit_feed.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransitFeed {

/// Gochara events: what each planet just did.
 List<TransitEvent> get events;/// Drishti aspect cycles active in the window.
 List<TransitAspect> get aspects;
/// Create a copy of TransitFeed
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitFeedCopyWith<TransitFeed> get copyWith => _$TransitFeedCopyWithImpl<TransitFeed>(this as TransitFeed, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransitFeed;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitFeed&&const DeepCollectionEquality().equals(other.events, _this.events)&&const DeepCollectionEquality().equals(other.aspects, _this.aspects));
}


@override
int get hashCode {
  final _this = this as TransitFeed;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.events),const DeepCollectionEquality().hash(_this.aspects));
}

@override
String toString() {
  final _this = this as TransitFeed;
  return 'TransitFeed(events: ${_this.events}, aspects: ${_this.aspects})';
}


}

/// @nodoc
abstract mixin class $TransitFeedCopyWith<$Res>  {
  factory $TransitFeedCopyWith(TransitFeed value, $Res Function(TransitFeed) _then) = _$TransitFeedCopyWithImpl;
@useResult
$Res call({
 List<TransitEvent> events, List<TransitAspect> aspects
});




}
/// @nodoc
class _$TransitFeedCopyWithImpl<$Res>
    implements $TransitFeedCopyWith<$Res> {
  _$TransitFeedCopyWithImpl(this._self, this._then);

  final TransitFeed _self;
  final $Res Function(TransitFeed) _then;

/// Create a copy of TransitFeed
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? events = null,Object? aspects = null,}) {
  return _then(TransitFeed(
events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<TransitEvent>,aspects: null == aspects ? _self.aspects : aspects // ignore: cast_nullable_to_non_nullable
as List<TransitAspect>,
  ));
}

}


/// Adds pattern-matching-related methods to [TransitFeed].
extension TransitFeedPatterns on TransitFeed {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransitFeed value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransitFeed() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransitFeed value)  $default,){
final _that = this;
switch (_that) {
case _TransitFeed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransitFeed value)?  $default,){
final _that = this;
switch (_that) {
case _TransitFeed() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<TransitEvent> events,  List<TransitAspect> aspects)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransitFeed() when $default != null:
return $default(_that.events,_that.aspects);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<TransitEvent> events,  List<TransitAspect> aspects)  $default,) {final _that = this;
switch (_that) {
case _TransitFeed():
return $default(_that.events,_that.aspects);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<TransitEvent> events,  List<TransitAspect> aspects)?  $default,) {final _that = this;
switch (_that) {
case _TransitFeed() when $default != null:
return $default(_that.events,_that.aspects);case _:
  return null;

}
}

}

/// @nodoc


class _TransitFeed implements TransitFeed {
  const _TransitFeed({ List<TransitEvent> events = const <TransitEvent>[],  List<TransitAspect> aspects = const <TransitAspect>[]}): _events = events,_aspects = aspects;
  

/// Gochara events: what each planet just did.
 final  List<TransitEvent> _events;
/// Gochara events: what each planet just did.
@override@JsonKey() List<TransitEvent> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}

/// Drishti aspect cycles active in the window.
 final  List<TransitAspect> _aspects;
/// Drishti aspect cycles active in the window.
@override@JsonKey() List<TransitAspect> get aspects {
  if (_aspects is EqualUnmodifiableListView) return _aspects;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_aspects);
}


/// Create a copy of TransitFeed
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransitFeedCopyWith<_TransitFeed> get copyWith => __$TransitFeedCopyWithImpl<_TransitFeed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitFeed&&const DeepCollectionEquality().equals(other.events, _events)&&const DeepCollectionEquality().equals(other.aspects, _aspects));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_events),const DeepCollectionEquality().hash(_aspects));
}

@override
String toString() {
    return 'TransitFeed(events: $events, aspects: $aspects)';
}


}

/// @nodoc
abstract mixin class _$TransitFeedCopyWith<$Res> implements $TransitFeedCopyWith<$Res> {
  factory _$TransitFeedCopyWith(_TransitFeed value, $Res Function(_TransitFeed) _then) = __$TransitFeedCopyWithImpl;
@override @useResult
$Res call({
 List<TransitEvent> events, List<TransitAspect> aspects
});




}
/// @nodoc
class __$TransitFeedCopyWithImpl<$Res>
    implements _$TransitFeedCopyWith<$Res> {
  __$TransitFeedCopyWithImpl(this._self, this._then);

  final _TransitFeed _self;
  final $Res Function(_TransitFeed) _then;

/// Create a copy of TransitFeed
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? events = null,Object? aspects = null,}) {
  return _then(_TransitFeed(
events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<TransitEvent>,aspects: null == aspects ? _self._aspects : aspects // ignore: cast_nullable_to_non_nullable
as List<TransitAspect>,
  ));
}


}

// dart format on
