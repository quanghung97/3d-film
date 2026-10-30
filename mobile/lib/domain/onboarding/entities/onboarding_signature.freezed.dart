// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'onboarding_signature.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OnboardingSignature {

/// Stable backend identifier of the signature.
 String get id;/// Markdown reading (a heading plus Strengths and Challenges bullets) or
/// legacy plain text. Never truncated or rewritten.
 String get insight;/// Plain-text follow-up question, at most 500 characters.
 String get question;
/// Create a copy of OnboardingSignature
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingSignatureCopyWith<OnboardingSignature> get copyWith => _$OnboardingSignatureCopyWithImpl<OnboardingSignature>(this as OnboardingSignature, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OnboardingSignature;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingSignature&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.insight, _this.insight) || other.insight == _this.insight)&&(identical(other.question, _this.question) || other.question == _this.question));
}


@override
int get hashCode {
  final _this = this as OnboardingSignature;
  return Object.hash(runtimeType,_this.id,_this.insight,_this.question);
}

@override
String toString() {
  final _this = this as OnboardingSignature;
  return 'OnboardingSignature(id: ${_this.id}, insight: ${_this.insight}, question: ${_this.question})';
}


}

/// @nodoc
abstract mixin class $OnboardingSignatureCopyWith<$Res>  {
  factory $OnboardingSignatureCopyWith(OnboardingSignature value, $Res Function(OnboardingSignature) _then) = _$OnboardingSignatureCopyWithImpl;
@useResult
$Res call({
 String id, String insight, String question
});




}
/// @nodoc
class _$OnboardingSignatureCopyWithImpl<$Res>
    implements $OnboardingSignatureCopyWith<$Res> {
  _$OnboardingSignatureCopyWithImpl(this._self, this._then);

  final OnboardingSignature _self;
  final $Res Function(OnboardingSignature) _then;

/// Create a copy of OnboardingSignature
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? insight = null,Object? question = null,}) {
  return _then(OnboardingSignature(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,insight: null == insight ? _self.insight : insight // ignore: cast_nullable_to_non_nullable
as String,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [OnboardingSignature].
extension OnboardingSignaturePatterns on OnboardingSignature {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OnboardingSignature value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OnboardingSignature() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OnboardingSignature value)  $default,){
final _that = this;
switch (_that) {
case _OnboardingSignature():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OnboardingSignature value)?  $default,){
final _that = this;
switch (_that) {
case _OnboardingSignature() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String insight,  String question)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OnboardingSignature() when $default != null:
return $default(_that.id,_that.insight,_that.question);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String insight,  String question)  $default,) {final _that = this;
switch (_that) {
case _OnboardingSignature():
return $default(_that.id,_that.insight,_that.question);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String insight,  String question)?  $default,) {final _that = this;
switch (_that) {
case _OnboardingSignature() when $default != null:
return $default(_that.id,_that.insight,_that.question);case _:
  return null;

}
}

}

/// @nodoc


class _OnboardingSignature implements OnboardingSignature {
  const _OnboardingSignature({required this.id, required this.insight, required this.question});
  

/// Stable backend identifier of the signature.
@override final  String id;
/// Markdown reading (a heading plus Strengths and Challenges bullets) or
/// legacy plain text. Never truncated or rewritten.
@override final  String insight;
/// Plain-text follow-up question, at most 500 characters.
@override final  String question;

/// Create a copy of OnboardingSignature
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OnboardingSignatureCopyWith<_OnboardingSignature> get copyWith => __$OnboardingSignatureCopyWithImpl<_OnboardingSignature>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingSignature&&(identical(other.id, id) || other.id == id)&&(identical(other.insight, insight) || other.insight == insight)&&(identical(other.question, question) || other.question == question));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,insight,question);
}

@override
String toString() {
    return 'OnboardingSignature(id: $id, insight: $insight, question: $question)';
}


}

/// @nodoc
abstract mixin class _$OnboardingSignatureCopyWith<$Res> implements $OnboardingSignatureCopyWith<$Res> {
  factory _$OnboardingSignatureCopyWith(_OnboardingSignature value, $Res Function(_OnboardingSignature) _then) = __$OnboardingSignatureCopyWithImpl;
@override @useResult
$Res call({
 String id, String insight, String question
});




}
/// @nodoc
class __$OnboardingSignatureCopyWithImpl<$Res>
    implements _$OnboardingSignatureCopyWith<$Res> {
  __$OnboardingSignatureCopyWithImpl(this._self, this._then);

  final _OnboardingSignature _self;
  final $Res Function(_OnboardingSignature) _then;

/// Create a copy of OnboardingSignature
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? insight = null,Object? question = null,}) {
  return _then(_OnboardingSignature(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,insight: null == insight ? _self.insight : insight // ignore: cast_nullable_to_non_nullable
as String,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
