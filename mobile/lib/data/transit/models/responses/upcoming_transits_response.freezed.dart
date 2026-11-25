// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'upcoming_transits_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpcomingTransitsResponse {

/// The user's transit cards under `cards`: a 90-day horizon plus the
/// partner's lookback window, at most 20, in returned `sortAtUtc` order.
/// Empty when the user has no partner chart yet or the window is quiet.
 List<UpcomingTransitCardResponse> get cards;
/// Create a copy of UpcomingTransitsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpcomingTransitsResponseCopyWith<UpcomingTransitsResponse> get copyWith => _$UpcomingTransitsResponseCopyWithImpl<UpcomingTransitsResponse>(this as UpcomingTransitsResponse, _$identity);

  /// Serializes this UpcomingTransitsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpcomingTransitsResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpcomingTransitsResponse&&const DeepCollectionEquality().equals(other.cards, _this.cards));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpcomingTransitsResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.cards));
}

@override
String toString() {
  final _this = this as UpcomingTransitsResponse;
  return 'UpcomingTransitsResponse(cards: ${_this.cards})';
}


}

/// @nodoc
abstract mixin class $UpcomingTransitsResponseCopyWith<$Res>  {
  factory $UpcomingTransitsResponseCopyWith(UpcomingTransitsResponse value, $Res Function(UpcomingTransitsResponse) _then) = _$UpcomingTransitsResponseCopyWithImpl;
@useResult
$Res call({
 List<UpcomingTransitCardResponse> cards
});




}
/// @nodoc
class _$UpcomingTransitsResponseCopyWithImpl<$Res>
    implements $UpcomingTransitsResponseCopyWith<$Res> {
  _$UpcomingTransitsResponseCopyWithImpl(this._self, this._then);

  final UpcomingTransitsResponse _self;
  final $Res Function(UpcomingTransitsResponse) _then;

/// Create a copy of UpcomingTransitsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cards = null,}) {
  return _then(UpcomingTransitsResponse(
cards: null == cards ? _self.cards : cards // ignore: cast_nullable_to_non_nullable
as List<UpcomingTransitCardResponse>,
  ));
}

}


/// Adds pattern-matching-related methods to [UpcomingTransitsResponse].
extension UpcomingTransitsResponsePatterns on UpcomingTransitsResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpcomingTransitsResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpcomingTransitsResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpcomingTransitsResponse value)  $default,){
final _that = this;
switch (_that) {
case _UpcomingTransitsResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpcomingTransitsResponse value)?  $default,){
final _that = this;
switch (_that) {
case _UpcomingTransitsResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<UpcomingTransitCardResponse> cards)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpcomingTransitsResponse() when $default != null:
return $default(_that.cards);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<UpcomingTransitCardResponse> cards)  $default,) {final _that = this;
switch (_that) {
case _UpcomingTransitsResponse():
return $default(_that.cards);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<UpcomingTransitCardResponse> cards)?  $default,) {final _that = this;
switch (_that) {
case _UpcomingTransitsResponse() when $default != null:
return $default(_that.cards);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpcomingTransitsResponse implements UpcomingTransitsResponse {
  const _UpcomingTransitsResponse({ List<UpcomingTransitCardResponse> cards = const <UpcomingTransitCardResponse>[]}): _cards = cards;
  factory _UpcomingTransitsResponse.fromJson(Map<String, dynamic> json) => _$UpcomingTransitsResponseFromJson(json);

/// The user's transit cards under `cards`: a 90-day horizon plus the
/// partner's lookback window, at most 20, in returned `sortAtUtc` order.
/// Empty when the user has no partner chart yet or the window is quiet.
 final  List<UpcomingTransitCardResponse> _cards;
/// The user's transit cards under `cards`: a 90-day horizon plus the
/// partner's lookback window, at most 20, in returned `sortAtUtc` order.
/// Empty when the user has no partner chart yet or the window is quiet.
@override@JsonKey() List<UpcomingTransitCardResponse> get cards {
  if (_cards is EqualUnmodifiableListView) return _cards;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cards);
}


/// Create a copy of UpcomingTransitsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpcomingTransitsResponseCopyWith<_UpcomingTransitsResponse> get copyWith => __$UpcomingTransitsResponseCopyWithImpl<_UpcomingTransitsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpcomingTransitsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpcomingTransitsResponse&&const DeepCollectionEquality().equals(other.cards, _cards));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_cards));
}

@override
String toString() {
    return 'UpcomingTransitsResponse(cards: $cards)';
}


}

/// @nodoc
abstract mixin class _$UpcomingTransitsResponseCopyWith<$Res> implements $UpcomingTransitsResponseCopyWith<$Res> {
  factory _$UpcomingTransitsResponseCopyWith(_UpcomingTransitsResponse value, $Res Function(_UpcomingTransitsResponse) _then) = __$UpcomingTransitsResponseCopyWithImpl;
@override @useResult
$Res call({
 List<UpcomingTransitCardResponse> cards
});




}
/// @nodoc
class __$UpcomingTransitsResponseCopyWithImpl<$Res>
    implements _$UpcomingTransitsResponseCopyWith<$Res> {
  __$UpcomingTransitsResponseCopyWithImpl(this._self, this._then);

  final _UpcomingTransitsResponse _self;
  final $Res Function(_UpcomingTransitsResponse) _then;

/// Create a copy of UpcomingTransitsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cards = null,}) {
  return _then(_UpcomingTransitsResponse(
cards: null == cards ? _self._cards : cards // ignore: cast_nullable_to_non_nullable
as List<UpcomingTransitCardResponse>,
  ));
}


}


