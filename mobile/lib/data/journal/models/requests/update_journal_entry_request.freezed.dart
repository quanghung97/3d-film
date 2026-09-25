// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_journal_entry_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateJournalEntryRequest {

/// Updated journal body text under `body`.
 String get body;/// Updated entry title under `title`; `null` clears the stored title.
 String? get title;
/// Create a copy of UpdateJournalEntryRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateJournalEntryRequestCopyWith<UpdateJournalEntryRequest> get copyWith => _$UpdateJournalEntryRequestCopyWithImpl<UpdateJournalEntryRequest>(this as UpdateJournalEntryRequest, _$identity);

  /// Serializes this UpdateJournalEntryRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpdateJournalEntryRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateJournalEntryRequest&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.title, _this.title) || other.title == _this.title));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpdateJournalEntryRequest;
  return Object.hash(runtimeType,_this.body,_this.title);
}

@override
String toString() {
  final _this = this as UpdateJournalEntryRequest;
  return 'UpdateJournalEntryRequest(body: ${_this.body}, title: ${_this.title})';
}


}

/// @nodoc
abstract mixin class $UpdateJournalEntryRequestCopyWith<$Res>  {
  factory $UpdateJournalEntryRequestCopyWith(UpdateJournalEntryRequest value, $Res Function(UpdateJournalEntryRequest) _then) = _$UpdateJournalEntryRequestCopyWithImpl;
@useResult
$Res call({
 String body, String? title
});




}
/// @nodoc
class _$UpdateJournalEntryRequestCopyWithImpl<$Res>
    implements $UpdateJournalEntryRequestCopyWith<$Res> {
  _$UpdateJournalEntryRequestCopyWithImpl(this._self, this._then);

  final UpdateJournalEntryRequest _self;
  final $Res Function(UpdateJournalEntryRequest) _then;

/// Create a copy of UpdateJournalEntryRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? body = null,Object? title = freezed,}) {
  return _then(UpdateJournalEntryRequest(
body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UpdateJournalEntryRequest].
extension UpdateJournalEntryRequestPatterns on UpdateJournalEntryRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateJournalEntryRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateJournalEntryRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateJournalEntryRequest value)  $default,){
final _that = this;
switch (_that) {
case _UpdateJournalEntryRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateJournalEntryRequest value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateJournalEntryRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String body,  String? title)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdateJournalEntryRequest() when $default != null:
return $default(_that.body,_that.title);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String body,  String? title)  $default,) {final _that = this;
switch (_that) {
case _UpdateJournalEntryRequest():
return $default(_that.body,_that.title);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String body,  String? title)?  $default,) {final _that = this;
switch (_that) {
case _UpdateJournalEntryRequest() when $default != null:
return $default(_that.body,_that.title);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpdateJournalEntryRequest implements UpdateJournalEntryRequest {
  const _UpdateJournalEntryRequest({required this.body, required this.title});
  factory _UpdateJournalEntryRequest.fromJson(Map<String, dynamic> json) => _$UpdateJournalEntryRequestFromJson(json);

/// Updated journal body text under `body`.
@override final  String body;
/// Updated entry title under `title`; `null` clears the stored title.
@override final  String? title;

/// Create a copy of UpdateJournalEntryRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateJournalEntryRequestCopyWith<_UpdateJournalEntryRequest> get copyWith => __$UpdateJournalEntryRequestCopyWithImpl<_UpdateJournalEntryRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateJournalEntryRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateJournalEntryRequest&&(identical(other.body, body) || other.body == body)&&(identical(other.title, title) || other.title == title));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,body,title);
}

@override
String toString() {
    return 'UpdateJournalEntryRequest(body: $body, title: $title)';
}


}

/// @nodoc
abstract mixin class _$UpdateJournalEntryRequestCopyWith<$Res> implements $UpdateJournalEntryRequestCopyWith<$Res> {
  factory _$UpdateJournalEntryRequestCopyWith(_UpdateJournalEntryRequest value, $Res Function(_UpdateJournalEntryRequest) _then) = __$UpdateJournalEntryRequestCopyWithImpl;
@override @useResult
$Res call({
 String body, String? title
});




}
/// @nodoc
class __$UpdateJournalEntryRequestCopyWithImpl<$Res>
    implements _$UpdateJournalEntryRequestCopyWith<$Res> {
  __$UpdateJournalEntryRequestCopyWithImpl(this._self, this._then);

  final _UpdateJournalEntryRequest _self;
  final $Res Function(_UpdateJournalEntryRequest) _then;

/// Create a copy of UpdateJournalEntryRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? body = null,Object? title = freezed,}) {
  return _then(_UpdateJournalEntryRequest(
body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
