// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_message_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConversationMessagePage {

/// Messages in chronological display order.
 List<ConversationMessage> get messages;/// Cursor identifying the first returned message, when present.
 String? get startCursor;/// Cursor used to request the next older page.
 String? get endCursor;/// Whether the backend has another older page after [endCursor].
 bool get hasNextPage;/// Whether the page has a previous cursor in server terms.
 bool get hasPreviousPage;
/// Create a copy of ConversationMessagePage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationMessagePageCopyWith<ConversationMessagePage> get copyWith => _$ConversationMessagePageCopyWithImpl<ConversationMessagePage>(this as ConversationMessagePage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ConversationMessagePage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationMessagePage&&const DeepCollectionEquality().equals(other.messages, _this.messages)&&(identical(other.startCursor, _this.startCursor) || other.startCursor == _this.startCursor)&&(identical(other.endCursor, _this.endCursor) || other.endCursor == _this.endCursor)&&(identical(other.hasNextPage, _this.hasNextPage) || other.hasNextPage == _this.hasNextPage)&&(identical(other.hasPreviousPage, _this.hasPreviousPage) || other.hasPreviousPage == _this.hasPreviousPage));
}


@override
int get hashCode {
  final _this = this as ConversationMessagePage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.messages),_this.startCursor,_this.endCursor,_this.hasNextPage,_this.hasPreviousPage);
}

@override
String toString() {
  final _this = this as ConversationMessagePage;
  return 'ConversationMessagePage(messages: ${_this.messages}, startCursor: ${_this.startCursor}, endCursor: ${_this.endCursor}, hasNextPage: ${_this.hasNextPage}, hasPreviousPage: ${_this.hasPreviousPage})';
}


}