/// @nodoc
mixin _$UpcomingTransitCardResponse {

/// Opaque card identifier under `id`; also the conversation snapshot's
/// `eventId`.
 String get id;/// The partner's event type under `eventType`, passed through by the
/// backend unnarrowed. A value this build does not know, such as an
/// aspect card's, maps to [TransitEventType.unknown].
@JsonKey(unknownEnumValue: TransitEventType.unknown) TransitEventType get eventType;/// The card's headline under `title`.
 String get title;/// The card's template-rendered reading under `narrative`.
 String get narrative;/// Technical prose for the detail under `astroNote`: display-mode planet
/// names, the numbered house and the period lord.
 String get astroNote;/// When the card sorts under `sortAtUtc`, as an ISO-8601 UTC timestamp;
/// the date the orbit shows.
 String get sortAtUtc;/// The transit's window under `milestones`.
 UpcomingTransitMilestonesResponse get milestones;/// Shared heading for the card's topics under `masterTitle`; absent on
/// older backend responses.
 String? get masterTitle;/// Routed transit house under `house`, from 1 through 12 when available.
 int? get house;/// Ordered editorial angles under `topics`; empty or absent for older
/// responses. Each angle supplies its own title, story and chat question.
 List<UpcomingTransitTopicResponse> get topics;/// Classification under `timing`: just_happened, ongoing or future,
/// relative to the partner's query anchor. Missing/null defaults to
/// future for older responses; unrecognised values stay unknown.
@JsonKey(unknownEnumValue: UpcomingTransitTiming.unknown) UpcomingTransitTiming get timing;/// Suggested questions under `chatQuestions`, in partner order; empty
/// when absent or when the partner has no suggestions.
 List<String> get chatQuestions;/// The card's first transiting planet under `planet` (`why.transit[0]`),
/// also for a two-planet aspect card. Absent in a direct partner response;
/// mapping then reads `why.transit[0].planet`. Unknown bodies stay safe.
@UpcomingTransitPlanetConverter() AstrologyPlanet get planet;/// The first planet's sign under `sign`; [ZodiacSign.unknown] when
/// unrecognised or absent; mapping then uses `why.transit[0].sign`.
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign get sign;/// All chart connections under `why`; absent in older backend responses.
 UpcomingTransitWhyResponse? get why;/// Optional reading period under `narrativeWindow`, distinct from sort order.
 TransitNarrativeWindowResponse? get narrativeWindow;
/// Create a copy of UpcomingTransitCardResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpcomingTransitCardResponseCopyWith<UpcomingTransitCardResponse> get copyWith => _$UpcomingTransitCardResponseCopyWithImpl<UpcomingTransitCardResponse>(this as UpcomingTransitCardResponse, _$identity);

  /// Serializes this UpcomingTransitCardResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpcomingTransitCardResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpcomingTransitCardResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.eventType, _this.eventType) || other.eventType == _this.eventType)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.narrative, _this.narrative) || other.narrative == _this.narrative)&&(identical(other.astroNote, _this.astroNote) || other.astroNote == _this.astroNote)&&(identical(other.sortAtUtc, _this.sortAtUtc) || other.sortAtUtc == _this.sortAtUtc)&&(identical(other.milestones, _this.milestones) || other.milestones == _this.milestones)&&(identical(other.masterTitle, _this.masterTitle) || other.masterTitle == _this.masterTitle)&&(identical(other.house, _this.house) || other.house == _this.house)&&const DeepCollectionEquality().equals(other.topics, _this.topics)&&(identical(other.timing, _this.timing) || other.timing == _this.timing)&&const DeepCollectionEquality().equals(other.chatQuestions, _this.chatQuestions)&&(identical(other.planet, _this.planet) || other.planet == _this.planet)&&(identical(other.sign, _this.sign) || other.sign == _this.sign)&&(identical(other.why, _this.why) || other.why == _this.why)&&(identical(other.narrativeWindow, _this.narrativeWindow) || other.narrativeWindow == _this.narrativeWindow));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpcomingTransitCardResponse;
  return Object.hash(runtimeType,_this.id,_this.eventType,_this.title,_this.narrative,_this.astroNote,_this.sortAtUtc,_this.milestones,_this.masterTitle,_this.house,const DeepCollectionEquality().hash(_this.topics),_this.timing,const DeepCollectionEquality().hash(_this.chatQuestions),_this.planet,_this.sign,_this.why,_this.narrativeWindow);
}

@override
String toString() {
  final _this = this as UpcomingTransitCardResponse;
  return 'UpcomingTransitCardResponse(id: ${_this.id}, eventType: ${_this.eventType}, title: ${_this.title}, narrative: ${_this.narrative}, astroNote: ${_this.astroNote}, sortAtUtc: ${_this.sortAtUtc}, milestones: ${_this.milestones}, masterTitle: ${_this.masterTitle}, house: ${_this.house}, topics: ${_this.topics}, timing: ${_this.timing}, chatQuestions: ${_this.chatQuestions}, planet: ${_this.planet}, sign: ${_this.sign}, why: ${_this.why}, narrativeWindow: ${_this.narrativeWindow})';
}


}

/// @nodoc
abstract mixin class $UpcomingTransitCardResponseCopyWith<$Res>  {
  factory $UpcomingTransitCardResponseCopyWith(UpcomingTransitCardResponse value, $Res Function(UpcomingTransitCardResponse) _then) = _$UpcomingTransitCardResponseCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(unknownEnumValue: TransitEventType.unknown) TransitEventType eventType, String title, String narrative, String astroNote, String sortAtUtc, UpcomingTransitMilestonesResponse milestones, String? masterTitle, int? house, List<UpcomingTransitTopicResponse> topics,@JsonKey(unknownEnumValue: UpcomingTransitTiming.unknown) UpcomingTransitTiming timing, List<String> chatQuestions,@UpcomingTransitPlanetConverter() AstrologyPlanet planet,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign sign, UpcomingTransitWhyResponse? why, TransitNarrativeWindowResponse? narrativeWindow
});


