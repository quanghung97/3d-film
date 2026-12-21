// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UserEntity {

/// Stable user identifier assigned by the backend.
 String get id;/// Whether the social-login exchange created a new account.
 bool get isNewUser;/// Whether the user has completed the onboarding flow.
 bool get hasCompletedOnboarding;/// Preferred language stored for the user.
 String get language;/// Account notification IANA zone last confirmed by the server, independent
/// of [birthTimezone]; null means unknown in an older snapshot or cache.
 String? get timezone;/// Post-onboarding entry mode (`journal` or `life_map`); null beforehand.
 AccessMode? get accessMode;/// Optional contact email when the current domain source provides one.
 String? get email;/// User-facing display name.
 String? get name;/// URL of the user's profile image, when available.
 String? get avatarUrl; Gender? get gender; DateTime? get birthDate;/// Partial birthplace city from the canonical server snapshot.
 String? get birthCity;/// Partial birthplace IANA timezone from the canonical server snapshot.
 String? get birthTimezone;/// Partial birthplace latitude in decimal degrees, when available.
 double? get birthLatitude;/// Partial birthplace longitude in decimal degrees, when available.
 double? get birthLongitude; BirthTimeKnowledge? get birthTimeKnowledge;/// Birth hour in 24-hour format: 0...23.
 int? get birthHour;/// Birth minute: 0...59.
 int? get birthMinute; List<InterpretationDomain>? get interests; ReadingVoiceEnum? get readingVoice; ReadingDepthEnum? get readingLength;/// Server-resolved entitlement tier.
 PaymentPlan get plan;/// REQ-JOUR-003 — whether The Priest may read journal entries for
/// context. The Profile toggle renders from this, so it survives a
/// reinstall instead of defaulting to off for a user who opted in.
 bool get journalAiOptin;/// Whether the account has configured a journal PIN. Null means the
/// snapshot predates this additive field, so callers should fall back to
/// the journal status endpoint.
 bool? get hasJournalPin;/// Whether Life Map and Film can use a verified natal chart. Null means
/// the snapshot predates this additive field; only `false` reopens
/// birth-time onboarding.
 bool? get hasVerifiedChart;/// Whether required onboarding consent has been accepted.
 bool get consentAccepted;/// Provenance of the current name, if the backend has recorded one.
 UserNameSource? get nameSource;/// Sole durable proof that the user submitted the Profile checkpoint.
 DateTime? get profileSubmittedAt;/// Last successfully persisted checkpoint, retained only for audit display.
 OnboardingCheckpoint? get lastSubmittedCheckpoint;/// Server-provided resume hint retained for transport compatibility.
/// Mobile navigation uses [computedNextRequiredCheckpoint] instead.
 OnboardingCheckpoint? get nextRequiredCheckpoint; AstrologyMode? get mode;
/// Create a copy of UserEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserEntityCopyWith<UserEntity> get copyWith => _$UserEntityCopyWithImpl<UserEntity>(this as UserEntity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UserEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserEntity&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.isNewUser, _this.isNewUser) || other.isNewUser == _this.isNewUser)&&(identical(other.hasCompletedOnboarding, _this.hasCompletedOnboarding) || other.hasCompletedOnboarding == _this.hasCompletedOnboarding)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.accessMode, _this.accessMode) || other.accessMode == _this.accessMode)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.avatarUrl, _this.avatarUrl) || other.avatarUrl == _this.avatarUrl)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.birthCity, _this.birthCity) || other.birthCity == _this.birthCity)&&(identical(other.birthTimezone, _this.birthTimezone) || other.birthTimezone == _this.birthTimezone)&&(identical(other.birthLatitude, _this.birthLatitude) || other.birthLatitude == _this.birthLatitude)&&(identical(other.birthLongitude, _this.birthLongitude) || other.birthLongitude == _this.birthLongitude)&&(identical(other.birthTimeKnowledge, _this.birthTimeKnowledge) || other.birthTimeKnowledge == _this.birthTimeKnowledge)&&(identical(other.birthHour, _this.birthHour) || other.birthHour == _this.birthHour)&&(identical(other.birthMinute, _this.birthMinute) || other.birthMinute == _this.birthMinute)&&const DeepCollectionEquality().equals(other.interests, _this.interests)&&(identical(other.readingVoice, _this.readingVoice) || other.readingVoice == _this.readingVoice)&&(identical(other.readingLength, _this.readingLength) || other.readingLength == _this.readingLength)&&(identical(other.plan, _this.plan) || other.plan == _this.plan)&&(identical(other.journalAiOptin, _this.journalAiOptin) || other.journalAiOptin == _this.journalAiOptin)&&(identical(other.hasJournalPin, _this.hasJournalPin) || other.hasJournalPin == _this.hasJournalPin)&&(identical(other.hasVerifiedChart, _this.hasVerifiedChart) || other.hasVerifiedChart == _this.hasVerifiedChart)&&(identical(other.consentAccepted, _this.consentAccepted) || other.consentAccepted == _this.consentAccepted)&&(identical(other.nameSource, _this.nameSource) || other.nameSource == _this.nameSource)&&(identical(other.profileSubmittedAt, _this.profileSubmittedAt) || other.profileSubmittedAt == _this.profileSubmittedAt)&&(identical(other.lastSubmittedCheckpoint, _this.lastSubmittedCheckpoint) || other.lastSubmittedCheckpoint == _this.lastSubmittedCheckpoint)&&(identical(other.nextRequiredCheckpoint, _this.nextRequiredCheckpoint) || other.nextRequiredCheckpoint == _this.nextRequiredCheckpoint)&&(identical(other.mode, _this.mode) || other.mode == _this.mode));
}


