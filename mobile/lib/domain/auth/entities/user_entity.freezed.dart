// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UserEntity {

/// Stable user identifier assigned by the backend.
 String get id;/// Whether the social-login exchange created a new account.
 bool get isNewUser;/// Whether the user has completed the onboarding flow.
 bool get hasCompletedOnboarding;/// Preferred language stored for the user.
 String get language;/// Post-onboarding entry mode (`journal` or `life_map`); null beforehand.
 String? get accessMode;/// Optional contact email when the current domain source provides one.
 String? get email;/// User-facing display name.
 String? get name;/// URL of the user's profile image, when available.
 String? get avatarUrl;// -------------------------------------------------------------------------
// Onboarding profile
// -------------------------------------------------------------------------
 Gender? get gender; SexualOrientation? get sexualOrientation; DateTime? get birthDate;/// Partial birthplace city from the canonical server snapshot.
 String? get birthCity;/// Partial birthplace IANA timezone from the canonical server snapshot.
 String? get birthTimezone;/// Partial birthplace latitude in decimal degrees, when available.
 double? get birthLatitude;/// Partial birthplace longitude in decimal degrees, when available.
 double? get birthLongitude; BirthTimeKnowledge? get birthTimeKnowledge;/// Birth hour in 24-hour format: 0...23.
 int? get birthHour;/// Birth minute: 0...59.
 int? get birthMinute; List<OnboardingInterest>? get interests; OnboardingReadingVoice? get readingVoice; OnboardingReadingLengthEnum? get readingLength;/// Server-resolved entitlement tier.
 PaymentPlan get plan;/// Whether required onboarding consent has been accepted.
 bool get consentAccepted;/// Provenance of the current name, if the backend has recorded one.
 UserNameSource? get nameSource;/// Sole durable proof that the user submitted the Profile checkpoint.
 DateTime? get profileSubmittedAt;/// Last successfully persisted checkpoint, retained only for audit display.
 OnboardingCheckpoint? get lastSubmittedCheckpoint;/// Server-provided resume hint retained for transport compatibility.
/// Mobile navigation uses [computedNextRequiredCheckpoint] instead.
 OnboardingCheckpoint? get nextRequiredCheckpoint;
/// Create a copy of UserEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserEntityCopyWith<UserEntity> get copyWith => _$UserEntityCopyWithImpl<UserEntity>(this as UserEntity, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.isNewUser, isNewUser) || other.isNewUser == isNewUser)&&(identical(other.hasCompletedOnboarding, hasCompletedOnboarding) || other.hasCompletedOnboarding == hasCompletedOnboarding)&&(identical(other.language, language) || other.language == language)&&(identical(other.accessMode, accessMode) || other.accessMode == accessMode)&&(identical(other.email, email) || other.email == email)&&(identical(other.name, name) || other.name == name)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.sexualOrientation, sexualOrientation) || other.sexualOrientation == sexualOrientation)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.birthCity, birthCity) || other.birthCity == birthCity)&&(identical(other.birthTimezone, birthTimezone) || other.birthTimezone == birthTimezone)&&(identical(other.birthLatitude, birthLatitude) || other.birthLatitude == birthLatitude)&&(identical(other.birthLongitude, birthLongitude) || other.birthLongitude == birthLongitude)&&(identical(other.birthTimeKnowledge, birthTimeKnowledge) || other.birthTimeKnowledge == birthTimeKnowledge)&&(identical(other.birthHour, birthHour) || other.birthHour == birthHour)&&(identical(other.birthMinute, birthMinute) || other.birthMinute == birthMinute)&&const DeepCollectionEquality().equals(other.interests, interests)&&(identical(other.readingVoice, readingVoice) || other.readingVoice == readingVoice)&&(identical(other.readingLength, readingLength) || other.readingLength == readingLength)&&(identical(other.plan, plan) || other.plan == plan)&&(identical(other.consentAccepted, consentAccepted) || other.consentAccepted == consentAccepted)&&(identical(other.nameSource, nameSource) || other.nameSource == nameSource)&&(identical(other.profileSubmittedAt, profileSubmittedAt) || other.profileSubmittedAt == profileSubmittedAt)&&(identical(other.lastSubmittedCheckpoint, lastSubmittedCheckpoint) || other.lastSubmittedCheckpoint == lastSubmittedCheckpoint)&&(identical(other.nextRequiredCheckpoint, nextRequiredCheckpoint) || other.nextRequiredCheckpoint == nextRequiredCheckpoint));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,isNewUser,hasCompletedOnboarding,language,accessMode,email,name,avatarUrl,gender,sexualOrientation,birthDate,birthCity,birthTimezone,birthLatitude,birthLongitude,birthTimeKnowledge,birthHour,birthMinute,const DeepCollectionEquality().hash(interests),readingVoice,readingLength,plan,consentAccepted,nameSource,profileSubmittedAt,lastSubmittedCheckpoint,nextRequiredCheckpoint]);

