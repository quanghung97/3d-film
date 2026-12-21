// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_user_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AuthUserResponse {

/// Stable user identifier assigned by the backend.
@JsonKey(name: 'user_id') String get userId;/// True when this social-auth request created the user account.
@JsonKey(name: 'is_new_user') bool get isNewUser;/// True after the user has completed the onboarding flow.
@JsonKey(name: 'has_completed_onboarding') bool get hasCompletedOnboarding;/// Preferred language stored for the user.
 String get language;/// Account notification IANA zone under `timezone`, independent of
/// `birth_timezone`; null/absence means an older snapshot has no device zone.
 String? get timezone;/// Identity email under the `email` key; null does not imply Profile completion.
 String? get email;/// User-facing display name, when available.
 String? get name;/// `name_source` records whether social login or onboarding supplied
/// [name]. Null/absence is safe; an unknown non-null value fails fast.
@JsonKey(name: 'name_source') UserNameSource? get nameSource;/// Profile image URL, when available.
@JsonKey(name: 'avatar_url') String? get avatarUrl;/// Entry mode selected during onboarding (`journal` or `life_map`); null
/// before consent. Unknown non-null access modes fail fast.
@JsonKey(name: 'access_mode') AccessMode? get accessMode;/// Optional `gender` using the documented F02 profile values.
 Gender? get gender;/// Nullable ISO `birth_date` calendar value from the canonical snapshot.
@JsonKey(name: 'birth_date') DateTime? get birthDate;/// Nullable partial birthplace city from the `birth_city` wire key.
@JsonKey(name: 'birth_city') String? get birthCity;/// Nullable partial IANA birthplace zone from `birth_timezone`.
@JsonKey(name: 'birth_timezone') String? get birthTimezone;/// Nullable birthplace latitude in decimal degrees from `birth_latitude`.
@JsonKey(name: 'birth_latitude') double? get birthLatitude;/// Nullable birthplace longitude in decimal degrees from `birth_longitude`.
@JsonKey(name: 'birth_longitude') double? get birthLongitude;/// Explicit saved `birth_time_knowledge`; unknown wire values fail parsing.
@JsonKey(name: 'birth_time_knowledge') BirthTimeKnowledge? get birthTimeKnowledge;/// Nullable 24-hour birth-hour component from `birth_hour`.
@JsonKey(name: 'birth_hour') int? get birthHour;/// Nullable birth-minute component from `birth_minute`.
@JsonKey(name: 'birth_minute') int? get birthMinute;/// One-element canonical interest list; unknown enum values fail parsing.
 List<InterpretationDomain>? get interests;/// Nullable `reading_voice` preference; unknown non-null values fail fast.
