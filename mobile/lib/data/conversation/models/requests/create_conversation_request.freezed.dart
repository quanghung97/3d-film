// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_conversation_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateConversationRequest {

/// Client-generated UUID used for idempotency under `clientMessageId`.
 String get clientMessageId;/// Non-blank first user message serialized under `message`.
 String get message;/// Language code selected for generation serialized under `language`.
 String get language;/// Required astrology system serialized under `mode` (`western` or `vedic`).
 AstrologyMode get mode;/// Saved authenticated-user reading voice serialized under `readingVoice`.
 ReadingVoiceEnum get readingVoice;/// Saved authenticated-user interpretation depth serialized under `readingLength`.
 ReadingDepthEnum get readingLength;/// Optional finite current latitude under `currentLatitude`.
@JsonKey(includeIfNull: false) double? get currentLatitude;/// Optional finite current longitude under `currentLongitude`.
@JsonKey(includeIfNull: false) double? get currentLongitude;/// The Home transit the question is asked from, under `transit`; omitted
/// for an ordinary conversation.
@JsonKey(includeIfNull: false) ConversationTransitRequest? get transit;/// The passage of the transit's reading the question quotes, under
/// `quote` (at most 500 characters); omitted when nothing was quoted.
@JsonKey(includeIfNull: false) String? get quote;
/// Create a copy of CreateConversationRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateConversationRequestCopyWith<CreateConversationRequest> get copyWith => _$CreateConversationRequestCopyWithImpl<CreateConversationRequest>(this as CreateConversationRequest, _$identity);

  /// Serializes this CreateConversationRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CreateConversationRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateConversationRequest&&(identical(other.clientMessageId, _this.clientMessageId) || other.clientMessageId == _this.clientMessageId)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.readingVoice, _this.readingVoice) || other.readingVoice == _this.readingVoice)&&(identical(other.readingLength, _this.readingLength) || other.readingLength == _this.readingLength)&&(identical(other.currentLatitude, _this.currentLatitude) || other.currentLatitude == _this.currentLatitude)&&(identical(other.currentLongitude, _this.currentLongitude) || other.currentLongitude == _this.currentLongitude)&&(identical(other.transit, _this.transit) || other.transit == _this.transit)&&(identical(other.quote, _this.quote) || other.quote == _this.quote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CreateConversationRequest;
  return Object.hash(runtimeType,_this.clientMessageId,_this.message,_this.language,_this.mode,_this.readingVoice,_this.readingLength,_this.currentLatitude,_this.currentLongitude,_this.transit,_this.quote);
}

@override
String toString() {
  final _this = this as CreateConversationRequest;
  return 'CreateConversationRequest(clientMessageId: ${_this.clientMessageId}, message: ${_this.message}, language: ${_this.language}, mode: ${_this.mode}, readingVoice: ${_this.readingVoice}, readingLength: ${_this.readingLength}, currentLatitude: ${_this.currentLatitude}, currentLongitude: ${_this.currentLongitude}, transit: ${_this.transit}, quote: ${_this.quote})';
}


}

