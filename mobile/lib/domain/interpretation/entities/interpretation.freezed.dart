// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'interpretation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Interpretation {

/// Topic returned under `domain`, including `summary` or one MVP domain.
 InterpretationDomain get domain;/// Time horizon returned under the backend's `timeScope` key.
 InterpretationTimeScope get timeScope;/// Start date of the requested day scope, represented as a date-only value.
 DateTime get scopeDate;/// Astrology system used by the engine (`vedic` or `western`).
 ConversationMode get mode;/// Reading voice captured when the interpretation was generated.
 ReadingVoiceEnum get interpretationStyle;/// Reading depth captured when the interpretation was generated.
 ReadingDepthEnum get interpretationLength;/// Decrypted interpretation text returned for rendering.
 String get content;/// UTC timestamp at which the backend generated the interpretation.
 DateTime get generatedAt;
/// Create a copy of Interpretation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationCopyWith<Interpretation> get copyWith => _$InterpretationCopyWithImpl<Interpretation>(this as Interpretation, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Interpretation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Interpretation&&(identical(other.domain, _this.domain) || other.domain == _this.domain)&&(identical(other.timeScope, _this.timeScope) || other.timeScope == _this.timeScope)&&(identical(other.scopeDate, _this.scopeDate) || other.scopeDate == _this.scopeDate)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.interpretationStyle, _this.interpretationStyle) || other.interpretationStyle == _this.interpretationStyle)&&(identical(other.interpretationLength, _this.interpretationLength) || other.interpretationLength == _this.interpretationLength)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.generatedAt, _this.generatedAt) || other.generatedAt == _this.generatedAt));
}


@override
int get hashCode {
  final _this = this as Interpretation;
  return Object.hash(runtimeType,_this.domain,_this.timeScope,_this.scopeDate,_this.mode,_this.interpretationStyle,_this.interpretationLength,_this.content,_this.generatedAt);
}

@override
String toString() {
  final _this = this as Interpretation;
  return 'Interpretation(domain: ${_this.domain}, timeScope: ${_this.timeScope}, scopeDate: ${_this.scopeDate}, mode: ${_this.mode}, interpretationStyle: ${_this.interpretationStyle}, interpretationLength: ${_this.interpretationLength}, content: ${_this.content}, generatedAt: ${_this.generatedAt})';
}


}

