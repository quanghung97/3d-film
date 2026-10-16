// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'upcoming_transit_cache_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpcomingTransitCacheRecord {

/// Layout of this record under `version`; a record of any other version
/// is read as a miss rather than migrated.
 int get version;/// The transits as Home last showed them, soonest first, under
/// `transits`; empty for a quiet window.
 List<CachedUpcomingTransit> get transits;/// When this response was fetched under `fetchedAt`, as ISO-8601 UTC.
 DateTime get fetchedAt;/// Opaque fingerprint of the chart and timezone under `contextKey`.
 String get contextKey;
/// Create a copy of UpcomingTransitCacheRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpcomingTransitCacheRecordCopyWith<UpcomingTransitCacheRecord> get copyWith => _$UpcomingTransitCacheRecordCopyWithImpl<UpcomingTransitCacheRecord>(this as UpcomingTransitCacheRecord, _$identity);

  /// Serializes this UpcomingTransitCacheRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpcomingTransitCacheRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpcomingTransitCacheRecord&&(identical(other.version, _this.version) || other.version == _this.version)&&const DeepCollectionEquality().equals(other.transits, _this.transits)&&(identical(other.fetchedAt, _this.fetchedAt) || other.fetchedAt == _this.fetchedAt)&&(identical(other.contextKey, _this.contextKey) || other.contextKey == _this.contextKey));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpcomingTransitCacheRecord;
  return Object.hash(runtimeType,_this.version,const DeepCollectionEquality().hash(_this.transits),_this.fetchedAt,_this.contextKey);
}

@override
String toString() {
  final _this = this as UpcomingTransitCacheRecord;
  return 'UpcomingTransitCacheRecord(version: ${_this.version}, transits: ${_this.transits}, fetchedAt: ${_this.fetchedAt}, contextKey: ${_this.contextKey})';
}


}

