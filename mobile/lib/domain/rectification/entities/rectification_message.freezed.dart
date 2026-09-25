// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rectification_message.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RectificationMessage {

/// Stable message identifier.
///
/// For persisted turns this is the backend event id.
/// For optimistic user/assistant turns this is a stable local id.
 String get id;/// Plain user answer or assistant markdown content.
 String get content;/// Whether the user or assistant authored this turn.
 RectificationMessageAuthor get author;/// Turn timestamp.
 DateTime get createdAt;/// Whether this assistant turn is still receiving stream deltas.
 bool get isStreaming;/// Delivery state of a user-authored message.
///
/// Backend/persisted messages default to [sent].
 MessageDeliveryStatus get deliveryStatus;
/// Create a copy of RectificationMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationMessageCopyWith<RectificationMessage> get copyWith => _$RectificationMessageCopyWithImpl<RectificationMessage>(this as RectificationMessage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RectificationMessage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationMessage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.author, _this.author) || other.author == _this.author)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.isStreaming, _this.isStreaming) || other.isStreaming == _this.isStreaming)&&(identical(other.deliveryStatus, _this.deliveryStatus) || other.deliveryStatus == _this.deliveryStatus));
}


@override
int get hashCode {
  final _this = this as RectificationMessage;
  return Object.hash(runtimeType,_this.id,_this.content,_this.author,_this.createdAt,_this.isStreaming,_this.deliveryStatus);
}

@override
String toString() {
  final _this = this as RectificationMessage;
  return 'RectificationMessage(id: ${_this.id}, content: ${_this.content}, author: ${_this.author}, createdAt: ${_this.createdAt}, isStreaming: ${_this.isStreaming}, deliveryStatus: ${_this.deliveryStatus})';
}


}

/// @nodoc
abstract mixin class $RectificationMessageCopyWith<$Res>  {
  factory $RectificationMessageCopyWith(RectificationMessage value, $Res Function(RectificationMessage) _then) = _$RectificationMessageCopyWithImpl;
@useResult
$Res call({
 String id, String content, RectificationMessageAuthor author, DateTime createdAt, bool isStreaming, MessageDeliveryStatus deliveryStatus
});




}
/// @nodoc
class _$RectificationMessageCopyWithImpl<$Res>
    implements $RectificationMessageCopyWith<$Res> {
  _$RectificationMessageCopyWithImpl(this._self, this._then);

  final RectificationMessage _self;
  final $Res Function(RectificationMessage) _then;

/// Create a copy of RectificationMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? content = null,Object? author = null,Object? createdAt = null,Object? isStreaming = null,Object? deliveryStatus = null,}) {
  return _then(RectificationMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as RectificationMessageAuthor,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,isStreaming: null == isStreaming ? _self.isStreaming : isStreaming // ignore: cast_nullable_to_non_nullable
as bool,deliveryStatus: null == deliveryStatus ? _self.deliveryStatus : deliveryStatus // ignore: cast_nullable_to_non_nullable
as MessageDeliveryStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [RectificationMessage].
extension RectificationMessagePatterns on RectificationMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RectificationMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RectificationMessage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RectificationMessage value)  $default,){
final _that = this;
switch (_that) {
case _RectificationMessage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RectificationMessage value)?  $default,){
final _that = this;
switch (_that) {
case _RectificationMessage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String content,  RectificationMessageAuthor author,  DateTime createdAt,  bool isStreaming,  MessageDeliveryStatus deliveryStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RectificationMessage() when $default != null:
return $default(_that.id,_that.content,_that.author,_that.createdAt,_that.isStreaming,_that.deliveryStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String content,  RectificationMessageAuthor author,  DateTime createdAt,  bool isStreaming,  MessageDeliveryStatus deliveryStatus)  $default,) {final _that = this;
switch (_that) {
case _RectificationMessage():
return $default(_that.id,_that.content,_that.author,_that.createdAt,_that.isStreaming,_that.deliveryStatus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String content,  RectificationMessageAuthor author,  DateTime createdAt,  bool isStreaming,  MessageDeliveryStatus deliveryStatus)?  $default,) {final _that = this;
switch (_that) {
case _RectificationMessage() when $default != null:
return $default(_that.id,_that.content,_that.author,_that.createdAt,_that.isStreaming,_that.deliveryStatus);case _:
  return null;

}
}

}

/// @nodoc


class _RectificationMessage implements RectificationMessage {
  const _RectificationMessage({required this.id, required this.content, required this.author, required this.createdAt, this.isStreaming = false, this.deliveryStatus = MessageDeliveryStatus.sent});
  

/// Stable message identifier.
///
/// For persisted turns this is the backend event id.
/// For optimistic user/assistant turns this is a stable local id.
@override final  String id;
/// Plain user answer or assistant markdown content.
@override final  String content;
/// Whether the user or assistant authored this turn.
@override final  RectificationMessageAuthor author;
/// Turn timestamp.
@override final  DateTime createdAt;
/// Whether this assistant turn is still receiving stream deltas.
@override@JsonKey() final  bool isStreaming;
/// Delivery state of a user-authored message.
///
/// Backend/persisted messages default to [sent].
@override@JsonKey() final  MessageDeliveryStatus deliveryStatus;

/// Create a copy of RectificationMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RectificationMessageCopyWith<_RectificationMessage> get copyWith => __$RectificationMessageCopyWithImpl<_RectificationMessage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RectificationMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.content, content) || other.content == content)&&(identical(other.author, author) || other.author == author)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.isStreaming, isStreaming) || other.isStreaming == isStreaming)&&(identical(other.deliveryStatus, deliveryStatus) || other.deliveryStatus == deliveryStatus));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,content,author,createdAt,isStreaming,deliveryStatus);
}

@override
String toString() {
    return 'RectificationMessage(id: $id, content: $content, author: $author, createdAt: $createdAt, isStreaming: $isStreaming, deliveryStatus: $deliveryStatus)';
}


}

/// @nodoc
abstract mixin class _$RectificationMessageCopyWith<$Res> implements $RectificationMessageCopyWith<$Res> {
  factory _$RectificationMessageCopyWith(_RectificationMessage value, $Res Function(_RectificationMessage) _then) = __$RectificationMessageCopyWithImpl;
@override @useResult
$Res call({
 String id, String content, RectificationMessageAuthor author, DateTime createdAt, bool isStreaming, MessageDeliveryStatus deliveryStatus
});




}
/// @nodoc
class __$RectificationMessageCopyWithImpl<$Res>
    implements _$RectificationMessageCopyWith<$Res> {
  __$RectificationMessageCopyWithImpl(this._self, this._then);

  final _RectificationMessage _self;
  final $Res Function(_RectificationMessage) _then;

/// Create a copy of RectificationMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? content = null,Object? author = null,Object? createdAt = null,Object? isStreaming = null,Object? deliveryStatus = null,}) {
  return _then(_RectificationMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as RectificationMessageAuthor,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,isStreaming: null == isStreaming ? _self.isStreaming : isStreaming // ignore: cast_nullable_to_non_nullable
as bool,deliveryStatus: null == deliveryStatus ? _self.deliveryStatus : deliveryStatus // ignore: cast_nullable_to_non_nullable
as MessageDeliveryStatus,
  ));
}


}

// dart format on