@override
String toString() {
  return 'UserEntity(id: $id, isNewUser: $isNewUser, hasCompletedOnboarding: $hasCompletedOnboarding, language: $language, accessMode: $accessMode, email: $email, name: $name, avatarUrl: $avatarUrl, gender: $gender, sexualOrientation: $sexualOrientation, birthDate: $birthDate, birthCity: $birthCity, birthTimezone: $birthTimezone, birthLatitude: $birthLatitude, birthLongitude: $birthLongitude, birthTimeKnowledge: $birthTimeKnowledge, birthHour: $birthHour, birthMinute: $birthMinute, interests: $interests, readingVoice: $readingVoice, readingLength: $readingLength, plan: $plan, consentAccepted: $consentAccepted, nameSource: $nameSource, profileSubmittedAt: $profileSubmittedAt, lastSubmittedCheckpoint: $lastSubmittedCheckpoint, nextRequiredCheckpoint: $nextRequiredCheckpoint)';
}


}

/// @nodoc
abstract mixin class $UserEntityCopyWith<$Res>  {
  factory $UserEntityCopyWith(UserEntity value, $Res Function(UserEntity) _then) = _$UserEntityCopyWithImpl;
@useResult
$Res call({
 String id, bool isNewUser, bool hasCompletedOnboarding, String language, String? accessMode, String? email, String? name, String? avatarUrl, Gender? gender, SexualOrientation? sexualOrientation, DateTime? birthDate, String? birthCity, String? birthTimezone, double? birthLatitude, double? birthLongitude, BirthTimeKnowledge? birthTimeKnowledge, int? birthHour, int? birthMinute, List<OnboardingInterest>? interests, OnboardingReadingVoice? readingVoice, OnboardingReadingLengthEnum? readingLength, PaymentPlan plan, bool consentAccepted, UserNameSource? nameSource, DateTime? profileSubmittedAt, OnboardingCheckpoint? lastSubmittedCheckpoint, OnboardingCheckpoint? nextRequiredCheckpoint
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? isNewUser = null,Object? hasCompletedOnboarding = null,Object? language = null,Object? accessMode = freezed,Object? email = freezed,Object? name = freezed,Object? avatarUrl = freezed,Object? gender = freezed,Object? sexualOrientation = freezed,Object? birthDate = freezed,Object? birthCity = freezed,Object? birthTimezone = freezed,Object? birthLatitude = freezed,Object? birthLongitude = freezed,Object? birthTimeKnowledge = freezed,Object? birthHour = freezed,Object? birthMinute = freezed,Object? interests = freezed,Object? readingVoice = freezed,Object? readingLength = freezed,Object? plan = null,Object? consentAccepted = null,Object? nameSource = freezed,Object? profileSubmittedAt = freezed,Object? lastSubmittedCheckpoint = freezed,Object? nextRequiredCheckpoint = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,isNewUser: null == isNewUser ? _self.isNewUser : isNewUser // ignore: cast_nullable_to_non_nullable
as bool,hasCompletedOnboarding: null == hasCompletedOnboarding ? _self.hasCompletedOnboarding : hasCompletedOnboarding // ignore: cast_nullable_to_non_nullable
as bool,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,accessMode: freezed == accessMode ? _self.accessMode : accessMode // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,sexualOrientation: freezed == sexualOrientation ? _self.sexualOrientation : sexualOrientation // ignore: cast_nullable_to_non_nullable
as SexualOrientation?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,birthCity: freezed == birthCity ? _self.birthCity : birthCity // ignore: cast_nullable_to_non_nullable
as String?,birthTimezone: freezed == birthTimezone ? _self.birthTimezone : birthTimezone // ignore: cast_nullable_to_non_nullable
as String?,birthLatitude: freezed == birthLatitude ? _self.birthLatitude : birthLatitude // ignore: cast_nullable_to_non_nullable
as double?,birthLongitude: freezed == birthLongitude ? _self.birthLongitude : birthLongitude // ignore: cast_nullable_to_non_nullable
as double?,birthTimeKnowledge: freezed == birthTimeKnowledge ? _self.birthTimeKnowledge : birthTimeKnowledge // ignore: cast_nullable_to_non_nullable
as BirthTimeKnowledge?,birthHour: freezed == birthHour ? _self.birthHour : birthHour // ignore: cast_nullable_to_non_nullable
as int?,birthMinute: freezed == birthMinute ? _self.birthMinute : birthMinute // ignore: cast_nullable_to_non_nullable
as int?,interests: freezed == interests ? _self.interests : interests // ignore: cast_nullable_to_non_nullable
as List<OnboardingInterest>?,readingVoice: freezed == readingVoice ? _self.readingVoice : readingVoice // ignore: cast_nullable_to_non_nullable
as OnboardingReadingVoice?,readingLength: freezed == readingLength ? _self.readingLength : readingLength // ignore: cast_nullable_to_non_nullable
as OnboardingReadingLengthEnum?,plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as PaymentPlan,consentAccepted: null == consentAccepted ? _self.consentAccepted : consentAccepted // ignore: cast_nullable_to_non_nullable
as bool,nameSource: freezed == nameSource ? _self.nameSource : nameSource // ignore: cast_nullable_to_non_nullable
as UserNameSource?,profileSubmittedAt: freezed == profileSubmittedAt ? _self.profileSubmittedAt : profileSubmittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastSubmittedCheckpoint: freezed == lastSubmittedCheckpoint ? _self.lastSubmittedCheckpoint : lastSubmittedCheckpoint // ignore: cast_nullable_to_non_nullable
as OnboardingCheckpoint?,nextRequiredCheckpoint: freezed == nextRequiredCheckpoint ? _self.nextRequiredCheckpoint : nextRequiredCheckpoint // ignore: cast_nullable_to_non_nullable
as OnboardingCheckpoint?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  bool isNewUser,  bool hasCompletedOnboarding,  String language,  String? accessMode,  String? email,  String? name,  String? avatarUrl,  Gender? gender,  SexualOrientation? sexualOrientation,  DateTime? birthDate,  String? birthCity,  String? birthTimezone,  double? birthLatitude,  double? birthLongitude,  BirthTimeKnowledge? birthTimeKnowledge,  int? birthHour,  int? birthMinute,  List<OnboardingInterest>? interests,  OnboardingReadingVoice? readingVoice,  OnboardingReadingLengthEnum? readingLength,  PaymentPlan plan,  bool consentAccepted,  UserNameSource? nameSource,  DateTime? profileSubmittedAt,  OnboardingCheckpoint? lastSubmittedCheckpoint,  OnboardingCheckpoint? nextRequiredCheckpoint)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserEntity() when $default != null:
return $default(_that.id,_that.isNewUser,_that.hasCompletedOnboarding,_that.language,_that.accessMode,_that.email,_that.name,_that.avatarUrl,_that.gender,_that.sexualOrientation,_that.birthDate,_that.birthCity,_that.birthTimezone,_that.birthLatitude,_that.birthLongitude,_that.birthTimeKnowledge,_that.birthHour,_that.birthMinute,_that.interests,_that.readingVoice,_that.readingLength,_that.plan,_that.consentAccepted,_that.nameSource,_that.profileSubmittedAt,_that.lastSubmittedCheckpoint,_that.nextRequiredCheckpoint);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  bool isNewUser,  bool hasCompletedOnboarding,  String language,  String? accessMode,  String? email,  String? name,  String? avatarUrl,  Gender? gender,  SexualOrientation? sexualOrientation,  DateTime? birthDate,  String? birthCity,  String? birthTimezone,  double? birthLatitude,  double? birthLongitude,  BirthTimeKnowledge? birthTimeKnowledge,  int? birthHour,  int? birthMinute,  List<OnboardingInterest>? interests,  OnboardingReadingVoice? readingVoice,  OnboardingReadingLengthEnum? readingLength,  PaymentPlan plan,  bool consentAccepted,  UserNameSource? nameSource,  DateTime? profileSubmittedAt,  OnboardingCheckpoint? lastSubmittedCheckpoint,  OnboardingCheckpoint? nextRequiredCheckpoint)  $default,) {final _that = this;
switch (_that) {
case _UserEntity():
return $default(_that.id,_that.isNewUser,_that.hasCompletedOnboarding,_that.language,_that.accessMode,_that.email,_that.name,_that.avatarUrl,_that.gender,_that.sexualOrientation,_that.birthDate,_that.birthCity,_that.birthTimezone,_that.birthLatitude,_that.birthLongitude,_that.birthTimeKnowledge,_that.birthHour,_that.birthMinute,_that.interests,_that.readingVoice,_that.readingLength,_that.plan,_that.consentAccepted,_that.nameSource,_that.profileSubmittedAt,_that.lastSubmittedCheckpoint,_that.nextRequiredCheckpoint);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  bool isNewUser,  bool hasCompletedOnboarding,  String language,  String? accessMode,  String? email,  String? name,  String? avatarUrl,  Gender? gender,  SexualOrientation? sexualOrientation,  DateTime? birthDate,  String? birthCity,  String? birthTimezone,  double? birthLatitude,  double? birthLongitude,  BirthTimeKnowledge? birthTimeKnowledge,  int? birthHour,  int? birthMinute,  List<OnboardingInterest>? interests,  OnboardingReadingVoice? readingVoice,  OnboardingReadingLengthEnum? readingLength,  PaymentPlan plan,  bool consentAccepted,  UserNameSource? nameSource,  DateTime? profileSubmittedAt,  OnboardingCheckpoint? lastSubmittedCheckpoint,  OnboardingCheckpoint? nextRequiredCheckpoint)?  $default,) {final _that = this;
switch (_that) {
case _UserEntity() when $default != null:
return $default(_that.id,_that.isNewUser,_that.hasCompletedOnboarding,_that.language,_that.accessMode,_that.email,_that.name,_that.avatarUrl,_that.gender,_that.sexualOrientation,_that.birthDate,_that.birthCity,_that.birthTimezone,_that.birthLatitude,_that.birthLongitude,_that.birthTimeKnowledge,_that.birthHour,_that.birthMinute,_that.interests,_that.readingVoice,_that.readingLength,_that.plan,_that.consentAccepted,_that.nameSource,_that.profileSubmittedAt,_that.lastSubmittedCheckpoint,_that.nextRequiredCheckpoint);case _:
  return null;

}
}

}