$UpcomingTransitMilestonesResponseCopyWith<$Res> get milestones;$UpcomingTransitWhyResponseCopyWith<$Res>? get why;$TransitNarrativeWindowResponseCopyWith<$Res>? get narrativeWindow;

}
/// @nodoc
class _$UpcomingTransitCardResponseCopyWithImpl<$Res>
    implements $UpcomingTransitCardResponseCopyWith<$Res> {
  _$UpcomingTransitCardResponseCopyWithImpl(this._self, this._then);

  final UpcomingTransitCardResponse _self;
  final $Res Function(UpcomingTransitCardResponse) _then;

/// Create a copy of UpcomingTransitCardResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? eventType = null,Object? title = null,Object? narrative = null,Object? astroNote = null,Object? sortAtUtc = null,Object? milestones = null,Object? masterTitle = freezed,Object? house = freezed,Object? topics = null,Object? timing = null,Object? chatQuestions = null,Object? planet = null,Object? sign = null,Object? why = freezed,Object? narrativeWindow = freezed,}) {
  return _then(UpcomingTransitCardResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,eventType: null == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as TransitEventType,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,narrative: null == narrative ? _self.narrative : narrative // ignore: cast_nullable_to_non_nullable
as String,astroNote: null == astroNote ? _self.astroNote : astroNote // ignore: cast_nullable_to_non_nullable
as String,sortAtUtc: null == sortAtUtc ? _self.sortAtUtc : sortAtUtc // ignore: cast_nullable_to_non_nullable
as String,milestones: null == milestones ? _self.milestones : milestones // ignore: cast_nullable_to_non_nullable
as UpcomingTransitMilestonesResponse,masterTitle: freezed == masterTitle ? _self.masterTitle : masterTitle // ignore: cast_nullable_to_non_nullable
as String?,house: freezed == house ? _self.house : house // ignore: cast_nullable_to_non_nullable
as int?,topics: null == topics ? _self.topics : topics // ignore: cast_nullable_to_non_nullable
as List<UpcomingTransitTopicResponse>,timing: null == timing ? _self.timing : timing // ignore: cast_nullable_to_non_nullable
as UpcomingTransitTiming,chatQuestions: null == chatQuestions ? _self.chatQuestions : chatQuestions // ignore: cast_nullable_to_non_nullable
as List<String>,planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign,why: freezed == why ? _self.why : why // ignore: cast_nullable_to_non_nullable
as UpcomingTransitWhyResponse?,narrativeWindow: freezed == narrativeWindow ? _self.narrativeWindow : narrativeWindow // ignore: cast_nullable_to_non_nullable
as TransitNarrativeWindowResponse?,
  ));
}
/// Create a copy of UpcomingTransitCardResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UpcomingTransitMilestonesResponseCopyWith<$Res> get milestones {
  
  return $UpcomingTransitMilestonesResponseCopyWith<$Res>(_self.milestones, (value) {
    return _then(_self.copyWith(milestones: value));
  });
}/// Create a copy of UpcomingTransitCardResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UpcomingTransitWhyResponseCopyWith<$Res>? get why {
    if (_self.why == null) {
    return null;
  }

  return $UpcomingTransitWhyResponseCopyWith<$Res>(_self.why!, (value) {
    return _then(_self.copyWith(why: value));
  });
}/// Create a copy of UpcomingTransitCardResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransitNarrativeWindowResponseCopyWith<$Res>? get narrativeWindow {
    if (_self.narrativeWindow == null) {
    return null;
  }

  return $TransitNarrativeWindowResponseCopyWith<$Res>(_self.narrativeWindow!, (value) {
    return _then(_self.copyWith(narrativeWindow: value));
  });
}
}