/// @nodoc
abstract mixin class $InterpretationCopyWith<$Res>  {
  factory $InterpretationCopyWith(Interpretation value, $Res Function(Interpretation) _then) = _$InterpretationCopyWithImpl;
@useResult
$Res call({
 InterpretationDomain domain, InterpretationTimeScope timeScope, DateTime scopeDate, ConversationMode mode, ReadingVoiceEnum interpretationStyle, ReadingDepthEnum interpretationLength, String content, DateTime generatedAt
});




}
/// @nodoc
class _$InterpretationCopyWithImpl<$Res>
    implements $InterpretationCopyWith<$Res> {
  _$InterpretationCopyWithImpl(this._self, this._then);

  final Interpretation _self;
  final $Res Function(Interpretation) _then;

/// Create a copy of Interpretation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? domain = null,Object? timeScope = null,Object? scopeDate = null,Object? mode = null,Object? interpretationStyle = null,Object? interpretationLength = null,Object? content = null,Object? generatedAt = null,}) {
  return _then(Interpretation(
domain: null == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as InterpretationDomain,timeScope: null == timeScope ? _self.timeScope : timeScope // ignore: cast_nullable_to_non_nullable
as InterpretationTimeScope,scopeDate: null == scopeDate ? _self.scopeDate : scopeDate // ignore: cast_nullable_to_non_nullable
as DateTime,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as ConversationMode,interpretationStyle: null == interpretationStyle ? _self.interpretationStyle : interpretationStyle // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum,interpretationLength: null == interpretationLength ? _self.interpretationLength : interpretationLength // ignore: cast_nullable_to_non_nullable
as ReadingDepthEnum,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Interpretation].
extension InterpretationPatterns on Interpretation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Interpretation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Interpretation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Interpretation value)  $default,){
final _that = this;
switch (_that) {
case _Interpretation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Interpretation value)?  $default,){
final _that = this;
switch (_that) {
case _Interpretation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( InterpretationDomain domain,  InterpretationTimeScope timeScope,  DateTime scopeDate,  ConversationMode mode,  ReadingVoiceEnum interpretationStyle,  ReadingDepthEnum interpretationLength,  String content,  DateTime generatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Interpretation() when $default != null:
return $default(_that.domain,_that.timeScope,_that.scopeDate,_that.mode,_that.interpretationStyle,_that.interpretationLength,_that.content,_that.generatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( InterpretationDomain domain,  InterpretationTimeScope timeScope,  DateTime scopeDate,  ConversationMode mode,  ReadingVoiceEnum interpretationStyle,  ReadingDepthEnum interpretationLength,  String content,  DateTime generatedAt)  $default,) {final _that = this;
switch (_that) {
case _Interpretation():
return $default(_that.domain,_that.timeScope,_that.scopeDate,_that.mode,_that.interpretationStyle,_that.interpretationLength,_that.content,_that.generatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( InterpretationDomain domain,  InterpretationTimeScope timeScope,  DateTime scopeDate,  ConversationMode mode,  ReadingVoiceEnum interpretationStyle,  ReadingDepthEnum interpretationLength,  String content,  DateTime generatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Interpretation() when $default != null:
return $default(_that.domain,_that.timeScope,_that.scopeDate,_that.mode,_that.interpretationStyle,_that.interpretationLength,_that.content,_that.generatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _Interpretation implements Interpretation {
  const _Interpretation({required this.domain, required this.timeScope, required this.scopeDate, required this.mode, required this.interpretationStyle, required this.interpretationLength, required this.content, required this.generatedAt});
  

/// Topic returned under `domain`, including `summary` or one MVP domain.
@override final  InterpretationDomain domain;
/// Time horizon returned under the backend's `timeScope` key.
@override final  InterpretationTimeScope timeScope;
/// Start date of the requested day scope, represented as a date-only value.
@override final  DateTime scopeDate;
/// Astrology system used by the engine (`vedic` or `western`).
@override final  ConversationMode mode;
/// Reading voice captured when the interpretation was generated.
@override final  ReadingVoiceEnum interpretationStyle;
/// Reading depth captured when the interpretation was generated.
@override final  ReadingDepthEnum interpretationLength;
/// Decrypted interpretation text returned for rendering.
@override final  String content;
/// UTC timestamp at which the backend generated the interpretation.
@override final  DateTime generatedAt;

/// Create a copy of Interpretation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InterpretationCopyWith<_Interpretation> get copyWith => __$InterpretationCopyWithImpl<_Interpretation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Interpretation&&(identical(other.domain, domain) || other.domain == domain)&&(identical(other.timeScope, timeScope) || other.timeScope == timeScope)&&(identical(other.scopeDate, scopeDate) || other.scopeDate == scopeDate)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.interpretationStyle, interpretationStyle) || other.interpretationStyle == interpretationStyle)&&(identical(other.interpretationLength, interpretationLength) || other.interpretationLength == interpretationLength)&&(identical(other.content, content) || other.content == content)&&(identical(other.generatedAt, generatedAt) || other.generatedAt == generatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,domain,timeScope,scopeDate,mode,interpretationStyle,interpretationLength,content,generatedAt);
}

@override
String toString() {
    return 'Interpretation(domain: $domain, timeScope: $timeScope, scopeDate: $scopeDate, mode: $mode, interpretationStyle: $interpretationStyle, interpretationLength: $interpretationLength, content: $content, generatedAt: $generatedAt)';
}


}

/// @nodoc
abstract mixin class _$InterpretationCopyWith<$Res> implements $InterpretationCopyWith<$Res> {
  factory _$InterpretationCopyWith(_Interpretation value, $Res Function(_Interpretation) _then) = __$InterpretationCopyWithImpl;
@override @useResult
$Res call({
 InterpretationDomain domain, InterpretationTimeScope timeScope, DateTime scopeDate, ConversationMode mode, ReadingVoiceEnum interpretationStyle, ReadingDepthEnum interpretationLength, String content, DateTime generatedAt
});




}
/// @nodoc
class __$InterpretationCopyWithImpl<$Res>
    implements _$InterpretationCopyWith<$Res> {
  __$InterpretationCopyWithImpl(this._self, this._then);

  final _Interpretation _self;
  final $Res Function(_Interpretation) _then;

/// Create a copy of Interpretation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? domain = null,Object? timeScope = null,Object? scopeDate = null,Object? mode = null,Object? interpretationStyle = null,Object? interpretationLength = null,Object? content = null,Object? generatedAt = null,}) {
  return _then(_Interpretation(
domain: null == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as InterpretationDomain,timeScope: null == timeScope ? _self.timeScope : timeScope // ignore: cast_nullable_to_non_nullable
as InterpretationTimeScope,scopeDate: null == scopeDate ? _self.scopeDate : scopeDate // ignore: cast_nullable_to_non_nullable
as DateTime,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as ConversationMode,interpretationStyle: null == interpretationStyle ? _self.interpretationStyle : interpretationStyle // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum,interpretationLength: null == interpretationLength ? _self.interpretationLength : interpretationLength // ignore: cast_nullable_to_non_nullable
as ReadingDepthEnum,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
