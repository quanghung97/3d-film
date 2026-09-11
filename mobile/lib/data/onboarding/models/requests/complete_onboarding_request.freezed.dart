// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'complete_onboarding_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CompleteOnboardingRequest {

/// Display name supplied by the user.
 String get name;/// Gender enum serialized as its backend value.
 Gender get gender;/// Sexual-orientation enum serialized under `sexual_orientation`.
@JsonKey(name: 'sexual_orientation') SexualOrientation get sexualOrientation;/// Selected interest serialized under `selected_interest`.
@JsonKey(name: 'selected_interest') OnboardingInterest get selectedInterest;/// Whether the user knew their birth time.
@JsonKey(name: 'birth_time_known') bool get birthTimeKnown;/// Birth date in `yyyy-MM-dd` format.
@JsonKey(name: 'birth_date') String get birthDate;/// Birth city used for chart calculation.
@JsonKey(name: 'birth_city') String get birthCity;/// IANA timezone associated with the birth location.
 String get timezone;/// Whether the user accepted the terms of service.
@JsonKey(name: 'tos_accepted') bool get tosAccepted;/// Whether the finance disclaimer was shown and acknowledged.
@JsonKey(name: 'finance_disclaimer_shown') bool get financeDisclaimerShown;/// Optional interpretation voice serialized as its backend value.
@JsonKey(name: 'preferred_interpretation_style') OnboardingReadingVoice? get preferredInterpretationStyle;/// Optional interpretation length serialized as its backend value.
@JsonKey(name: 'preferred_interpretation_length') OnboardingReadingLengthEnum? get preferredInterpretationLength;/// Optional birth time in `HH:mm:ss` format.
@JsonKey(name: 'birth_time') String? get birthTime;/// Optional birth latitude in decimal degrees.
@JsonKey(name: 'birth_latitude') double? get birthLatitude;/// Optional birth longitude in decimal degrees.
@JsonKey(name: 'birth_longitude') double? get birthLongitude;
/// Create a copy of CompleteOnboardingRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompleteOnboardingRequestCopyWith<CompleteOnboardingRequest> get copyWith => _$CompleteOnboardingRequestCopyWithImpl<CompleteOnboardingRequest>(this as CompleteOnboardingRequest, _$identity);

  /// Serializes this CompleteOnboardingRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CompleteOnboardingRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.sexualOrientation, sexualOrientation) || other.sexualOrientation == sexualOrientation)&&(identical(other.selectedInterest, selectedInterest) || other.selectedInterest == selectedInterest)&&(identical(other.birthTimeKnown, birthTimeKnown) || other.birthTimeKnown == birthTimeKnown)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.birthCity, birthCity) || other.birthCity == birthCity)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.tosAccepted, tosAccepted) || other.tosAccepted == tosAccepted)&&(identical(other.financeDisclaimerShown, financeDisclaimerShown) || other.financeDisclaimerShown == financeDisclaimerShown)&&(identical(other.preferredInterpretationStyle, preferredInterpretationStyle) || other.preferredInterpretationStyle == preferredInterpretationStyle)&&(identical(other.preferredInterpretationLength, preferredInterpretationLength) || other.preferredInterpretationLength == preferredInterpretationLength)&&(identical(other.birthTime, birthTime) || other.birthTime == birthTime)&&(identical(other.birthLatitude, birthLatitude) || other.birthLatitude == birthLatitude)&&(identical(other.birthLongitude, birthLongitude) || other.birthLongitude == birthLongitude));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,gender,sexualOrientation,selectedInterest,birthTimeKnown,birthDate,birthCity,timezone,tosAccepted,financeDisclaimerShown,preferredInterpretationStyle,preferredInterpretationLength,birthTime,birthLatitude,birthLongitude);

@override
String toString() {
  return 'CompleteOnboardingRequest(name: $name, gender: $gender, sexualOrientation: $sexualOrientation, selectedInterest: $selectedInterest, birthTimeKnown: $birthTimeKnown, birthDate: $birthDate, birthCity: $birthCity, timezone: $timezone, tosAccepted: $tosAccepted, financeDisclaimerShown: $financeDisclaimerShown, preferredInterpretationStyle: $preferredInterpretationStyle, preferredInterpretationLength: $preferredInterpretationLength, birthTime: $birthTime, birthLatitude: $birthLatitude, birthLongitude: $birthLongitude)';
}


}