/// @nodoc
abstract mixin class $UpcomingTransitCacheRecordCopyWith<$Res>  {
  factory $UpcomingTransitCacheRecordCopyWith(UpcomingTransitCacheRecord value, $Res Function(UpcomingTransitCacheRecord) _then) = _$UpcomingTransitCacheRecordCopyWithImpl;
@useResult
$Res call({
 int version, List<CachedUpcomingTransit> transits, DateTime fetchedAt, String contextKey
});




}
/// @nodoc
class _$UpcomingTransitCacheRecordCopyWithImpl<$Res>
    implements $UpcomingTransitCacheRecordCopyWith<$Res> {
  _$UpcomingTransitCacheRecordCopyWithImpl(this._self, this._then);

  final UpcomingTransitCacheRecord _self;
  final $Res Function(UpcomingTransitCacheRecord) _then;

/// Create a copy of UpcomingTransitCacheRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? transits = null,Object? fetchedAt = null,Object? contextKey = null,}) {
  return _then(UpcomingTransitCacheRecord(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,transits: null == transits ? _self.transits : transits // ignore: cast_nullable_to_non_nullable
as List<CachedUpcomingTransit>,fetchedAt: null == fetchedAt ? _self.fetchedAt : fetchedAt // ignore: cast_nullable_to_non_nullable
as DateTime,contextKey: null == contextKey ? _self.contextKey : contextKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [UpcomingTransitCacheRecord].
extension UpcomingTransitCacheRecordPatterns on UpcomingTransitCacheRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpcomingTransitCacheRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpcomingTransitCacheRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpcomingTransitCacheRecord value)  $default,){
final _that = this;
switch (_that) {
case _UpcomingTransitCacheRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpcomingTransitCacheRecord value)?  $default,){
final _that = this;
switch (_that) {
case _UpcomingTransitCacheRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int version,  List<CachedUpcomingTransit> transits,  DateTime fetchedAt,  String contextKey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpcomingTransitCacheRecord() when $default != null:
return $default(_that.version,_that.transits,_that.fetchedAt,_that.contextKey);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int version,  List<CachedUpcomingTransit> transits,  DateTime fetchedAt,  String contextKey)  $default,) {final _that = this;
switch (_that) {
case _UpcomingTransitCacheRecord():
return $default(_that.version,_that.transits,_that.fetchedAt,_that.contextKey);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int version,  List<CachedUpcomingTransit> transits,  DateTime fetchedAt,  String contextKey)?  $default,) {final _that = this;
switch (_that) {
case _UpcomingTransitCacheRecord() when $default != null:
return $default(_that.version,_that.transits,_that.fetchedAt,_that.contextKey);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpcomingTransitCacheRecord implements UpcomingTransitCacheRecord {
  const _UpcomingTransitCacheRecord({required this.version, required  List<CachedUpcomingTransit> transits, required this.fetchedAt, required this.contextKey}): _transits = transits;
  factory _UpcomingTransitCacheRecord.fromJson(Map<String, dynamic> json) => _$UpcomingTransitCacheRecordFromJson(json);

/// Layout of this record under `version`; a record of any other version
/// is read as a miss rather than migrated.
@override final  int version;
/// The transits as Home last showed them, soonest first, under
/// `transits`; empty for a quiet window.
 final  List<CachedUpcomingTransit> _transits;
/// The transits as Home last showed them, soonest first, under
/// `transits`; empty for a quiet window.
@override List<CachedUpcomingTransit> get transits {
  if (_transits is EqualUnmodifiableListView) return _transits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_transits);
}

/// When this response was fetched under `fetchedAt`, as ISO-8601 UTC.
@override final  DateTime fetchedAt;
/// Opaque fingerprint of the chart and timezone under `contextKey`.
@override final  String contextKey;

/// Create a copy of UpcomingTransitCacheRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpcomingTransitCacheRecordCopyWith<_UpcomingTransitCacheRecord> get copyWith => __$UpcomingTransitCacheRecordCopyWithImpl<_UpcomingTransitCacheRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpcomingTransitCacheRecordToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpcomingTransitCacheRecord&&(identical(other.version, version) || other.version == version)&&const DeepCollectionEquality().equals(other.transits, _transits)&&(identical(other.fetchedAt, fetchedAt) || other.fetchedAt == fetchedAt)&&(identical(other.contextKey, contextKey) || other.contextKey == contextKey));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,version,const DeepCollectionEquality().hash(_transits),fetchedAt,contextKey);
}

@override
String toString() {
    return 'UpcomingTransitCacheRecord(version: $version, transits: $transits, fetchedAt: $fetchedAt, contextKey: $contextKey)';
}


}

/// @nodoc
abstract mixin class _$UpcomingTransitCacheRecordCopyWith<$Res> implements $UpcomingTransitCacheRecordCopyWith<$Res> {
  factory _$UpcomingTransitCacheRecordCopyWith(_UpcomingTransitCacheRecord value, $Res Function(_UpcomingTransitCacheRecord) _then) = __$UpcomingTransitCacheRecordCopyWithImpl;
@override @useResult
$Res call({
 int version, List<CachedUpcomingTransit> transits, DateTime fetchedAt, String contextKey
});




}
/// @nodoc
class __$UpcomingTransitCacheRecordCopyWithImpl<$Res>
    implements _$UpcomingTransitCacheRecordCopyWith<$Res> {
  __$UpcomingTransitCacheRecordCopyWithImpl(this._self, this._then);

  final _UpcomingTransitCacheRecord _self;
  final $Res Function(_UpcomingTransitCacheRecord) _then;

/// Create a copy of UpcomingTransitCacheRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? transits = null,Object? fetchedAt = null,Object? contextKey = null,}) {
  return _then(_UpcomingTransitCacheRecord(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,transits: null == transits ? _self._transits : transits // ignore: cast_nullable_to_non_nullable
as List<CachedUpcomingTransit>,fetchedAt: null == fetchedAt ? _self.fetchedAt : fetchedAt // ignore: cast_nullable_to_non_nullable
as DateTime,contextKey: null == contextKey ? _self.contextKey : contextKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CachedUpcomingTransit {

/// The card's opaque id under `id`.
 String get id;/// The card's first planet under `planet`, in the feed's spelling.
 AstrologyPlanet get planet;/// The card's event type under `type`, in the feed's spelling.
 TransitEventType get type;/// The first planet's sign under `sign`, in the feed's spelling.
 ZodiacSign get sign;/// The nakshatra under `nakshatra`; empty for an upcoming card.
 String get nakshatra;/// When the card sorts under `occursAt`, as an ISO-8601 UTC timestamp.
 DateTime get occursAt;/// Optional reading window, retained when Home restores an older snapshot.
 TransitNarrativeWindowResponse? get narrativeWindow;/// Partner classification under `timing`, retained as received. Missing
/// values default to future; unknown stays unknown.
@JsonKey(unknownEnumValue: UpcomingTransitTiming.unknown) UpcomingTransitTiming get timing;/// The card's headline under `title`; null when the partner sent none.
 String? get title;/// The card's reading under `description`; null when it had none.
 String? get description;/// The technical note under `astroNote`; null when the card had none.
 String? get astroNote;/// Chart connections under `why`; null for existing version-1 records.
 UpcomingTransitWhyResponse? get why;/// Suggested questions under `chatQuestions`, in partner order; empty
/// when none.
 List<String> get chatQuestions;/// When the transit comes into range under `entryAt`, as ISO-8601 UTC;
/// null when unknown.
 DateTime? get entryAt;/// When the transit is exact under `exactAt`, as ISO-8601 UTC; null
/// when unknown or absent from older records.
 DateTime? get exactAt;/// When the transit leaves range under `exitAt`, as ISO-8601 UTC; null
/// when unknown.
 DateTime? get exitAt;
/// Create a copy of CachedUpcomingTransit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CachedUpcomingTransitCopyWith<CachedUpcomingTransit> get copyWith => _$CachedUpcomingTransitCopyWithImpl<CachedUpcomingTransit>(this as CachedUpcomingTransit, _$identity);

  /// Serializes this CachedUpcomingTransit to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CachedUpcomingTransit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CachedUpcomingTransit&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.planet, _this.planet) || other.planet == _this.planet)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.sign, _this.sign) || other.sign == _this.sign)&&(identical(other.nakshatra, _this.nakshatra) || other.nakshatra == _this.nakshatra)&&(identical(other.occursAt, _this.occursAt) || other.occursAt == _this.occursAt)&&(identical(other.narrativeWindow, _this.narrativeWindow) || other.narrativeWindow == _this.narrativeWindow)&&(identical(other.timing, _this.timing) || other.timing == _this.timing)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.astroNote, _this.astroNote) || other.astroNote == _this.astroNote)&&(identical(other.why, _this.why) || other.why == _this.why)&&const DeepCollectionEquality().equals(other.chatQuestions, _this.chatQuestions)&&(identical(other.entryAt, _this.entryAt) || other.entryAt == _this.entryAt)&&(identical(other.exactAt, _this.exactAt) || other.exactAt == _this.exactAt)&&(identical(other.exitAt, _this.exitAt) || other.exitAt == _this.exitAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CachedUpcomingTransit;
  return Object.hash(runtimeType,_this.id,_this.planet,_this.type,_this.sign,_this.nakshatra,_this.occursAt,_this.narrativeWindow,_this.timing,_this.title,_this.description,_this.astroNote,_this.why,const DeepCollectionEquality().hash(_this.chatQuestions),_this.entryAt,_this.exactAt,_this.exitAt);
}

@override
String toString() {
  final _this = this as CachedUpcomingTransit;
  return 'CachedUpcomingTransit(id: ${_this.id}, planet: ${_this.planet}, type: ${_this.type}, sign: ${_this.sign}, nakshatra: ${_this.nakshatra}, occursAt: ${_this.occursAt}, narrativeWindow: ${_this.narrativeWindow}, timing: ${_this.timing}, title: ${_this.title}, description: ${_this.description}, astroNote: ${_this.astroNote}, why: ${_this.why}, chatQuestions: ${_this.chatQuestions}, entryAt: ${_this.entryAt}, exactAt: ${_this.exactAt}, exitAt: ${_this.exitAt})';
}


}

/// @nodoc
abstract mixin class $CachedUpcomingTransitCopyWith<$Res>  {
  factory $CachedUpcomingTransitCopyWith(CachedUpcomingTransit value, $Res Function(CachedUpcomingTransit) _then) = _$CachedUpcomingTransitCopyWithImpl;
@useResult
$Res call({
 String id, AstrologyPlanet planet, TransitEventType type, ZodiacSign sign, String nakshatra, DateTime occursAt, TransitNarrativeWindowResponse? narrativeWindow,@JsonKey(unknownEnumValue: UpcomingTransitTiming.unknown) UpcomingTransitTiming timing, String? title, String? description, String? astroNote, UpcomingTransitWhyResponse? why, List<String> chatQuestions, DateTime? entryAt, DateTime? exactAt, DateTime? exitAt
});


$TransitNarrativeWindowResponseCopyWith<$Res>? get narrativeWindow;$UpcomingTransitWhyResponseCopyWith<$Res>? get why;

}
/// @nodoc
class _$CachedUpcomingTransitCopyWithImpl<$Res>
    implements $CachedUpcomingTransitCopyWith<$Res> {
  _$CachedUpcomingTransitCopyWithImpl(this._self, this._then);

  final CachedUpcomingTransit _self;
  final $Res Function(CachedUpcomingTransit) _then;

/// Create a copy of CachedUpcomingTransit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? planet = null,Object? type = null,Object? sign = null,Object? nakshatra = null,Object? occursAt = null,Object? narrativeWindow = freezed,Object? timing = null,Object? title = freezed,Object? description = freezed,Object? astroNote = freezed,Object? why = freezed,Object? chatQuestions = null,Object? entryAt = freezed,Object? exactAt = freezed,Object? exitAt = freezed,}) {
  return _then(CachedUpcomingTransit(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransitEventType,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign,nakshatra: null == nakshatra ? _self.nakshatra : nakshatra // ignore: cast_nullable_to_non_nullable
as String,occursAt: null == occursAt ? _self.occursAt : occursAt // ignore: cast_nullable_to_non_nullable
as DateTime,narrativeWindow: freezed == narrativeWindow ? _self.narrativeWindow : narrativeWindow // ignore: cast_nullable_to_non_nullable
as TransitNarrativeWindowResponse?,timing: null == timing ? _self.timing : timing // ignore: cast_nullable_to_non_nullable
as UpcomingTransitTiming,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,astroNote: freezed == astroNote ? _self.astroNote : astroNote // ignore: cast_nullable_to_non_nullable
as String?,why: freezed == why ? _self.why : why // ignore: cast_nullable_to_non_nullable
as UpcomingTransitWhyResponse?,chatQuestions: null == chatQuestions ? _self.chatQuestions : chatQuestions // ignore: cast_nullable_to_non_nullable
as List<String>,entryAt: freezed == entryAt ? _self.entryAt : entryAt // ignore: cast_nullable_to_non_nullable
as DateTime?,exactAt: freezed == exactAt ? _self.exactAt : exactAt // ignore: cast_nullable_to_non_nullable
as DateTime?,exitAt: freezed == exitAt ? _self.exitAt : exitAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of CachedUpcomingTransit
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
}/// Create a copy of CachedUpcomingTransit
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
}
}


/// Adds pattern-matching-related methods to [CachedUpcomingTransit].
extension CachedUpcomingTransitPatterns on CachedUpcomingTransit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CachedUpcomingTransit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CachedUpcomingTransit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CachedUpcomingTransit value)  $default,){
final _that = this;
switch (_that) {
case _CachedUpcomingTransit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CachedUpcomingTransit value)?  $default,){
final _that = this;
switch (_that) {
case _CachedUpcomingTransit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  AstrologyPlanet planet,  TransitEventType type,  ZodiacSign sign,  String nakshatra,  DateTime occursAt,  TransitNarrativeWindowResponse? narrativeWindow, @JsonKey(unknownEnumValue: UpcomingTransitTiming.unknown)  UpcomingTransitTiming timing,  String? title,  String? description,  String? astroNote,  UpcomingTransitWhyResponse? why,  List<String> chatQuestions,  DateTime? entryAt,  DateTime? exactAt,  DateTime? exitAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CachedUpcomingTransit() when $default != null:
return $default(_that.id,_that.planet,_that.type,_that.sign,_that.nakshatra,_that.occursAt,_that.narrativeWindow,_that.timing,_that.title,_that.description,_that.astroNote,_that.why,_that.chatQuestions,_that.entryAt,_that.exactAt,_that.exitAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  AstrologyPlanet planet,  TransitEventType type,  ZodiacSign sign,  String nakshatra,  DateTime occursAt,  TransitNarrativeWindowResponse? narrativeWindow, @JsonKey(unknownEnumValue: UpcomingTransitTiming.unknown)  UpcomingTransitTiming timing,  String? title,  String? description,  String? astroNote,  UpcomingTransitWhyResponse? why,  List<String> chatQuestions,  DateTime? entryAt,  DateTime? exactAt,  DateTime? exitAt)  $default,) {final _that = this;
switch (_that) {
case _CachedUpcomingTransit():
return $default(_that.id,_that.planet,_that.type,_that.sign,_that.nakshatra,_that.occursAt,_that.narrativeWindow,_that.timing,_that.title,_that.description,_that.astroNote,_that.why,_that.chatQuestions,_that.entryAt,_that.exactAt,_that.exitAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  AstrologyPlanet planet,  TransitEventType type,  ZodiacSign sign,  String nakshatra,  DateTime occursAt,  TransitNarrativeWindowResponse? narrativeWindow, @JsonKey(unknownEnumValue: UpcomingTransitTiming.unknown)  UpcomingTransitTiming timing,  String? title,  String? description,  String? astroNote,  UpcomingTransitWhyResponse? why,  List<String> chatQuestions,  DateTime? entryAt,  DateTime? exactAt,  DateTime? exitAt)?  $default,) {final _that = this;
switch (_that) {
case _CachedUpcomingTransit() when $default != null:
return $default(_that.id,_that.planet,_that.type,_that.sign,_that.nakshatra,_that.occursAt,_that.narrativeWindow,_that.timing,_that.title,_that.description,_that.astroNote,_that.why,_that.chatQuestions,_that.entryAt,_that.exactAt,_that.exitAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CachedUpcomingTransit implements CachedUpcomingTransit {
  const _CachedUpcomingTransit({required this.id, required this.planet, required this.type, required this.sign, required this.nakshatra, required this.occursAt, this.narrativeWindow, @JsonKey(unknownEnumValue: UpcomingTransitTiming.unknown) this.timing = UpcomingTransitTiming.future, this.title, this.description, this.astroNote, this.why,  List<String> chatQuestions = const <String>[], this.entryAt, this.exactAt, this.exitAt}): _chatQuestions = chatQuestions;
  factory _CachedUpcomingTransit.fromJson(Map<String, dynamic> json) => _$CachedUpcomingTransitFromJson(json);

/// The card's opaque id under `id`.
@override final  String id;
/// The card's first planet under `planet`, in the feed's spelling.
@override final  AstrologyPlanet planet;
/// The card's event type under `type`, in the feed's spelling.
@override final  TransitEventType type;
/// The first planet's sign under `sign`, in the feed's spelling.
@override final  ZodiacSign sign;
/// The nakshatra under `nakshatra`; empty for an upcoming card.
@override final  String nakshatra;
/// When the card sorts under `occursAt`, as an ISO-8601 UTC timestamp.
@override final  DateTime occursAt;
/// Optional reading window, retained when Home restores an older snapshot.
@override final  TransitNarrativeWindowResponse? narrativeWindow;
/// Partner classification under `timing`, retained as received. Missing
/// values default to future; unknown stays unknown.
@override@JsonKey(unknownEnumValue: UpcomingTransitTiming.unknown) final  UpcomingTransitTiming timing;
/// The card's headline under `title`; null when the partner sent none.
@override final  String? title;
/// The card's reading under `description`; null when it had none.
@override final  String? description;
/// The technical note under `astroNote`; null when the card had none.
@override final  String? astroNote;
/// Chart connections under `why`; null for existing version-1 records.
@override final  UpcomingTransitWhyResponse? why;
/// Suggested questions under `chatQuestions`, in partner order; empty
/// when none.
 final  List<String> _chatQuestions;
/// Suggested questions under `chatQuestions`, in partner order; empty
/// when none.
@override@JsonKey() List<String> get chatQuestions {
  if (_chatQuestions is EqualUnmodifiableListView) return _chatQuestions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_chatQuestions);
}

/// When the transit comes into range under `entryAt`, as ISO-8601 UTC;
/// null when unknown.
@override final  DateTime? entryAt;
/// When the transit is exact under `exactAt`, as ISO-8601 UTC; null
/// when unknown or absent from older records.
@override final  DateTime? exactAt;
/// When the transit leaves range under `exitAt`, as ISO-8601 UTC; null
/// when unknown.
@override final  DateTime? exitAt;

/// Create a copy of CachedUpcomingTransit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CachedUpcomingTransitCopyWith<_CachedUpcomingTransit> get copyWith => __$CachedUpcomingTransitCopyWithImpl<_CachedUpcomingTransit>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CachedUpcomingTransitToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CachedUpcomingTransit&&(identical(other.id, id) || other.id == id)&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.type, type) || other.type == type)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.nakshatra, nakshatra) || other.nakshatra == nakshatra)&&(identical(other.occursAt, occursAt) || other.occursAt == occursAt)&&(identical(other.narrativeWindow, narrativeWindow) || other.narrativeWindow == narrativeWindow)&&(identical(other.timing, timing) || other.timing == timing)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.astroNote, astroNote) || other.astroNote == astroNote)&&(identical(other.why, why) || other.why == why)&&const DeepCollectionEquality().equals(other.chatQuestions, _chatQuestions)&&(identical(other.entryAt, entryAt) || other.entryAt == entryAt)&&(identical(other.exactAt, exactAt) || other.exactAt == exactAt)&&(identical(other.exitAt, exitAt) || other.exitAt == exitAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,planet,type,sign,nakshatra,occursAt,narrativeWindow,timing,title,description,astroNote,why,const DeepCollectionEquality().hash(_chatQuestions),entryAt,exactAt,exitAt);
}

@override
String toString() {
    return 'CachedUpcomingTransit(id: $id, planet: $planet, type: $type, sign: $sign, nakshatra: $nakshatra, occursAt: $occursAt, narrativeWindow: $narrativeWindow, timing: $timing, title: $title, description: $description, astroNote: $astroNote, why: $why, chatQuestions: $chatQuestions, entryAt: $entryAt, exactAt: $exactAt, exitAt: $exitAt)';
}


}

/// @nodoc
abstract mixin class _$CachedUpcomingTransitCopyWith<$Res> implements $CachedUpcomingTransitCopyWith<$Res> {
  factory _$CachedUpcomingTransitCopyWith(_CachedUpcomingTransit value, $Res Function(_CachedUpcomingTransit) _then) = __$CachedUpcomingTransitCopyWithImpl;
@override @useResult
$Res call({
 String id, AstrologyPlanet planet, TransitEventType type, ZodiacSign sign, String nakshatra, DateTime occursAt, TransitNarrativeWindowResponse? narrativeWindow,@JsonKey(unknownEnumValue: UpcomingTransitTiming.unknown) UpcomingTransitTiming timing, String? title, String? description, String? astroNote, UpcomingTransitWhyResponse? why, List<String> chatQuestions, DateTime? entryAt, DateTime? exactAt, DateTime? exitAt
});


@override $TransitNarrativeWindowResponseCopyWith<$Res>? get narrativeWindow;@override $UpcomingTransitWhyResponseCopyWith<$Res>? get why;

}
/// @nodoc
class __$CachedUpcomingTransitCopyWithImpl<$Res>
    implements _$CachedUpcomingTransitCopyWith<$Res> {
  __$CachedUpcomingTransitCopyWithImpl(this._self, this._then);

  final _CachedUpcomingTransit _self;
  final $Res Function(_CachedUpcomingTransit) _then;

/// Create a copy of CachedUpcomingTransit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? planet = null,Object? type = null,Object? sign = null,Object? nakshatra = null,Object? occursAt = null,Object? narrativeWindow = freezed,Object? timing = null,Object? title = freezed,Object? description = freezed,Object? astroNote = freezed,Object? why = freezed,Object? chatQuestions = null,Object? entryAt = freezed,Object? exactAt = freezed,Object? exitAt = freezed,}) {
  return _then(_CachedUpcomingTransit(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransitEventType,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign,nakshatra: null == nakshatra ? _self.nakshatra : nakshatra // ignore: cast_nullable_to_non_nullable
as String,occursAt: null == occursAt ? _self.occursAt : occursAt // ignore: cast_nullable_to_non_nullable
as DateTime,narrativeWindow: freezed == narrativeWindow ? _self.narrativeWindow : narrativeWindow // ignore: cast_nullable_to_non_nullable
as TransitNarrativeWindowResponse?,timing: null == timing ? _self.timing : timing // ignore: cast_nullable_to_non_nullable
as UpcomingTransitTiming,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,astroNote: freezed == astroNote ? _self.astroNote : astroNote // ignore: cast_nullable_to_non_nullable
as String?,why: freezed == why ? _self.why : why // ignore: cast_nullable_to_non_nullable
as UpcomingTransitWhyResponse?,chatQuestions: null == chatQuestions ? _self._chatQuestions : chatQuestions // ignore: cast_nullable_to_non_nullable
as List<String>,entryAt: freezed == entryAt ? _self.entryAt : entryAt // ignore: cast_nullable_to_non_nullable
as DateTime?,exactAt: freezed == exactAt ? _self.exactAt : exactAt // ignore: cast_nullable_to_non_nullable
as DateTime?,exitAt: freezed == exitAt ? _self.exitAt : exitAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of CachedUpcomingTransit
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
}/// Create a copy of CachedUpcomingTransit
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
}
}

// dart format on