@override
int get hashCode {
  final _this = this as UserEntity;
  return Object.hashAll([runtimeType,_this.id,_this.isNewUser,_this.hasCompletedOnboarding,_this.language,_this.timezone,_this.accessMode,_this.email,_this.name,_this.avatarUrl,_this.gender,_this.birthDate,_this.birthCity,_this.birthTimezone,_this.birthLatitude,_this.birthLongitude,_this.birthTimeKnowledge,_this.birthHour,_this.birthMinute,const DeepCollectionEquality().hash(_this.interests),_this.readingVoice,_this.readingLength,_this.plan,_this.journalAiOptin,_this.hasJournalPin,_this.hasVerifiedChart,_this.consentAccepted,_this.nameSource,_this.profileSubmittedAt,_this.lastSubmittedCheckpoint,_this.nextRequiredCheckpoint,_this.mode]);
}

@override
String toString() {
  final _this = this as UserEntity;
  return 'UserEntity(id: ${_this.id}, isNewUser: ${_this.isNewUser}, hasCompletedOnboarding: ${_this.hasCompletedOnboarding}, language: ${_this.language}, timezone: ${_this.timezone}, accessMode: ${_this.accessMode}, email: ${_this.email}, name: ${_this.name}, avatarUrl: ${_this.avatarUrl}, gender: ${_this.gender}, birthDate: ${_this.birthDate}, birthCity: ${_this.birthCity}, birthTimezone: ${_this.birthTimezone}, birthLatitude: ${_this.birthLatitude}, birthLongitude: ${_this.birthLongitude}, birthTimeKnowledge: ${_this.birthTimeKnowledge}, birthHour: ${_this.birthHour}, birthMinute: ${_this.birthMinute}, interests: ${_this.interests}, readingVoice: ${_this.readingVoice}, readingLength: ${_this.readingLength}, plan: ${_this.plan}, journalAiOptin: ${_this.journalAiOptin}, hasJournalPin: ${_this.hasJournalPin}, hasVerifiedChart: ${_this.hasVerifiedChart}, consentAccepted: ${_this.consentAccepted}, nameSource: ${_this.nameSource}, profileSubmittedAt: ${_this.profileSubmittedAt}, lastSubmittedCheckpoint: ${_this.lastSubmittedCheckpoint}, nextRequiredCheckpoint: ${_this.nextRequiredCheckpoint}, mode: ${_this.mode})';
}


}