/// @nodoc
abstract mixin class $CreateConversationRequestCopyWith<$Res>  {
  factory $CreateConversationRequestCopyWith(CreateConversationRequest value, $Res Function(CreateConversationRequest) _then) = _$CreateConversationRequestCopyWithImpl;
@useResult
$Res call({
 String clientMessageId, String message, String language, AstrologyMode mode, ReadingVoiceEnum readingVoice, ReadingDepthEnum readingLength,@JsonKey(includeIfNull: false) double? currentLatitude,@JsonKey(includeIfNull: false) double? currentLongitude,@JsonKey(includeIfNull: false) ConversationTransitRequest? transit,@JsonKey(includeIfNull: false) String? quote
});


$ConversationTransitRequestCopyWith<$Res>? get transit;

}
/// @nodoc
class _$CreateConversationRequestCopyWithImpl<$Res>
    implements $CreateConversationRequestCopyWith<$Res> {
  _$CreateConversationRequestCopyWithImpl(this._self, this._then);

  final CreateConversationRequest _self;
  final $Res Function(CreateConversationRequest) _then;

/// Create a copy of CreateConversationRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clientMessageId = null,Object? message = null,Object? language = null,Object? mode = null,Object? readingVoice = null,Object? readingLength = null,Object? currentLatitude = freezed,Object? currentLongitude = freezed,Object? transit = freezed,Object? quote = freezed,}) {
  return _then(CreateConversationRequest(
clientMessageId: null == clientMessageId ? _self.clientMessageId : clientMessageId // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,readingVoice: null == readingVoice ? _self.readingVoice : readingVoice // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum,readingLength: null == readingLength ? _self.readingLength : readingLength // ignore: cast_nullable_to_non_nullable
as ReadingDepthEnum,currentLatitude: freezed == currentLatitude ? _self.currentLatitude : currentLatitude // ignore: cast_nullable_to_non_nullable
as double?,currentLongitude: freezed == currentLongitude ? _self.currentLongitude : currentLongitude // ignore: cast_nullable_to_non_nullable
as double?,transit: freezed == transit ? _self.transit : transit // ignore: cast_nullable_to_non_nullable
as ConversationTransitRequest?,quote: freezed == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of CreateConversationRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationTransitRequestCopyWith<$Res>? get transit {
    if (_self.transit == null) {
    return null;
  }

  return $ConversationTransitRequestCopyWith<$Res>(_self.transit!, (value) {
    return _then(_self.copyWith(transit: value));
  });
}
}


/// Adds pattern-matching-related methods to [CreateConversationRequest].
extension CreateConversationRequestPatterns on CreateConversationRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateConversationRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateConversationRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateConversationRequest value)  $default,){
final _that = this;
switch (_that) {
case _CreateConversationRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateConversationRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CreateConversationRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String clientMessageId,  String message,  String language,  AstrologyMode mode,  ReadingVoiceEnum readingVoice,  ReadingDepthEnum readingLength, @JsonKey(includeIfNull: false)  double? currentLatitude, @JsonKey(includeIfNull: false)  double? currentLongitude, @JsonKey(includeIfNull: false)  ConversationTransitRequest? transit, @JsonKey(includeIfNull: false)  String? quote)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateConversationRequest() when $default != null:
return $default(_that.clientMessageId,_that.message,_that.language,_that.mode,_that.readingVoice,_that.readingLength,_that.currentLatitude,_that.currentLongitude,_that.transit,_that.quote);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String clientMessageId,  String message,  String language,  AstrologyMode mode,  ReadingVoiceEnum readingVoice,  ReadingDepthEnum readingLength, @JsonKey(includeIfNull: false)  double? currentLatitude, @JsonKey(includeIfNull: false)  double? currentLongitude, @JsonKey(includeIfNull: false)  ConversationTransitRequest? transit, @JsonKey(includeIfNull: false)  String? quote)  $default,) {final _that = this;
switch (_that) {
case _CreateConversationRequest():
return $default(_that.clientMessageId,_that.message,_that.language,_that.mode,_that.readingVoice,_that.readingLength,_that.currentLatitude,_that.currentLongitude,_that.transit,_that.quote);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String clientMessageId,  String message,  String language,  AstrologyMode mode,  ReadingVoiceEnum readingVoice,  ReadingDepthEnum readingLength, @JsonKey(includeIfNull: false)  double? currentLatitude, @JsonKey(includeIfNull: false)  double? currentLongitude, @JsonKey(includeIfNull: false)  ConversationTransitRequest? transit, @JsonKey(includeIfNull: false)  String? quote)?  $default,) {final _that = this;
switch (_that) {
case _CreateConversationRequest() when $default != null:
return $default(_that.clientMessageId,_that.message,_that.language,_that.mode,_that.readingVoice,_that.readingLength,_that.currentLatitude,_that.currentLongitude,_that.transit,_that.quote);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _CreateConversationRequest implements CreateConversationRequest {
  const _CreateConversationRequest({required this.clientMessageId, required this.message, required this.language, required this.mode, required this.readingVoice, required this.readingLength, @JsonKey(includeIfNull: false) this.currentLatitude, @JsonKey(includeIfNull: false) this.currentLongitude, @JsonKey(includeIfNull: false) this.transit, @JsonKey(includeIfNull: false) this.quote});
  factory _CreateConversationRequest.fromJson(Map<String, dynamic> json) => _$CreateConversationRequestFromJson(json);

/// Client-generated UUID used for idempotency under `clientMessageId`.
@override final  String clientMessageId;
/// Non-blank first user message serialized under `message`.
@override final  String message;
/// Language code selected for generation serialized under `language`.
@override final  String language;
/// Required astrology system serialized under `mode` (`western` or `vedic`).
@override final  AstrologyMode mode;
/// Saved authenticated-user reading voice serialized under `readingVoice`.
@override final  ReadingVoiceEnum readingVoice;
/// Saved authenticated-user interpretation depth serialized under `readingLength`.
@override final  ReadingDepthEnum readingLength;
/// Optional finite current latitude under `currentLatitude`.
@override@JsonKey(includeIfNull: false) final  double? currentLatitude;
/// Optional finite current longitude under `currentLongitude`.
@override@JsonKey(includeIfNull: false) final  double? currentLongitude;
/// The Home transit the question is asked from, under `transit`; omitted
/// for an ordinary conversation.
@override@JsonKey(includeIfNull: false) final  ConversationTransitRequest? transit;
/// The passage of the transit's reading the question quotes, under
/// `quote` (at most 500 characters); omitted when nothing was quoted.
@override@JsonKey(includeIfNull: false) final  String? quote;

/// Create a copy of CreateConversationRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateConversationRequestCopyWith<_CreateConversationRequest> get copyWith => __$CreateConversationRequestCopyWithImpl<_CreateConversationRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateConversationRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateConversationRequest&&(identical(other.clientMessageId, clientMessageId) || other.clientMessageId == clientMessageId)&&(identical(other.message, message) || other.message == message)&&(identical(other.language, language) || other.language == language)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.readingVoice, readingVoice) || other.readingVoice == readingVoice)&&(identical(other.readingLength, readingLength) || other.readingLength == readingLength)&&(identical(other.currentLatitude, currentLatitude) || other.currentLatitude == currentLatitude)&&(identical(other.currentLongitude, currentLongitude) || other.currentLongitude == currentLongitude)&&(identical(other.transit, transit) || other.transit == transit)&&(identical(other.quote, quote) || other.quote == quote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,clientMessageId,message,language,mode,readingVoice,readingLength,currentLatitude,currentLongitude,transit,quote);
}

@override
String toString() {
    return 'CreateConversationRequest(clientMessageId: $clientMessageId, message: $message, language: $language, mode: $mode, readingVoice: $readingVoice, readingLength: $readingLength, currentLatitude: $currentLatitude, currentLongitude: $currentLongitude, transit: $transit, quote: $quote)';
}


}

/// @nodoc
abstract mixin class _$CreateConversationRequestCopyWith<$Res> implements $CreateConversationRequestCopyWith<$Res> {
  factory _$CreateConversationRequestCopyWith(_CreateConversationRequest value, $Res Function(_CreateConversationRequest) _then) = __$CreateConversationRequestCopyWithImpl;
@override @useResult
$Res call({
 String clientMessageId, String message, String language, AstrologyMode mode, ReadingVoiceEnum readingVoice, ReadingDepthEnum readingLength,@JsonKey(includeIfNull: false) double? currentLatitude,@JsonKey(includeIfNull: false) double? currentLongitude,@JsonKey(includeIfNull: false) ConversationTransitRequest? transit,@JsonKey(includeIfNull: false) String? quote
});


@override $ConversationTransitRequestCopyWith<$Res>? get transit;

}
/// @nodoc
class __$CreateConversationRequestCopyWithImpl<$Res>
    implements _$CreateConversationRequestCopyWith<$Res> {
  __$CreateConversationRequestCopyWithImpl(this._self, this._then);

  final _CreateConversationRequest _self;
  final $Res Function(_CreateConversationRequest) _then;

/// Create a copy of CreateConversationRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clientMessageId = null,Object? message = null,Object? language = null,Object? mode = null,Object? readingVoice = null,Object? readingLength = null,Object? currentLatitude = freezed,Object? currentLongitude = freezed,Object? transit = freezed,Object? quote = freezed,}) {
  return _then(_CreateConversationRequest(
clientMessageId: null == clientMessageId ? _self.clientMessageId : clientMessageId // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,readingVoice: null == readingVoice ? _self.readingVoice : readingVoice // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum,readingLength: null == readingLength ? _self.readingLength : readingLength // ignore: cast_nullable_to_non_nullable
as ReadingDepthEnum,currentLatitude: freezed == currentLatitude ? _self.currentLatitude : currentLatitude // ignore: cast_nullable_to_non_nullable
as double?,currentLongitude: freezed == currentLongitude ? _self.currentLongitude : currentLongitude // ignore: cast_nullable_to_non_nullable
as double?,transit: freezed == transit ? _self.transit : transit // ignore: cast_nullable_to_non_nullable
as ConversationTransitRequest?,quote: freezed == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of CreateConversationRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationTransitRequestCopyWith<$Res>? get transit {
    if (_self.transit == null) {
    return null;
  }

  return $ConversationTransitRequestCopyWith<$Res>(_self.transit!, (value) {
    return _then(_self.copyWith(transit: value));
  });
}
}

// dart format on