/// @nodoc


class _UserEntity implements UserEntity {
  const _UserEntity({required this.id, required this.isNewUser, required this.hasCompletedOnboarding, required this.language, this.accessMode, this.email, this.name, this.avatarUrl, this.gender, this.sexualOrientation, this.birthDate, this.birthCity, this.birthTimezone, this.birthLatitude, this.birthLongitude, this.birthTimeKnowledge, this.birthHour, this.birthMinute, final  List<OnboardingInterest>? interests, this.readingVoice, this.readingLength, this.plan = PaymentPlan.free, this.consentAccepted = false, this.nameSource, this.profileSubmittedAt, this.lastSubmittedCheckpoint, this.nextRequiredCheckpoint}): _interests = interests;
  

/// Stable user identifier assigned by the backend.
@override final  String id;
/// Whether the social-login exchange created a new account.
@override final  bool isNewUser;
/// Whether the user has completed the onboarding flow.
@override final  bool hasCompletedOnboarding;
/// Preferred language stored for the user.
@override final  String language;
/// Post-onboarding entry mode (`journal` or `life_map`); null beforehand.
@override final  String? accessMode;
/// Optional contact email when the current domain source provides one.
@override final  String? email;
/// User-facing display name.
@override final  String? name;
/// URL of the user's profile image, when available.
@override final  String? avatarUrl;
// -------------------------------------------------------------------------
// Onboarding profile
// -------------------------------------------------------------------------
@override final  Gender? gender;
@override final  SexualOrientation? sexualOrientation;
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
 final  List<OnboardingInterest>? _interests;
@override List<OnboardingInterest>? get interests {
  final value = _interests;
  if (value == null) return null;
  if (_interests is EqualUnmodifiableListView) return _interests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  OnboardingReadingVoice? readingVoice;
@override final  OnboardingReadingLengthEnum? readingLength;
/// Server-resolved entitlement tier.
@override@JsonKey() final  PaymentPlan plan;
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

/// Create a copy of UserEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserEntityCopyWith<_UserEntity> get copyWith => __$UserEntityCopyWithImpl<_UserEntity>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.isNewUser, isNewUser) || other.isNewUser == isNewUser)&&(identical(other.hasCompletedOnboarding, hasCompletedOnboarding) || other.hasCompletedOnboarding == hasCompletedOnboarding)&&(identical(other.language, language) || other.language == language)&&(identical(other.accessMode, accessMode) || other.accessMode == accessMode)&&(identical(other.email, email) || other.email == email)&&(identical(other.name, name) || other.name == name)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.sexualOrientation, sexualOrientation) || other.sexualOrientation == sexualOrientation)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.birthCity, birthCity) || other.birthCity == birthCity)&&(identical(other.birthTimezone, birthTimezone) || other.birthTimezone == birthTimezone)&&(identical(other.birthLatitude, birthLatitude) || other.birthLatitude == birthLatitude)&&(identical(other.birthLongitude, birthLongitude) || other.birthLongitude == birthLongitude)&&(identical(other.birthTimeKnowledge, birthTimeKnowledge) || other.birthTimeKnowledge == birthTimeKnowledge)&&(identical(other.birthHour, birthHour) || other.birthHour == birthHour)&&(identical(other.birthMinute, birthMinute) || other.birthMinute == birthMinute)&&const DeepCollectionEquality().equals(other._interests, _interests)&&(identical(other.readingVoice, readingVoice) || other.readingVoice == readingVoice)&&(identical(other.readingLength, readingLength) || other.readingLength == readingLength)&&(identical(other.plan, plan) || other.plan == plan)&&(identical(other.consentAccepted, consentAccepted) || other.consentAccepted == consentAccepted)&&(identical(other.nameSource, nameSource) || other.nameSource == nameSource)&&(identical(other.profileSubmittedAt, profileSubmittedAt) || other.profileSubmittedAt == profileSubmittedAt)&&(identical(other.lastSubmittedCheckpoint, lastSubmittedCheckpoint) || other.lastSubmittedCheckpoint == lastSubmittedCheckpoint)&&(identical(other.nextRequiredCheckpoint, nextRequiredCheckpoint) || other.nextRequiredCheckpoint == nextRequiredCheckpoint));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,isNewUser,hasCompletedOnboarding,language,accessMode,email,name,avatarUrl,gender,sexualOrientation,birthDate,birthCity,birthTimezone,birthLatitude,birthLongitude,birthTimeKnowledge,birthHour,birthMinute,const DeepCollectionEquality().hash(_interests),readingVoice,readingLength,plan,consentAccepted,nameSource,profileSubmittedAt,lastSubmittedCheckpoint,nextRequiredCheckpoint]);

@override
String toString() {
  return 'UserEntity(id: $id, isNewUser: $isNewUser, hasCompletedOnboarding: $hasCompletedOnboarding, language: $language, accessMode: $accessMode, email: $email, name: $name, avatarUrl: $avatarUrl, gender: $gender, sexualOrientation: $sexualOrientation, birthDate: $birthDate, birthCity: $birthCity, birthTimezone: $birthTimezone, birthLatitude: $birthLatitude, birthLongitude: $birthLongitude, birthTimeKnowledge: $birthTimeKnowledge, birthHour: $birthHour, birthMinute: $birthMinute, interests: $interests, readingVoice: $readingVoice, readingLength: $readingLength, plan: $plan, consentAccepted: $consentAccepted, nameSource: $nameSource, profileSubmittedAt: $profileSubmittedAt, lastSubmittedCheckpoint: $lastSubmittedCheckpoint, nextRequiredCheckpoint: $nextRequiredCheckpoint)';
}


}

/// @nodoc
abstract mixin class _$UserEntityCopyWith<$Res> implements $UserEntityCopyWith<$Res> {
  factory _$UserEntityCopyWith(_UserEntity value, $Res Function(_UserEntity) _then) = __$UserEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, bool isNewUser, bool hasCompletedOnboarding, String language, String? accessMode, String? email, String? name, String? avatarUrl, Gender? gender, SexualOrientation? sexualOrientation, DateTime? birthDate, String? birthCity, String? birthTimezone, double? birthLatitude, double? birthLongitude, BirthTimeKnowledge? birthTimeKnowledge, int? birthHour, int? birthMinute, List<OnboardingInterest>? interests, OnboardingReadingVoice? readingVoice, OnboardingReadingLengthEnum? readingLength, PaymentPlan plan, bool consentAccepted, UserNameSource? nameSource, DateTime? profileSubmittedAt, OnboardingCheckpoint? lastSubmittedCheckpoint, OnboardingCheckpoint? nextRequiredCheckpoint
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? isNewUser = null,Object? hasCompletedOnboarding = null,Object? language = null,Object? accessMode = freezed,Object? email = freezed,Object? name = freezed,Object? avatarUrl = freezed,Object? gender = freezed,Object? sexualOrientation = freezed,Object? birthDate = freezed,Object? birthCity = freezed,Object? birthTimezone = freezed,Object? birthLatitude = freezed,Object? birthLongitude = freezed,Object? birthTimeKnowledge = freezed,Object? birthHour = freezed,Object? birthMinute = freezed,Object? interests = freezed,Object? readingVoice = freezed,Object? readingLength = freezed,Object? plan = null,Object? consentAccepted = null,Object? nameSource = freezed,Object? profileSubmittedAt = freezed,Object? lastSubmittedCheckpoint = freezed,Object? nextRequiredCheckpoint = freezed,}) {
  return _then(_UserEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,isNewUser: null == isNewUser ? _self.isNewUser : isNewUser // ignore: cast_nullable_to_non_nullable
as bool,hasCompletedOnboarding: null == hasCompletedOnboarding ? _self.hasCompletedOnboarding : hasCompletedOnboarding // ignore: cast_nullable_to_non_nullable
as bool,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,accessMode: freezed == accessMode ? _self.accessMode : accessMode // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,sexualOrientation: freezed == sexualOrientation ? _self.sexualOrientation : sexualOrientation // ignore: cast_nullable_to_non_nullable
as SexualOrientation?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,birthCity: freezed == birthCity ? _self.birthCity : birthCity // ignore: cast_nullable_to_non_nullable
as String?,birthTimezone: freezed == birthTimezone ? _self.birthTimezone : birthTimezone // ignore: cast_nullable_to_non_nullable
as String?,birthLatitude: freezed == birthLatitude ? _self.birthLatitude : birthLatitude // ignore: cast_nullable_to_non_nullable
as double?,birthLongitude: freezed == birthLongitude ? _self.birthLongitude : birthLongitude // ignore: cast_nullable_to_non_nullable
as double?,birthTimeKnowledge: freezed == birthTimeKnowledge ? _self.birthTimeKnowledge : birthTimeKnowledge // ignore: cast_nullable_to_non_nullable
as BirthTimeKnowledge?,birthHour: freezed == birthHour ? _self.birthHour : birthHour // ignore: cast_nullable_to_non_nullable
as int?,birthMinute: freezed == birthMinute ? _self.birthMinute : birthMinute // ignore: cast_nullable_to_non_nullable
as int?,interests: freezed == interests ? _self._interests : interests // ignore: cast_nullable_to_non_nullable
as List<OnboardingInterest>?,readingVoice: freezed == readingVoice ? _self.readingVoice : readingVoice // ignore: cast_nullable_to_non_nullable
as OnboardingReadingVoice?,readingLength: freezed == readingLength ? _self.readingLength : readingLength // ignore: cast_nullable_to_non_nullable
as OnboardingReadingLengthEnum?,plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as PaymentPlan,consentAccepted: null == consentAccepted ? _self.consentAccepted : consentAccepted // ignore: cast_nullable_to_non_nullable
as bool,nameSource: freezed == nameSource ? _self.nameSource : nameSource // ignore: cast_nullable_to_non_nullable
as UserNameSource?,profileSubmittedAt: freezed == profileSubmittedAt ? _self.profileSubmittedAt : profileSubmittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastSubmittedCheckpoint: freezed == lastSubmittedCheckpoint ? _self.lastSubmittedCheckpoint : lastSubmittedCheckpoint // ignore: cast_nullable_to_non_nullable
as OnboardingCheckpoint?,nextRequiredCheckpoint: freezed == nextRequiredCheckpoint ? _self.nextRequiredCheckpoint : nextRequiredCheckpoint // ignore: cast_nullable_to_non_nullable
as OnboardingCheckpoint?,
  ));
}


}

// dart format on