/// @nodoc
abstract mixin class $UserEntityCopyWith<$Res>  {
  factory $UserEntityCopyWith(UserEntity value, $Res Function(UserEntity) _then) = _$UserEntityCopyWithImpl;
@useResult
$Res call({
 String id, bool isNewUser, bool hasCompletedOnboarding, String language, String? timezone, AccessMode? accessMode, String? email, String? name, String? avatarUrl, Gender? gender, DateTime? birthDate, String? birthCity, String? birthTimezone, double? birthLatitude, double? birthLongitude, BirthTimeKnowledge? birthTimeKnowledge, int? birthHour, int? birthMinute, List<InterpretationDomain>? interests, ReadingVoiceEnum? readingVoice, ReadingDepthEnum? readingLength, PaymentPlan plan, bool journalAiOptin, bool? hasJournalPin, bool? hasVerifiedChart, bool consentAccepted, UserNameSource? nameSource, DateTime? profileSubmittedAt, OnboardingCheckpoint? lastSubmittedCheckpoint, OnboardingCheckpoint? nextRequiredCheckpoint, AstrologyMode? mode
});




}
/// @nodoc
class _$UserEntityCopyWithImpl<$Res>
    implements $UserEntityCopyWith<$Res> {
  _$UserEntityCopyWithImpl(this._self, this._then);

  final UserEntity _self;
  final $Res Function(UserEntity) _then;

/// Create a copy of UserEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? isNewUser = null,Object? hasCompletedOnboarding = null,Object? language = null,Object? timezone = freezed,Object? accessMode = freezed,Object? email = freezed,Object? name = freezed,Object? avatarUrl = freezed,Object? gender = freezed,Object? birthDate = freezed,Object? birthCity = freezed,Object? birthTimezone = freezed,Object? birthLatitude = freezed,Object? birthLongitude = freezed,Object? birthTimeKnowledge = freezed,Object? birthHour = freezed,Object? birthMinute = freezed,Object? interests = freezed,Object? readingVoice = freezed,Object? readingLength = freezed,Object? plan = null,Object? journalAiOptin = null,Object? hasJournalPin = freezed,Object? hasVerifiedChart = freezed,Object? consentAccepted = null,Object? nameSource = freezed,Object? profileSubmittedAt = freezed,Object? lastSubmittedCheckpoint = freezed,Object? nextRequiredCheckpoint = freezed,Object? mode = freezed,}) {
  return _then(UserEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,isNewUser: null == isNewUser ? _self.isNewUser : isNewUser // ignore: cast_nullable_to_non_nullable
as bool,hasCompletedOnboarding: null == hasCompletedOnboarding ? _self.hasCompletedOnboarding : hasCompletedOnboarding // ignore: cast_nullable_to_non_nullable
as bool,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,accessMode: freezed == accessMode ? _self.accessMode : accessMode // ignore: cast_nullable_to_non_nullable
as AccessMode?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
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
as ReadingDepthEnum?,plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as PaymentPlan,journalAiOptin: null == journalAiOptin ? _self.journalAiOptin : journalAiOptin // ignore: cast_nullable_to_non_nullable
as bool,hasJournalPin: freezed == hasJournalPin ? _self.hasJournalPin : hasJournalPin // ignore: cast_nullable_to_non_nullable
as bool?,hasVerifiedChart: freezed == hasVerifiedChart ? _self.hasVerifiedChart : hasVerifiedChart // ignore: cast_nullable_to_non_nullable
as bool?,consentAccepted: null == consentAccepted ? _self.consentAccepted : consentAccepted // ignore: cast_nullable_to_non_nullable
as bool,nameSource: freezed == nameSource ? _self.nameSource : nameSource // ignore: cast_nullable_to_non_nullable
as UserNameSource?,profileSubmittedAt: freezed == profileSubmittedAt ? _self.profileSubmittedAt : profileSubmittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastSubmittedCheckpoint: freezed == lastSubmittedCheckpoint ? _self.lastSubmittedCheckpoint : lastSubmittedCheckpoint // ignore: cast_nullable_to_non_nullable
as OnboardingCheckpoint?,nextRequiredCheckpoint: freezed == nextRequiredCheckpoint ? _self.nextRequiredCheckpoint : nextRequiredCheckpoint // ignore: cast_nullable_to_non_nullable
as OnboardingCheckpoint?,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode?,
  ));
}

}


