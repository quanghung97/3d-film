// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_ask_turn_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateAskTurnRequest {

/// User-authored Ask letter content serialized under the `question` wire key.
 String get question;
/// Create a copy of CreateAskTurnRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateAskTurnRequestCopyWith<CreateAskTurnRequest> get copyWith => _$CreateAskTurnRequestCopyWithImpl<CreateAskTurnRequest>(this as CreateAskTurnRequest, _$identity);

  /// Serializes this CreateAskTurnRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CreateAskTurnRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateAskTurnRequest&&(identical(other.question, _this.question) || other.question == _this.question));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CreateAskTurnRequest;
  return Object.hash(runtimeType,_this.question);
}

@override
String toString() {
  final _this = this as CreateAskTurnRequest;
  return 'CreateAskTurnRequest(question: ${_this.question})';
}


}

/// @nodoc
abstract mixin class $CreateAskTurnRequestCopyWith<$Res>  {
  factory $CreateAskTurnRequestCopyWith(CreateAskTurnRequest value, $Res Function(CreateAskTurnRequest) _then) = _$CreateAskTurnRequestCopyWithImpl;
@useResult
$Res call({
 String question
});




}
/// @nodoc
class _$CreateAskTurnRequestCopyWithImpl<$Res>
    implements $CreateAskTurnRequestCopyWith<$Res> {
  _$CreateAskTurnRequestCopyWithImpl(this._self, this._then);

  final CreateAskTurnRequest _self;
  final $Res Function(CreateAskTurnRequest) _then;

/// Create a copy of CreateAskTurnRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? question = null,}) {
  return _then(CreateAskTurnRequest(
question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateAskTurnRequest].
extension CreateAskTurnRequestPatterns on CreateAskTurnRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateAskTurnRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateAskTurnRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateAskTurnRequest value)  $default,){
final _that = this;
switch (_that) {
case _CreateAskTurnRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateAskTurnRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CreateAskTurnRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String question)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateAskTurnRequest() when $default != null:
return $default(_that.question);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String question)  $default,) {final _that = this;
switch (_that) {
case _CreateAskTurnRequest():
return $default(_that.question);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String question)?  $default,) {final _that = this;
switch (_that) {
case _CreateAskTurnRequest() when $default != null:
return $default(_that.question);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateAskTurnRequest implements CreateAskTurnRequest {
  const _CreateAskTurnRequest({required this.question});
  factory _CreateAskTurnRequest.fromJson(Map<String, dynamic> json) => _$CreateAskTurnRequestFromJson(json);

/// User-authored Ask letter content serialized under the `question` wire key.
@override final  String question;

/// Create a copy of CreateAskTurnRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateAskTurnRequestCopyWith<_CreateAskTurnRequest> get copyWith => __$CreateAskTurnRequestCopyWithImpl<_CreateAskTurnRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateAskTurnRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateAskTurnRequest&&(identical(other.question, question) || other.question == question));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,question);
}

@override
String toString() {
    return 'CreateAskTurnRequest(question: $question)';
}


}

/// @nodoc
abstract mixin class _$CreateAskTurnRequestCopyWith<$Res> implements $CreateAskTurnRequestCopyWith<$Res> {
  factory _$CreateAskTurnRequestCopyWith(_CreateAskTurnRequest value, $Res Function(_CreateAskTurnRequest) _then) = __$CreateAskTurnRequestCopyWithImpl;
@override @useResult
$Res call({
 String question
});




}
/// @nodoc
class __$CreateAskTurnRequestCopyWithImpl<$Res>
    implements _$CreateAskTurnRequestCopyWith<$Res> {
  __$CreateAskTurnRequestCopyWithImpl(this._self, this._then);

  final _CreateAskTurnRequest _self;
  final $Res Function(_CreateAskTurnRequest) _then;

/// Create a copy of CreateAskTurnRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? question = null,}) {
  return _then(_CreateAskTurnRequest(
question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
