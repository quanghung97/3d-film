// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_user_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AuthUserResponse {

/// Stable user identifier assigned by the backend.
@JsonKey(name: 'user_id') String get userId;/// True when this social-auth request created the user account.
@JsonKey(name: 'is_new_user') bool get isNewUser;/// True after the user has completed the onboarding flow.
@JsonKey(name: 'has_completed_onboarding') bool get hasCompletedOnboarding;/// Preferred language stored for the user.
 String get language;/// User-facing display name, when available.
 String? get name;/// Profile image URL, when available.
@JsonKey(name: 'avatar_url') String? get avatarUrl;/// Entry mode selected during onboarding (`journal` or `life_map`).
@JsonKey(name: 'access_mode') String? get accessMode;// -------------------------------------------------------------------------
// Onboarding profile
// -------------------------------------------------------------------------
 Gender? get gender;@JsonKey(name: 'sexual_orientation') SexualOrientation? get sexualOrientation;@JsonKey(name: 'birth_date') DateTime? get birthDate;@JsonKey(name: 'birth_time_knowledge') BirthTimeKnowledge? get birthTimeKnowledge;@JsonKey(name: 'birth_hour') int? get birthHour;@JsonKey(name: 'birth_minute') int? get birthMinute; List<OnboardingInterest>? get interests;@JsonKey(name: 'reading_voice') OnboardingReadingVoice? get readingVoice;@JsonKey(name: 'reading_length') OnboardingReadingLengthEnum? get readingLength;@JsonKey(name: 'is_pro') bool get isPro;@JsonKey(name: 'consent_accepted') bool get consentAccepted;
/// Create a copy of AuthUserResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthUserResponseCopyWith<AuthUserResponse> get copyWith => _$AuthUserResponseCopyWithImpl<AuthUserResponse>(this as AuthUserResponse, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthUserResponse&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.isNewUser, isNewUser) || other.isNewUser == isNewUser)&&(identical(other.hasCompletedOnboarding, hasCompletedOnboarding) || other.hasCompletedOnboarding == hasCompletedOnboarding)&&(identical(other.language, language) || other.language == language)&&(identical(other.name, name) || other.name == name)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.accessMode, accessMode) || other.accessMode == accessMode)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.sexualOrientation, sexualOrientation) || other.sexualOrientation == sexualOrientation)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.birthTimeKnowledge, birthTimeKnowledge) || other.birthTimeKnowledge == birthTimeKnowledge)&&(identical(other.birthHour, birthHour) || other.birthHour == birthHour)&&(identical(other.birthMinute, birthMinute) || other.birthMinute == birthMinute)&&const DeepCollectionEquality().equals(other.interests, interests)&&(identical(other.readingVoice, readingVoice) || other.readingVoice == readingVoice)&&(identical(other.readingLength, readingLength) || other.readingLength == readingLength)&&(identical(other.isPro, isPro) || other.isPro == isPro)&&(identical(other.consentAccepted, consentAccepted) || other.consentAccepted == consentAccepted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,isNewUser,hasCompletedOnboarding,language,name,avatarUrl,accessMode,gender,sexualOrientation,birthDate,birthTimeKnowledge,birthHour,birthMinute,const DeepCollectionEquality().hash(interests),readingVoice,readingLength,isPro,consentAccepted);

@override
String toString() {
  return 'AuthUserResponse(userId: $userId, isNewUser: $isNewUser, hasCompletedOnboarding: $hasCompletedOnboarding, language: $language, name: $name, avatarUrl: $avatarUrl, accessMode: $accessMode, gender: $gender, sexualOrientation: $sexualOrientation, birthDate: $birthDate, birthTimeKnowledge: $birthTimeKnowledge, birthHour: $birthHour, birthMinute: $birthMinute, interests: $interests, readingVoice: $readingVoice, readingLength: $readingLength, isPro: $isPro, consentAccepted: $consentAccepted)';
}


}