/// Adds pattern-matching-related methods to [UpcomingTransitCardResponse].
extension UpcomingTransitCardResponsePatterns on UpcomingTransitCardResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpcomingTransitCardResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpcomingTransitCardResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpcomingTransitCardResponse value)  $default,){
final _that = this;
switch (_that) {
case _UpcomingTransitCardResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpcomingTransitCardResponse value)?  $default,){
final _that = this;
switch (_that) {
case _UpcomingTransitCardResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(unknownEnumValue: TransitEventType.unknown)  TransitEventType eventType,  String title,  String narrative,  String astroNote,  String sortAtUtc,  UpcomingTransitMilestonesResponse milestones,  String? masterTitle,  int? house,  List<UpcomingTransitTopicResponse> topics, @JsonKey(unknownEnumValue: UpcomingTransitTiming.unknown)  UpcomingTransitTiming timing,  List<String> chatQuestions, @UpcomingTransitPlanetConverter()  AstrologyPlanet planet, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign sign,  UpcomingTransitWhyResponse? why,  TransitNarrativeWindowResponse? narrativeWindow)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpcomingTransitCardResponse() when $default != null:
return $default(_that.id,_that.eventType,_that.title,_that.narrative,_that.astroNote,_that.sortAtUtc,_that.milestones,_that.masterTitle,_that.house,_that.topics,_that.timing,_that.chatQuestions,_that.planet,_that.sign,_that.why,_that.narrativeWindow);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(unknownEnumValue: TransitEventType.unknown)  TransitEventType eventType,  String title,  String narrative,  String astroNote,  String sortAtUtc,  UpcomingTransitMilestonesResponse milestones,  String? masterTitle,  int? house,  List<UpcomingTransitTopicResponse> topics, @JsonKey(unknownEnumValue: UpcomingTransitTiming.unknown)  UpcomingTransitTiming timing,  List<String> chatQuestions, @UpcomingTransitPlanetConverter()  AstrologyPlanet planet, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign sign,  UpcomingTransitWhyResponse? why,  TransitNarrativeWindowResponse? narrativeWindow)  $default,) {final _that = this;
switch (_that) {
case _UpcomingTransitCardResponse():
return $default(_that.id,_that.eventType,_that.title,_that.narrative,_that.astroNote,_that.sortAtUtc,_that.milestones,_that.masterTitle,_that.house,_that.topics,_that.timing,_that.chatQuestions,_that.planet,_that.sign,_that.why,_that.narrativeWindow);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(unknownEnumValue: TransitEventType.unknown)  TransitEventType eventType,  String title,  String narrative,  String astroNote,  String sortAtUtc,  UpcomingTransitMilestonesResponse milestones,  String? masterTitle,  int? house,  List<UpcomingTransitTopicResponse> topics, @JsonKey(unknownEnumValue: UpcomingTransitTiming.unknown)  UpcomingTransitTiming timing,  List<String> chatQuestions, @UpcomingTransitPlanetConverter()  AstrologyPlanet planet, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign sign,  UpcomingTransitWhyResponse? why,  TransitNarrativeWindowResponse? narrativeWindow)?  $default,) {final _that = this;
switch (_that) {
case _UpcomingTransitCardResponse() when $default != null:
return $default(_that.id,_that.eventType,_that.title,_that.narrative,_that.astroNote,_that.sortAtUtc,_that.milestones,_that.masterTitle,_that.house,_that.topics,_that.timing,_that.chatQuestions,_that.planet,_that.sign,_that.why,_that.narrativeWindow);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpcomingTransitCardResponse implements UpcomingTransitCardResponse {
  const _UpcomingTransitCardResponse({required this.id, @JsonKey(unknownEnumValue: TransitEventType.unknown) required this.eventType, required this.title, required this.narrative, required this.astroNote, required this.sortAtUtc, required this.milestones, this.masterTitle, this.house,  List<UpcomingTransitTopicResponse> topics = const <UpcomingTransitTopicResponse>[], @JsonKey(unknownEnumValue: UpcomingTransitTiming.unknown) this.timing = UpcomingTransitTiming.future,  List<String> chatQuestions = const <String>[], @UpcomingTransitPlanetConverter() this.planet = AstrologyPlanet.unknown, @JsonKey(unknownEnumValue: ZodiacSign.unknown) this.sign = ZodiacSign.unknown, this.why, this.narrativeWindow}): _topics = topics,_chatQuestions = chatQuestions;
  factory _UpcomingTransitCardResponse.fromJson(Map<String, dynamic> json) => _$UpcomingTransitCardResponseFromJson(json);

/// Opaque card identifier under `id`; also the conversation snapshot's
/// `eventId`.
@override final  String id;
/// The partner's event type under `eventType`, passed through by the
/// backend unnarrowed. A value this build does not know, such as an
/// aspect card's, maps to [TransitEventType.unknown].
@override@JsonKey(unknownEnumValue: TransitEventType.unknown) final  TransitEventType eventType;
/// The card's headline under `title`.
@override final  String title;
/// The card's template-rendered reading under `narrative`.
@override final  String narrative;
/// Technical prose for the detail under `astroNote`: display-mode planet
/// names, the numbered house and the period lord.
@override final  String astroNote;
/// When the card sorts under `sortAtUtc`, as an ISO-8601 UTC timestamp;
/// the date the orbit shows.
@override final  String sortAtUtc;
/// The transit's window under `milestones`.
@override final  UpcomingTransitMilestonesResponse milestones;
/// Shared heading for the card's topics under `masterTitle`; absent on
/// older backend responses.
@override final  String? masterTitle;
/// Routed transit house under `house`, from 1 through 12 when available.
@override final  int? house;
/// Ordered editorial angles under `topics`; empty or absent for older
/// responses. Each angle supplies its own title, story and chat question.
 final  List<UpcomingTransitTopicResponse> _topics;
/// Ordered editorial angles under `topics`; empty or absent for older
/// responses. Each angle supplies its own title, story and chat question.
@override@JsonKey() List<UpcomingTransitTopicResponse> get topics {
  if (_topics is EqualUnmodifiableListView) return _topics;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topics);
}

/// Classification under `timing`: just_happened, ongoing or future,
/// relative to the partner's query anchor. Missing/null defaults to
/// future for older responses; unrecognised values stay unknown.
@override@JsonKey(unknownEnumValue: UpcomingTransitTiming.unknown) final  UpcomingTransitTiming timing;
/// Suggested questions under `chatQuestions`, in partner order; empty
/// when absent or when the partner has no suggestions.
 final  List<String> _chatQuestions;
/// Suggested questions under `chatQuestions`, in partner order; empty
/// when absent or when the partner has no suggestions.
@override@JsonKey() List<String> get chatQuestions {
  if (_chatQuestions is EqualUnmodifiableListView) return _chatQuestions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_chatQuestions);
}

/// The card's first transiting planet under `planet` (`why.transit[0]`),
/// also for a two-planet aspect card. Absent in a direct partner response;
/// mapping then reads `why.transit[0].planet`. Unknown bodies stay safe.
@override@JsonKey()@UpcomingTransitPlanetConverter() final  AstrologyPlanet planet;
/// The first planet's sign under `sign`; [ZodiacSign.unknown] when
/// unrecognised or absent; mapping then uses `why.transit[0].sign`.
@override@JsonKey(unknownEnumValue: ZodiacSign.unknown) final  ZodiacSign sign;
/// All chart connections under `why`; absent in older backend responses.
@override final  UpcomingTransitWhyResponse? why;
/// Optional reading period under `narrativeWindow`, distinct from sort order.
@override final  TransitNarrativeWindowResponse? narrativeWindow;

/// Create a copy of UpcomingTransitCardResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpcomingTransitCardResponseCopyWith<_UpcomingTransitCardResponse> get copyWith => __$UpcomingTransitCardResponseCopyWithImpl<_UpcomingTransitCardResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpcomingTransitCardResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpcomingTransitCardResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.eventType, eventType) || other.eventType == eventType)&&(identical(other.title, title) || other.title == title)&&(identical(other.narrative, narrative) || other.narrative == narrative)&&(identical(other.astroNote, astroNote) || other.astroNote == astroNote)&&(identical(other.sortAtUtc, sortAtUtc) || other.sortAtUtc == sortAtUtc)&&(identical(other.milestones, milestones) || other.milestones == milestones)&&(identical(other.masterTitle, masterTitle) || other.masterTitle == masterTitle)&&(identical(other.house, house) || other.house == house)&&const DeepCollectionEquality().equals(other.topics, _topics)&&(identical(other.timing, timing) || other.timing == timing)&&const DeepCollectionEquality().equals(other.chatQuestions, _chatQuestions)&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.why, why) || other.why == why)&&(identical(other.narrativeWindow, narrativeWindow) || other.narrativeWindow == narrativeWindow));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,eventType,title,narrative,astroNote,sortAtUtc,milestones,masterTitle,house,const DeepCollectionEquality().hash(_topics),timing,const DeepCollectionEquality().hash(_chatQuestions),planet,sign,why,narrativeWindow);
}