/// Adds pattern-matching-related methods to [UserEntity].
extension UserEntityPatterns on UserEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserEntity value)  $default,){
final _that = this;
switch (_that) {
case _UserEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserEntity value)?  $default,){
final _that = this;
switch (_that) {
case _UserEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  bool isNewUser,  bool hasCompletedOnboarding,  String language,  String? timezone,  AccessMode? accessMode,  String? email,  String? name,  String? avatarUrl,  Gender? gender,  DateTime? birthDate,  String? birthCity,  String? birthTimezone,  double? birthLatitude,  double? birthLongitude,  BirthTimeKnowledge? birthTimeKnowledge,  int? birthHour,  int? birthMinute,  List<InterpretationDomain>? interests,  ReadingVoiceEnum? readingVoice,  ReadingDepthEnum? readingLength,  PaymentPlan plan,  bool journalAiOptin,  bool? hasJournalPin,  bool? hasVerifiedChart,  bool consentAccepted,  UserNameSource? nameSource,  DateTime? profileSubmittedAt,  OnboardingCheckpoint? lastSubmittedCheckpoint,  OnboardingCheckpoint? nextRequiredCheckpoint,  AstrologyMode? mode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserEntity() when $default != null:
return $default(_that.id,_that.isNewUser,_that.hasCompletedOnboarding,_that.language,_that.timezone,_that.accessMode,_that.email,_that.name,_that.avatarUrl,_that.gender,_that.birthDate,_that.birthCity,_that.birthTimezone,_that.birthLatitude,_that.birthLongitude,_that.birthTimeKnowledge,_that.birthHour,_that.birthMinute,_that.interests,_that.readingVoice,_that.readingLength,_that.plan,_that.journalAiOptin,_that.hasJournalPin,_that.hasVerifiedChart,_that.consentAccepted,_that.nameSource,_that.profileSubmittedAt,_that.lastSubmittedCheckpoint,_that.nextRequiredCheckpoint,_that.mode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  bool isNewUser,  bool hasCompletedOnboarding,  String language,  String? timezone,  AccessMode? accessMode,  String? email,  String? name,  String? avatarUrl,  Gender? gender,  DateTime? birthDate,  String? birthCity,  String? birthTimezone,  double? birthLatitude,  double? birthLongitude,  BirthTimeKnowledge? birthTimeKnowledge,  int? birthHour,  int? birthMinute,  List<InterpretationDomain>? interests,  ReadingVoiceEnum? readingVoice,  ReadingDepthEnum? readingLength,  PaymentPlan plan,  bool journalAiOptin,  bool? hasJournalPin,  bool? hasVerifiedChart,  bool consentAccepted,  UserNameSource? nameSource,  DateTime? profileSubmittedAt,  OnboardingCheckpoint? lastSubmittedCheckpoint,  OnboardingCheckpoint? nextRequiredCheckpoint,  AstrologyMode? mode)  $default,) {final _that = this;
switch (_that) {
case _UserEntity():
return $default(_that.id,_that.isNewUser,_that.hasCompletedOnboarding,_that.language,_that.timezone,_that.accessMode,_that.email,_that.name,_that.avatarUrl,_that.gender,_that.birthDate,_that.birthCity,_that.birthTimezone,_that.birthLatitude,_that.birthLongitude,_that.birthTimeKnowledge,_that.birthHour,_that.birthMinute,_that.interests,_that.readingVoice,_that.readingLength,_that.plan,_that.journalAiOptin,_that.hasJournalPin,_that.hasVerifiedChart,_that.consentAccepted,_that.nameSource,_that.profileSubmittedAt,_that.lastSubmittedCheckpoint,_that.nextRequiredCheckpoint,_that.mode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  bool isNewUser,  bool hasCompletedOnboarding,  String language,  String? timezone,  AccessMode? accessMode,  String? email,  String? name,  String? avatarUrl,  Gender? gender,  DateTime? birthDate,  String? birthCity,  String? birthTimezone,  double? birthLatitude,  double? birthLongitude,  BirthTimeKnowledge? birthTimeKnowledge,  int? birthHour,  int? birthMinute,  List<InterpretationDomain>? interests,  ReadingVoiceEnum? readingVoice,  ReadingDepthEnum? readingLength,  PaymentPlan plan,  bool journalAiOptin,  bool? hasJournalPin,  bool? hasVerifiedChart,  bool consentAccepted,  UserNameSource? nameSource,  DateTime? profileSubmittedAt,  OnboardingCheckpoint? lastSubmittedCheckpoint,  OnboardingCheckpoint? nextRequiredCheckpoint,  AstrologyMode? mode)?  $default,) {final _that = this;
switch (_that) {
case _UserEntity() when $default != null:
return $default(_that.id,_that.isNewUser,_that.hasCompletedOnboarding,_that.language,_that.timezone,_that.accessMode,_that.email,_that.name,_that.avatarUrl,_that.gender,_that.birthDate,_that.birthCity,_that.birthTimezone,_that.birthLatitude,_that.birthLongitude,_that.birthTimeKnowledge,_that.birthHour,_that.birthMinute,_that.interests,_that.readingVoice,_that.readingLength,_that.plan,_that.journalAiOptin,_that.hasJournalPin,_that.hasVerifiedChart,_that.consentAccepted,_that.nameSource,_that.profileSubmittedAt,_that.lastSubmittedCheckpoint,_that.nextRequiredCheckpoint,_that.mode);case _:
  return null;

}
}

}

/// @nodoc


class _UserEntity implements UserEntity {
  const _UserEntity({required this.id, required this.isNewUser, required this.hasCompletedOnboarding, required this.language, this.timezone, this.accessMode, this.email, this.name, this.avatarUrl, this.gender, this.birthDate, this.birthCity, this.birthTimezone, this.birthLatitude, this.birthLongitude, this.birthTimeKnowledge, this.birthHour, this.birthMinute,  List<InterpretationDomain>? interests, this.readingVoice, this.readingLength, this.plan = PaymentPlan.free, this.journalAiOptin = false, this.hasJournalPin, this.hasVerifiedChart, this.consentAccepted = false, this.nameSource, this.profileSubmittedAt, this.lastSubmittedCheckpoint, this.nextRequiredCheckpoint, this.mode}): _interests = interests;
  

/// Stable user identifier assigned by the backend.
@override final  String id;
/// Whether the social-login exchange created a new account.
@override final  bool isNewUser;
/// Whether the user has completed the onboarding flow.
@override final  bool hasCompletedOnboarding;
/// Preferred language stored for the user.
@override final  String language;
/// Account notification IANA zone last confirmed by the server, independent
/// of [birthTimezone]; null means unknown in an older snapshot or cache.
@override final  String? timezone;
/// Post-onboarding entry mode (`journal` or `life_map`); null beforehand.
@override final  AccessMode? accessMode;
/// Optional contact email when the current domain source provides one.
@override final  String? email;
/// User-facing display name.
@override final  String? name;
/// URL of the user's profile image, when available.
@override final  String? avatarUrl;
@override final  Gender? gender;
@override final  DateTime? birthDate;
/// Partial birthplace city from the canonical server snapshot.
@override final  String? birthCity;
/// Partial birthplace IANA timezone from the canonical server snapshot.
@override final  String? birthTimezone;
/// Partial birthplace latitude in decimal degrees, when available.
@override final  double? birthLatitude;
/// Partial birthplace longitude in decimal degrees, when available.
@override final  double? birthLongitude;
@override final  BirthTimeKnowledge? birthTimeKnowledge;
/// Birth hour in 24-hour format: 0...23.
@override final  int? birthHour;
/// Birth minute: 0...59.
@override final  int? birthMinute;
 final  List<InterpretationDomain>? _interests;
@override List<InterpretationDomain>? get interests {
  final value = _interests;
  if (value == null) return null;
  if (_interests is EqualUnmodifiableListView) return _interests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  ReadingVoiceEnum? readingVoice;
@override final  ReadingDepthEnum? readingLength;
/// Server-resolved entitlement tier.
@override@JsonKey() final  PaymentPlan plan;
/// REQ-JOUR-003 — whether The Priest may read journal entries for
/// context. The Profile toggle renders from this, so it survives a
/// reinstall instead of defaulting to off for a user who opted in.
@override@JsonKey() final  bool journalAiOptin;
/// Whether the account has configured a journal PIN. Null means the
/// snapshot predates this additive field, so callers should fall back to
/// the journal status endpoint.
@override final  bool? hasJournalPin;
/// Whether Life Map and Film can use a verified natal chart. Null means
/// the snapshot predates this additive field; only `false` reopens
/// birth-time onboarding.
@override final  bool? hasVerifiedChart;
/// Whether required onboarding consent has been accepted.
@override@JsonKey() final  bool consentAccepted;
/// Provenance of the current name, if the backend has recorded one.
@override final  UserNameSource? nameSource;
/// Sole durable proof that the user submitted the Profile checkpoint.
@override final  DateTime? profileSubmittedAt;
/// Last successfully persisted checkpoint, retained only for audit display.
@override final  OnboardingCheckpoint? lastSubmittedCheckpoint;
/// Server-provided resume hint retained for transport compatibility.
/// Mobile navigation uses [computedNextRequiredCheckpoint] instead.
@override final  OnboardingCheckpoint? nextRequiredCheckpoint;
@override final  AstrologyMode? mode;

/// Create a copy of UserEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserEntityCopyWith<_UserEntity> get copyWith => __$UserEntityCopyWithImpl<_UserEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.isNewUser, isNewUser) || other.isNewUser == isNewUser)&&(identical(other.hasCompletedOnboarding, hasCompletedOnboarding) || other.hasCompletedOnboarding == hasCompletedOnboarding)&&(identical(other.language, language) || other.language == language)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.accessMode, accessMode) || other.accessMode == accessMode)&&(identical(other.email, email) || other.email == email)&&(identical(other.name, name) || other.name == name)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.birthCity, birthCity) || other.birthCity == birthCity)&&(identical(other.birthTimezone, birthTimezone) || other.birthTimezone == birthTimezone)&&(identical(other.birthLatitude, birthLatitude) || other.birthLatitude == birthLatitude)&&(identical(other.birthLongitude, birthLongitude) || other.birthLongitude == birthLongitude)&&(identical(other.birthTimeKnowledge, birthTimeKnowledge) || other.birthTimeKnowledge == birthTimeKnowledge)&&(identical(other.birthHour, birthHour) || other.birthHour == birthHour)&&(identical(other.birthMinute, birthMinute) || other.birthMinute == birthMinute)&&const DeepCollectionEquality().equals(other.interests, _interests)&&(identical(other.readingVoice, readingVoice) || other.readingVoice == readingVoice)&&(identical(other.readingLength, readingLength) || other.readingLength == readingLength)&&(identical(other.plan, plan) || other.plan == plan)&&(identical(other.journalAiOptin, journalAiOptin) || other.journalAiOptin == journalAiOptin)&&(identical(other.hasJournalPin, hasJournalPin) || other.hasJournalPin == hasJournalPin)&&(identical(other.hasVerifiedChart, hasVerifiedChart) || other.hasVerifiedChart == hasVerifiedChart)&&(identical(other.consentAccepted, consentAccepted) || other.consentAccepted == consentAccepted)&&(identical(other.nameSource, nameSource) || other.nameSource == nameSource)&&(identical(other.profileSubmittedAt, profileSubmittedAt) || other.profileSubmittedAt == profileSubmittedAt)&&(identical(other.lastSubmittedCheckpoint, lastSubmittedCheckpoint) || other.lastSubmittedCheckpoint == lastSubmittedCheckpoint)&&(identical(other.nextRequiredCheckpoint, nextRequiredCheckpoint) || other.nextRequiredCheckpoint == nextRequiredCheckpoint)&&(identical(other.mode, mode) || other.mode == mode));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,isNewUser,hasCompletedOnboarding,language,timezone,accessMode,email,name,avatarUrl,gender,birthDate,birthCity,birthTimezone,birthLatitude,birthLongitude,birthTimeKnowledge,birthHour,birthMinute,const DeepCollectionEquality().hash(_interests),readingVoice,readingLength,plan,journalAiOptin,hasJournalPin,hasVerifiedChart,consentAccepted,nameSource,profileSubmittedAt,lastSubmittedCheckpoint,nextRequiredCheckpoint,mode]);
}

@override
String toString() {
    return 'UserEntity(id: $id, isNewUser: $isNewUser, hasCompletedOnboarding: $hasCompletedOnboarding, language: $language, timezone: $timezone, accessMode: $accessMode, email: $email, name: $name, avatarUrl: $avatarUrl, gender: $gender, birthDate: $birthDate, birthCity: $birthCity, birthTimezone: $birthTimezone, birthLatitude: $birthLatitude, birthLongitude: $birthLongitude, birthTimeKnowledge: $birthTimeKnowledge, birthHour: $birthHour, birthMinute: $birthMinute, interests: $interests, readingVoice: $readingVoice, readingLength: $readingLength, plan: $plan, journalAiOptin: $journalAiOptin, hasJournalPin: $hasJournalPin, hasVerifiedChart: $hasVerifiedChart, consentAccepted: $consentAccepted, nameSource: $nameSource, profileSubmittedAt: $profileSubmittedAt, lastSubmittedCheckpoint: $lastSubmittedCheckpoint, nextRequiredCheckpoint: $nextRequiredCheckpoint, mode: $mode)';
}


}

/// @nodoc
abstract mixin class _$UserEntityCopyWith<$Res> implements $UserEntityCopyWith<$Res> {
  factory _$UserEntityCopyWith(_UserEntity value, $Res Function(_UserEntity) _then) = __$UserEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, bool isNewUser, bool hasCompletedOnboarding, String language, String? timezone, AccessMode? accessMode, String? email, String? name, String? avatarUrl, Gender? gender, DateTime? birthDate, String? birthCity, String? birthTimezone, double? birthLatitude, double? birthLongitude, BirthTimeKnowledge? birthTimeKnowledge, int? birthHour, int? birthMinute, List<InterpretationDomain>? interests, ReadingVoiceEnum? readingVoice, ReadingDepthEnum? readingLength, PaymentPlan plan, bool journalAiOptin, bool? hasJournalPin, bool? hasVerifiedChart, bool consentAccepted, UserNameSource? nameSource, DateTime? profileSubmittedAt, OnboardingCheckpoint? lastSubmittedCheckpoint, OnboardingCheckpoint? nextRequiredCheckpoint, AstrologyMode? mode
});




}
/// @nodoc
class __$UserEntityCopyWithImpl<$Res>
    implements _$UserEntityCopyWith<$Res> {
  __$UserEntityCopyWithImpl(this._self, this._then);

  final _UserEntity _self;
  final $Res Function(_UserEntity) _then;

/// Create a copy of UserEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? isNewUser = null,Object? hasCompletedOnboarding = null,Object? language = null,Object? timezone = freezed,Object? accessMode = freezed,Object? email = freezed,Object? name = freezed,Object? avatarUrl = freezed,Object? gender = freezed,Object? birthDate = freezed,Object? birthCity = freezed,Object? birthTimezone = freezed,Object? birthLatitude = freezed,Object? birthLongitude = freezed,Object? birthTimeKnowledge = freezed,Object? birthHour = freezed,Object? birthMinute = freezed,Object? interests = freezed,Object? readingVoice = freezed,Object? readingLength = freezed,Object? plan = null,Object? journalAiOptin = null,Object? hasJournalPin = freezed,Object? hasVerifiedChart = freezed,Object? consentAccepted = null,Object? nameSource = freezed,Object? profileSubmittedAt = freezed,Object? lastSubmittedCheckpoint = freezed,Object? nextRequiredCheckpoint = freezed,Object? mode = freezed,}) {
  return _then(_UserEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,isNewUser: null == isNewUser ? _self.isNewUser : isNewUser // ignore: cast_nullable_to_non_nullable
as bool,hasCompletedOnboarding: null == hasCompletedOnboarding ? _self.hasCompletedOnboarding : hasCompletedOnboarding // ignore: cast_nullable_to_non_nullable
as bool,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,accessMode: freezed == accessMode ? _self.accessMode : accessMode // ignore: cast_nullable_to_non_nullable
as AccessMode?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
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
as ReadingDepthEnum?,plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as PaymentPlan,journalAiOptin: null == journalAiOptin ? _self.journalAiOptin : journalAiOptin // ignore: cast_nullable_to_non_nullable
as bool,hasJournalPin: freezed == hasJournalPin ? _self.hasJournalPin : hasJournalPin // ignore: cast_nullable_to_non_nullable
as bool?,hasVerifiedChart: freezed == hasVerifiedChart ? _self.hasVerifiedChart : hasVerifiedChart // ignore: cast_nullable_to_non_nullable
as bool?,consentAccepted: null == consentAccepted ? _self.consentAccepted : consentAccepted // ignore: cast_nullable_to_non_nullable
as bool,nameSource: freezed == nameSource ? _self.nameSource : nameSource // ignore: cast_nullable_to_non_nullable
as UserNameSource?,profileSubmittedAt: freezed == profileSubmittedAt ? _self.profileSubmittedAt : profileSubmittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastSubmittedCheckpoint: freezed == lastSubmittedCheckpoint ? _self.lastSubmittedCheckpoint : lastSubmittedCheckpoint // ignore: cast_nullable_to_non_nullable
as OnboardingCheckpoint?,nextRequiredCheckpoint: freezed == nextRequiredCheckpoint ? _self.nextRequiredCheckpoint : nextRequiredCheckpoint // ignore: cast_nullable_to_non_nullable
as OnboardingCheckpoint?,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode?,
  ));
}


}

// dart format on