@JsonKey(name: 'reading_voice') ReadingVoiceEnum? get readingVoice;/// Nullable `reading_length` preference; unknown non-null values fail fast.
@JsonKey(name: 'reading_length') ReadingDepthEnum? get readingLength;/// `is_pro` entitlement flag; defaults to false only when absent.
@JsonKey(name: 'is_pro') bool get isPro;/// Whether the account has configured a journal PIN. This is a safe
/// boolean projection; the PIN hash is never part of the response.
@JsonKey(name: 'has_journal_pin') bool? get hasJournalPin;/// REQ-JOUR-003 — whether The Priest may read journal entries for context.
/// Defaults to false only when absent (older backends), which matches the
/// column default.
@JsonKey(name: 'journal_ai_optin') bool get journalAiOptin;/// Additive `has_verified_chart`: true when life_map access has a verified
/// birth time and Core chart ids. Null when absent (older backends).
@JsonKey(name: 'has_verified_chart') bool? get hasVerifiedChart;/// `consent_accepted` is true only after both mandatory consents commit.
@JsonKey(name: 'consent_accepted') bool get consentAccepted;/// Nullable ISO `profile_submitted_at` marker proving Profile submission.
@JsonKey(name: 'profile_submitted_at') DateTime? get profileSubmittedAt;/// Nullable audit-only `last_submitted_checkpoint`; unknown non-null
/// checkpoint values fail fast instead of fabricating progress.
@JsonKey(name: 'last_submitted_checkpoint') OnboardingCheckpoint? get lastSubmittedCheckpoint;/// Nullable authoritative `next_required_checkpoint`; unknown non-null
/// values fail fast and are never inferred locally.
@JsonKey(name: 'next_required_checkpoint') OnboardingCheckpoint? get nextRequiredCheckpoint;/// Nullable conversation `mode`; unknown non-null values fail fast.
@JsonKey(name: 'mode') AstrologyMode? get mode;
/// Create a copy of AuthUserResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthUserResponseCopyWith<AuthUserResponse> get copyWith => _$AuthUserResponseCopyWithImpl<AuthUserResponse>(this as AuthUserResponse, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuthUserResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthUserResponse&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.isNewUser, _this.isNewUser) || other.isNewUser == _this.isNewUser)&&(identical(other.hasCompletedOnboarding, _this.hasCompletedOnboarding) || other.hasCompletedOnboarding == _this.hasCompletedOnboarding)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.nameSource, _this.nameSource) || other.nameSource == _this.nameSource)&&(identical(other.avatarUrl, _this.avatarUrl) || other.avatarUrl == _this.avatarUrl)&&(identical(other.accessMode, _this.accessMode) || other.accessMode == _this.accessMode)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.birthCity, _this.birthCity) || other.birthCity == _this.birthCity)&&(identical(other.birthTimezone, _this.birthTimezone) || other.birthTimezone == _this.birthTimezone)&&(identical(other.birthLatitude, _this.birthLatitude) || other.birthLatitude == _this.birthLatitude)&&(identical(other.birthLongitude, _this.birthLongitude) || other.birthLongitude == _this.birthLongitude)&&(identical(other.birthTimeKnowledge, _this.birthTimeKnowledge) || other.birthTimeKnowledge == _this.birthTimeKnowledge)&&(identical(other.birthHour, _this.birthHour) || other.birthHour == _this.birthHour)&&(identical(other.birthMinute, _this.birthMinute) || other.birthMinute == _this.birthMinute)&&const DeepCollectionEquality().equals(other.interests, _this.interests)&&(identical(other.readingVoice, _this.readingVoice) || other.readingVoice == _this.readingVoice)&&(identical(other.readingLength, _this.readingLength) || other.readingLength == _this.readingLength)&&(identical(other.isPro, _this.isPro) || other.isPro == _this.isPro)&&(identical(other.hasJournalPin, _this.hasJournalPin) || other.hasJournalPin == _this.hasJournalPin)&&(identical(other.journalAiOptin, _this.journalAiOptin) || other.journalAiOptin == _this.journalAiOptin)&&(identical(other.hasVerifiedChart, _this.hasVerifiedChart) || other.hasVerifiedChart == _this.hasVerifiedChart)&&(identical(other.consentAccepted, _this.consentAccepted) || other.consentAccepted == _this.consentAccepted)&&(identical(other.profileSubmittedAt, _this.profileSubmittedAt) || other.profileSubmittedAt == _this.profileSubmittedAt)&&(identical(other.lastSubmittedCheckpoint, _this.lastSubmittedCheckpoint) || other.lastSubmittedCheckpoint == _this.lastSubmittedCheckpoint)&&(identical(other.nextRequiredCheckpoint, _this.nextRequiredCheckpoint) || other.nextRequiredCheckpoint == _this.nextRequiredCheckpoint)&&(identical(other.mode, _this.mode) || other.mode == _this.mode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AuthUserResponse;
  return Object.hashAll([runtimeType,_this.userId,_this.isNewUser,_this.hasCompletedOnboarding,_this.language,_this.timezone,_this.email,_this.name,_this.nameSource,_this.avatarUrl,_this.accessMode,_this.gender,_this.birthDate,_this.birthCity,_this.birthTimezone,_this.birthLatitude,_this.birthLongitude,_this.birthTimeKnowledge,_this.birthHour,_this.birthMinute,const DeepCollectionEquality().hash(_this.interests),_this.readingVoice,_this.readingLength,_this.isPro,_this.hasJournalPin,_this.journalAiOptin,_this.hasVerifiedChart,_this.consentAccepted,_this.profileSubmittedAt,_this.lastSubmittedCheckpoint,_this.nextRequiredCheckpoint,_this.mode]);
}

@override
String toString() {
  final _this = this as AuthUserResponse;
  return 'AuthUserResponse(userId: ${_this.userId}, isNewUser: ${_this.isNewUser}, hasCompletedOnboarding: ${_this.hasCompletedOnboarding}, language: ${_this.language}, timezone: ${_this.timezone}, email: ${_this.email}, name: ${_this.name}, nameSource: ${_this.nameSource}, avatarUrl: ${_this.avatarUrl}, accessMode: ${_this.accessMode}, gender: ${_this.gender}, birthDate: ${_this.birthDate}, birthCity: ${_this.birthCity}, birthTimezone: ${_this.birthTimezone}, birthLatitude: ${_this.birthLatitude}, birthLongitude: ${_this.birthLongitude}, birthTimeKnowledge: ${_this.birthTimeKnowledge}, birthHour: ${_this.birthHour}, birthMinute: ${_this.birthMinute}, interests: ${_this.interests}, readingVoice: ${_this.readingVoice}, readingLength: ${_this.readingLength}, isPro: ${_this.isPro}, hasJournalPin: ${_this.hasJournalPin}, journalAiOptin: ${_this.journalAiOptin}, hasVerifiedChart: ${_this.hasVerifiedChart}, consentAccepted: ${_this.consentAccepted}, profileSubmittedAt: ${_this.profileSubmittedAt}, lastSubmittedCheckpoint: ${_this.lastSubmittedCheckpoint}, nextRequiredCheckpoint: ${_this.nextRequiredCheckpoint}, mode: ${_this.mode})';
}


}