@override
String toString() {
    return 'UpcomingTransitCardResponse(id: $id, eventType: $eventType, title: $title, narrative: $narrative, astroNote: $astroNote, sortAtUtc: $sortAtUtc, milestones: $milestones, masterTitle: $masterTitle, house: $house, topics: $topics, timing: $timing, chatQuestions: $chatQuestions, planet: $planet, sign: $sign, why: $why, narrativeWindow: $narrativeWindow)';
}


}

/// @nodoc
abstract mixin class _$UpcomingTransitCardResponseCopyWith<$Res> implements $UpcomingTransitCardResponseCopyWith<$Res> {
  factory _$UpcomingTransitCardResponseCopyWith(_UpcomingTransitCardResponse value, $Res Function(_UpcomingTransitCardResponse) _then) = __$UpcomingTransitCardResponseCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(unknownEnumValue: TransitEventType.unknown) TransitEventType eventType, String title, String narrative, String astroNote, String sortAtUtc, UpcomingTransitMilestonesResponse milestones, String? masterTitle, int? house, List<UpcomingTransitTopicResponse> topics,@JsonKey(unknownEnumValue: UpcomingTransitTiming.unknown) UpcomingTransitTiming timing, List<String> chatQuestions,@UpcomingTransitPlanetConverter() AstrologyPlanet planet,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign sign, UpcomingTransitWhyResponse? why, TransitNarrativeWindowResponse? narrativeWindow
});


@override $UpcomingTransitMilestonesResponseCopyWith<$Res> get milestones;@override $UpcomingTransitWhyResponseCopyWith<$Res>? get why;@override $TransitNarrativeWindowResponseCopyWith<$Res>? get narrativeWindow;

}
/// @nodoc
class __$UpcomingTransitCardResponseCopyWithImpl<$Res>
    implements _$UpcomingTransitCardResponseCopyWith<$Res> {
  __$UpcomingTransitCardResponseCopyWithImpl(this._self, this._then);

  final _UpcomingTransitCardResponse _self;
  final $Res Function(_UpcomingTransitCardResponse) _then;

/// Create a copy of UpcomingTransitCardResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? eventType = null,Object? title = null,Object? narrative = null,Object? astroNote = null,Object? sortAtUtc = null,Object? milestones = null,Object? masterTitle = freezed,Object? house = freezed,Object? topics = null,Object? timing = null,Object? chatQuestions = null,Object? planet = null,Object? sign = null,Object? why = freezed,Object? narrativeWindow = freezed,}) {
  return _then(_UpcomingTransitCardResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,eventType: null == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as TransitEventType,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,narrative: null == narrative ? _self.narrative : narrative // ignore: cast_nullable_to_non_nullable
as String,astroNote: null == astroNote ? _self.astroNote : astroNote // ignore: cast_nullable_to_non_nullable
as String,sortAtUtc: null == sortAtUtc ? _self.sortAtUtc : sortAtUtc // ignore: cast_nullable_to_non_nullable
as String,milestones: null == milestones ? _self.milestones : milestones // ignore: cast_nullable_to_non_nullable
as UpcomingTransitMilestonesResponse,masterTitle: freezed == masterTitle ? _self.masterTitle : masterTitle // ignore: cast_nullable_to_non_nullable
as String?,house: freezed == house ? _self.house : house // ignore: cast_nullable_to_non_nullable
as int?,topics: null == topics ? _self._topics : topics // ignore: cast_nullable_to_non_nullable
as List<UpcomingTransitTopicResponse>,timing: null == timing ? _self.timing : timing // ignore: cast_nullable_to_non_nullable
as UpcomingTransitTiming,chatQuestions: null == chatQuestions ? _self._chatQuestions : chatQuestions // ignore: cast_nullable_to_non_nullable
as List<String>,planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign,why: freezed == why ? _self.why : why // ignore: cast_nullable_to_non_nullable
as UpcomingTransitWhyResponse?,narrativeWindow: freezed == narrativeWindow ? _self.narrativeWindow : narrativeWindow // ignore: cast_nullable_to_non_nullable
as TransitNarrativeWindowResponse?,
  ));
}

