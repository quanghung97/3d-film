// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transit_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransitEvent {

/// Stable identifier for this event, used to address its row.
 String get id;/// The transiting planet. Typed so the row renders a localized name
/// rather than the engine's English wire spelling.
 AstrologyPlanet get planet;/// What the planet did.
 TransitEventType get type;/// The sign the planet occupies after the event.
 ZodiacSign get sign;/// The nakshatra the planet occupies after the event, e.g. `"Rohini"`.
 String get nakshatra;/// When the event occurs, converted from the wire's UTC timestamp to the
/// device-local time used for display.
 DateTime get occursAt;/// The reading's optional period; its start drives display/context dates.
 TransitNarrativeWindow? get narrativeWindow;/// Upcoming-card timing relative to the partner's query anchor; older
/// cards and the panchanga feed default to future.
 UpcomingTransitTiming get timing;/// Previous/new position values from the partner, not timestamps.
 String? get fromPosition; String? get toPosition;/// Vedic nakshatra or Western lunar-mansion ruler, if supplied.
 AstrologyPlanet? get ruler;/// Vedic pada or Western mansion quarter after the event, if supplied.
 int? get division;/// Editorial headline for the event, when the feed supplies one. The
/// partner sends none yet, so Home falls back to naming the planet and
/// its new position.
 String? get title;/// Optional Markdown description supplied by the transit feed.
 String? get description;/// Technical prose for the detail (planet names, the numbered house, the
/// period lord), when an upcoming-transit card supplies one. Given to The
/// Priest as context when the user asks about the transit.
 String? get astroNote;/// Shared heading for the card's ordered editorial topics, when supplied.
 String? get masterTitle;/// Routed transit house, from 1 through 12, when supplied.
 int? get house;/// Editorial angles for the detail; empty for older or unreworked cards.
 List<TransitEventTopic> get topics;/// Structured chart connections for the detail; absent on older cards.
 TransitWhy? get why;/// Suggested questions in partner order; empty when none. The orbit's
/// quick ask uses the first; the detail lets the user choose.
 List<String> get chatQuestions;/// When the transit comes into range, in device-local time; null when
/// the card has no entry milestone.
 DateTime? get entryAt;/// When the transit is exact, in device-local time; null when the card
/// has no exact milestone.
 DateTime? get exactAt;/// When the transit leaves range, in device-local time; null when the
/// card has no exit milestone.
 DateTime? get exitAt;
/// Create a copy of TransitEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitEventCopyWith<TransitEvent> get copyWith => _$TransitEventCopyWithImpl<TransitEvent>(this as TransitEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransitEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitEvent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.planet, _this.planet) || other.planet == _this.planet)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.sign, _this.sign) || other.sign == _this.sign)&&(identical(other.nakshatra, _this.nakshatra) || other.nakshatra == _this.nakshatra)&&(identical(other.occursAt, _this.occursAt) || other.occursAt == _this.occursAt)&&(identical(other.narrativeWindow, _this.narrativeWindow) || other.narrativeWindow == _this.narrativeWindow)&&(identical(other.timing, _this.timing) || other.timing == _this.timing)&&(identical(other.fromPosition, _this.fromPosition) || other.fromPosition == _this.fromPosition)&&(identical(other.toPosition, _this.toPosition) || other.toPosition == _this.toPosition)&&(identical(other.ruler, _this.ruler) || other.ruler == _this.ruler)&&(identical(other.division, _this.division) || other.division == _this.division)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.astroNote, _this.astroNote) || other.astroNote == _this.astroNote)&&(identical(other.masterTitle, _this.masterTitle) || other.masterTitle == _this.masterTitle)&&(identical(other.house, _this.house) || other.house == _this.house)&&const DeepCollectionEquality().equals(other.topics, _this.topics)&&(identical(other.why, _this.why) || other.why == _this.why)&&const DeepCollectionEquality().equals(other.chatQuestions, _this.chatQuestions)&&(identical(other.entryAt, _this.entryAt) || other.entryAt == _this.entryAt)&&(identical(other.exactAt, _this.exactAt) || other.exactAt == _this.exactAt)&&(identical(other.exitAt, _this.exitAt) || other.exitAt == _this.exitAt));
}


