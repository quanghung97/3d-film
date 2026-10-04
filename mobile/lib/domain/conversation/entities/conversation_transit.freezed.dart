// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_transit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConversationTransit {

/// The transit feed's event id the user asked from.
 String get eventId;/// The headline the user saw: the feed's title, or the localized
/// "planet in position" fallback.
 String get title;/// The transiting body.
 AstrologyPlanet get planet;/// When the transit happens.
 DateTime get occursAt;/// The reading the user saw, as Markdown, when the feed supplied one.
 String? get description;/// The transit card's technical note (planet names, the numbered house,
/// the period lord), when it had one; context for The Priest.
 String? get astroNote;/// When the transit comes into range, when known.
 DateTime? get entryAt;/// When the transit leaves range, when known.
 DateTime? get exitAt;
/// Create a copy of ConversationTransit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationTransitCopyWith<ConversationTransit> get copyWith => _$ConversationTransitCopyWithImpl<ConversationTransit>(this as ConversationTransit, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ConversationTransit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationTransit&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.planet, _this.planet) || other.planet == _this.planet)&&(identical(other.occursAt, _this.occursAt) || other.occursAt == _this.occursAt)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.astroNote, _this.astroNote) || other.astroNote == _this.astroNote)&&(identical(other.entryAt, _this.entryAt) || other.entryAt == _this.entryAt)&&(identical(other.exitAt, _this.exitAt) || other.exitAt == _this.exitAt));
}


@override
int get hashCode {
  final _this = this as ConversationTransit;
  return Object.hash(runtimeType,_this.eventId,_this.title,_this.planet,_this.occursAt,_this.description,_this.astroNote,_this.entryAt,_this.exitAt);
}

@override
String toString() {
  final _this = this as ConversationTransit;
  return 'ConversationTransit(eventId: ${_this.eventId}, title: ${_this.title}, planet: ${_this.planet}, occursAt: ${_this.occursAt}, description: ${_this.description}, astroNote: ${_this.astroNote}, entryAt: ${_this.entryAt}, exitAt: ${_this.exitAt})';
}


}