/// @nodoc
abstract mixin class $CompleteOnboardingRequestCopyWith<$Res>  {
  factory $CompleteOnboardingRequestCopyWith(CompleteOnboardingRequest value, $Res Function(CompleteOnboardingRequest) _then) = _$CompleteOnboardingRequestCopyWithImpl;
@useResult
$Res call({
 String name, Gender gender,@JsonKey(name: 'sexual_orientation') SexualOrientation sexualOrientation,@JsonKey(name: 'selected_interest') OnboardingInterest selectedInterest,@JsonKey(name: 'birth_time_known') bool birthTimeKnown,@JsonKey(name: 'birth_date') String birthDate,@JsonKey(name: 'birth_city') String birthCity, String timezone,@JsonKey(name: 'tos_accepted') bool tosAccepted,@JsonKey(name: 'finance_disclaimer_shown') bool financeDisclaimerShown,@JsonKey(name: 'preferred_interpretation_style') OnboardingReadingVoice? preferredInterpretationStyle,@JsonKey(name: 'preferred_interpretation_length') OnboardingReadingLengthEnum? preferredInterpretationLength,@JsonKey(name: 'birth_time') String? birthTime,@JsonKey(name: 'birth_latitude') double? birthLatitude,@JsonKey(name: 'birth_longitude') double? birthLongitude
});




}
/// @nodoc
class _$CompleteOnboardingRequestCopyWithImpl<$Res>
    implements $CompleteOnboardingRequestCopyWith<$Res> {
  _$CompleteOnboardingRequestCopyWithImpl(this._self, this._then);

  final CompleteOnboardingRequest _self;
  final $Res Function(CompleteOnboardingRequest) _then;

/// Create a copy of CompleteOnboardingRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? gender = null,Object? sexualOrientation = null,Object? selectedInterest = null,Object? birthTimeKnown = null,Object? birthDate = null,Object? birthCity = null,Object? timezone = null,Object? tosAccepted = null,Object? financeDisclaimerShown = null,Object? preferredInterpretationStyle = freezed,Object? preferredInterpretationLength = freezed,Object? birthTime = freezed,Object? birthLatitude = freezed,Object? birthLongitude = freezed,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,gender: null == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender,sexualOrientation: null == sexualOrientation ? _self.sexualOrientation : sexualOrientation // ignore: cast_nullable_to_non_nullable
as SexualOrientation,selectedInterest: null == selectedInterest ? _self.selectedInterest : selectedInterest // ignore: cast_nullable_to_non_nullable
as OnboardingInterest,birthTimeKnown: null == birthTimeKnown ? _self.birthTimeKnown : birthTimeKnown // ignore: cast_nullable_to_non_nullable
as bool,birthDate: null == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String,birthCity: null == birthCity ? _self.birthCity : birthCity // ignore: cast_nullable_to_non_nullable
as String,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,tosAccepted: null == tosAccepted ? _self.tosAccepted : tosAccepted // ignore: cast_nullable_to_non_nullable
as bool,financeDisclaimerShown: null == financeDisclaimerShown ? _self.financeDisclaimerShown : financeDisclaimerShown // ignore: cast_nullable_to_non_nullable
as bool,preferredInterpretationStyle: freezed == preferredInterpretationStyle ? _self.preferredInterpretationStyle : preferredInterpretationStyle // ignore: cast_nullable_to_non_nullable
as OnboardingReadingVoice?,preferredInterpretationLength: freezed == preferredInterpretationLength ? _self.preferredInterpretationLength : preferredInterpretationLength // ignore: cast_nullable_to_non_nullable
as OnboardingReadingLengthEnum?,birthTime: freezed == birthTime ? _self.birthTime : birthTime // ignore: cast_nullable_to_non_nullable
as String?,birthLatitude: freezed == birthLatitude ? _self.birthLatitude : birthLatitude // ignore: cast_nullable_to_non_nullable
as double?,birthLongitude: freezed == birthLongitude ? _self.birthLongitude : birthLongitude // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [CompleteOnboardingRequest].
extension CompleteOnboardingRequestPatterns on CompleteOnboardingRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CompleteOnboardingRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CompleteOnboardingRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CompleteOnboardingRequest value)  $default,){
final _that = this;
switch (_that) {
case _CompleteOnboardingRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CompleteOnboardingRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CompleteOnboardingRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  Gender gender, @JsonKey(name: 'sexual_orientation')  SexualOrientation sexualOrientation, @JsonKey(name: 'selected_interest')  OnboardingInterest selectedInterest, @JsonKey(name: 'birth_time_known')  bool birthTimeKnown, @JsonKey(name: 'birth_date')  String birthDate, @JsonKey(name: 'birth_city')  String birthCity,  String timezone, @JsonKey(name: 'tos_accepted')  bool tosAccepted, @JsonKey(name: 'finance_disclaimer_shown')  bool financeDisclaimerShown, @JsonKey(name: 'preferred_interpretation_style')  OnboardingReadingVoice? preferredInterpretationStyle, @JsonKey(name: 'preferred_interpretation_length')  OnboardingReadingLengthEnum? preferredInterpretationLength, @JsonKey(name: 'birth_time')  String? birthTime, @JsonKey(name: 'birth_latitude')  double? birthLatitude, @JsonKey(name: 'birth_longitude')  double? birthLongitude)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CompleteOnboardingRequest() when $default != null:
return $default(_that.name,_that.gender,_that.sexualOrientation,_that.selectedInterest,_that.birthTimeKnown,_that.birthDate,_that.birthCity,_that.timezone,_that.tosAccepted,_that.financeDisclaimerShown,_that.preferredInterpretationStyle,_that.preferredInterpretationLength,_that.birthTime,_that.birthLatitude,_that.birthLongitude);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  Gender gender, @JsonKey(name: 'sexual_orientation')  SexualOrientation sexualOrientation, @JsonKey(name: 'selected_interest')  OnboardingInterest selectedInterest, @JsonKey(name: 'birth_time_known')  bool birthTimeKnown, @JsonKey(name: 'birth_date')  String birthDate, @JsonKey(name: 'birth_city')  String birthCity,  String timezone, @JsonKey(name: 'tos_accepted')  bool tosAccepted, @JsonKey(name: 'finance_disclaimer_shown')  bool financeDisclaimerShown, @JsonKey(name: 'preferred_interpretation_style')  OnboardingReadingVoice? preferredInterpretationStyle, @JsonKey(name: 'preferred_interpretation_length')  OnboardingReadingLengthEnum? preferredInterpretationLength, @JsonKey(name: 'birth_time')  String? birthTime, @JsonKey(name: 'birth_latitude')  double? birthLatitude, @JsonKey(name: 'birth_longitude')  double? birthLongitude)  $default,) {final _that = this;
switch (_that) {
case _CompleteOnboardingRequest():
return $default(_that.name,_that.gender,_that.sexualOrientation,_that.selectedInterest,_that.birthTimeKnown,_that.birthDate,_that.birthCity,_that.timezone,_that.tosAccepted,_that.financeDisclaimerShown,_that.preferredInterpretationStyle,_that.preferredInterpretationLength,_that.birthTime,_that.birthLatitude,_that.birthLongitude);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  Gender gender, @JsonKey(name: 'sexual_orientation')  SexualOrientation sexualOrientation, @JsonKey(name: 'selected_interest')  OnboardingInterest selectedInterest, @JsonKey(name: 'birth_time_known')  bool birthTimeKnown, @JsonKey(name: 'birth_date')  String birthDate, @JsonKey(name: 'birth_city')  String birthCity,  String timezone, @JsonKey(name: 'tos_accepted')  bool tosAccepted, @JsonKey(name: 'finance_disclaimer_shown')  bool financeDisclaimerShown, @JsonKey(name: 'preferred_interpretation_style')  OnboardingReadingVoice? preferredInterpretationStyle, @JsonKey(name: 'preferred_interpretation_length')  OnboardingReadingLengthEnum? preferredInterpretationLength, @JsonKey(name: 'birth_time')  String? birthTime, @JsonKey(name: 'birth_latitude')  double? birthLatitude, @JsonKey(name: 'birth_longitude')  double? birthLongitude)?  $default,) {final _that = this;
switch (_that) {
case _CompleteOnboardingRequest() when $default != null:
return $default(_that.name,_that.gender,_that.sexualOrientation,_that.selectedInterest,_that.birthTimeKnown,_that.birthDate,_that.birthCity,_that.timezone,_that.tosAccepted,_that.financeDisclaimerShown,_that.preferredInterpretationStyle,_that.preferredInterpretationLength,_that.birthTime,_that.birthLatitude,_that.birthLongitude);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createFactory: false)

class _CompleteOnboardingRequest implements CompleteOnboardingRequest {
  const _CompleteOnboardingRequest({required this.name, required this.gender, @JsonKey(name: 'sexual_orientation') required this.sexualOrientation, @JsonKey(name: 'selected_interest') required this.selectedInterest, @JsonKey(name: 'birth_time_known') required this.birthTimeKnown, @JsonKey(name: 'birth_date') required this.birthDate, @JsonKey(name: 'birth_city') required this.birthCity, required this.timezone, @JsonKey(name: 'tos_accepted') required this.tosAccepted, @JsonKey(name: 'finance_disclaimer_shown') required this.financeDisclaimerShown, @JsonKey(name: 'preferred_interpretation_style') this.preferredInterpretationStyle, @JsonKey(name: 'preferred_interpretation_length') this.preferredInterpretationLength, @JsonKey(name: 'birth_time') this.birthTime, @JsonKey(name: 'birth_latitude') this.birthLatitude, @JsonKey(name: 'birth_longitude') this.birthLongitude});
  

/// Display name supplied by the user.
@override final  String name;
/// Gender enum serialized as its backend value.
@override final  Gender gender;
/// Sexual-orientation enum serialized under `sexual_orientation`.
@override@JsonKey(name: 'sexual_orientation') final  SexualOrientation sexualOrientation;
/// Selected interest serialized under `selected_interest`.
@override@JsonKey(name: 'selected_interest') final  OnboardingInterest selectedInterest;
/// Whether the user knew their birth time.
@override@JsonKey(name: 'birth_time_known') final  bool birthTimeKnown;
/// Birth date in `yyyy-MM-dd` format.
@override@JsonKey(name: 'birth_date') final  String birthDate;
/// Birth city used for chart calculation.
@override@JsonKey(name: 'birth_city') final  String birthCity;
/// IANA timezone associated with the birth location.
@override final  String timezone;
/// Whether the user accepted the terms of service.
@override@JsonKey(name: 'tos_accepted') final  bool tosAccepted;
/// Whether the finance disclaimer was shown and acknowledged.
@override@JsonKey(name: 'finance_disclaimer_shown') final  bool financeDisclaimerShown;
/// Optional interpretation voice serialized as its backend value.
@override@JsonKey(name: 'preferred_interpretation_style') final  OnboardingReadingVoice? preferredInterpretationStyle;
/// Optional interpretation length serialized as its backend value.
@override@JsonKey(name: 'preferred_interpretation_length') final  OnboardingReadingLengthEnum? preferredInterpretationLength;
/// Optional birth time in `HH:mm:ss` format.
@override@JsonKey(name: 'birth_time') final  String? birthTime;
/// Optional birth latitude in decimal degrees.
@override@JsonKey(name: 'birth_latitude') final  double? birthLatitude;
/// Optional birth longitude in decimal degrees.
@override@JsonKey(name: 'birth_longitude') final  double? birthLongitude;

/// Create a copy of CompleteOnboardingRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompleteOnboardingRequestCopyWith<_CompleteOnboardingRequest> get copyWith => __$CompleteOnboardingRequestCopyWithImpl<_CompleteOnboardingRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CompleteOnboardingRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CompleteOnboardingRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.sexualOrientation, sexualOrientation) || other.sexualOrientation == sexualOrientation)&&(identical(other.selectedInterest, selectedInterest) || other.selectedInterest == selectedInterest)&&(identical(other.birthTimeKnown, birthTimeKnown) || other.birthTimeKnown == birthTimeKnown)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.birthCity, birthCity) || other.birthCity == birthCity)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.tosAccepted, tosAccepted) || other.tosAccepted == tosAccepted)&&(identical(other.financeDisclaimerShown, financeDisclaimerShown) || other.financeDisclaimerShown == financeDisclaimerShown)&&(identical(other.preferredInterpretationStyle, preferredInterpretationStyle) || other.preferredInterpretationStyle == preferredInterpretationStyle)&&(identical(other.preferredInterpretationLength, preferredInterpretationLength) || other.preferredInterpretationLength == preferredInterpretationLength)&&(identical(other.birthTime, birthTime) || other.birthTime == birthTime)&&(identical(other.birthLatitude, birthLatitude) || other.birthLatitude == birthLatitude)&&(identical(other.birthLongitude, birthLongitude) || other.birthLongitude == birthLongitude));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,gender,sexualOrientation,selectedInterest,birthTimeKnown,birthDate,birthCity,timezone,tosAccepted,financeDisclaimerShown,preferredInterpretationStyle,preferredInterpretationLength,birthTime,birthLatitude,birthLongitude);

@override
String toString() {
  return 'CompleteOnboardingRequest(name: $name, gender: $gender, sexualOrientation: $sexualOrientation, selectedInterest: $selectedInterest, birthTimeKnown: $birthTimeKnown, birthDate: $birthDate, birthCity: $birthCity, timezone: $timezone, tosAccepted: $tosAccepted, financeDisclaimerShown: $financeDisclaimerShown, preferredInterpretationStyle: $preferredInterpretationStyle, preferredInterpretationLength: $preferredInterpretationLength, birthTime: $birthTime, birthLatitude: $birthLatitude, birthLongitude: $birthLongitude)';
}


}

/// @nodoc
abstract mixin class _$CompleteOnboardingRequestCopyWith<$Res> implements $CompleteOnboardingRequestCopyWith<$Res> {
  factory _$CompleteOnboardingRequestCopyWith(_CompleteOnboardingRequest value, $Res Function(_CompleteOnboardingRequest) _then) = __$CompleteOnboardingRequestCopyWithImpl;
@override @useResult
$Res call({
 String name, Gender gender,@JsonKey(name: 'sexual_orientation') SexualOrientation sexualOrientation,@JsonKey(name: 'selected_interest') OnboardingInterest selectedInterest,@JsonKey(name: 'birth_time_known') bool birthTimeKnown,@JsonKey(name: 'birth_date') String birthDate,@JsonKey(name: 'birth_city') String birthCity, String timezone,@JsonKey(name: 'tos_accepted') bool tosAccepted,@JsonKey(name: 'finance_disclaimer_shown') bool financeDisclaimerShown,@JsonKey(name: 'preferred_interpretation_style') OnboardingReadingVoice? preferredInterpretationStyle,@JsonKey(name: 'preferred_interpretation_length') OnboardingReadingLengthEnum? preferredInterpretationLength,@JsonKey(name: 'birth_time') String? birthTime,@JsonKey(name: 'birth_latitude') double? birthLatitude,@JsonKey(name: 'birth_longitude') double? birthLongitude
});




}
/// @nodoc
class __$CompleteOnboardingRequestCopyWithImpl<$Res>
    implements _$CompleteOnboardingRequestCopyWith<$Res> {
  __$CompleteOnboardingRequestCopyWithImpl(this._self, this._then);

  final _CompleteOnboardingRequest _self;
  final $Res Function(_CompleteOnboardingRequest) _then;

/// Create a copy of CompleteOnboardingRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? gender = null,Object? sexualOrientation = null,Object? selectedInterest = null,Object? birthTimeKnown = null,Object? birthDate = null,Object? birthCity = null,Object? timezone = null,Object? tosAccepted = null,Object? financeDisclaimerShown = null,Object? preferredInterpretationStyle = freezed,Object? preferredInterpretationLength = freezed,Object? birthTime = freezed,Object? birthLatitude = freezed,Object? birthLongitude = freezed,}) {
  return _then(_CompleteOnboardingRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,gender: null == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender,sexualOrientation: null == sexualOrientation ? _self.sexualOrientation : sexualOrientation // ignore: cast_nullable_to_non_nullable
as SexualOrientation,selectedInterest: null == selectedInterest ? _self.selectedInterest : selectedInterest // ignore: cast_nullable_to_non_nullable
as OnboardingInterest,birthTimeKnown: null == birthTimeKnown ? _self.birthTimeKnown : birthTimeKnown // ignore: cast_nullable_to_non_nullable
as bool,birthDate: null == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String,birthCity: null == birthCity ? _self.birthCity : birthCity // ignore: cast_nullable_to_non_nullable
as String,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,tosAccepted: null == tosAccepted ? _self.tosAccepted : tosAccepted // ignore: cast_nullable_to_non_nullable
as bool,financeDisclaimerShown: null == financeDisclaimerShown ? _self.financeDisclaimerShown : financeDisclaimerShown // ignore: cast_nullable_to_non_nullable
as bool,preferredInterpretationStyle: freezed == preferredInterpretationStyle ? _self.preferredInterpretationStyle : preferredInterpretationStyle // ignore: cast_nullable_to_non_nullable
as OnboardingReadingVoice?,preferredInterpretationLength: freezed == preferredInterpretationLength ? _self.preferredInterpretationLength : preferredInterpretationLength // ignore: cast_nullable_to_non_nullable
as OnboardingReadingLengthEnum?,birthTime: freezed == birthTime ? _self.birthTime : birthTime // ignore: cast_nullable_to_non_nullable
as String?,birthLatitude: freezed == birthLatitude ? _self.birthLatitude : birthLatitude // ignore: cast_nullable_to_non_nullable
as double?,birthLongitude: freezed == birthLongitude ? _self.birthLongitude : birthLongitude // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