@override
int get hashCode {
  final _this = this as TransitEvent;
  return Object.hashAll([runtimeType,_this.id,_this.planet,_this.type,_this.sign,_this.nakshatra,_this.occursAt,_this.narrativeWindow,_this.timing,_this.fromPosition,_this.toPosition,_this.ruler,_this.division,_this.title,_this.description,_this.astroNote,_this.masterTitle,_this.house,const DeepCollectionEquality().hash(_this.topics),_this.why,const DeepCollectionEquality().hash(_this.chatQuestions),_this.entryAt,_this.exactAt,_this.exitAt]);
}

@override
String toString() {
  final _this = this as TransitEvent;
  return 'TransitEvent(id: ${_this.id}, planet: ${_this.planet}, type: ${_this.type}, sign: ${_this.sign}, nakshatra: ${_this.nakshatra}, occursAt: ${_this.occursAt}, narrativeWindow: ${_this.narrativeWindow}, timing: ${_this.timing}, fromPosition: ${_this.fromPosition}, toPosition: ${_this.toPosition}, ruler: ${_this.ruler}, division: ${_this.division}, title: ${_this.title}, description: ${_this.description}, astroNote: ${_this.astroNote}, masterTitle: ${_this.masterTitle}, house: ${_this.house}, topics: ${_this.topics}, why: ${_this.why}, chatQuestions: ${_this.chatQuestions}, entryAt: ${_this.entryAt}, exactAt: ${_this.exactAt}, exitAt: ${_this.exitAt})';
}


}