/// @nodoc
abstract mixin class $ConversationTransitCopyWith<$Res>  {
  factory $ConversationTransitCopyWith(ConversationTransit value, $Res Function(ConversationTransit) _then) = _$ConversationTransitCopyWithImpl;
@useResult
$Res call({
 String eventId, String title, AstrologyPlanet planet, DateTime occursAt, String? description, String? astroNote, DateTime? entryAt, DateTime? exitAt
});




}
/// @nodoc
class _$ConversationTransitCopyWithImpl<$Res>
    implements $ConversationTransitCopyWith<$Res> {
  _$ConversationTransitCopyWithImpl(this._self, this._then);

  final ConversationTransit _self;
  final $Res Function(ConversationTransit) _then;

/// Create a copy of ConversationTransit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eventId = null,Object? title = null,Object? planet = null,Object? occursAt = null,Object? description = freezed,Object? astroNote = freezed,Object? entryAt = freezed,Object? exitAt = freezed,}) {
  return _then(ConversationTransit(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,occursAt: null == occursAt ? _self.occursAt : occursAt // ignore: cast_nullable_to_non_nullable
as DateTime,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,astroNote: freezed == astroNote ? _self.astroNote : astroNote // ignore: cast_nullable_to_non_nullable
as String?,entryAt: freezed == entryAt ? _self.entryAt : entryAt // ignore: cast_nullable_to_non_nullable
as DateTime?,exitAt: freezed == exitAt ? _self.exitAt : exitAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ConversationTransit].
extension ConversationTransitPatterns on ConversationTransit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationTransit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationTransit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationTransit value)  $default,){
final _that = this;
switch (_that) {
case _ConversationTransit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationTransit value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationTransit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String eventId,  String title,  AstrologyPlanet planet,  DateTime occursAt,  String? description,  String? astroNote,  DateTime? entryAt,  DateTime? exitAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationTransit() when $default != null:
return $default(_that.eventId,_that.title,_that.planet,_that.occursAt,_that.description,_that.astroNote,_that.entryAt,_that.exitAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String eventId,  String title,  AstrologyPlanet planet,  DateTime occursAt,  String? description,  String? astroNote,  DateTime? entryAt,  DateTime? exitAt)  $default,) {final _that = this;
switch (_that) {
case _ConversationTransit():
return $default(_that.eventId,_that.title,_that.planet,_that.occursAt,_that.description,_that.astroNote,_that.entryAt,_that.exitAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String eventId,  String title,  AstrologyPlanet planet,  DateTime occursAt,  String? description,  String? astroNote,  DateTime? entryAt,  DateTime? exitAt)?  $default,) {final _that = this;
switch (_that) {
case _ConversationTransit() when $default != null:
return $default(_that.eventId,_that.title,_that.planet,_that.occursAt,_that.description,_that.astroNote,_that.entryAt,_that.exitAt);case _:
  return null;

}
}

}

/// @nodoc


class _ConversationTransit implements ConversationTransit {
  const _ConversationTransit({required this.eventId, required this.title, required this.planet, required this.occursAt, this.description, this.astroNote, this.entryAt, this.exitAt});
  

/// The transit feed's event id the user asked from.
@override final  String eventId;
/// The headline the user saw: the feed's title, or the localized
/// "planet in position" fallback.
@override final  String title;
/// The transiting body.
@override final  AstrologyPlanet planet;
/// When the transit happens.
@override final  DateTime occursAt;
/// The reading the user saw, as Markdown, when the feed supplied one.
@override final  String? description;
/// The transit card's technical note (planet names, the numbered house,
/// the period lord), when it had one; context for The Priest.
@override final  String? astroNote;
/// When the transit comes into range, when known.
@override final  DateTime? entryAt;
/// When the transit leaves range, when known.
@override final  DateTime? exitAt;

/// Create a copy of ConversationTransit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationTransitCopyWith<_ConversationTransit> get copyWith => __$ConversationTransitCopyWithImpl<_ConversationTransit>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationTransit&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.title, title) || other.title == title)&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.occursAt, occursAt) || other.occursAt == occursAt)&&(identical(other.description, description) || other.description == description)&&(identical(other.astroNote, astroNote) || other.astroNote == astroNote)&&(identical(other.entryAt, entryAt) || other.entryAt == entryAt)&&(identical(other.exitAt, exitAt) || other.exitAt == exitAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,eventId,title,planet,occursAt,description,astroNote,entryAt,exitAt);
}

@override
String toString() {
    return 'ConversationTransit(eventId: $eventId, title: $title, planet: $planet, occursAt: $occursAt, description: $description, astroNote: $astroNote, entryAt: $entryAt, exitAt: $exitAt)';
}


}

/// @nodoc
abstract mixin class _$ConversationTransitCopyWith<$Res> implements $ConversationTransitCopyWith<$Res> {
  factory _$ConversationTransitCopyWith(_ConversationTransit value, $Res Function(_ConversationTransit) _then) = __$ConversationTransitCopyWithImpl;
@override @useResult
$Res call({
 String eventId, String title, AstrologyPlanet planet, DateTime occursAt, String? description, String? astroNote, DateTime? entryAt, DateTime? exitAt
});




}
/// @nodoc
class __$ConversationTransitCopyWithImpl<$Res>
    implements _$ConversationTransitCopyWith<$Res> {
  __$ConversationTransitCopyWithImpl(this._self, this._then);

  final _ConversationTransit _self;
  final $Res Function(_ConversationTransit) _then;

/// Create a copy of ConversationTransit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eventId = null,Object? title = null,Object? planet = null,Object? occursAt = null,Object? description = freezed,Object? astroNote = freezed,Object? entryAt = freezed,Object? exitAt = freezed,}) {
  return _then(_ConversationTransit(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,occursAt: null == occursAt ? _self.occursAt : occursAt // ignore: cast_nullable_to_non_nullable
as DateTime,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,astroNote: freezed == astroNote ? _self.astroNote : astroNote // ignore: cast_nullable_to_non_nullable
as String?,entryAt: freezed == entryAt ? _self.entryAt : entryAt // ignore: cast_nullable_to_non_nullable
as DateTime?,exitAt: freezed == exitAt ? _self.exitAt : exitAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