/// @nodoc
abstract mixin class $AuthUserResponseCopyWith<$Res>  {
  factory $AuthUserResponseCopyWith(AuthUserResponse value, $Res Function(AuthUserResponse) _then) = _$AuthUserResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'is_new_user') bool isNewUser,@JsonKey(name: 'has_completed_onboarding') bool hasCompletedOnboarding, String language, String? timezone, String? email, String? name,@JsonKey(name: 'name_source') UserNameSource? nameSource,@JsonKey(name: 'avatar_url') String? avatarUrl,@JsonKey(name: 'access_mode') AccessMode? accessMode, Gender? gender,@JsonKey(name: 'birth_date') DateTime? birthDate,@JsonKey(name: 'birth_city') String? birthCity,@JsonKey(name: 'birth_timezone') String? birthTimezone,@JsonKey(name: 'birth_latitude') double? birthLatitude,@JsonKey(name: 'birth_longitude') double? birthLongitude,@JsonKey(name: 'birth_time_knowledge') BirthTimeKnowledge? birthTimeKnowledge,@JsonKey(name: 'birth_hour') int? birthHour,@JsonKey(name: 'birth_minute') int? birthMinute, List<InterpretationDomain>? interests,@JsonKey(name: 'reading_voice') ReadingVoiceEnum? readingVoice,@JsonKey(name: 'reading_length') ReadingDepthEnum? readingLength,@JsonKey(name: 'is_pro') bool isPro,@JsonKey(name: 'has_journal_pin') bool? hasJournalPin,@JsonKey(name: 'journal_ai_optin') bool journalAiOptin,@JsonKey(name: 'has_verified_chart') bool? hasVerifiedChart,@JsonKey(name: 'consent_accepted') bool consentAccepted,@JsonKey(name: 'profile_submitted_at') DateTime? profileSubmittedAt,@JsonKey(name: 'last_submitted_checkpoint') OnboardingCheckpoint? lastSubmittedCheckpoint,@JsonKey(name: 'next_required_checkpoint') OnboardingCheckpoint? nextRequiredCheckpoint,@JsonKey(name: 'mode') AstrologyMode? mode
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
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? isNewUser = null,Object? hasCompletedOnboarding = null,Object? language = null,Object? timezone = freezed,Object? email = freezed,Object? name = freezed,Object? nameSource = freezed,Object? avatarUrl = freezed,Object? accessMode = freezed,Object? gender = freezed,Object? birthDate = freezed,Object? birthCity = freezed,Object? birthTimezone = freezed,Object? birthLatitude = freezed,Object? birthLongitude = freezed,Object? birthTimeKnowledge = freezed,Object? birthHour = freezed,Object? birthMinute = freezed,Object? interests = freezed,Object? readingVoice = freezed,Object? readingLength = freezed,Object? isPro = null,Object? hasJournalPin = freezed,Object? journalAiOptin = null,Object? hasVerifiedChart = freezed,Object? consentAccepted = null,Object? profileSubmittedAt = freezed,Object? lastSubmittedCheckpoint = freezed,Object? nextRequiredCheckpoint = freezed,Object? mode = freezed,}) {
  return _then(AuthUserResponse(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,isNewUser: null == isNewUser ? _self.isNewUser : isNewUser // ignore: cast_nullable_to_non_nullable
as bool,hasCompletedOnboarding: null == hasCompletedOnboarding ? _self.hasCompletedOnboarding : hasCompletedOnboarding // ignore: cast_nullable_to_non_nullable
as bool,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,nameSource: freezed == nameSource ? _self.nameSource : nameSource // ignore: cast_nullable_to_non_nullable
as UserNameSource?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,accessMode: freezed == accessMode ? _self.accessMode : accessMode // ignore: cast_nullable_to_non_nullable
as AccessMode?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,birthCity: freezed == birthCity ? _self.birthCity : birthCity // ignore: cast_nullable_to_non_nullable
as String?,birthTimezone: freezed == birthTimezone ? _self.birthTimezone : birthTimezone // ignore: cast_nullable_to_non_nullable
as String?,birthLatitude: freezed == birthLatitude ? _self.birthLatitude : birthLatitude // ignore: cast_nullable_to_non_nullable
as double?,birthLongitude: freezed == birthLongitude ? _self.birthLongitude : birthLongitude // ignore: cast_nullable_to_non_nullable
as double?,birthTimeKnowledge: freezed == birthTimeKnowledge ? _self.birthTimeKnowledge : birthTimeKnowledge // ignore: cast_nullable_to_non_nullable
as BirthTimeKnowledge?,birthHour: freezed == birthHour ? _self.birthHour : birthHour // ignore: cast_nullable_to_non_nullable
as int?,birthMinute: freezed == birthMinute ? _self.birthMinute : birthMinute // ignore: cast_nullable_to_non_nullable
as int?,interests: freezed == interests ? _self.interests : interests // ignore: cast_nullable_to_non_nullable
as List<InterpretationDomain>?,readingVoice: freezed == readingVoice ? _self.readingVoice : readingVoice // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum?,readingLength: freezed == readingLength ? _self.readingLength : readingLength // ignore: cast_nullable_to_non_nullable
as ReadingDepthEnum?,isPro: null == isPro ? _self.isPro : isPro // ignore: cast_nullable_to_non_nullable
as bool,hasJournalPin: freezed == hasJournalPin ? _self.hasJournalPin : hasJournalPin // ignore: cast_nullable_to_non_nullable
as bool?,journalAiOptin: null == journalAiOptin ? _self.journalAiOptin : journalAiOptin // ignore: cast_nullable_to_non_nullable
as bool,hasVerifiedChart: freezed == hasVerifiedChart ? _self.hasVerifiedChart : hasVerifiedChart // ignore: cast_nullable_to_non_nullable
as bool?,consentAccepted: null == consentAccepted ? _self.consentAccepted : consentAccepted // ignore: cast_nullable_to_non_nullable
as bool,profileSubmittedAt: freezed == profileSubmittedAt ? _self.profileSubmittedAt : profileSubmittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastSubmittedCheckpoint: freezed == lastSubmittedCheckpoint ? _self.lastSubmittedCheckpoint : lastSubmittedCheckpoint // ignore: cast_nullable_to_non_nullable
as OnboardingCheckpoint?,nextRequiredCheckpoint: freezed == nextRequiredCheckpoint ? _self.nextRequiredCheckpoint : nextRequiredCheckpoint // ignore: cast_nullable_to_non_nullable
as OnboardingCheckpoint?,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'is_new_user')  bool isNewUser, @JsonKey(name: 'has_completed_onboarding')  bool hasCompletedOnboarding,  String language,  String? timezone,  String? email,  String? name, @JsonKey(name: 'name_source')  UserNameSource? nameSource, @JsonKey(name: 'avatar_url')  String? avatarUrl, @JsonKey(name: 'access_mode')  AccessMode? accessMode,  Gender? gender, @JsonKey(name: 'birth_date')  DateTime? birthDate, @JsonKey(name: 'birth_city')  String? birthCity, @JsonKey(name: 'birth_timezone')  String? birthTimezone, @JsonKey(name: 'birth_latitude')  double? birthLatitude, @JsonKey(name: 'birth_longitude')  double? birthLongitude, @JsonKey(name: 'birth_time_knowledge')  BirthTimeKnowledge? birthTimeKnowledge, @JsonKey(name: 'birth_hour')  int? birthHour, @JsonKey(name: 'birth_minute')  int? birthMinute,  List<InterpretationDomain>? interests, @JsonKey(name: 'reading_voice')  ReadingVoiceEnum? readingVoice, @JsonKey(name: 'reading_length')  ReadingDepthEnum? readingLength, @JsonKey(name: 'is_pro')  bool isPro, @JsonKey(name: 'has_journal_pin')  bool? hasJournalPin, @JsonKey(name: 'journal_ai_optin')  bool journalAiOptin, @JsonKey(name: 'has_verified_chart')  bool? hasVerifiedChart, @JsonKey(name: 'consent_accepted')  bool consentAccepted, @JsonKey(name: 'profile_submitted_at')  DateTime? profileSubmittedAt, @JsonKey(name: 'last_submitted_checkpoint')  OnboardingCheckpoint? lastSubmittedCheckpoint, @JsonKey(name: 'next_required_checkpoint')  OnboardingCheckpoint? nextRequiredCheckpoint, @JsonKey(name: 'mode')  AstrologyMode? mode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthUserResponse() when $default != null:
return $default(_that.userId,_that.isNewUser,_that.hasCompletedOnboarding,_that.language,_that.timezone,_that.email,_that.name,_that.nameSource,_that.avatarUrl,_that.accessMode,_that.gender,_that.birthDate,_that.birthCity,_that.birthTimezone,_that.birthLatitude,_that.birthLongitude,_that.birthTimeKnowledge,_that.birthHour,_that.birthMinute,_that.interests,_that.readingVoice,_that.readingLength,_that.isPro,_that.hasJournalPin,_that.journalAiOptin,_that.hasVerifiedChart,_that.consentAccepted,_that.profileSubmittedAt,_that.lastSubmittedCheckpoint,_that.nextRequiredCheckpoint,_that.mode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'is_new_user')  bool isNewUser, @JsonKey(name: 'has_completed_onboarding')  bool hasCompletedOnboarding,  String language,  String? timezone,  String? email,  String? name, @JsonKey(name: 'name_source')  UserNameSource? nameSource, @JsonKey(name: 'avatar_url')  String? avatarUrl, @JsonKey(name: 'access_mode')  AccessMode? accessMode,  Gender? gender, @JsonKey(name: 'birth_date')  DateTime? birthDate, @JsonKey(name: 'birth_city')  String? birthCity, @JsonKey(name: 'birth_timezone')  String? birthTimezone, @JsonKey(name: 'birth_latitude')  double? birthLatitude, @JsonKey(name: 'birth_longitude')  double? birthLongitude, @JsonKey(name: 'birth_time_knowledge')  BirthTimeKnowledge? birthTimeKnowledge, @JsonKey(name: 'birth_hour')  int? birthHour, @JsonKey(name: 'birth_minute')  int? birthMinute,  List<InterpretationDomain>? interests, @JsonKey(name: 'reading_voice')  ReadingVoiceEnum? readingVoice, @JsonKey(name: 'reading_length')  ReadingDepthEnum? readingLength, @JsonKey(name: 'is_pro')  bool isPro, @JsonKey(name: 'has_journal_pin')  bool? hasJournalPin, @JsonKey(name: 'journal_ai_optin')  bool journalAiOptin, @JsonKey(name: 'has_verified_chart')  bool? hasVerifiedChart, @JsonKey(name: 'consent_accepted')  bool consentAccepted, @JsonKey(name: 'profile_submitted_at')  DateTime? profileSubmittedAt, @JsonKey(name: 'last_submitted_checkpoint')  OnboardingCheckpoint? lastSubmittedCheckpoint, @JsonKey(name: 'next_required_checkpoint')  OnboardingCheckpoint? nextRequiredCheckpoint, @JsonKey(name: 'mode')  AstrologyMode? mode)  $default,) {final _that = this;
switch (_that) {
case _AuthUserResponse():
return $default(_that.userId,_that.isNewUser,_that.hasCompletedOnboarding,_that.language,_that.timezone,_that.email,_that.name,_that.nameSource,_that.avatarUrl,_that.accessMode,_that.gender,_that.birthDate,_that.birthCity,_that.birthTimezone,_that.birthLatitude,_that.birthLongitude,_that.birthTimeKnowledge,_that.birthHour,_that.birthMinute,_that.interests,_that.readingVoice,_that.readingLength,_that.isPro,_that.hasJournalPin,_that.journalAiOptin,_that.hasVerifiedChart,_that.consentAccepted,_that.profileSubmittedAt,_that.lastSubmittedCheckpoint,_that.nextRequiredCheckpoint,_that.mode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'is_new_user')  bool isNewUser, @JsonKey(name: 'has_completed_onboarding')  bool hasCompletedOnboarding,  String language,  String? timezone,  String? email,  String? name, @JsonKey(name: 'name_source')  UserNameSource? nameSource, @JsonKey(name: 'avatar_url')  String? avatarUrl, @JsonKey(name: 'access_mode')  AccessMode? accessMode,  Gender? gender, @JsonKey(name: 'birth_date')  DateTime? birthDate, @JsonKey(name: 'birth_city')  String? birthCity, @JsonKey(name: 'birth_timezone')  String? birthTimezone, @JsonKey(name: 'birth_latitude')  double? birthLatitude, @JsonKey(name: 'birth_longitude')  double? birthLongitude, @JsonKey(name: 'birth_time_knowledge')  BirthTimeKnowledge? birthTimeKnowledge, @JsonKey(name: 'birth_hour')  int? birthHour, @JsonKey(name: 'birth_minute')  int? birthMinute,  List<InterpretationDomain>? interests, @JsonKey(name: 'reading_voice')  ReadingVoiceEnum? readingVoice, @JsonKey(name: 'reading_length')  ReadingDepthEnum? readingLength, @JsonKey(name: 'is_pro')  bool isPro, @JsonKey(name: 'has_journal_pin')  bool? hasJournalPin, @JsonKey(name: 'journal_ai_optin')  bool journalAiOptin, @JsonKey(name: 'has_verified_chart')  bool? hasVerifiedChart, @JsonKey(name: 'consent_accepted')  bool consentAccepted, @JsonKey(name: 'profile_submitted_at')  DateTime? profileSubmittedAt, @JsonKey(name: 'last_submitted_checkpoint')  OnboardingCheckpoint? lastSubmittedCheckpoint, @JsonKey(name: 'next_required_checkpoint')  OnboardingCheckpoint? nextRequiredCheckpoint, @JsonKey(name: 'mode')  AstrologyMode? mode)?  $default,) {final _that = this;
switch (_that) {
case _AuthUserResponse() when $default != null:
return $default(_that.userId,_that.isNewUser,_that.hasCompletedOnboarding,_that.language,_that.timezone,_that.email,_that.name,_that.nameSource,_that.avatarUrl,_that.accessMode,_that.gender,_that.birthDate,_that.birthCity,_that.birthTimezone,_that.birthLatitude,_that.birthLongitude,_that.birthTimeKnowledge,_that.birthHour,_that.birthMinute,_that.interests,_that.readingVoice,_that.readingLength,_that.isPro,_that.hasJournalPin,_that.journalAiOptin,_that.hasVerifiedChart,_that.consentAccepted,_that.profileSubmittedAt,_that.lastSubmittedCheckpoint,_that.nextRequiredCheckpoint,_that.mode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _AuthUserResponse implements AuthUserResponse {
  const _AuthUserResponse({@JsonKey(name: 'user_id') required this.userId, @JsonKey(name: 'is_new_user') required this.isNewUser, @JsonKey(name: 'has_completed_onboarding') required this.hasCompletedOnboarding, required this.language, this.timezone, this.email, this.name, @JsonKey(name: 'name_source') this.nameSource, @JsonKey(name: 'avatar_url') this.avatarUrl, @JsonKey(name: 'access_mode') this.accessMode, this.gender, @JsonKey(name: 'birth_date') this.birthDate, @JsonKey(name: 'birth_city') this.birthCity, @JsonKey(name: 'birth_timezone') this.birthTimezone, @JsonKey(name: 'birth_latitude') this.birthLatitude, @JsonKey(name: 'birth_longitude') this.birthLongitude, @JsonKey(name: 'birth_time_knowledge') this.birthTimeKnowledge, @JsonKey(name: 'birth_hour') this.birthHour, @JsonKey(name: 'birth_minute') this.birthMinute,  List<InterpretationDomain>? interests, @JsonKey(name: 'reading_voice') this.readingVoice, @JsonKey(name: 'reading_length') this.readingLength, @JsonKey(name: 'is_pro') this.isPro = false, @JsonKey(name: 'has_journal_pin') this.hasJournalPin, @JsonKey(name: 'journal_ai_optin') this.journalAiOptin = false, @JsonKey(name: 'has_verified_chart') this.hasVerifiedChart, @JsonKey(name: 'consent_accepted') this.consentAccepted = false, @JsonKey(name: 'profile_submitted_at') this.profileSubmittedAt, @JsonKey(name: 'last_submitted_checkpoint') this.lastSubmittedCheckpoint, @JsonKey(name: 'next_required_checkpoint') this.nextRequiredCheckpoint, @JsonKey(name: 'mode') this.mode}): _interests = interests;
  factory _AuthUserResponse.fromJson(Map<String, dynamic> json) => _$AuthUserResponseFromJson(json);

/// Stable user identifier assigned by the backend.
@override@JsonKey(name: 'user_id') final  String userId;
/// True when this social-auth request created the user account.
@override@JsonKey(name: 'is_new_user') final  bool isNewUser;
/// True after the user has completed the onboarding flow.
@override@JsonKey(name: 'has_completed_onboarding') final  bool hasCompletedOnboarding;
/// Preferred language stored for the user.
@override final  String language;
/// Account notification IANA zone under `timezone`, independent of
/// `birth_timezone`; null/absence means an older snapshot has no device zone.
@override final  String? timezone;
/// Identity email under the `email` key; null does not imply Profile completion.
@override final  String? email;
/// User-facing display name, when available.
@override final  String? name;
/// `name_source` records whether social login or onboarding supplied
/// [name]. Null/absence is safe; an unknown non-null value fails fast.
@override@JsonKey(name: 'name_source') final  UserNameSource? nameSource;
/// Profile image URL, when available.
@override@JsonKey(name: 'avatar_url') final  String? avatarUrl;
/// Entry mode selected during onboarding (`journal` or `life_map`); null
/// before consent. Unknown non-null access modes fail fast.
@override@JsonKey(name: 'access_mode') final  AccessMode? accessMode;
/// Optional `gender` using the documented F02 profile values.
@override final  Gender? gender;
/// Nullable ISO `birth_date` calendar value from the canonical snapshot.
@override@JsonKey(name: 'birth_date') final  DateTime? birthDate;
/// Nullable partial birthplace city from the `birth_city` wire key.
@override@JsonKey(name: 'birth_city') final  String? birthCity;
/// Nullable partial IANA birthplace zone from `birth_timezone`.
@override@JsonKey(name: 'birth_timezone') final  String? birthTimezone;
/// Nullable birthplace latitude in decimal degrees from `birth_latitude`.
@override@JsonKey(name: 'birth_latitude') final  double? birthLatitude;
/// Nullable birthplace longitude in decimal degrees from `birth_longitude`.
@override@JsonKey(name: 'birth_longitude') final  double? birthLongitude;
/// Explicit saved `birth_time_knowledge`; unknown wire values fail parsing.
@override@JsonKey(name: 'birth_time_knowledge') final  BirthTimeKnowledge? birthTimeKnowledge;
/// Nullable 24-hour birth-hour component from `birth_hour`.
@override@JsonKey(name: 'birth_hour') final  int? birthHour;
/// Nullable birth-minute component from `birth_minute`.
@override@JsonKey(name: 'birth_minute') final  int? birthMinute;
/// One-element canonical interest list; unknown enum values fail parsing.
 final  List<InterpretationDomain>? _interests;
/// One-element canonical interest list; unknown enum values fail parsing.
@override List<InterpretationDomain>? get interests {
  final value = _interests;
  if (value == null) return null;
  if (_interests is EqualUnmodifiableListView) return _interests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Nullable `reading_voice` preference; unknown non-null values fail fast.
@override@JsonKey(name: 'reading_voice') final  ReadingVoiceEnum? readingVoice;
/// Nullable `reading_length` preference; unknown non-null values fail fast.
@override@JsonKey(name: 'reading_length') final  ReadingDepthEnum? readingLength;
/// `is_pro` entitlement flag; defaults to false only when absent.
@override@JsonKey(name: 'is_pro') final  bool isPro;
/// Whether the account has configured a journal PIN. This is a safe
/// boolean projection; the PIN hash is never part of the response.
@override@JsonKey(name: 'has_journal_pin') final  bool? hasJournalPin;
/// REQ-JOUR-003 — whether The Priest may read journal entries for context.
/// Defaults to false only when absent (older backends), which matches the
/// column default.
@override@JsonKey(name: 'journal_ai_optin') final  bool journalAiOptin;
/// Additive `has_verified_chart`: true when life_map access has a verified
/// birth time and Core chart ids. Null when absent (older backends).
@override@JsonKey(name: 'has_verified_chart') final  bool? hasVerifiedChart;
/// `consent_accepted` is true only after both mandatory consents commit.
@override@JsonKey(name: 'consent_accepted') final  bool consentAccepted;
/// Nullable ISO `profile_submitted_at` marker proving Profile submission.
@override@JsonKey(name: 'profile_submitted_at') final  DateTime? profileSubmittedAt;
/// Nullable audit-only `last_submitted_checkpoint`; unknown non-null
/// checkpoint values fail fast instead of fabricating progress.
@override@JsonKey(name: 'last_submitted_checkpoint') final  OnboardingCheckpoint? lastSubmittedCheckpoint;
/// Nullable authoritative `next_required_checkpoint`; unknown non-null
/// values fail fast and are never inferred locally.
@override@JsonKey(name: 'next_required_checkpoint') final  OnboardingCheckpoint? nextRequiredCheckpoint;
/// Nullable conversation `mode`; unknown non-null values fail fast.
@override@JsonKey(name: 'mode') final  AstrologyMode? mode;

/// Create a copy of AuthUserResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthUserResponseCopyWith<_AuthUserResponse> get copyWith => __$AuthUserResponseCopyWithImpl<_AuthUserResponse>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthUserResponse&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.isNewUser, isNewUser) || other.isNewUser == isNewUser)&&(identical(other.hasCompletedOnboarding, hasCompletedOnboarding) || other.hasCompletedOnboarding == hasCompletedOnboarding)&&(identical(other.language, language) || other.language == language)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.email, email) || other.email == email)&&(identical(other.name, name) || other.name == name)&&(identical(other.nameSource, nameSource) || other.nameSource == nameSource)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.accessMode, accessMode) || other.accessMode == accessMode)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.birthCity, birthCity) || other.birthCity == birthCity)&&(identical(other.birthTimezone, birthTimezone) || other.birthTimezone == birthTimezone)&&(identical(other.birthLatitude, birthLatitude) || other.birthLatitude == birthLatitude)&&(identical(other.birthLongitude, birthLongitude) || other.birthLongitude == birthLongitude)&&(identical(other.birthTimeKnowledge, birthTimeKnowledge) || other.birthTimeKnowledge == birthTimeKnowledge)&&(identical(other.birthHour, birthHour) || other.birthHour == birthHour)&&(identical(other.birthMinute, birthMinute) || other.birthMinute == birthMinute)&&const DeepCollectionEquality().equals(other.interests, _interests)&&(identical(other.readingVoice, readingVoice) || other.readingVoice == readingVoice)&&(identical(other.readingLength, readingLength) || other.readingLength == readingLength)&&(identical(other.isPro, isPro) || other.isPro == isPro)&&(identical(other.hasJournalPin, hasJournalPin) || other.hasJournalPin == hasJournalPin)&&(identical(other.journalAiOptin, journalAiOptin) || other.journalAiOptin == journalAiOptin)&&(identical(other.hasVerifiedChart, hasVerifiedChart) || other.hasVerifiedChart == hasVerifiedChart)&&(identical(other.consentAccepted, consentAccepted) || other.consentAccepted == consentAccepted)&&(identical(other.profileSubmittedAt, profileSubmittedAt) || other.profileSubmittedAt == profileSubmittedAt)&&(identical(other.lastSubmittedCheckpoint, lastSubmittedCheckpoint) || other.lastSubmittedCheckpoint == lastSubmittedCheckpoint)&&(identical(other.nextRequiredCheckpoint, nextRequiredCheckpoint) || other.nextRequiredCheckpoint == nextRequiredCheckpoint)&&(identical(other.mode, mode) || other.mode == mode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,userId,isNewUser,hasCompletedOnboarding,language,timezone,email,name,nameSource,avatarUrl,accessMode,gender,birthDate,birthCity,birthTimezone,birthLatitude,birthLongitude,birthTimeKnowledge,birthHour,birthMinute,const DeepCollectionEquality().hash(_interests),readingVoice,readingLength,isPro,hasJournalPin,journalAiOptin,hasVerifiedChart,consentAccepted,profileSubmittedAt,lastSubmittedCheckpoint,nextRequiredCheckpoint,mode]);
}

@override
String toString() {
    return 'AuthUserResponse(userId: $userId, isNewUser: $isNewUser, hasCompletedOnboarding: $hasCompletedOnboarding, language: $language, timezone: $timezone, email: $email, name: $name, nameSource: $nameSource, avatarUrl: $avatarUrl, accessMode: $accessMode, gender: $gender, birthDate: $birthDate, birthCity: $birthCity, birthTimezone: $birthTimezone, birthLatitude: $birthLatitude, birthLongitude: $birthLongitude, birthTimeKnowledge: $birthTimeKnowledge, birthHour: $birthHour, birthMinute: $birthMinute, interests: $interests, readingVoice: $readingVoice, readingLength: $readingLength, isPro: $isPro, hasJournalPin: $hasJournalPin, journalAiOptin: $journalAiOptin, hasVerifiedChart: $hasVerifiedChart, consentAccepted: $consentAccepted, profileSubmittedAt: $profileSubmittedAt, lastSubmittedCheckpoint: $lastSubmittedCheckpoint, nextRequiredCheckpoint: $nextRequiredCheckpoint, mode: $mode)';
}


}

/// @nodoc
abstract mixin class _$AuthUserResponseCopyWith<$Res> implements $AuthUserResponseCopyWith<$Res> {
  factory _$AuthUserResponseCopyWith(_AuthUserResponse value, $Res Function(_AuthUserResponse) _then) = __$AuthUserResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'is_new_user') bool isNewUser,@JsonKey(name: 'has_completed_onboarding') bool hasCompletedOnboarding, String language, String? timezone, String? email, String? name,@JsonKey(name: 'name_source') UserNameSource? nameSource,@JsonKey(name: 'avatar_url') String? avatarUrl,@JsonKey(name: 'access_mode') AccessMode? accessMode, Gender? gender,@JsonKey(name: 'birth_date') DateTime? birthDate,@JsonKey(name: 'birth_city') String? birthCity,@JsonKey(name: 'birth_timezone') String? birthTimezone,@JsonKey(name: 'birth_latitude') double? birthLatitude,@JsonKey(name: 'birth_longitude') double? birthLongitude,@JsonKey(name: 'birth_time_knowledge') BirthTimeKnowledge? birthTimeKnowledge,@JsonKey(name: 'birth_hour') int? birthHour,@JsonKey(name: 'birth_minute') int? birthMinute, List<InterpretationDomain>? interests,@JsonKey(name: 'reading_voice') ReadingVoiceEnum? readingVoice,@JsonKey(name: 'reading_length') ReadingDepthEnum? readingLength,@JsonKey(name: 'is_pro') bool isPro,@JsonKey(name: 'has_journal_pin') bool? hasJournalPin,@JsonKey(name: 'journal_ai_optin') bool journalAiOptin,@JsonKey(name: 'has_verified_chart') bool? hasVerifiedChart,@JsonKey(name: 'consent_accepted') bool consentAccepted,@JsonKey(name: 'profile_submitted_at') DateTime? profileSubmittedAt,@JsonKey(name: 'last_submitted_checkpoint') OnboardingCheckpoint? lastSubmittedCheckpoint,@JsonKey(name: 'next_required_checkpoint') OnboardingCheckpoint? nextRequiredCheckpoint,@JsonKey(name: 'mode') AstrologyMode? mode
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
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? isNewUser = null,Object? hasCompletedOnboarding = null,Object? language = null,Object? timezone = freezed,Object? email = freezed,Object? name = freezed,Object? nameSource = freezed,Object? avatarUrl = freezed,Object? accessMode = freezed,Object? gender = freezed,Object? birthDate = freezed,Object? birthCity = freezed,Object? birthTimezone = freezed,Object? birthLatitude = freezed,Object? birthLongitude = freezed,Object? birthTimeKnowledge = freezed,Object? birthHour = freezed,Object? birthMinute = freezed,Object? interests = freezed,Object? readingVoice = freezed,Object? readingLength = freezed,Object? isPro = null,Object? hasJournalPin = freezed,Object? journalAiOptin = null,Object? hasVerifiedChart = freezed,Object? consentAccepted = null,Object? profileSubmittedAt = freezed,Object? lastSubmittedCheckpoint = freezed,Object? nextRequiredCheckpoint = freezed,Object? mode = freezed,}) {
  return _then(_AuthUserResponse(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,isNewUser: null == isNewUser ? _self.isNewUser : isNewUser // ignore: cast_nullable_to_non_nullable
as bool,hasCompletedOnboarding: null == hasCompletedOnboarding ? _self.hasCompletedOnboarding : hasCompletedOnboarding // ignore: cast_nullable_to_non_nullable
as bool,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,nameSource: freezed == nameSource ? _self.nameSource : nameSource // ignore: cast_nullable_to_non_nullable
as UserNameSource?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,accessMode: freezed == accessMode ? _self.accessMode : accessMode // ignore: cast_nullable_to_non_nullable
as AccessMode?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,birthCity: freezed == birthCity ? _self.birthCity : birthCity // ignore: cast_nullable_to_non_nullable
as String?,birthTimezone: freezed == birthTimezone ? _self.birthTimezone : birthTimezone // ignore: cast_nullable_to_non_nullable
as String?,birthLatitude: freezed == birthLatitude ? _self.birthLatitude : birthLatitude // ignore: cast_nullable_to_non_nullable
as double?,birthLongitude: freezed == birthLongitude ? _self.birthLongitude : birthLongitude // ignore: cast_nullable_to_non_nullable
as double?,birthTimeKnowledge: freezed == birthTimeKnowledge ? _self.birthTimeKnowledge : birthTimeKnowledge // ignore: cast_nullable_to_non_nullable
as BirthTimeKnowledge?,birthHour: freezed == birthHour ? _self.birthHour : birthHour // ignore: cast_nullable_to_non_nullable
as int?,birthMinute: freezed == birthMinute ? _self.birthMinute : birthMinute // ignore: cast_nullable_to_non_nullable
as int?,interests: freezed == interests ? _self._interests : interests // ignore: cast_nullable_to_non_nullable
as List<InterpretationDomain>?,readingVoice: freezed == readingVoice ? _self.readingVoice : readingVoice // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum?,readingLength: freezed == readingLength ? _self.readingLength : readingLength // ignore: cast_nullable_to_non_nullable
as ReadingDepthEnum?,isPro: null == isPro ? _self.isPro : isPro // ignore: cast_nullable_to_non_nullable
as bool,hasJournalPin: freezed == hasJournalPin ? _self.hasJournalPin : hasJournalPin // ignore: cast_nullable_to_non_nullable
as bool?,journalAiOptin: null == journalAiOptin ? _self.journalAiOptin : journalAiOptin // ignore: cast_nullable_to_non_nullable
as bool,hasVerifiedChart: freezed == hasVerifiedChart ? _self.hasVerifiedChart : hasVerifiedChart // ignore: cast_nullable_to_non_nullable
as bool?,consentAccepted: null == consentAccepted ? _self.consentAccepted : consentAccepted // ignore: cast_nullable_to_non_nullable
as bool,profileSubmittedAt: freezed == profileSubmittedAt ? _self.profileSubmittedAt : profileSubmittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastSubmittedCheckpoint: freezed == lastSubmittedCheckpoint ? _self.lastSubmittedCheckpoint : lastSubmittedCheckpoint // ignore: cast_nullable_to_non_nullable
as OnboardingCheckpoint?,nextRequiredCheckpoint: freezed == nextRequiredCheckpoint ? _self.nextRequiredCheckpoint : nextRequiredCheckpoint // ignore: cast_nullable_to_non_nullable
as OnboardingCheckpoint?,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode?,
  ));
}


}

// dart format on