/// @nodoc
abstract mixin class $ConversationMessagePageCopyWith<$Res>  {
  factory $ConversationMessagePageCopyWith(ConversationMessagePage value, $Res Function(ConversationMessagePage) _then) = _$ConversationMessagePageCopyWithImpl;
@useResult
$Res call({
 List<ConversationMessage> messages, String? startCursor, String? endCursor, bool hasNextPage, bool hasPreviousPage
});




}
/// @nodoc
class _$ConversationMessagePageCopyWithImpl<$Res>
    implements $ConversationMessagePageCopyWith<$Res> {
  _$ConversationMessagePageCopyWithImpl(this._self, this._then);

  final ConversationMessagePage _self;
  final $Res Function(ConversationMessagePage) _then;

/// Create a copy of ConversationMessagePage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? messages = null,Object? startCursor = freezed,Object? endCursor = freezed,Object? hasNextPage = null,Object? hasPreviousPage = null,}) {
  return _then(ConversationMessagePage(
messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as List<ConversationMessage>,startCursor: freezed == startCursor ? _self.startCursor : startCursor // ignore: cast_nullable_to_non_nullable
as String?,endCursor: freezed == endCursor ? _self.endCursor : endCursor // ignore: cast_nullable_to_non_nullable
as String?,hasNextPage: null == hasNextPage ? _self.hasNextPage : hasNextPage // ignore: cast_nullable_to_non_nullable
as bool,hasPreviousPage: null == hasPreviousPage ? _self.hasPreviousPage : hasPreviousPage // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ConversationMessagePage].
extension ConversationMessagePagePatterns on ConversationMessagePage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationMessagePage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationMessagePage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationMessagePage value)  $default,){
final _that = this;
switch (_that) {
case _ConversationMessagePage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationMessagePage value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationMessagePage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ConversationMessage> messages,  String? startCursor,  String? endCursor,  bool hasNextPage,  bool hasPreviousPage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationMessagePage() when $default != null:
return $default(_that.messages,_that.startCursor,_that.endCursor,_that.hasNextPage,_that.hasPreviousPage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ConversationMessage> messages,  String? startCursor,  String? endCursor,  bool hasNextPage,  bool hasPreviousPage)  $default,) {final _that = this;
switch (_that) {
case _ConversationMessagePage():
return $default(_that.messages,_that.startCursor,_that.endCursor,_that.hasNextPage,_that.hasPreviousPage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ConversationMessage> messages,  String? startCursor,  String? endCursor,  bool hasNextPage,  bool hasPreviousPage)?  $default,) {final _that = this;
switch (_that) {
case _ConversationMessagePage() when $default != null:
return $default(_that.messages,_that.startCursor,_that.endCursor,_that.hasNextPage,_that.hasPreviousPage);case _:
  return null;

}
}

}

/// @nodoc


class _ConversationMessagePage implements ConversationMessagePage {
  const _ConversationMessagePage({required  List<ConversationMessage> messages, required this.startCursor, required this.endCursor, required this.hasNextPage, required this.hasPreviousPage}): _messages = messages;
  

/// Messages in chronological display order.
 final  List<ConversationMessage> _messages;
/// Messages in chronological display order.
@override List<ConversationMessage> get messages {
  if (_messages is EqualUnmodifiableListView) return _messages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_messages);
}

/// Cursor identifying the first returned message, when present.
@override final  String? startCursor;
/// Cursor used to request the next older page.
@override final  String? endCursor;
/// Whether the backend has another older page after [endCursor].
@override final  bool hasNextPage;
/// Whether the page has a previous cursor in server terms.
@override final  bool hasPreviousPage;

/// Create a copy of ConversationMessagePage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationMessagePageCopyWith<_ConversationMessagePage> get copyWith => __$ConversationMessagePageCopyWithImpl<_ConversationMessagePage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationMessagePage&&const DeepCollectionEquality().equals(other.messages, _messages)&&(identical(other.startCursor, startCursor) || other.startCursor == startCursor)&&(identical(other.endCursor, endCursor) || other.endCursor == endCursor)&&(identical(other.hasNextPage, hasNextPage) || other.hasNextPage == hasNextPage)&&(identical(other.hasPreviousPage, hasPreviousPage) || other.hasPreviousPage == hasPreviousPage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_messages),startCursor,endCursor,hasNextPage,hasPreviousPage);
}

@override
String toString() {
    return 'ConversationMessagePage(messages: $messages, startCursor: $startCursor, endCursor: $endCursor, hasNextPage: $hasNextPage, hasPreviousPage: $hasPreviousPage)';
}


}

/// @nodoc
abstract mixin class _$ConversationMessagePageCopyWith<$Res> implements $ConversationMessagePageCopyWith<$Res> {
  factory _$ConversationMessagePageCopyWith(_ConversationMessagePage value, $Res Function(_ConversationMessagePage) _then) = __$ConversationMessagePageCopyWithImpl;
@override @useResult
$Res call({
 List<ConversationMessage> messages, String? startCursor, String? endCursor, bool hasNextPage, bool hasPreviousPage
});




}
/// @nodoc
class __$ConversationMessagePageCopyWithImpl<$Res>
    implements _$ConversationMessagePageCopyWith<$Res> {
  __$ConversationMessagePageCopyWithImpl(this._self, this._then);

  final _ConversationMessagePage _self;
  final $Res Function(_ConversationMessagePage) _then;

/// Create a copy of ConversationMessagePage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? messages = null,Object? startCursor = freezed,Object? endCursor = freezed,Object? hasNextPage = null,Object? hasPreviousPage = null,}) {
  return _then(_ConversationMessagePage(
messages: null == messages ? _self._messages : messages // ignore: cast_nullable_to_non_nullable
as List<ConversationMessage>,startCursor: freezed == startCursor ? _self.startCursor : startCursor // ignore: cast_nullable_to_non_nullable
as String?,endCursor: freezed == endCursor ? _self.endCursor : endCursor // ignore: cast_nullable_to_non_nullable
as String?,hasNextPage: null == hasNextPage ? _self.hasNextPage : hasNextPage // ignore: cast_nullable_to_non_nullable
as bool,hasPreviousPage: null == hasPreviousPage ? _self.hasPreviousPage : hasPreviousPage // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
