// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_journal_entry_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateJournalEntryRequest {

/// Journal body text under `body` (encrypted at rest server-side).
 String get body;/// Optional entry title under `title`; the key is omitted entirely when
/// null so the backend keeps its own "no title" default rather than
/// receiving an explicit empty/null value.
@JsonKey(includeIfNull: false) String? get title;
/// Create a copy of CreateJournalEntryRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateJournalEntryRequestCopyWith<CreateJournalEntryRequest> get copyWith => _$CreateJournalEntryRequestCopyWithImpl<CreateJournalEntryRequest>(this as CreateJournalEntryRequest, _$identity);

  /// Serializes this CreateJournalEntryRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CreateJournalEntryRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateJournalEntryRequest&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.title, _this.title) || other.title == _this.title));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CreateJournalEntryRequest;
  return Object.hash(runtimeType,_this.body,_this.title);
}

@override
String toString() {
  final _this = this as CreateJournalEntryRequest;
  return 'CreateJournalEntryRequest(body: ${_this.body}, title: ${_this.title})';
}


}

/// @nodoc
abstract mixin class $CreateJournalEntryRequestCopyWith<$Res>  {
  factory $CreateJournalEntryRequestCopyWith(CreateJournalEntryRequest value, $Res Function(CreateJournalEntryRequest) _then) = _$CreateJournalEntryRequestCopyWithImpl;
@useResult
$Res call({
 String body,@JsonKey(includeIfNull: false) String? title
});




}
/// @nodoc
class _$CreateJournalEntryRequestCopyWithImpl<$Res>
    implements $CreateJournalEntryRequestCopyWith<$Res> {
  _$CreateJournalEntryRequestCopyWithImpl(this._self, this._then);

  final CreateJournalEntryRequest _self;
  final $Res Function(CreateJournalEntryRequest) _then;

/// Create a copy of CreateJournalEntryRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? body = null,Object? title = freezed,}) {
  return _then(CreateJournalEntryRequest(
body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateJournalEntryRequest].
extension CreateJournalEntryRequestPatterns on CreateJournalEntryRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateJournalEntryRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateJournalEntryRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateJournalEntryRequest value)  $default,){
final _that = this;
switch (_that) {
case _CreateJournalEntryRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateJournalEntryRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CreateJournalEntryRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String body, @JsonKey(includeIfNull: false)  String? title)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateJournalEntryRequest() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String body, @JsonKey(includeIfNull: false)  String? title)  $default,) {final _that = this;
switch (_that) {
case _CreateJournalEntryRequest():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String body, @JsonKey(includeIfNull: false)  String? title)?  $default,) {final _that = this;
switch (_that) {
case _CreateJournalEntryRequest() when $default != null:
return $default(_that.body,_that.title);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateJournalEntryRequest implements CreateJournalEntryRequest {
  const _CreateJournalEntryRequest({required this.body, @JsonKey(includeIfNull: false) this.title});
  factory _CreateJournalEntryRequest.fromJson(Map<String, dynamic> json) => _$CreateJournalEntryRequestFromJson(json);

/// Journal body text under `body` (encrypted at rest server-side).
@override final  String body;
/// Optional entry title under `title`; the key is omitted entirely when
/// null so the backend keeps its own "no title" default rather than
/// receiving an explicit empty/null value.
@override@JsonKey(includeIfNull: false) final  String? title;

/// Create a copy of CreateJournalEntryRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateJournalEntryRequestCopyWith<_CreateJournalEntryRequest> get copyWith => __$CreateJournalEntryRequestCopyWithImpl<_CreateJournalEntryRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateJournalEntryRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateJournalEntryRequest&&(identical(other.body, body) || other.body == body)&&(identical(other.title, title) || other.title == title));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,body,title);
}

@override
String toString() {
    return 'CreateJournalEntryRequest(body: $body, title: $title)';
}


}

/// @nodoc
abstract mixin class _$CreateJournalEntryRequestCopyWith<$Res> implements $CreateJournalEntryRequestCopyWith<$Res> {
  factory _$CreateJournalEntryRequestCopyWith(_CreateJournalEntryRequest value, $Res Function(_CreateJournalEntryRequest) _then) = __$CreateJournalEntryRequestCopyWithImpl;
@override @useResult
$Res call({
 String body,@JsonKey(includeIfNull: false) String? title
});




}
/// @nodoc
class __$CreateJournalEntryRequestCopyWithImpl<$Res>
    implements _$CreateJournalEntryRequestCopyWith<$Res> {
  __$CreateJournalEntryRequestCopyWithImpl(this._self, this._then);

  final _CreateJournalEntryRequest _self;
  final $Res Function(_CreateJournalEntryRequest) _then;

/// Create a copy of CreateJournalEntryRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? body = null,Object? title = freezed,}) {
  return _then(_CreateJournalEntryRequest(
body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
