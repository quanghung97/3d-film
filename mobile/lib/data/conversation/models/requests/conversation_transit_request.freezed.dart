// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_transit_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ConversationTransitRequest {

/// The transit feed's event id under `eventId`; opaque to the backend.
 String get eventId;/// The headline the user saw under `title`: the feed's title or the
/// localized "planet in position" fallback, at most 200 characters.
 String get title;/// The transiting body under `planet`, in the feed's wire spelling
/// (e.g. `"Mars"`).
 AstrologyPlanet get planet;/// When the transit happens under `occursAt`, as an ISO-8601 UTC
/// timestamp.
 DateTime get occursAt;/// The reading the user saw, as Markdown, under `description`; omitted
/// when the feed supplied none.
@JsonKey(includeIfNull: false) String? get description;/// The card's technical note under `astroNote`, given to The Priest as
/// context; at most 2000 characters, omitted when the card had none.
@JsonKey(includeIfNull: false) String? get astroNote;/// When the transit comes into range under `entryAt`, as an ISO-8601 UTC
/// timestamp; omitted when unknown.
@JsonKey(includeIfNull: false) DateTime? get entryAt;/// When the transit leaves range under `exitAt`, as an ISO-8601 UTC
/// timestamp; omitted when unknown.
@JsonKey(includeIfNull: false) DateTime? get exitAt;
/// Create a copy of ConversationTransitRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationTransitRequestCopyWith<ConversationTransitRequest> get copyWith => _$ConversationTransitRequestCopyWithImpl<ConversationTransitRequest>(this as ConversationTransitRequest, _$identity);

  /// Serializes this ConversationTransitRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ConversationTransitRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationTransitRequest&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.planet, _this.planet) || other.planet == _this.planet)&&(identical(other.occursAt, _this.occursAt) || other.occursAt == _this.occursAt)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.astroNote, _this.astroNote) || other.astroNote == _this.astroNote)&&(identical(other.entryAt, _this.entryAt) || other.entryAt == _this.entryAt)&&(identical(other.exitAt, _this.exitAt) || other.exitAt == _this.exitAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ConversationTransitRequest;
  return Object.hash(runtimeType,_this.eventId,_this.title,_this.planet,_this.occursAt,_this.description,_this.astroNote,_this.entryAt,_this.exitAt);
}

@override
String toString() {
  final _this = this as ConversationTransitRequest;
  return 'ConversationTransitRequest(eventId: ${_this.eventId}, title: ${_this.title}, planet: ${_this.planet}, occursAt: ${_this.occursAt}, description: ${_this.description}, astroNote: ${_this.astroNote}, entryAt: ${_this.entryAt}, exitAt: ${_this.exitAt})';
}


}

