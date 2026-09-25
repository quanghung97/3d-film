// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rectification_event_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RectificationEventResponse {

/// Backend `RectificationEvent.id`.
 String get id;/// Plain user answer or assistant markdown content, under the
/// `eventText` wire key.
@JsonKey(name: 'eventText') String get content;/// Turn timestamp under `createdAt`.
 DateTime get createdAt;/// Who authored this turn, under `author`. Backend field added by the
/// A2 change; absent on rows written before it ships, so this defaults
/// to [RectificationMessageAuthor.user] until A2 is deployed.
///
/// TODO(rectification-a2): flip to `required` once A2 ships and every
/// row carries `author`.
 RectificationMessageAuthor get author;
/// Create a copy of RectificationEventResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationEventResponseCopyWith<RectificationEventResponse> get copyWith => _$RectificationEventResponseCopyWithImpl<RectificationEventResponse>(this as RectificationEventResponse, _$identity);

  /// Serializes this RectificationEventResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RectificationEventResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationEventResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.author, _this.author) || other.author == _this.author));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RectificationEventResponse;
  return Object.hash(runtimeType,_this.id,_this.content,_this.createdAt,_this.author);
}

@override
String toString() {
  final _this = this as RectificationEventResponse;
  return 'RectificationEventResponse(id: ${_this.id}, content: ${_this.content}, createdAt: ${_this.createdAt}, author: ${_this.author})';
}


}

/// @nodoc
abstract mixin class $RectificationEventResponseCopyWith<$Res>  {
  factory $RectificationEventResponseCopyWith(RectificationEventResponse value, $Res Function(RectificationEventResponse) _then) = _$RectificationEventResponseCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'eventText') String content, DateTime createdAt, RectificationMessageAuthor author
});




}
/// @nodoc
class _$RectificationEventResponseCopyWithImpl<$Res>
    implements $RectificationEventResponseCopyWith<$Res> {
  _$RectificationEventResponseCopyWithImpl(this._self, this._then);

  final RectificationEventResponse _self;
  final $Res Function(RectificationEventResponse) _then;

/// Create a copy of RectificationEventResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? content = null,Object? createdAt = null,Object? author = null,}) {
  return _then(RectificationEventResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as RectificationMessageAuthor,
  ));
}

}


/// Adds pattern-matching-related methods to [RectificationEventResponse].
extension RectificationEventResponsePatterns on RectificationEventResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RectificationEventResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RectificationEventResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RectificationEventResponse value)  $default,){
final _that = this;
switch (_that) {
case _RectificationEventResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RectificationEventResponse value)?  $default,){
final _that = this;
switch (_that) {
case _RectificationEventResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'eventText')  String content,  DateTime createdAt,  RectificationMessageAuthor author)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RectificationEventResponse() when $default != null:
return $default(_that.id,_that.content,_that.createdAt,_that.author);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'eventText')  String content,  DateTime createdAt,  RectificationMessageAuthor author)  $default,) {final _that = this;
switch (_that) {
case _RectificationEventResponse():
return $default(_that.id,_that.content,_that.createdAt,_that.author);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'eventText')  String content,  DateTime createdAt,  RectificationMessageAuthor author)?  $default,) {final _that = this;
switch (_that) {
case _RectificationEventResponse() when $default != null:
return $default(_that.id,_that.content,_that.createdAt,_that.author);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RectificationEventResponse implements RectificationEventResponse {
  const _RectificationEventResponse({required this.id, @JsonKey(name: 'eventText') required this.content, required this.createdAt, this.author = RectificationMessageAuthor.user});
  factory _RectificationEventResponse.fromJson(Map<String, dynamic> json) => _$RectificationEventResponseFromJson(json);

/// Backend `RectificationEvent.id`.
@override final  String id;
/// Plain user answer or assistant markdown content, under the
/// `eventText` wire key.
@override@JsonKey(name: 'eventText') final  String content;
/// Turn timestamp under `createdAt`.
@override final  DateTime createdAt;
/// Who authored this turn, under `author`. Backend field added by the
/// A2 change; absent on rows written before it ships, so this defaults
/// to [RectificationMessageAuthor.user] until A2 is deployed.
///
/// TODO(rectification-a2): flip to `required` once A2 ships and every
/// row carries `author`.
@override@JsonKey() final  RectificationMessageAuthor author;

/// Create a copy of RectificationEventResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RectificationEventResponseCopyWith<_RectificationEventResponse> get copyWith => __$RectificationEventResponseCopyWithImpl<_RectificationEventResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RectificationEventResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RectificationEventResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.content, content) || other.content == content)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.author, author) || other.author == author));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,content,createdAt,author);
}

@override
String toString() {
    return 'RectificationEventResponse(id: $id, content: $content, createdAt: $createdAt, author: $author)';
}


}

/// @nodoc
abstract mixin class _$RectificationEventResponseCopyWith<$Res> implements $RectificationEventResponseCopyWith<$Res> {
  factory _$RectificationEventResponseCopyWith(_RectificationEventResponse value, $Res Function(_RectificationEventResponse) _then) = __$RectificationEventResponseCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'eventText') String content, DateTime createdAt, RectificationMessageAuthor author
});




}
/// @nodoc
class __$RectificationEventResponseCopyWithImpl<$Res>
    implements _$RectificationEventResponseCopyWith<$Res> {
  __$RectificationEventResponseCopyWithImpl(this._self, this._then);

  final _RectificationEventResponse _self;
  final $Res Function(_RectificationEventResponse) _then;

/// Create a copy of RectificationEventResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? content = null,Object? createdAt = null,Object? author = null,}) {
  return _then(_RectificationEventResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as RectificationMessageAuthor,
  ));
}


}

// dart format on