/// @nodoc
abstract mixin class $TransitEventCopyWith<$Res>  {
  factory $TransitEventCopyWith(TransitEvent value, $Res Function(TransitEvent) _then) = _$TransitEventCopyWithImpl;
@useResult
$Res call({
 String id, AstrologyPlanet planet, TransitEventType type, ZodiacSign sign, String nakshatra, DateTime occursAt, TransitNarrativeWindow? narrativeWindow, UpcomingTransitTiming timing, String? fromPosition, String? toPosition, AstrologyPlanet? ruler, int? division, String? title, String? description, String? astroNote, String? masterTitle, int? house, List<TransitEventTopic> topics, TransitWhy? why, List<String> chatQuestions, DateTime? entryAt, DateTime? exactAt, DateTime? exitAt
});


$TransitWhyCopyWith<$Res>? get why;

}
/// @nodoc
class _$TransitEventCopyWithImpl<$Res>
    implements $TransitEventCopyWith<$Res> {
  _$TransitEventCopyWithImpl(this._self, this._then);

  final TransitEvent _self;
  final $Res Function(TransitEvent) _then;

/// Create a copy of TransitEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? planet = null,Object? type = null,Object? sign = null,Object? nakshatra = null,Object? occursAt = null,Object? narrativeWindow = freezed,Object? timing = null,Object? fromPosition = freezed,Object? toPosition = freezed,Object? ruler = freezed,Object? division = freezed,Object? title = freezed,Object? description = freezed,Object? astroNote = freezed,Object? masterTitle = freezed,Object? house = freezed,Object? topics = null,Object? why = freezed,Object? chatQuestions = null,Object? entryAt = freezed,Object? exactAt = freezed,Object? exitAt = freezed,}) {
  return _then(TransitEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransitEventType,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign,nakshatra: null == nakshatra ? _self.nakshatra : nakshatra // ignore: cast_nullable_to_non_nullable
as String,occursAt: null == occursAt ? _self.occursAt : occursAt // ignore: cast_nullable_to_non_nullable
as DateTime,narrativeWindow: freezed == narrativeWindow ? _self.narrativeWindow : narrativeWindow // ignore: cast_nullable_to_non_nullable
as TransitNarrativeWindow?,timing: null == timing ? _self.timing : timing // ignore: cast_nullable_to_non_nullable
as UpcomingTransitTiming,fromPosition: freezed == fromPosition ? _self.fromPosition : fromPosition // ignore: cast_nullable_to_non_nullable
as String?,toPosition: freezed == toPosition ? _self.toPosition : toPosition // ignore: cast_nullable_to_non_nullable
as String?,ruler: freezed == ruler ? _self.ruler : ruler // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,division: freezed == division ? _self.division : division // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,astroNote: freezed == astroNote ? _self.astroNote : astroNote // ignore: cast_nullable_to_non_nullable
as String?,masterTitle: freezed == masterTitle ? _self.masterTitle : masterTitle // ignore: cast_nullable_to_non_nullable
as String?,house: freezed == house ? _self.house : house // ignore: cast_nullable_to_non_nullable
as int?,topics: null == topics ? _self.topics : topics // ignore: cast_nullable_to_non_nullable
as List<TransitEventTopic>,why: freezed == why ? _self.why : why // ignore: cast_nullable_to_non_nullable
as TransitWhy?,chatQuestions: null == chatQuestions ? _self.chatQuestions : chatQuestions // ignore: cast_nullable_to_non_nullable
as List<String>,entryAt: freezed == entryAt ? _self.entryAt : entryAt // ignore: cast_nullable_to_non_nullable
as DateTime?,exactAt: freezed == exactAt ? _self.exactAt : exactAt // ignore: cast_nullable_to_non_nullable
as DateTime?,exitAt: freezed == exitAt ? _self.exitAt : exitAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of TransitEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransitWhyCopyWith<$Res>? get why {
    if (_self.why == null) {
    return null;
  }

  return $TransitWhyCopyWith<$Res>(_self.why!, (value) {
    return _then(_self.copyWith(why: value));
  });
}
}


/// Adds pattern-matching-related methods to [TransitEvent].
extension TransitEventPatterns on TransitEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransitEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransitEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransitEvent value)  $default,){
final _that = this;
switch (_that) {
case _TransitEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransitEvent value)?  $default,){
final _that = this;
switch (_that) {
case _TransitEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  AstrologyPlanet planet,  TransitEventType type,  ZodiacSign sign,  String nakshatra,  DateTime occursAt,  TransitNarrativeWindow? narrativeWindow,  UpcomingTransitTiming timing,  String? fromPosition,  String? toPosition,  AstrologyPlanet? ruler,  int? division,  String? title,  String? description,  String? astroNote,  String? masterTitle,  int? house,  List<TransitEventTopic> topics,  TransitWhy? why,  List<String> chatQuestions,  DateTime? entryAt,  DateTime? exactAt,  DateTime? exitAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransitEvent() when $default != null:
return $default(_that.id,_that.planet,_that.type,_that.sign,_that.nakshatra,_that.occursAt,_that.narrativeWindow,_that.timing,_that.fromPosition,_that.toPosition,_that.ruler,_that.division,_that.title,_that.description,_that.astroNote,_that.masterTitle,_that.house,_that.topics,_that.why,_that.chatQuestions,_that.entryAt,_that.exactAt,_that.exitAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  AstrologyPlanet planet,  TransitEventType type,  ZodiacSign sign,  String nakshatra,  DateTime occursAt,  TransitNarrativeWindow? narrativeWindow,  UpcomingTransitTiming timing,  String? fromPosition,  String? toPosition,  AstrologyPlanet? ruler,  int? division,  String? title,  String? description,  String? astroNote,  String? masterTitle,  int? house,  List<TransitEventTopic> topics,  TransitWhy? why,  List<String> chatQuestions,  DateTime? entryAt,  DateTime? exactAt,  DateTime? exitAt)  $default,) {final _that = this;
switch (_that) {
case _TransitEvent():
return $default(_that.id,_that.planet,_that.type,_that.sign,_that.nakshatra,_that.occursAt,_that.narrativeWindow,_that.timing,_that.fromPosition,_that.toPosition,_that.ruler,_that.division,_that.title,_that.description,_that.astroNote,_that.masterTitle,_that.house,_that.topics,_that.why,_that.chatQuestions,_that.entryAt,_that.exactAt,_that.exitAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  AstrologyPlanet planet,  TransitEventType type,  ZodiacSign sign,  String nakshatra,  DateTime occursAt,  TransitNarrativeWindow? narrativeWindow,  UpcomingTransitTiming timing,  String? fromPosition,  String? toPosition,  AstrologyPlanet? ruler,  int? division,  String? title,  String? description,  String? astroNote,  String? masterTitle,  int? house,  List<TransitEventTopic> topics,  TransitWhy? why,  List<String> chatQuestions,  DateTime? entryAt,  DateTime? exactAt,  DateTime? exitAt)?  $default,) {final _that = this;
switch (_that) {
case _TransitEvent() when $default != null:
return $default(_that.id,_that.planet,_that.type,_that.sign,_that.nakshatra,_that.occursAt,_that.narrativeWindow,_that.timing,_that.fromPosition,_that.toPosition,_that.ruler,_that.division,_that.title,_that.description,_that.astroNote,_that.masterTitle,_that.house,_that.topics,_that.why,_that.chatQuestions,_that.entryAt,_that.exactAt,_that.exitAt);case _:
  return null;

}
}

}

/// @nodoc


class _TransitEvent implements TransitEvent {
  const _TransitEvent({required this.id, required this.planet, required this.type, required this.sign, required this.nakshatra, required this.occursAt, this.narrativeWindow, this.timing = UpcomingTransitTiming.future, this.fromPosition, this.toPosition, this.ruler, this.division, this.title, this.description, this.astroNote, this.masterTitle, this.house,  List<TransitEventTopic> topics = const <TransitEventTopic>[], this.why,  List<String> chatQuestions = const <String>[], this.entryAt, this.exactAt, this.exitAt}): _topics = topics,_chatQuestions = chatQuestions;
  

/// Stable identifier for this event, used to address its row.
@override final  String id;
/// The transiting planet. Typed so the row renders a localized name
/// rather than the engine's English wire spelling.
@override final  AstrologyPlanet planet;
/// What the planet did.
@override final  TransitEventType type;
/// The sign the planet occupies after the event.
@override final  ZodiacSign sign;
/// The nakshatra the planet occupies after the event, e.g. `"Rohini"`.
@override final  String nakshatra;
/// When the event occurs, converted from the wire's UTC timestamp to the
/// device-local time used for display.
@override final  DateTime occursAt;
/// The reading's optional period; its start drives display/context dates.
@override final  TransitNarrativeWindow? narrativeWindow;
/// Upcoming-card timing relative to the partner's query anchor; older
/// cards and the panchanga feed default to future.
@override@JsonKey() final  UpcomingTransitTiming timing;
/// Previous/new position values from the partner, not timestamps.
@override final  String? fromPosition;
@override final  String? toPosition;
/// Vedic nakshatra or Western lunar-mansion ruler, if supplied.
@override final  AstrologyPlanet? ruler;
/// Vedic pada or Western mansion quarter after the event, if supplied.
@override final  int? division;
/// Editorial headline for the event, when the feed supplies one. The
/// partner sends none yet, so Home falls back to naming the planet and
/// its new position.
@override final  String? title;
/// Optional Markdown description supplied by the transit feed.
@override final  String? description;
/// Technical prose for the detail (planet names, the numbered house, the
/// period lord), when an upcoming-transit card supplies one. Given to The
/// Priest as context when the user asks about the transit.
@override final  String? astroNote;
/// Shared heading for the card's ordered editorial topics, when supplied.
@override final  String? masterTitle;
/// Routed transit house, from 1 through 12, when supplied.
@override final  int? house;
/// Editorial angles for the detail; empty for older or unreworked cards.
 final  List<TransitEventTopic> _topics;
/// Editorial angles for the detail; empty for older or unreworked cards.
@override@JsonKey() List<TransitEventTopic> get topics {
  if (_topics is EqualUnmodifiableListView) return _topics;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topics);
}

/// Structured chart connections for the detail; absent on older cards.
@override final  TransitWhy? why;
/// Suggested questions in partner order; empty when none. The orbit's
/// quick ask uses the first; the detail lets the user choose.
 final  List<String> _chatQuestions;
/// Suggested questions in partner order; empty when none. The orbit's
/// quick ask uses the first; the detail lets the user choose.
@override@JsonKey() List<String> get chatQuestions {
  if (_chatQuestions is EqualUnmodifiableListView) return _chatQuestions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_chatQuestions);
}

