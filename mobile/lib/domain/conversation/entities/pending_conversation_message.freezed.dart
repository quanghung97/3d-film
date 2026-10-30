// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pending_conversation_message.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PendingConversationMessage {

 String get clientMessageId; String get content; DateTime get createdAt;/// The passage the question quotes from a transit's reading, if any.
 String? get quote;
/// Create a copy of PendingConversationMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingConversationMessageCopyWith<PendingConversationMessage> get copyWith => _$PendingConversationMessageCopyWithImpl<PendingConversationMessage>(this as PendingConversationMessage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PendingConversationMessage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingConversationMessage&&(identical(other.clientMessageId, _this.clientMessageId) || other.clientMessageId == _this.clientMessageId)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.quote, _this.quote) || other.quote == _this.quote));
}


@override
int get hashCode {
  final _this = this as PendingConversationMessage;
  return Object.hash(runtimeType,_this.clientMessageId,_this.content,_this.createdAt,_this.quote);
}

@override
String toString() {
  final _this = this as PendingConversationMessage;
  return 'PendingConversationMessage(clientMessageId: ${_this.clientMessageId}, content: ${_this.content}, createdAt: ${_this.createdAt}, quote: ${_this.quote})';
}


}

/// @nodoc
abstract mixin class $PendingConversationMessageCopyWith<$Res>  {
  factory $PendingConversationMessageCopyWith(PendingConversationMessage value, $Res Function(PendingConversationMessage) _then) = _$PendingConversationMessageCopyWithImpl;
@useResult
$Res call({
 String clientMessageId, String content, DateTime createdAt, String? quote
});




}
/// @nodoc
class _$PendingConversationMessageCopyWithImpl<$Res>
    implements $PendingConversationMessageCopyWith<$Res> {
  _$PendingConversationMessageCopyWithImpl(this._self, this._then);

  final PendingConversationMessage _self;
  final $Res Function(PendingConversationMessage) _then;

/// Create a copy of PendingConversationMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clientMessageId = null,Object? content = null,Object? createdAt = null,Object? quote = freezed,}) {
  return _then(PendingConversationMessage(
clientMessageId: null == clientMessageId ? _self.clientMessageId : clientMessageId // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,quote: freezed == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PendingConversationMessage].
extension PendingConversationMessagePatterns on PendingConversationMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PendingConversationMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PendingConversationMessage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PendingConversationMessage value)  $default,){
final _that = this;
switch (_that) {
case _PendingConversationMessage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PendingConversationMessage value)?  $default,){
final _that = this;
switch (_that) {
case _PendingConversationMessage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String clientMessageId,  String content,  DateTime createdAt,  String? quote)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PendingConversationMessage() when $default != null:
return $default(_that.clientMessageId,_that.content,_that.createdAt,_that.quote);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String clientMessageId,  String content,  DateTime createdAt,  String? quote)  $default,) {final _that = this;
switch (_that) {
case _PendingConversationMessage():
return $default(_that.clientMessageId,_that.content,_that.createdAt,_that.quote);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String clientMessageId,  String content,  DateTime createdAt,  String? quote)?  $default,) {final _that = this;
switch (_that) {
case _PendingConversationMessage() when $default != null:
return $default(_that.clientMessageId,_that.content,_that.createdAt,_that.quote);case _:
  return null;

}
}

}

/// @nodoc


class _PendingConversationMessage implements PendingConversationMessage {
  const _PendingConversationMessage({required this.clientMessageId, required this.content, required this.createdAt, this.quote});
  

@override final  String clientMessageId;
@override final  String content;
@override final  DateTime createdAt;
/// The passage the question quotes from a transit's reading, if any.
@override final  String? quote;

/// Create a copy of PendingConversationMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PendingConversationMessageCopyWith<_PendingConversationMessage> get copyWith => __$PendingConversationMessageCopyWithImpl<_PendingConversationMessage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PendingConversationMessage&&(identical(other.clientMessageId, clientMessageId) || other.clientMessageId == clientMessageId)&&(identical(other.content, content) || other.content == content)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.quote, quote) || other.quote == quote));
}


@override
int get hashCode {
    return Object.hash(runtimeType,clientMessageId,content,createdAt,quote);
}

@override
String toString() {
    return 'PendingConversationMessage(clientMessageId: $clientMessageId, content: $content, createdAt: $createdAt, quote: $quote)';
}


}

/// @nodoc
abstract mixin class _$PendingConversationMessageCopyWith<$Res> implements $PendingConversationMessageCopyWith<$Res> {
  factory _$PendingConversationMessageCopyWith(_PendingConversationMessage value, $Res Function(_PendingConversationMessage) _then) = __$PendingConversationMessageCopyWithImpl;
@override @useResult
$Res call({
 String clientMessageId, String content, DateTime createdAt, String? quote
});




}
/// @nodoc
class __$PendingConversationMessageCopyWithImpl<$Res>
    implements _$PendingConversationMessageCopyWith<$Res> {
  __$PendingConversationMessageCopyWithImpl(this._self, this._then);

  final _PendingConversationMessage _self;
  final $Res Function(_PendingConversationMessage) _then;

/// Create a copy of PendingConversationMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clientMessageId = null,Object? content = null,Object? createdAt = null,Object? quote = freezed,}) {
  return _then(_PendingConversationMessage(
clientMessageId: null == clientMessageId ? _self.clientMessageId : clientMessageId // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,quote: freezed == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