/// Create a copy of UpcomingTransitCardResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UpcomingTransitMilestonesResponseCopyWith<$Res> get milestones {
  
  return $UpcomingTransitMilestonesResponseCopyWith<$Res>(_self.milestones, (value) {
    return _then(_self.copyWith(milestones: value));
  });
}/// Create a copy of UpcomingTransitCardResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UpcomingTransitWhyResponseCopyWith<$Res>? get why {
    if (_self.why == null) {
    return null;
  }

  return $UpcomingTransitWhyResponseCopyWith<$Res>(_self.why!, (value) {
    return _then(_self.copyWith(why: value));
  });
}/// Create a copy of UpcomingTransitCardResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransitNarrativeWindowResponseCopyWith<$Res>? get narrativeWindow {
    if (_self.narrativeWindow == null) {
    return null;
  }

  return $TransitNarrativeWindowResponseCopyWith<$Res>(_self.narrativeWindow!, (value) {
    return _then(_self.copyWith(narrativeWindow: value));
  });
}
}


/// @nodoc
mixin _$UpcomingTransitTopicResponse {

/// Stable identifier for this topic under `topicId`.
 String get topicId;/// Short navigation label under `label`.
 String get label;/// Topic-specific editorial heading under `title`.
 String get title;/// Topic-specific reading under `narrative`.
 String get narrative;/// Suggested question under `chatQuestion`.
 String get chatQuestion;
/// Create a copy of UpcomingTransitTopicResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpcomingTransitTopicResponseCopyWith<UpcomingTransitTopicResponse> get copyWith => _$UpcomingTransitTopicResponseCopyWithImpl<UpcomingTransitTopicResponse>(this as UpcomingTransitTopicResponse, _$identity);

  /// Serializes this UpcomingTransitTopicResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpcomingTransitTopicResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpcomingTransitTopicResponse&&(identical(other.topicId, _this.topicId) || other.topicId == _this.topicId)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.narrative, _this.narrative) || other.narrative == _this.narrative)&&(identical(other.chatQuestion, _this.chatQuestion) || other.chatQuestion == _this.chatQuestion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpcomingTransitTopicResponse;
  return Object.hash(runtimeType,_this.topicId,_this.label,_this.title,_this.narrative,_this.chatQuestion);
}

@override
String toString() {
  final _this = this as UpcomingTransitTopicResponse;
  return 'UpcomingTransitTopicResponse(topicId: ${_this.topicId}, label: ${_this.label}, title: ${_this.title}, narrative: ${_this.narrative}, chatQuestion: ${_this.chatQuestion})';
}


}