/// @nodoc
abstract mixin class $ConversationTransitRequestCopyWith<$Res>  {
  factory $ConversationTransitRequestCopyWith(ConversationTransitRequest value, $Res Function(ConversationTransitRequest) _then) = _$ConversationTransitRequestCopyWithImpl;
@useResult
$Res call({
 String eventId, String title, AstrologyPlanet planet, DateTime occursAt,@JsonKey(includeIfNull: false) String? description,@JsonKey(includeIfNull: false) String? astroNote,@JsonKey(includeIfNull: false) DateTime? entryAt,@JsonKey(includeIfNull: false) DateTime? exitAt
});




}
/// @nodoc
class _$ConversationTransitRequestCopyWithImpl<$Res>
    implements $ConversationTransitRequestCopyWith<$Res> {
  _$ConversationTransitRequestCopyWithImpl(this._self, this._then);

  final ConversationTransitRequest _self;
  final $Res Function(ConversationTransitRequest) _then;

/// Create a copy of ConversationTransitRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eventId = null,Object? title = null,Object? planet = null,Object? occursAt = null,Object? description = freezed,Object? astroNote = freezed,Object? entryAt = freezed,Object? exitAt = freezed,}) {
  return _then(ConversationTransitRequest(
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


/// Adds pattern-matching-related methods to [ConversationTransitRequest].
extension ConversationTransitRequestPatterns on ConversationTransitRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationTransitRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationTransitRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationTransitRequest value)  $default,){
final _that = this;
switch (_that) {
case _ConversationTransitRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationTransitRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationTransitRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String eventId,  String title,  AstrologyPlanet planet,  DateTime occursAt, @JsonKey(includeIfNull: false)  String? description, @JsonKey(includeIfNull: false)  String? astroNote, @JsonKey(includeIfNull: false)  DateTime? entryAt, @JsonKey(includeIfNull: false)  DateTime? exitAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationTransitRequest() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String eventId,  String title,  AstrologyPlanet planet,  DateTime occursAt, @JsonKey(includeIfNull: false)  String? description, @JsonKey(includeIfNull: false)  String? astroNote, @JsonKey(includeIfNull: false)  DateTime? entryAt, @JsonKey(includeIfNull: false)  DateTime? exitAt)  $default,) {final _that = this;
switch (_that) {
case _ConversationTransitRequest():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String eventId,  String title,  AstrologyPlanet planet,  DateTime occursAt, @JsonKey(includeIfNull: false)  String? description, @JsonKey(includeIfNull: false)  String? astroNote, @JsonKey(includeIfNull: false)  DateTime? entryAt, @JsonKey(includeIfNull: false)  DateTime? exitAt)?  $default,) {final _that = this;
switch (_that) {
case _ConversationTransitRequest() when $default != null:
return $default(_that.eventId,_that.title,_that.planet,_that.occursAt,_that.description,_that.astroNote,_that.entryAt,_that.exitAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ConversationTransitRequest implements ConversationTransitRequest {
  const _ConversationTransitRequest({required this.eventId, required this.title, required this.planet, required this.occursAt, @JsonKey(includeIfNull: false) this.description, @JsonKey(includeIfNull: false) this.astroNote, @JsonKey(includeIfNull: false) this.entryAt, @JsonKey(includeIfNull: false) this.exitAt});
  factory _ConversationTransitRequest.fromJson(Map<String, dynamic> json) => _$ConversationTransitRequestFromJson(json);

/// The transit feed's event id under `eventId`; opaque to the backend.
@override final  String eventId;
/// The headline the user saw under `title`: the feed's title or the
/// localized "planet in position" fallback, at most 200 characters.
@override final  String title;
/// The transiting body under `planet`, in the feed's wire spelling
/// (e.g. `"Mars"`).
@override final  AstrologyPlanet planet;
/// When the transit happens under `occursAt`, as an ISO-8601 UTC
/// timestamp.
@override final  DateTime occursAt;
/// The reading the user saw, as Markdown, under `description`; omitted
/// when the feed supplied none.
@override@JsonKey(includeIfNull: false) final  String? description;
/// The card's technical note under `astroNote`, given to The Priest as
/// context; at most 2000 characters, omitted when the card had none.
@override@JsonKey(includeIfNull: false) final  String? astroNote;
/// When the transit comes into range under `entryAt`, as an ISO-8601 UTC
/// timestamp; omitted when unknown.
@override@JsonKey(includeIfNull: false) final  DateTime? entryAt;
/// When the transit leaves range under `exitAt`, as an ISO-8601 UTC
/// timestamp; omitted when unknown.
@override@JsonKey(includeIfNull: false) final  DateTime? exitAt;

/// Create a copy of ConversationTransitRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationTransitRequestCopyWith<_ConversationTransitRequest> get copyWith => __$ConversationTransitRequestCopyWithImpl<_ConversationTransitRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConversationTransitRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationTransitRequest&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.title, title) || other.title == title)&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.occursAt, occursAt) || other.occursAt == occursAt)&&(identical(other.description, description) || other.description == description)&&(identical(other.astroNote, astroNote) || other.astroNote == astroNote)&&(identical(other.entryAt, entryAt) || other.entryAt == entryAt)&&(identical(other.exitAt, exitAt) || other.exitAt == exitAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,eventId,title,planet,occursAt,description,astroNote,entryAt,exitAt);
}

@override
String toString() {
    return 'ConversationTransitRequest(eventId: $eventId, title: $title, planet: $planet, occursAt: $occursAt, description: $description, astroNote: $astroNote, entryAt: $entryAt, exitAt: $exitAt)';
}


}

/// @nodoc
abstract mixin class _$ConversationTransitRequestCopyWith<$Res> implements $ConversationTransitRequestCopyWith<$Res> {
  factory _$ConversationTransitRequestCopyWith(_ConversationTransitRequest value, $Res Function(_ConversationTransitRequest) _then) = __$ConversationTransitRequestCopyWithImpl;
@override @useResult
$Res call({
 String eventId, String title, AstrologyPlanet planet, DateTime occursAt,@JsonKey(includeIfNull: false) String? description,@JsonKey(includeIfNull: false) String? astroNote,@JsonKey(includeIfNull: false) DateTime? entryAt,@JsonKey(includeIfNull: false) DateTime? exitAt
});




}
/// @nodoc
class __$ConversationTransitRequestCopyWithImpl<$Res>
    implements _$ConversationTransitRequestCopyWith<$Res> {
  __$ConversationTransitRequestCopyWithImpl(this._self, this._then);

  final _ConversationTransitRequest _self;
  final $Res Function(_ConversationTransitRequest) _then;

/// Create a copy of ConversationTransitRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eventId = null,Object? title = null,Object? planet = null,Object? occursAt = null,Object? description = freezed,Object? astroNote = freezed,Object? entryAt = freezed,Object? exitAt = freezed,}) {
  return _then(_ConversationTransitRequest(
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
