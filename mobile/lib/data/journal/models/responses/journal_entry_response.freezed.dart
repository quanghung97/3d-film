// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal_entry_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JournalEntryResponse {

/// Stable entry identifier under `id`.
 String get id;/// Id of the owning CalendarDay row under `calendarDayId`.
 String get calendarDayId;/// Journal body text under `body` (decrypted server-side).
 String get body;/// Optional entry title under `title`; `null` for entries saved without
/// one or created before titles existed. Preserved as `null`, never
/// coerced to an empty string — the UI decides the display fallback.
 String? get title;/// Server-owned creation moment under `entryTimestamp`, ISO-8601.
 DateTime get entryTimestamp;/// Row creation timestamp under `createdAt`, ISO-8601.
 DateTime get createdAt;/// Row last-update timestamp under `updatedAt`, ISO-8601.
 DateTime get updatedAt;
/// Create a copy of JournalEntryResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalEntryResponseCopyWith<JournalEntryResponse> get copyWith => _$JournalEntryResponseCopyWithImpl<JournalEntryResponse>(this as JournalEntryResponse, _$identity);

  /// Serializes this JournalEntryResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as JournalEntryResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalEntryResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.calendarDayId, _this.calendarDayId) || other.calendarDayId == _this.calendarDayId)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.entryTimestamp, _this.entryTimestamp) || other.entryTimestamp == _this.entryTimestamp)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalEntryResponse;
  return Object.hash(runtimeType,_this.id,_this.calendarDayId,_this.body,_this.title,_this.entryTimestamp,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as JournalEntryResponse;
  return 'JournalEntryResponse(id: ${_this.id}, calendarDayId: ${_this.calendarDayId}, body: ${_this.body}, title: ${_this.title}, entryTimestamp: ${_this.entryTimestamp}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $JournalEntryResponseCopyWith<$Res>  {
  factory $JournalEntryResponseCopyWith(JournalEntryResponse value, $Res Function(JournalEntryResponse) _then) = _$JournalEntryResponseCopyWithImpl;
@useResult
$Res call({
 String id, String calendarDayId, String body, String? title, DateTime entryTimestamp, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class _$JournalEntryResponseCopyWithImpl<$Res>
    implements $JournalEntryResponseCopyWith<$Res> {
  _$JournalEntryResponseCopyWithImpl(this._self, this._then);

  final JournalEntryResponse _self;
  final $Res Function(JournalEntryResponse) _then;

/// Create a copy of JournalEntryResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? calendarDayId = null,Object? body = null,Object? title = freezed,Object? entryTimestamp = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(JournalEntryResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,calendarDayId: null == calendarDayId ? _self.calendarDayId : calendarDayId // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,entryTimestamp: null == entryTimestamp ? _self.entryTimestamp : entryTimestamp // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalEntryResponse].
extension JournalEntryResponsePatterns on JournalEntryResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JournalEntryResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JournalEntryResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JournalEntryResponse value)  $default,){
final _that = this;
switch (_that) {
case _JournalEntryResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JournalEntryResponse value)?  $default,){
final _that = this;
switch (_that) {
case _JournalEntryResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String calendarDayId,  String body,  String? title,  DateTime entryTimestamp,  DateTime createdAt,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JournalEntryResponse() when $default != null:
return $default(_that.id,_that.calendarDayId,_that.body,_that.title,_that.entryTimestamp,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String calendarDayId,  String body,  String? title,  DateTime entryTimestamp,  DateTime createdAt,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _JournalEntryResponse():
return $default(_that.id,_that.calendarDayId,_that.body,_that.title,_that.entryTimestamp,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String calendarDayId,  String body,  String? title,  DateTime entryTimestamp,  DateTime createdAt,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _JournalEntryResponse() when $default != null:
return $default(_that.id,_that.calendarDayId,_that.body,_that.title,_that.entryTimestamp,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JournalEntryResponse implements JournalEntryResponse {
  const _JournalEntryResponse({required this.id, required this.calendarDayId, required this.body, required this.title, required this.entryTimestamp, required this.createdAt, required this.updatedAt});
  factory _JournalEntryResponse.fromJson(Map<String, dynamic> json) => _$JournalEntryResponseFromJson(json);

/// Stable entry identifier under `id`.
@override final  String id;
/// Id of the owning CalendarDay row under `calendarDayId`.
@override final  String calendarDayId;
/// Journal body text under `body` (decrypted server-side).
@override final  String body;
/// Optional entry title under `title`; `null` for entries saved without
/// one or created before titles existed. Preserved as `null`, never
/// coerced to an empty string — the UI decides the display fallback.
@override final  String? title;
/// Server-owned creation moment under `entryTimestamp`, ISO-8601.
@override final  DateTime entryTimestamp;
/// Row creation timestamp under `createdAt`, ISO-8601.
@override final  DateTime createdAt;
/// Row last-update timestamp under `updatedAt`, ISO-8601.
@override final  DateTime updatedAt;

/// Create a copy of JournalEntryResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JournalEntryResponseCopyWith<_JournalEntryResponse> get copyWith => __$JournalEntryResponseCopyWithImpl<_JournalEntryResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JournalEntryResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JournalEntryResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.calendarDayId, calendarDayId) || other.calendarDayId == calendarDayId)&&(identical(other.body, body) || other.body == body)&&(identical(other.title, title) || other.title == title)&&(identical(other.entryTimestamp, entryTimestamp) || other.entryTimestamp == entryTimestamp)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,calendarDayId,body,title,entryTimestamp,createdAt,updatedAt);
}

@override
String toString() {
    return 'JournalEntryResponse(id: $id, calendarDayId: $calendarDayId, body: $body, title: $title, entryTimestamp: $entryTimestamp, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$JournalEntryResponseCopyWith<$Res> implements $JournalEntryResponseCopyWith<$Res> {
  factory _$JournalEntryResponseCopyWith(_JournalEntryResponse value, $Res Function(_JournalEntryResponse) _then) = __$JournalEntryResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String calendarDayId, String body, String? title, DateTime entryTimestamp, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class __$JournalEntryResponseCopyWithImpl<$Res>
    implements _$JournalEntryResponseCopyWith<$Res> {
  __$JournalEntryResponseCopyWithImpl(this._self, this._then);

  final _JournalEntryResponse _self;
  final $Res Function(_JournalEntryResponse) _then;

/// Create a copy of JournalEntryResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? calendarDayId = null,Object? body = null,Object? title = freezed,Object? entryTimestamp = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_JournalEntryResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,calendarDayId: null == calendarDayId ? _self.calendarDayId : calendarDayId // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,entryTimestamp: null == entryTimestamp ? _self.entryTimestamp : entryTimestamp // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