/// When the transit comes into range, in device-local time; null when
/// the card has no entry milestone.
@override final  DateTime? entryAt;
/// When the transit is exact, in device-local time; null when the card
/// has no exact milestone.
@override final  DateTime? exactAt;
/// When the transit leaves range, in device-local time; null when the
/// card has no exit milestone.
@override final  DateTime? exitAt;

/// Create a copy of TransitEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransitEventCopyWith<_TransitEvent> get copyWith => __$TransitEventCopyWithImpl<_TransitEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.type, type) || other.type == type)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.nakshatra, nakshatra) || other.nakshatra == nakshatra)&&(identical(other.occursAt, occursAt) || other.occursAt == occursAt)&&(identical(other.narrativeWindow, narrativeWindow) || other.narrativeWindow == narrativeWindow)&&(identical(other.timing, timing) || other.timing == timing)&&(identical(other.fromPosition, fromPosition) || other.fromPosition == fromPosition)&&(identical(other.toPosition, toPosition) || other.toPosition == toPosition)&&(identical(other.ruler, ruler) || other.ruler == ruler)&&(identical(other.division, division) || other.division == division)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.astroNote, astroNote) || other.astroNote == astroNote)&&(identical(other.masterTitle, masterTitle) || other.masterTitle == masterTitle)&&(identical(other.house, house) || other.house == house)&&const DeepCollectionEquality().equals(other.topics, _topics)&&(identical(other.why, why) || other.why == why)&&const DeepCollectionEquality().equals(other.chatQuestions, _chatQuestions)&&(identical(other.entryAt, entryAt) || other.entryAt == entryAt)&&(identical(other.exactAt, exactAt) || other.exactAt == exactAt)&&(identical(other.exitAt, exitAt) || other.exitAt == exitAt));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,planet,type,sign,nakshatra,occursAt,narrativeWindow,timing,fromPosition,toPosition,ruler,division,title,description,astroNote,masterTitle,house,const DeepCollectionEquality().hash(_topics),why,const DeepCollectionEquality().hash(_chatQuestions),entryAt,exactAt,exitAt]);
}

