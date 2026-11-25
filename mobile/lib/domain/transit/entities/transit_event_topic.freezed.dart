// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transit_event_topic.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransitEventTopic {

/// Stable identifier for this topic within the transit card.
 String get topicId;/// Short label used to identify the topic in detail navigation.
 String get label;/// Editorial heading shown when this topic is selected.
 String get title;/// Story written for this topic.
 String get narrative;/// Suggested question for starting a conversation about this topic.
 String get chatQuestion;
/// Create a copy of TransitEventTopic
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitEventTopicCopyWith<TransitEventTopic> get copyWith => _$TransitEventTopicCopyWithImpl<TransitEventTopic>(this as TransitEventTopic, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransitEventTopic;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitEventTopic&&(identical(other.topicId, _this.topicId) || other.topicId == _this.topicId)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.narrative, _this.narrative) || other.narrative == _this.narrative)&&(identical(other.chatQuestion, _this.chatQuestion) || other.chatQuestion == _this.chatQuestion));
}


@override
int get hashCode {
  final _this = this as TransitEventTopic;
  return Object.hash(runtimeType,_this.topicId,_this.label,_this.title,_this.narrative,_this.chatQuestion);
}

@override
String toString() {
  final _this = this as TransitEventTopic;
  return 'TransitEventTopic(topicId: ${_this.topicId}, label: ${_this.label}, title: ${_this.title}, narrative: ${_this.narrative}, chatQuestion: ${_this.chatQuestion})';
}


}

/// @nodoc
abstract mixin class $TransitEventTopicCopyWith<$Res>  {
  factory $TransitEventTopicCopyWith(TransitEventTopic value, $Res Function(TransitEventTopic) _then) = _$TransitEventTopicCopyWithImpl;
@useResult
$Res call({
 String topicId, String label, String title, String narrative, String chatQuestion
});




}
/// @nodoc
class _$TransitEventTopicCopyWithImpl<$Res>
    implements $TransitEventTopicCopyWith<$Res> {
  _$TransitEventTopicCopyWithImpl(this._self, this._then);

  final TransitEventTopic _self;
  final $Res Function(TransitEventTopic) _then;

/// Create a copy of TransitEventTopic
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? topicId = null,Object? label = null,Object? title = null,Object? narrative = null,Object? chatQuestion = null,}) {
  return _then(TransitEventTopic(
topicId: null == topicId ? _self.topicId : topicId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,narrative: null == narrative ? _self.narrative : narrative // ignore: cast_nullable_to_non_nullable
as String,chatQuestion: null == chatQuestion ? _self.chatQuestion : chatQuestion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TransitEventTopic].
extension TransitEventTopicPatterns on TransitEventTopic {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransitEventTopic value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransitEventTopic() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransitEventTopic value)  $default,){
final _that = this;
switch (_that) {
case _TransitEventTopic():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransitEventTopic value)?  $default,){
final _that = this;
switch (_that) {
case _TransitEventTopic() when $default != null:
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
case _TransitEventTopic() when $default != null:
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
case _TransitEventTopic():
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
case _TransitEventTopic() when $default != null:
return $default(_that.topicId,_that.label,_that.title,_that.narrative,_that.chatQuestion);case _:
  return null;

}
}

}

/// @nodoc


class _TransitEventTopic implements TransitEventTopic {
  const _TransitEventTopic({required this.topicId, required this.label, required this.title, required this.narrative, required this.chatQuestion});


/// Stable identifier for this topic within the transit card.
@override final  String topicId;
/// Short label used to identify the topic in detail navigation.
@override final  String label;
/// Editorial heading shown when this topic is selected.
@override final  String title;
/// Story written for this topic.
@override final  String narrative;
/// Suggested question for starting a conversation about this topic.
@override final  String chatQuestion;

/// Create a copy of TransitEventTopic
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransitEventTopicCopyWith<_TransitEventTopic> get copyWith => __$TransitEventTopicCopyWithImpl<_TransitEventTopic>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitEventTopic&&(identical(other.topicId, topicId) || other.topicId == topicId)&&(identical(other.label, label) || other.label == label)&&(identical(other.title, title) || other.title == title)&&(identical(other.narrative, narrative) || other.narrative == narrative)&&(identical(other.chatQuestion, chatQuestion) || other.chatQuestion == chatQuestion));
}


@override
int get hashCode {
    return Object.hash(runtimeType,topicId,label,title,narrative,chatQuestion);
}

@override
String toString() {
    return 'TransitEventTopic(topicId: $topicId, label: $label, title: $title, narrative: $narrative, chatQuestion: $chatQuestion)';
}


}

/// @nodoc
abstract mixin class _$TransitEventTopicCopyWith<$Res> implements $TransitEventTopicCopyWith<$Res> {
  factory _$TransitEventTopicCopyWith(_TransitEventTopic value, $Res Function(_TransitEventTopic) _then) = __$TransitEventTopicCopyWithImpl;
@override @useResult
$Res call({
 String topicId, String label, String title, String narrative, String chatQuestion
});




}
/// @nodoc
class __$TransitEventTopicCopyWithImpl<$Res>
    implements _$TransitEventTopicCopyWith<$Res> {
  __$TransitEventTopicCopyWithImpl(this._self, this._then);

  final _TransitEventTopic _self;
  final $Res Function(_TransitEventTopic) _then;

/// Create a copy of TransitEventTopic
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? topicId = null,Object? label = null,Object? title = null,Object? narrative = null,Object? chatQuestion = null,}) {
  return _then(_TransitEventTopic(
topicId: null == topicId ? _self.topicId : topicId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,narrative: null == narrative ? _self.narrative : narrative // ignore: cast_nullable_to_non_nullable
as String,chatQuestion: null == chatQuestion ? _self.chatQuestion : chatQuestion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
