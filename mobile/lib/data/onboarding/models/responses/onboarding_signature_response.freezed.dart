// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'onboarding_signature_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OnboardingSignatureResponse {

/// Stable backend identifier of the signature.
 String get id;/// Markdown reading or legacy plain text; preserved verbatim.
 String get insight;/// Plain-text follow-up question, at most 500 characters.
 String get question;
/// Create a copy of OnboardingSignatureResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingSignatureResponseCopyWith<OnboardingSignatureResponse> get copyWith => _$OnboardingSignatureResponseCopyWithImpl<OnboardingSignatureResponse>(this as OnboardingSignatureResponse, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OnboardingSignatureResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingSignatureResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.insight, _this.insight) || other.insight == _this.insight)&&(identical(other.question, _this.question) || other.question == _this.question));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OnboardingSignatureResponse;
  return Object.hash(runtimeType,_this.id,_this.insight,_this.question);
}

@override
String toString() {
  final _this = this as OnboardingSignatureResponse;
  return 'OnboardingSignatureResponse(id: ${_this.id}, insight: ${_this.insight}, question: ${_this.question})';
}


}

/// @nodoc
abstract mixin class $OnboardingSignatureResponseCopyWith<$Res>  {
  factory $OnboardingSignatureResponseCopyWith(OnboardingSignatureResponse value, $Res Function(OnboardingSignatureResponse) _then) = _$OnboardingSignatureResponseCopyWithImpl;
@useResult
$Res call({
 String id, String insight, String question
});




}
/// @nodoc
class _$OnboardingSignatureResponseCopyWithImpl<$Res>
    implements $OnboardingSignatureResponseCopyWith<$Res> {
  _$OnboardingSignatureResponseCopyWithImpl(this._self, this._then);

  final OnboardingSignatureResponse _self;
  final $Res Function(OnboardingSignatureResponse) _then;

/// Create a copy of OnboardingSignatureResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? insight = null,Object? question = null,}) {
  return _then(OnboardingSignatureResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,insight: null == insight ? _self.insight : insight // ignore: cast_nullable_to_non_nullable
as String,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [OnboardingSignatureResponse].
extension OnboardingSignatureResponsePatterns on OnboardingSignatureResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OnboardingSignatureResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OnboardingSignatureResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OnboardingSignatureResponse value)  $default,){
final _that = this;
switch (_that) {
case _OnboardingSignatureResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OnboardingSignatureResponse value)?  $default,){
final _that = this;
switch (_that) {
case _OnboardingSignatureResponse() when $default != null:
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
case _OnboardingSignatureResponse() when $default != null:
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
case _OnboardingSignatureResponse():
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
case _OnboardingSignatureResponse() when $default != null:
return $default(_that.id,_that.insight,_that.question);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _OnboardingSignatureResponse implements OnboardingSignatureResponse {
  const _OnboardingSignatureResponse({required this.id, required this.insight, required this.question});
  factory _OnboardingSignatureResponse.fromJson(Map<String, dynamic> json) => _$OnboardingSignatureResponseFromJson(json);

/// Stable backend identifier of the signature.
@override final  String id;
/// Markdown reading or legacy plain text; preserved verbatim.
@override final  String insight;
/// Plain-text follow-up question, at most 500 characters.
@override final  String question;

/// Create a copy of OnboardingSignatureResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OnboardingSignatureResponseCopyWith<_OnboardingSignatureResponse> get copyWith => __$OnboardingSignatureResponseCopyWithImpl<_OnboardingSignatureResponse>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingSignatureResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.insight, insight) || other.insight == insight)&&(identical(other.question, question) || other.question == question));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,insight,question);
}

@override
String toString() {
    return 'OnboardingSignatureResponse(id: $id, insight: $insight, question: $question)';
}


}

/// @nodoc
abstract mixin class _$OnboardingSignatureResponseCopyWith<$Res> implements $OnboardingSignatureResponseCopyWith<$Res> {
  factory _$OnboardingSignatureResponseCopyWith(_OnboardingSignatureResponse value, $Res Function(_OnboardingSignatureResponse) _then) = __$OnboardingSignatureResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String insight, String question
});




}
/// @nodoc
class __$OnboardingSignatureResponseCopyWithImpl<$Res>
    implements _$OnboardingSignatureResponseCopyWith<$Res> {
  __$OnboardingSignatureResponseCopyWithImpl(this._self, this._then);

  final _OnboardingSignatureResponse _self;
  final $Res Function(_OnboardingSignatureResponse) _then;

/// Create a copy of OnboardingSignatureResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? insight = null,Object? question = null,}) {
  return _then(_OnboardingSignatureResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,insight: null == insight ? _self.insight : insight // ignore: cast_nullable_to_non_nullable
as String,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