/// @nodoc
abstract mixin class $UpcomingTransitTopicResponseCopyWith<$Res>  {
  factory $UpcomingTransitTopicResponseCopyWith(UpcomingTransitTopicResponse value, $Res Function(UpcomingTransitTopicResponse) _then) = _$UpcomingTransitTopicResponseCopyWithImpl;
@useResult
$Res call({
 String topicId, String label, String title, String narrative, String chatQuestion
});




}
/// @nodoc
class _$UpcomingTransitTopicResponseCopyWithImpl<$Res>
    implements $UpcomingTransitTopicResponseCopyWith<$Res> {
  _$UpcomingTransitTopicResponseCopyWithImpl(this._self, this._then);

  final UpcomingTransitTopicResponse _self;
  final $Res Function(UpcomingTransitTopicResponse) _then;

/// Create a copy of UpcomingTransitTopicResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? topicId = null,Object? label = null,Object? title = null,Object? narrative = null,Object? chatQuestion = null,}) {
  return _then(UpcomingTransitTopicResponse(
topicId: null == topicId ? _self.topicId : topicId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,narrative: null == narrative ? _self.narrative : narrative // ignore: cast_nullable_to_non_nullable
as String,chatQuestion: null == chatQuestion ? _self.chatQuestion : chatQuestion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [UpcomingTransitTopicResponse].
extension UpcomingTransitTopicResponsePatterns on UpcomingTransitTopicResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpcomingTransitTopicResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpcomingTransitTopicResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpcomingTransitTopicResponse value)  $default,){
final _that = this;
switch (_that) {
case _UpcomingTransitTopicResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpcomingTransitTopicResponse value)?  $default,){
final _that = this;
switch (_that) {
case _UpcomingTransitTopicResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String topicId,  String label,  String title,  String narrative,  String chatQuestion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpcomingTransitTopicResponse() when $default != null:
return $default(_that.topicId,_that.label,_that.title,_that.narrative,_that.chatQuestion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String topicId,  String label,  String title,  String narrative,  String chatQuestion)  $default,) {final _that = this;
switch (_that) {
case _UpcomingTransitTopicResponse():
return $default(_that.topicId,_that.label,_that.title,_that.narrative,_that.chatQuestion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String topicId,  String label,  String title,  String narrative,  String chatQuestion)?  $default,) {final _that = this;
switch (_that) {
case _UpcomingTransitTopicResponse() when $default != null:
return $default(_that.topicId,_that.label,_that.title,_that.narrative,_that.chatQuestion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpcomingTransitTopicResponse implements UpcomingTransitTopicResponse {
  const _UpcomingTransitTopicResponse({required this.topicId, required this.label, required this.title, required this.narrative, required this.chatQuestion});
  factory _UpcomingTransitTopicResponse.fromJson(Map<String, dynamic> json) => _$UpcomingTransitTopicResponseFromJson(json);

/// Stable identifier for this topic under `topicId`.
@override final  String topicId;
/// Short navigation label under `label`.
@override final  String label;
/// Topic-specific editorial heading under `title`.
@override final  String title;
/// Topic-specific reading under `narrative`.
@override final  String narrative;
/// Suggested question under `chatQuestion`.
@override final  String chatQuestion;

/// Create a copy of UpcomingTransitTopicResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpcomingTransitTopicResponseCopyWith<_UpcomingTransitTopicResponse> get copyWith => __$UpcomingTransitTopicResponseCopyWithImpl<_UpcomingTransitTopicResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpcomingTransitTopicResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpcomingTransitTopicResponse&&(identical(other.topicId, topicId) || other.topicId == topicId)&&(identical(other.label, label) || other.label == label)&&(identical(other.title, title) || other.title == title)&&(identical(other.narrative, narrative) || other.narrative == narrative)&&(identical(other.chatQuestion, chatQuestion) || other.chatQuestion == chatQuestion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,topicId,label,title,narrative,chatQuestion);
}

@override
String toString() {
    return 'UpcomingTransitTopicResponse(topicId: $topicId, label: $label, title: $title, narrative: $narrative, chatQuestion: $chatQuestion)';
}


}

/// @nodoc
abstract mixin class _$UpcomingTransitTopicResponseCopyWith<$Res> implements $UpcomingTransitTopicResponseCopyWith<$Res> {
  factory _$UpcomingTransitTopicResponseCopyWith(_UpcomingTransitTopicResponse value, $Res Function(_UpcomingTransitTopicResponse) _then) = __$UpcomingTransitTopicResponseCopyWithImpl;
@override @useResult
$Res call({
 String topicId, String label, String title, String narrative, String chatQuestion
});




}
/// @nodoc
class __$UpcomingTransitTopicResponseCopyWithImpl<$Res>
    implements _$UpcomingTransitTopicResponseCopyWith<$Res> {
  __$UpcomingTransitTopicResponseCopyWithImpl(this._self, this._then);

  final _UpcomingTransitTopicResponse _self;
  final $Res Function(_UpcomingTransitTopicResponse) _then;

/// Create a copy of UpcomingTransitTopicResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? topicId = null,Object? label = null,Object? title = null,Object? narrative = null,Object? chatQuestion = null,}) {
  return _then(_UpcomingTransitTopicResponse(
topicId: null == topicId ? _self.topicId : topicId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,narrative: null == narrative ? _self.narrative : narrative // ignore: cast_nullable_to_non_nullable
as String,chatQuestion: null == chatQuestion ? _self.chatQuestion : chatQuestion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$UpcomingTransitMilestonesResponse {

/// When the transit comes into range under `entryAtUtc`, as an ISO-8601
/// UTC timestamp; null when the partner has no entry time.
 String? get entryAtUtc;/// When the transit is exact under `exactAtUtc`, as an ISO-8601 UTC
/// timestamp; null when the partner has no exact time.
 String? get exactAtUtc;/// When the transit leaves range under `exitAtUtc`, as an ISO-8601 UTC
/// timestamp; null when the partner has no exit time.
 String? get exitAtUtc;
/// Create a copy of UpcomingTransitMilestonesResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpcomingTransitMilestonesResponseCopyWith<UpcomingTransitMilestonesResponse> get copyWith => _$UpcomingTransitMilestonesResponseCopyWithImpl<UpcomingTransitMilestonesResponse>(this as UpcomingTransitMilestonesResponse, _$identity);

  /// Serializes this UpcomingTransitMilestonesResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpcomingTransitMilestonesResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpcomingTransitMilestonesResponse&&(identical(other.entryAtUtc, _this.entryAtUtc) || other.entryAtUtc == _this.entryAtUtc)&&(identical(other.exactAtUtc, _this.exactAtUtc) || other.exactAtUtc == _this.exactAtUtc)&&(identical(other.exitAtUtc, _this.exitAtUtc) || other.exitAtUtc == _this.exitAtUtc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpcomingTransitMilestonesResponse;
  return Object.hash(runtimeType,_this.entryAtUtc,_this.exactAtUtc,_this.exitAtUtc);
}

@override
String toString() {
  final _this = this as UpcomingTransitMilestonesResponse;
  return 'UpcomingTransitMilestonesResponse(entryAtUtc: ${_this.entryAtUtc}, exactAtUtc: ${_this.exactAtUtc}, exitAtUtc: ${_this.exitAtUtc})';
}


}

/// @nodoc
abstract mixin class $UpcomingTransitMilestonesResponseCopyWith<$Res>  {
  factory $UpcomingTransitMilestonesResponseCopyWith(UpcomingTransitMilestonesResponse value, $Res Function(UpcomingTransitMilestonesResponse) _then) = _$UpcomingTransitMilestonesResponseCopyWithImpl;
@useResult
$Res call({
 String? entryAtUtc, String? exactAtUtc, String? exitAtUtc
});




}
/// @nodoc
class _$UpcomingTransitMilestonesResponseCopyWithImpl<$Res>
    implements $UpcomingTransitMilestonesResponseCopyWith<$Res> {
  _$UpcomingTransitMilestonesResponseCopyWithImpl(this._self, this._then);

  final UpcomingTransitMilestonesResponse _self;
  final $Res Function(UpcomingTransitMilestonesResponse) _then;

/// Create a copy of UpcomingTransitMilestonesResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entryAtUtc = freezed,Object? exactAtUtc = freezed,Object? exitAtUtc = freezed,}) {
  return _then(UpcomingTransitMilestonesResponse(
entryAtUtc: freezed == entryAtUtc ? _self.entryAtUtc : entryAtUtc // ignore: cast_nullable_to_non_nullable
as String?,exactAtUtc: freezed == exactAtUtc ? _self.exactAtUtc : exactAtUtc // ignore: cast_nullable_to_non_nullable
as String?,exitAtUtc: freezed == exitAtUtc ? _self.exitAtUtc : exitAtUtc // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UpcomingTransitMilestonesResponse].
extension UpcomingTransitMilestonesResponsePatterns on UpcomingTransitMilestonesResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpcomingTransitMilestonesResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpcomingTransitMilestonesResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpcomingTransitMilestonesResponse value)  $default,){
final _that = this;
switch (_that) {
case _UpcomingTransitMilestonesResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpcomingTransitMilestonesResponse value)?  $default,){
final _that = this;
switch (_that) {
case _UpcomingTransitMilestonesResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? entryAtUtc,  String? exactAtUtc,  String? exitAtUtc)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpcomingTransitMilestonesResponse() when $default != null:
return $default(_that.entryAtUtc,_that.exactAtUtc,_that.exitAtUtc);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? entryAtUtc,  String? exactAtUtc,  String? exitAtUtc)  $default,) {final _that = this;
switch (_that) {
case _UpcomingTransitMilestonesResponse():
return $default(_that.entryAtUtc,_that.exactAtUtc,_that.exitAtUtc);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? entryAtUtc,  String? exactAtUtc,  String? exitAtUtc)?  $default,) {final _that = this;
switch (_that) {
case _UpcomingTransitMilestonesResponse() when $default != null:
return $default(_that.entryAtUtc,_that.exactAtUtc,_that.exitAtUtc);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpcomingTransitMilestonesResponse implements UpcomingTransitMilestonesResponse {
  const _UpcomingTransitMilestonesResponse({this.entryAtUtc, this.exactAtUtc, this.exitAtUtc});
  factory _UpcomingTransitMilestonesResponse.fromJson(Map<String, dynamic> json) => _$UpcomingTransitMilestonesResponseFromJson(json);

/// When the transit comes into range under `entryAtUtc`, as an ISO-8601
/// UTC timestamp; null when the partner has no entry time.
@override final  String? entryAtUtc;
/// When the transit is exact under `exactAtUtc`, as an ISO-8601 UTC
/// timestamp; null when the partner has no exact time.
@override final  String? exactAtUtc;
/// When the transit leaves range under `exitAtUtc`, as an ISO-8601 UTC
/// timestamp; null when the partner has no exit time.
@override final  String? exitAtUtc;

/// Create a copy of UpcomingTransitMilestonesResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpcomingTransitMilestonesResponseCopyWith<_UpcomingTransitMilestonesResponse> get copyWith => __$UpcomingTransitMilestonesResponseCopyWithImpl<_UpcomingTransitMilestonesResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpcomingTransitMilestonesResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpcomingTransitMilestonesResponse&&(identical(other.entryAtUtc, entryAtUtc) || other.entryAtUtc == entryAtUtc)&&(identical(other.exactAtUtc, exactAtUtc) || other.exactAtUtc == exactAtUtc)&&(identical(other.exitAtUtc, exitAtUtc) || other.exitAtUtc == exitAtUtc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,entryAtUtc,exactAtUtc,exitAtUtc);
}

@override
String toString() {
    return 'UpcomingTransitMilestonesResponse(entryAtUtc: $entryAtUtc, exactAtUtc: $exactAtUtc, exitAtUtc: $exitAtUtc)';
}


}

/// @nodoc
abstract mixin class _$UpcomingTransitMilestonesResponseCopyWith<$Res> implements $UpcomingTransitMilestonesResponseCopyWith<$Res> {
  factory _$UpcomingTransitMilestonesResponseCopyWith(_UpcomingTransitMilestonesResponse value, $Res Function(_UpcomingTransitMilestonesResponse) _then) = __$UpcomingTransitMilestonesResponseCopyWithImpl;
@override @useResult
$Res call({
 String? entryAtUtc, String? exactAtUtc, String? exitAtUtc
});




}
/// @nodoc
class __$UpcomingTransitMilestonesResponseCopyWithImpl<$Res>
    implements _$UpcomingTransitMilestonesResponseCopyWith<$Res> {
  __$UpcomingTransitMilestonesResponseCopyWithImpl(this._self, this._then);

  final _UpcomingTransitMilestonesResponse _self;
  final $Res Function(_UpcomingTransitMilestonesResponse) _then;

/// Create a copy of UpcomingTransitMilestonesResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entryAtUtc = freezed,Object? exactAtUtc = freezed,Object? exitAtUtc = freezed,}) {
  return _then(_UpcomingTransitMilestonesResponse(
entryAtUtc: freezed == entryAtUtc ? _self.entryAtUtc : entryAtUtc // ignore: cast_nullable_to_non_nullable
as String?,exactAtUtc: freezed == exactAtUtc ? _self.exactAtUtc : exactAtUtc // ignore: cast_nullable_to_non_nullable
as String?,exitAtUtc: freezed == exitAtUtc ? _self.exitAtUtc : exitAtUtc // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