@override
String toString() {
    return 'TransitEvent(id: $id, planet: $planet, type: $type, sign: $sign, nakshatra: $nakshatra, occursAt: $occursAt, narrativeWindow: $narrativeWindow, timing: $timing, fromPosition: $fromPosition, toPosition: $toPosition, ruler: $ruler, division: $division, title: $title, description: $description, astroNote: $astroNote, masterTitle: $masterTitle, house: $house, topics: $topics, why: $why, chatQuestions: $chatQuestions, entryAt: $entryAt, exactAt: $exactAt, exitAt: $exitAt)';
}


}

/// @nodoc
abstract mixin class _$TransitEventCopyWith<$Res> implements $TransitEventCopyWith<$Res> {
  factory _$TransitEventCopyWith(_TransitEvent value, $Res Function(_TransitEvent) _then) = __$TransitEventCopyWithImpl;
@override @useResult
$Res call({
 String id, AstrologyPlanet planet, TransitEventType type, ZodiacSign sign, String nakshatra, DateTime occursAt, TransitNarrativeWindow? narrativeWindow, UpcomingTransitTiming timing, String? fromPosition, String? toPosition, AstrologyPlanet? ruler, int? division, String? title, String? description, String? astroNote, String? masterTitle, int? house, List<TransitEventTopic> topics, TransitWhy? why, List<String> chatQuestions, DateTime? entryAt, DateTime? exactAt, DateTime? exitAt
});


@override $TransitWhyCopyWith<$Res>? get why;

}
/// @nodoc
class __$TransitEventCopyWithImpl<$Res>
    implements _$TransitEventCopyWith<$Res> {
  __$TransitEventCopyWithImpl(this._self, this._then);

  final _TransitEvent _self;
  final $Res Function(_TransitEvent) _then;

/// Create a copy of TransitEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? planet = null,Object? type = null,Object? sign = null,Object? nakshatra = null,Object? occursAt = null,Object? narrativeWindow = freezed,Object? timing = null,Object? fromPosition = freezed,Object? toPosition = freezed,Object? ruler = freezed,Object? division = freezed,Object? title = freezed,Object? description = freezed,Object? astroNote = freezed,Object? masterTitle = freezed,Object? house = freezed,Object? topics = null,Object? why = freezed,Object? chatQuestions = null,Object? entryAt = freezed,Object? exactAt = freezed,Object? exitAt = freezed,}) {
  return _then(_TransitEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransitEventType,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign,nakshatra: null == nakshatra ? _self.nakshatra : nakshatra // ignore: cast_nullable_to_non_nullable
as String,occursAt: null == occursAt ? _self.occursAt : occursAt // ignore: cast_nullable_to_non_nullable
as DateTime,narrativeWindow: freezed == narrativeWindow ? _self.narrativeWindow : narrativeWindow // ignore: cast_nullable_to_non_nullable
as TransitNarrativeWindow?,timing: null == timing ? _self.timing : timing // ignore: cast_nullable_to_non_nullable
as UpcomingTransitTiming,fromPosition: freezed == fromPosition ? _self.fromPosition : fromPosition // ignore: cast_nullable_to_non_nullable
as String?,toPosition: freezed == toPosition ? _self.toPosition : toPosition // ignore: cast_nullable_to_non_nullable
as String?,ruler: freezed == ruler ? _self.ruler : ruler // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,division: freezed == division ? _self.division : division // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,astroNote: freezed == astroNote ? _self.astroNote : astroNote // ignore: cast_nullable_to_non_nullable
as String?,masterTitle: freezed == masterTitle ? _self.masterTitle : masterTitle // ignore: cast_nullable_to_non_nullable
as String?,house: freezed == house ? _self.house : house // ignore: cast_nullable_to_non_nullable
as int?,topics: null == topics ? _self._topics : topics // ignore: cast_nullable_to_non_nullable
as List<TransitEventTopic>,why: freezed == why ? _self.why : why // ignore: cast_nullable_to_non_nullable
as TransitWhy?,chatQuestions: null == chatQuestions ? _self._chatQuestions : chatQuestions // ignore: cast_nullable_to_non_nullable
as List<String>,entryAt: freezed == entryAt ? _self.entryAt : entryAt // ignore: cast_nullable_to_non_nullable
as DateTime?,exactAt: freezed == exactAt ? _self.exactAt : exactAt // ignore: cast_nullable_to_non_nullable
as DateTime?,exitAt: freezed == exitAt ? _self.exitAt : exitAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of TransitEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransitWhyCopyWith<$Res>? get why {
    if (_self.why == null) {
    return null;
  }

  return $TransitWhyCopyWith<$Res>(_self.why!, (value) {
    return _then(_self.copyWith(why: value));
  });
}
}

// dart format on