/// @nodoc
abstract mixin class $AuthUserResponseCopyWith<$Res>  {
  factory $AuthUserResponseCopyWith(AuthUserResponse value, $Res Function(AuthUserResponse) _then) = _$AuthUserResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'is_new_user') bool isNewUser,@JsonKey(name: 'has_completed_onboarding') bool hasCompletedOnboarding, String language, String? name,@JsonKey(name: 'avatar_url') String? avatarUrl,@JsonKey(name: 'access_mode') String? accessMode, Gender? gender,@JsonKey(name: 'sexual_orientation') SexualOrientation? sexualOrientation,@JsonKey(name: 'birth_date') DateTime? birthDate,@JsonKey(name: 'birth_time_knowledge') BirthTimeKnowledge? birthTimeKnowledge,@JsonKey(name: 'birth_hour') int? birthHour,@JsonKey(name: 'birth_minute') int? birthMinute, List<OnboardingInterest>? interests,@JsonKey(name: 'reading_voice') OnboardingReadingVoice? readingVoice,@JsonKey(name: 'reading_length') OnboardingReadingLengthEnum? readingLength,@JsonKey(name: 'is_pro') bool isPro,@JsonKey(name: 'consent_accepted') bool consentAccepted
});




}
/// @nodoc
class _$AuthUserResponseCopyWithImpl<$Res>
    implements $AuthUserResponseCopyWith<$Res> {
  _$AuthUserResponseCopyWithImpl(this._self, this._then);

  final AuthUserResponse _self;
  final $Res Function(AuthUserResponse) _then;

/// Create a copy of AuthUserResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? isNewUser = null,Object? hasCompletedOnboarding = null,Object? language = null,Object? name = freezed,Object? avatarUrl = freezed,Object? accessMode = freezed,Object? gender = freezed,Object? sexualOrientation = freezed,Object? birthDate = freezed,Object? birthTimeKnowledge = freezed,Object? birthHour = freezed,Object? birthMinute = freezed,Object? interests = freezed,Object? readingVoice = freezed,Object? readingLength = freezed,Object? isPro = null,Object? consentAccepted = null,}) {
  return _then(_self.copyWith(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,isNewUser: null == isNewUser ? _self.isNewUser : isNewUser // ignore: cast_nullable_to_non_nullable
as bool,hasCompletedOnboarding: null == hasCompletedOnboarding ? _self.hasCompletedOnboarding : hasCompletedOnboarding // ignore: cast_nullable_to_non_nullable
as bool,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,accessMode: freezed == accessMode ? _self.accessMode : accessMode // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,sexualOrientation: freezed == sexualOrientation ? _self.sexualOrientation : sexualOrientation // ignore: cast_nullable_to_non_nullable
as SexualOrientation?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,birthTimeKnowledge: freezed == birthTimeKnowledge ? _self.birthTimeKnowledge : birthTimeKnowledge // ignore: cast_nullable_to_non_nullable
as BirthTimeKnowledge?,birthHour: freezed == birthHour ? _self.birthHour : birthHour // ignore: cast_nullable_to_non_nullable
as int?,birthMinute: freezed == birthMinute ? _self.birthMinute : birthMinute // ignore: cast_nullable_to_non_nullable
as int?,interests: freezed == interests ? _self.interests : interests // ignore: cast_nullable_to_non_nullable
as List<OnboardingInterest>?,readingVoice: freezed == readingVoice ? _self.readingVoice : readingVoice // ignore: cast_nullable_to_non_nullable
as OnboardingReadingVoice?,readingLength: freezed == readingLength ? _self.readingLength : readingLength // ignore: cast_nullable_to_non_nullable
as OnboardingReadingLengthEnum?,isPro: null == isPro ? _self.isPro : isPro // ignore: cast_nullable_to_non_nullable
as bool,consentAccepted: null == consentAccepted ? _self.consentAccepted : consentAccepted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AuthUserResponse].
extension AuthUserResponsePatterns on AuthUserResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthUserResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthUserResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthUserResponse value)  $default,){
final _that = this;
switch (_that) {
case _AuthUserResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthUserResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AuthUserResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'is_new_user')  bool isNewUser, @JsonKey(name: 'has_completed_onboarding')  bool hasCompletedOnboarding,  String language,  String? name, @JsonKey(name: 'avatar_url')  String? avatarUrl, @JsonKey(name: 'access_mode')  String? accessMode,  Gender? gender, @JsonKey(name: 'sexual_orientation')  SexualOrientation? sexualOrientation, @JsonKey(name: 'birth_date')  DateTime? birthDate, @JsonKey(name: 'birth_time_knowledge')  BirthTimeKnowledge? birthTimeKnowledge, @JsonKey(name: 'birth_hour')  int? birthHour, @JsonKey(name: 'birth_minute')  int? birthMinute,  List<OnboardingInterest>? interests, @JsonKey(name: 'reading_voice')  OnboardingReadingVoice? readingVoice, @JsonKey(name: 'reading_length')  OnboardingReadingLengthEnum? readingLength, @JsonKey(name: 'is_pro')  bool isPro, @JsonKey(name: 'consent_accepted')  bool consentAccepted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthUserResponse() when $default != null:
return $default(_that.userId,_that.isNewUser,_that.hasCompletedOnboarding,_that.language,_that.name,_that.avatarUrl,_that.accessMode,_that.gender,_that.sexualOrientation,_that.birthDate,_that.birthTimeKnowledge,_that.birthHour,_that.birthMinute,_that.interests,_that.readingVoice,_that.readingLength,_that.isPro,_that.consentAccepted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'is_new_user')  bool isNewUser, @JsonKey(name: 'has_completed_onboarding')  bool hasCompletedOnboarding,  String language,  String? name, @JsonKey(name: 'avatar_url')  String? avatarUrl, @JsonKey(name: 'access_mode')  String? accessMode,  Gender? gender, @JsonKey(name: 'sexual_orientation')  SexualOrientation? sexualOrientation, @JsonKey(name: 'birth_date')  DateTime? birthDate, @JsonKey(name: 'birth_time_knowledge')  BirthTimeKnowledge? birthTimeKnowledge, @JsonKey(name: 'birth_hour')  int? birthHour, @JsonKey(name: 'birth_minute')  int? birthMinute,  List<OnboardingInterest>? interests, @JsonKey(name: 'reading_voice')  OnboardingReadingVoice? readingVoice, @JsonKey(name: 'reading_length')  OnboardingReadingLengthEnum? readingLength, @JsonKey(name: 'is_pro')  bool isPro, @JsonKey(name: 'consent_accepted')  bool consentAccepted)  $default,) {final _that = this;
switch (_that) {
case _AuthUserResponse():
return $default(_that.userId,_that.isNewUser,_that.hasCompletedOnboarding,_that.language,_that.name,_that.avatarUrl,_that.accessMode,_that.gender,_that.sexualOrientation,_that.birthDate,_that.birthTimeKnowledge,_that.birthHour,_that.birthMinute,_that.interests,_that.readingVoice,_that.readingLength,_that.isPro,_that.consentAccepted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'is_new_user')  bool isNewUser, @JsonKey(name: 'has_completed_onboarding')  bool hasCompletedOnboarding,  String language,  String? name, @JsonKey(name: 'avatar_url')  String? avatarUrl, @JsonKey(name: 'access_mode')  String? accessMode,  Gender? gender, @JsonKey(name: 'sexual_orientation')  SexualOrientation? sexualOrientation, @JsonKey(name: 'birth_date')  DateTime? birthDate, @JsonKey(name: 'birth_time_knowledge')  BirthTimeKnowledge? birthTimeKnowledge, @JsonKey(name: 'birth_hour')  int? birthHour, @JsonKey(name: 'birth_minute')  int? birthMinute,  List<OnboardingInterest>? interests, @JsonKey(name: 'reading_voice')  OnboardingReadingVoice? readingVoice, @JsonKey(name: 'reading_length')  OnboardingReadingLengthEnum? readingLength, @JsonKey(name: 'is_pro')  bool isPro, @JsonKey(name: 'consent_accepted')  bool consentAccepted)?  $default,) {final _that = this;
switch (_that) {
case _AuthUserResponse() when $default != null:
return $default(_that.userId,_that.isNewUser,_that.hasCompletedOnboarding,_that.language,_that.name,_that.avatarUrl,_that.accessMode,_that.gender,_that.sexualOrientation,_that.birthDate,_that.birthTimeKnowledge,_that.birthHour,_that.birthMinute,_that.interests,_that.readingVoice,_that.readingLength,_that.isPro,_that.consentAccepted);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _AuthUserResponse implements AuthUserResponse {
  const _AuthUserResponse({@JsonKey(name: 'user_id') required this.userId, @JsonKey(name: 'is_new_user') required this.isNewUser, @JsonKey(name: 'has_completed_onboarding') required this.hasCompletedOnboarding, required this.language, this.name, @JsonKey(name: 'avatar_url') this.avatarUrl, @JsonKey(name: 'access_mode') this.accessMode, this.gender, @JsonKey(name: 'sexual_orientation') this.sexualOrientation, @JsonKey(name: 'birth_date') this.birthDate, @JsonKey(name: 'birth_time_knowledge') this.birthTimeKnowledge, @JsonKey(name: 'birth_hour') this.birthHour, @JsonKey(name: 'birth_minute') this.birthMinute, final  List<OnboardingInterest>? interests, @JsonKey(name: 'reading_voice') this.readingVoice, @JsonKey(name: 'reading_length') this.readingLength, @JsonKey(name: 'is_pro') this.isPro = false, @JsonKey(name: 'consent_accepted') this.consentAccepted = false}): _interests = interests;
  factory _AuthUserResponse.fromJson(Map<String, dynamic> json) => _$AuthUserResponseFromJson(json);

/// Stable user identifier assigned by the backend.
@override@JsonKey(name: 'user_id') final  String userId;
/// True when this social-auth request created the user account.
@override@JsonKey(name: 'is_new_user') final  bool isNewUser;
/// True after the user has completed the onboarding flow.
@override@JsonKey(name: 'has_completed_onboarding') final  bool hasCompletedOnboarding;
/// Preferred language stored for the user.
@override final  String language;
/// User-facing display name, when available.
@override final  String? name;
/// Profile image URL, when available.
@override@JsonKey(name: 'avatar_url') final  String? avatarUrl;
/// Entry mode selected during onboarding (`journal` or `life_map`).
@override@JsonKey(name: 'access_mode') final  String? accessMode;
// -------------------------------------------------------------------------
// Onboarding profile
// -------------------------------------------------------------------------
@override final  Gender? gender;
@override@JsonKey(name: 'sexual_orientation') final  SexualOrientation? sexualOrientation;
@override@JsonKey(name: 'birth_date') final  DateTime? birthDate;
@override@JsonKey(name: 'birth_time_knowledge') final  BirthTimeKnowledge? birthTimeKnowledge;
@override@JsonKey(name: 'birth_hour') final  int? birthHour;
@override@JsonKey(name: 'birth_minute') final  int? birthMinute;
 final  List<OnboardingInterest>? _interests;
@override List<OnboardingInterest>? get interests {
  final value = _interests;
  if (value == null) return null;
  if (_interests is EqualUnmodifiableListView) return _interests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'reading_voice') final  OnboardingReadingVoice? readingVoice;
@override@JsonKey(name: 'reading_length') final  OnboardingReadingLengthEnum? readingLength;
@override@JsonKey(name: 'is_pro') final  bool isPro;
@override@JsonKey(name: 'consent_accepted') final  bool consentAccepted;

/// Create a copy of AuthUserResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthUserResponseCopyWith<_AuthUserResponse> get copyWith => __$AuthUserResponseCopyWithImpl<_AuthUserResponse>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthUserResponse&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.isNewUser, isNewUser) || other.isNewUser == isNewUser)&&(identical(other.hasCompletedOnboarding, hasCompletedOnboarding) || other.hasCompletedOnboarding == hasCompletedOnboarding)&&(identical(other.language, language) || other.language == language)&&(identical(other.name, name) || other.name == name)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.accessMode, accessMode) || other.accessMode == accessMode)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.sexualOrientation, sexualOrientation) || other.sexualOrientation == sexualOrientation)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.birthTimeKnowledge, birthTimeKnowledge) || other.birthTimeKnowledge == birthTimeKnowledge)&&(identical(other.birthHour, birthHour) || other.birthHour == birthHour)&&(identical(other.birthMinute, birthMinute) || other.birthMinute == birthMinute)&&const DeepCollectionEquality().equals(other._interests, _interests)&&(identical(other.readingVoice, readingVoice) || other.readingVoice == readingVoice)&&(identical(other.readingLength, readingLength) || other.readingLength == readingLength)&&(identical(other.isPro, isPro) || other.isPro == isPro)&&(identical(other.consentAccepted, consentAccepted) || other.consentAccepted == consentAccepted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,isNewUser,hasCompletedOnboarding,language,name,avatarUrl,accessMode,gender,sexualOrientation,birthDate,birthTimeKnowledge,birthHour,birthMinute,const DeepCollectionEquality().hash(_interests),readingVoice,readingLength,isPro,consentAccepted);

@override
String toString() {
  return 'AuthUserResponse(userId: $userId, isNewUser: $isNewUser, hasCompletedOnboarding: $hasCompletedOnboarding, language: $language, name: $name, avatarUrl: $avatarUrl, accessMode: $accessMode, gender: $gender, sexualOrientation: $sexualOrientation, birthDate: $birthDate, birthTimeKnowledge: $birthTimeKnowledge, birthHour: $birthHour, birthMinute: $birthMinute, interests: $interests, readingVoice: $readingVoice, readingLength: $readingLength, isPro: $isPro, consentAccepted: $consentAccepted)';
}


}

/// @nodoc
abstract mixin class _$AuthUserResponseCopyWith<$Res> implements $AuthUserResponseCopyWith<$Res> {
  factory _$AuthUserResponseCopyWith(_AuthUserResponse value, $Res Function(_AuthUserResponse) _then) = __$AuthUserResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'is_new_user') bool isNewUser,@JsonKey(name: 'has_completed_onboarding') bool hasCompletedOnboarding, String language, String? name,@JsonKey(name: 'avatar_url') String? avatarUrl,@JsonKey(name: 'access_mode') String? accessMode, Gender? gender,@JsonKey(name: 'sexual_orientation') SexualOrientation? sexualOrientation,@JsonKey(name: 'birth_date') DateTime? birthDate,@JsonKey(name: 'birth_time_knowledge') BirthTimeKnowledge? birthTimeKnowledge,@JsonKey(name: 'birth_hour') int? birthHour,@JsonKey(name: 'birth_minute') int? birthMinute, List<OnboardingInterest>? interests,@JsonKey(name: 'reading_voice') OnboardingReadingVoice? readingVoice,@JsonKey(name: 'reading_length') OnboardingReadingLengthEnum? readingLength,@JsonKey(name: 'is_pro') bool isPro,@JsonKey(name: 'consent_accepted') bool consentAccepted
});




}
/// @nodoc
class __$AuthUserResponseCopyWithImpl<$Res>
    implements _$AuthUserResponseCopyWith<$Res> {
  __$AuthUserResponseCopyWithImpl(this._self, this._then);

  final _AuthUserResponse _self;
  final $Res Function(_AuthUserResponse) _then;

/// Create a copy of AuthUserResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? isNewUser = null,Object? hasCompletedOnboarding = null,Object? language = null,Object? name = freezed,Object? avatarUrl = freezed,Object? accessMode = freezed,Object? gender = freezed,Object? sexualOrientation = freezed,Object? birthDate = freezed,Object? birthTimeKnowledge = freezed,Object? birthHour = freezed,Object? birthMinute = freezed,Object? interests = freezed,Object? readingVoice = freezed,Object? readingLength = freezed,Object? isPro = null,Object? consentAccepted = null,}) {
  return _then(_AuthUserResponse(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,isNewUser: null == isNewUser ? _self.isNewUser : isNewUser // ignore: cast_nullable_to_non_nullable
as bool,hasCompletedOnboarding: null == hasCompletedOnboarding ? _self.hasCompletedOnboarding : hasCompletedOnboarding // ignore: cast_nullable_to_non_nullable
as bool,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,accessMode: freezed == accessMode ? _self.accessMode : accessMode // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,sexualOrientation: freezed == sexualOrientation ? _self.sexualOrientation : sexualOrientation // ignore: cast_nullable_to_non_nullable
as SexualOrientation?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,birthTimeKnowledge: freezed == birthTimeKnowledge ? _self.birthTimeKnowledge : birthTimeKnowledge // ignore: cast_nullable_to_non_nullable
as BirthTimeKnowledge?,birthHour: freezed == birthHour ? _self.birthHour : birthHour // ignore: cast_nullable_to_non_nullable
as int?,birthMinute: freezed == birthMinute ? _self.birthMinute : birthMinute // ignore: cast_nullable_to_non_nullable
as int?,interests: freezed == interests ? _self._interests : interests // ignore: cast_nullable_to_non_nullable
as List<OnboardingInterest>?,readingVoice: freezed == readingVoice ? _self.readingVoice : readingVoice // ignore: cast_nullable_to_non_nullable
as OnboardingReadingVoice?,readingLength: freezed == readingLength ? _self.readingLength : readingLength // ignore: cast_nullable_to_non_nullable
as OnboardingReadingLengthEnum?,isPro: null == isPro ? _self.isPro : isPro // ignore: cast_nullable_to_non_nullable
as bool,consentAccepted: null == consentAccepted ? _self.consentAccepted : consentAccepted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
