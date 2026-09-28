// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'onboarding_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OnboardingEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OnboardingEvent()';
}


}

/// @nodoc
class $OnboardingEventCopyWith<$Res>  {
$OnboardingEventCopyWith(OnboardingEvent _, $Res Function(OnboardingEvent) __);
}


/// Adds pattern-matching-related methods to [OnboardingEvent].
extension OnboardingEventPatterns on OnboardingEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( OnboardingInitialized value)?  initialized,TResult Function( OnboardingPageChanged value)?  pageChanged,TResult Function( OnboardingNameChanged value)?  nameChanged,TResult Function( OnboardingGenderChanged value)?  genderChanged,TResult Function( OnboardingOrientationChanged value)?  orientationChanged,TResult Function( OnboardingBirthDateChanged value)?  birthDateChanged,TResult Function( OnboardingBirthPlaceChanged value)?  birthPlaceChanged,TResult Function( OnboardingBirthTimeKnowledgeChanged value)?  birthTimeKnowledgeChanged,TResult Function( OnboardingBirthTimeChanged value)?  birthTimeChanged,TResult Function( OnboardingBirthTimePeriodChanged value)?  birthTimePeriodChanged,TResult Function( OnboardingInterestToggled value)?  interestToggled,TResult Function( OnboardingReadingVoiceChanged value)?  readingVoiceChanged,TResult Function( OnboardingReadingLengthChanged value)?  readingLengthChanged,TResult Function( OnboardingProStatusChanged value)?  proStatusChanged,TResult Function( OnboardingConsentChanged value)?  consentChanged,TResult Function( OnboardingContinueRequested value)?  continueRequested,required TResult orElse(),}){
final _that = this;
switch (_that) {
case OnboardingInitialized() when initialized != null:
return initialized(_that);case OnboardingPageChanged() when pageChanged != null:
return pageChanged(_that);case OnboardingNameChanged() when nameChanged != null:
return nameChanged(_that);case OnboardingGenderChanged() when genderChanged != null:
return genderChanged(_that);case OnboardingOrientationChanged() when orientationChanged != null:
return orientationChanged(_that);case OnboardingBirthDateChanged() when birthDateChanged != null:
return birthDateChanged(_that);case OnboardingBirthPlaceChanged() when birthPlaceChanged != null:
return birthPlaceChanged(_that);case OnboardingBirthTimeKnowledgeChanged() when birthTimeKnowledgeChanged != null:
return birthTimeKnowledgeChanged(_that);case OnboardingBirthTimeChanged() when birthTimeChanged != null:
return birthTimeChanged(_that);case OnboardingBirthTimePeriodChanged() when birthTimePeriodChanged != null:
return birthTimePeriodChanged(_that);case OnboardingInterestToggled() when interestToggled != null:
return interestToggled(_that);case OnboardingReadingVoiceChanged() when readingVoiceChanged != null:
return readingVoiceChanged(_that);case OnboardingReadingLengthChanged() when readingLengthChanged != null:
return readingLengthChanged(_that);case OnboardingProStatusChanged() when proStatusChanged != null:
return proStatusChanged(_that);case OnboardingConsentChanged() when consentChanged != null:
return consentChanged(_that);case OnboardingContinueRequested() when continueRequested != null:
return continueRequested(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( OnboardingInitialized value)  initialized,required TResult Function( OnboardingPageChanged value)  pageChanged,required TResult Function( OnboardingNameChanged value)  nameChanged,required TResult Function( OnboardingGenderChanged value)  genderChanged,required TResult Function( OnboardingOrientationChanged value)  orientationChanged,required TResult Function( OnboardingBirthDateChanged value)  birthDateChanged,required TResult Function( OnboardingBirthPlaceChanged value)  birthPlaceChanged,required TResult Function( OnboardingBirthTimeKnowledgeChanged value)  birthTimeKnowledgeChanged,required TResult Function( OnboardingBirthTimeChanged value)  birthTimeChanged,required TResult Function( OnboardingBirthTimePeriodChanged value)  birthTimePeriodChanged,required TResult Function( OnboardingInterestToggled value)  interestToggled,required TResult Function( OnboardingReadingVoiceChanged value)  readingVoiceChanged,required TResult Function( OnboardingReadingLengthChanged value)  readingLengthChanged,required TResult Function( OnboardingProStatusChanged value)  proStatusChanged,required TResult Function( OnboardingConsentChanged value)  consentChanged,required TResult Function( OnboardingContinueRequested value)  continueRequested,}){
final _that = this;
switch (_that) {
case OnboardingInitialized():
return initialized(_that);case OnboardingPageChanged():
return pageChanged(_that);case OnboardingNameChanged():
return nameChanged(_that);case OnboardingGenderChanged():
return genderChanged(_that);case OnboardingOrientationChanged():
return orientationChanged(_that);case OnboardingBirthDateChanged():
return birthDateChanged(_that);case OnboardingBirthPlaceChanged():
return birthPlaceChanged(_that);case OnboardingBirthTimeKnowledgeChanged():
return birthTimeKnowledgeChanged(_that);case OnboardingBirthTimeChanged():
return birthTimeChanged(_that);case OnboardingBirthTimePeriodChanged():
return birthTimePeriodChanged(_that);case OnboardingInterestToggled():
return interestToggled(_that);case OnboardingReadingVoiceChanged():
return readingVoiceChanged(_that);case OnboardingReadingLengthChanged():
return readingLengthChanged(_that);case OnboardingProStatusChanged():
return proStatusChanged(_that);case OnboardingConsentChanged():
return consentChanged(_that);case OnboardingContinueRequested():
return continueRequested(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( OnboardingInitialized value)?  initialized,TResult? Function( OnboardingPageChanged value)?  pageChanged,TResult? Function( OnboardingNameChanged value)?  nameChanged,TResult? Function( OnboardingGenderChanged value)?  genderChanged,TResult? Function( OnboardingOrientationChanged value)?  orientationChanged,TResult? Function( OnboardingBirthDateChanged value)?  birthDateChanged,TResult? Function( OnboardingBirthPlaceChanged value)?  birthPlaceChanged,TResult? Function( OnboardingBirthTimeKnowledgeChanged value)?  birthTimeKnowledgeChanged,TResult? Function( OnboardingBirthTimeChanged value)?  birthTimeChanged,TResult? Function( OnboardingBirthTimePeriodChanged value)?  birthTimePeriodChanged,TResult? Function( OnboardingInterestToggled value)?  interestToggled,TResult? Function( OnboardingReadingVoiceChanged value)?  readingVoiceChanged,TResult? Function( OnboardingReadingLengthChanged value)?  readingLengthChanged,TResult? Function( OnboardingProStatusChanged value)?  proStatusChanged,TResult? Function( OnboardingConsentChanged value)?  consentChanged,TResult? Function( OnboardingContinueRequested value)?  continueRequested,}){
final _that = this;
switch (_that) {
case OnboardingInitialized() when initialized != null:
return initialized(_that);case OnboardingPageChanged() when pageChanged != null:
return pageChanged(_that);case OnboardingNameChanged() when nameChanged != null:
return nameChanged(_that);case OnboardingGenderChanged() when genderChanged != null:
return genderChanged(_that);case OnboardingOrientationChanged() when orientationChanged != null:
return orientationChanged(_that);case OnboardingBirthDateChanged() when birthDateChanged != null:
return birthDateChanged(_that);case OnboardingBirthPlaceChanged() when birthPlaceChanged != null:
return birthPlaceChanged(_that);case OnboardingBirthTimeKnowledgeChanged() when birthTimeKnowledgeChanged != null:
return birthTimeKnowledgeChanged(_that);case OnboardingBirthTimeChanged() when birthTimeChanged != null:
return birthTimeChanged(_that);case OnboardingBirthTimePeriodChanged() when birthTimePeriodChanged != null:
return birthTimePeriodChanged(_that);case OnboardingInterestToggled() when interestToggled != null:
return interestToggled(_that);case OnboardingReadingVoiceChanged() when readingVoiceChanged != null:
return readingVoiceChanged(_that);case OnboardingReadingLengthChanged() when readingLengthChanged != null:
return readingLengthChanged(_that);case OnboardingProStatusChanged() when proStatusChanged != null:
return proStatusChanged(_that);case OnboardingConsentChanged() when consentChanged != null:
return consentChanged(_that);case OnboardingContinueRequested() when continueRequested != null:
return continueRequested(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( UserEntity? user)?  initialized,TResult Function( int index)?  pageChanged,TResult Function( String name)?  nameChanged,TResult Function( Gender? gender)?  genderChanged,TResult Function( SexualOrientation? orientation)?  orientationChanged,TResult Function( DateTime birthDate)?  birthDateChanged,TResult Function( BirthPlaceEntity birthPlace)?  birthPlaceChanged,TResult Function( BirthTimeKnowledge knowledge)?  birthTimeKnowledgeChanged,TResult Function( TimeOfDay birthTime)?  birthTimeChanged,TResult Function( AppTimePickerPeriod period)?  birthTimePeriodChanged,TResult Function( InterpretationDomain? interest,  List<InterpretationDomain>? interests)?  interestToggled,TResult Function( ReadingVoiceEnum voice)?  readingVoiceChanged,TResult Function( ReadingDepthEnum length)?  readingLengthChanged,TResult Function( bool isPro)?  proStatusChanged,TResult Function( bool accepted)?  consentChanged,TResult Function()?  continueRequested,required TResult orElse(),}) {final _that = this;
switch (_that) {
case OnboardingInitialized() when initialized != null:
return initialized(_that.user);case OnboardingPageChanged() when pageChanged != null:
return pageChanged(_that.index);case OnboardingNameChanged() when nameChanged != null:
return nameChanged(_that.name);case OnboardingGenderChanged() when genderChanged != null:
return genderChanged(_that.gender);case OnboardingOrientationChanged() when orientationChanged != null:
return orientationChanged(_that.orientation);case OnboardingBirthDateChanged() when birthDateChanged != null:
return birthDateChanged(_that.birthDate);case OnboardingBirthPlaceChanged() when birthPlaceChanged != null:
return birthPlaceChanged(_that.birthPlace);case OnboardingBirthTimeKnowledgeChanged() when birthTimeKnowledgeChanged != null:
return birthTimeKnowledgeChanged(_that.knowledge);case OnboardingBirthTimeChanged() when birthTimeChanged != null:
return birthTimeChanged(_that.birthTime);case OnboardingBirthTimePeriodChanged() when birthTimePeriodChanged != null:
return birthTimePeriodChanged(_that.period);case OnboardingInterestToggled() when interestToggled != null:
return interestToggled(_that.interest,_that.interests);case OnboardingReadingVoiceChanged() when readingVoiceChanged != null:
return readingVoiceChanged(_that.voice);case OnboardingReadingLengthChanged() when readingLengthChanged != null:
return readingLengthChanged(_that.length);case OnboardingProStatusChanged() when proStatusChanged != null:
return proStatusChanged(_that.isPro);case OnboardingConsentChanged() when consentChanged != null:
return consentChanged(_that.accepted);case OnboardingContinueRequested() when continueRequested != null:
return continueRequested();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( UserEntity? user)  initialized,required TResult Function( int index)  pageChanged,required TResult Function( String name)  nameChanged,required TResult Function( Gender? gender)  genderChanged,required TResult Function( SexualOrientation? orientation)  orientationChanged,required TResult Function( DateTime birthDate)  birthDateChanged,required TResult Function( BirthPlaceEntity birthPlace)  birthPlaceChanged,required TResult Function( BirthTimeKnowledge knowledge)  birthTimeKnowledgeChanged,required TResult Function( TimeOfDay birthTime)  birthTimeChanged,required TResult Function( AppTimePickerPeriod period)  birthTimePeriodChanged,required TResult Function( InterpretationDomain? interest,  List<InterpretationDomain>? interests)  interestToggled,required TResult Function( ReadingVoiceEnum voice)  readingVoiceChanged,required TResult Function( ReadingDepthEnum length)  readingLengthChanged,required TResult Function( bool isPro)  proStatusChanged,required TResult Function( bool accepted)  consentChanged,required TResult Function()  continueRequested,}) {final _that = this;
switch (_that) {
case OnboardingInitialized():
return initialized(_that.user);case OnboardingPageChanged():
return pageChanged(_that.index);case OnboardingNameChanged():
return nameChanged(_that.name);case OnboardingGenderChanged():
return genderChanged(_that.gender);case OnboardingOrientationChanged():
return orientationChanged(_that.orientation);case OnboardingBirthDateChanged():
return birthDateChanged(_that.birthDate);case OnboardingBirthPlaceChanged():
return birthPlaceChanged(_that.birthPlace);case OnboardingBirthTimeKnowledgeChanged():
return birthTimeKnowledgeChanged(_that.knowledge);case OnboardingBirthTimeChanged():
return birthTimeChanged(_that.birthTime);case OnboardingBirthTimePeriodChanged():
return birthTimePeriodChanged(_that.period);case OnboardingInterestToggled():
return interestToggled(_that.interest,_that.interests);case OnboardingReadingVoiceChanged():
return readingVoiceChanged(_that.voice);case OnboardingReadingLengthChanged():
return readingLengthChanged(_that.length);case OnboardingProStatusChanged():
return proStatusChanged(_that.isPro);case OnboardingConsentChanged():
return consentChanged(_that.accepted);case OnboardingContinueRequested():
return continueRequested();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( UserEntity? user)?  initialized,TResult? Function( int index)?  pageChanged,TResult? Function( String name)?  nameChanged,TResult? Function( Gender? gender)?  genderChanged,TResult? Function( SexualOrientation? orientation)?  orientationChanged,TResult? Function( DateTime birthDate)?  birthDateChanged,TResult? Function( BirthPlaceEntity birthPlace)?  birthPlaceChanged,TResult? Function( BirthTimeKnowledge knowledge)?  birthTimeKnowledgeChanged,TResult? Function( TimeOfDay birthTime)?  birthTimeChanged,TResult? Function( AppTimePickerPeriod period)?  birthTimePeriodChanged,TResult? Function( InterpretationDomain? interest,  List<InterpretationDomain>? interests)?  interestToggled,TResult? Function( ReadingVoiceEnum voice)?  readingVoiceChanged,TResult? Function( ReadingDepthEnum length)?  readingLengthChanged,TResult? Function( bool isPro)?  proStatusChanged,TResult? Function( bool accepted)?  consentChanged,TResult? Function()?  continueRequested,}) {final _that = this;
switch (_that) {
case OnboardingInitialized() when initialized != null:
return initialized(_that.user);case OnboardingPageChanged() when pageChanged != null:
return pageChanged(_that.index);case OnboardingNameChanged() when nameChanged != null:
return nameChanged(_that.name);case OnboardingGenderChanged() when genderChanged != null:
return genderChanged(_that.gender);case OnboardingOrientationChanged() when orientationChanged != null:
return orientationChanged(_that.orientation);case OnboardingBirthDateChanged() when birthDateChanged != null:
return birthDateChanged(_that.birthDate);case OnboardingBirthPlaceChanged() when birthPlaceChanged != null:
return birthPlaceChanged(_that.birthPlace);case OnboardingBirthTimeKnowledgeChanged() when birthTimeKnowledgeChanged != null:
return birthTimeKnowledgeChanged(_that.knowledge);case OnboardingBirthTimeChanged() when birthTimeChanged != null:
return birthTimeChanged(_that.birthTime);case OnboardingBirthTimePeriodChanged() when birthTimePeriodChanged != null:
return birthTimePeriodChanged(_that.period);case OnboardingInterestToggled() when interestToggled != null:
return interestToggled(_that.interest,_that.interests);case OnboardingReadingVoiceChanged() when readingVoiceChanged != null:
return readingVoiceChanged(_that.voice);case OnboardingReadingLengthChanged() when readingLengthChanged != null:
return readingLengthChanged(_that.length);case OnboardingProStatusChanged() when proStatusChanged != null:
return proStatusChanged(_that.isPro);case OnboardingConsentChanged() when consentChanged != null:
return consentChanged(_that.accepted);case OnboardingContinueRequested() when continueRequested != null:
return continueRequested();case _:
  return null;

}
}

}

/// @nodoc


class OnboardingInitialized implements OnboardingEvent {
  const OnboardingInitialized({this.user});
  

 final  UserEntity? user;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingInitializedCopyWith<OnboardingInitialized> get copyWith => _$OnboardingInitializedCopyWithImpl<OnboardingInitialized>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingInitialized&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode {
    return Object.hash(runtimeType,user);
}

@override
String toString() {
    return 'OnboardingEvent.initialized(user: $user)';
}


}

/// @nodoc
abstract mixin class $OnboardingInitializedCopyWith<$Res> implements $OnboardingEventCopyWith<$Res> {
  factory $OnboardingInitializedCopyWith(OnboardingInitialized value, $Res Function(OnboardingInitialized) _then) = _$OnboardingInitializedCopyWithImpl;
@useResult
$Res call({
 UserEntity? user
});


$UserEntityCopyWith<$Res>? get user;

}
/// @nodoc
class _$OnboardingInitializedCopyWithImpl<$Res>
    implements $OnboardingInitializedCopyWith<$Res> {
  _$OnboardingInitializedCopyWithImpl(this._self, this._then);

  final OnboardingInitialized _self;
  final $Res Function(OnboardingInitialized) _then;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = freezed,}) {
  return _then(OnboardingInitialized(
user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity?,
  ));
}

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserEntityCopyWith<$Res>? get user {
    if (_self.user == null) {
    return null;
  }

  return $UserEntityCopyWith<$Res>(_self.user!, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}

/// @nodoc


class OnboardingPageChanged implements OnboardingEvent {
  const OnboardingPageChanged(this.index);
  

 final  int index;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingPageChangedCopyWith<OnboardingPageChanged> get copyWith => _$OnboardingPageChangedCopyWithImpl<OnboardingPageChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingPageChanged&&(identical(other.index, index) || other.index == index));
}


@override
int get hashCode {
    return Object.hash(runtimeType,index);
}

@override
String toString() {
    return 'OnboardingEvent.pageChanged(index: $index)';
}


}

/// @nodoc
abstract mixin class $OnboardingPageChangedCopyWith<$Res> implements $OnboardingEventCopyWith<$Res> {
  factory $OnboardingPageChangedCopyWith(OnboardingPageChanged value, $Res Function(OnboardingPageChanged) _then) = _$OnboardingPageChangedCopyWithImpl;
@useResult
$Res call({
 int index
});




}
/// @nodoc
class _$OnboardingPageChangedCopyWithImpl<$Res>
    implements $OnboardingPageChangedCopyWith<$Res> {
  _$OnboardingPageChangedCopyWithImpl(this._self, this._then);

  final OnboardingPageChanged _self;
  final $Res Function(OnboardingPageChanged) _then;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? index = null,}) {
  return _then(OnboardingPageChanged(
null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class OnboardingNameChanged implements OnboardingEvent {
  const OnboardingNameChanged(this.name);
  

 final  String name;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingNameChangedCopyWith<OnboardingNameChanged> get copyWith => _$OnboardingNameChangedCopyWithImpl<OnboardingNameChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingNameChanged&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name);
}

@override
String toString() {
    return 'OnboardingEvent.nameChanged(name: $name)';
}


}

/// @nodoc
abstract mixin class $OnboardingNameChangedCopyWith<$Res> implements $OnboardingEventCopyWith<$Res> {
  factory $OnboardingNameChangedCopyWith(OnboardingNameChanged value, $Res Function(OnboardingNameChanged) _then) = _$OnboardingNameChangedCopyWithImpl;
@useResult
$Res call({
 String name
});




}
/// @nodoc
class _$OnboardingNameChangedCopyWithImpl<$Res>
    implements $OnboardingNameChangedCopyWith<$Res> {
  _$OnboardingNameChangedCopyWithImpl(this._self, this._then);

  final OnboardingNameChanged _self;
  final $Res Function(OnboardingNameChanged) _then;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,}) {
  return _then(OnboardingNameChanged(
null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class OnboardingGenderChanged implements OnboardingEvent {
  const OnboardingGenderChanged(this.gender);
  

 final  Gender? gender;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingGenderChangedCopyWith<OnboardingGenderChanged> get copyWith => _$OnboardingGenderChangedCopyWithImpl<OnboardingGenderChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingGenderChanged&&(identical(other.gender, gender) || other.gender == gender));
}


@override
int get hashCode {
    return Object.hash(runtimeType,gender);
}

@override
String toString() {
    return 'OnboardingEvent.genderChanged(gender: $gender)';
}


}

/// @nodoc
abstract mixin class $OnboardingGenderChangedCopyWith<$Res> implements $OnboardingEventCopyWith<$Res> {
  factory $OnboardingGenderChangedCopyWith(OnboardingGenderChanged value, $Res Function(OnboardingGenderChanged) _then) = _$OnboardingGenderChangedCopyWithImpl;
@useResult
$Res call({
 Gender? gender
});




}
/// @nodoc
class _$OnboardingGenderChangedCopyWithImpl<$Res>
    implements $OnboardingGenderChangedCopyWith<$Res> {
  _$OnboardingGenderChangedCopyWithImpl(this._self, this._then);

  final OnboardingGenderChanged _self;
  final $Res Function(OnboardingGenderChanged) _then;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? gender = freezed,}) {
  return _then(OnboardingGenderChanged(
freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,
  ));
}


}

/// @nodoc


class OnboardingOrientationChanged implements OnboardingEvent {
  const OnboardingOrientationChanged(this.orientation);
  

 final  SexualOrientation? orientation;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingOrientationChangedCopyWith<OnboardingOrientationChanged> get copyWith => _$OnboardingOrientationChangedCopyWithImpl<OnboardingOrientationChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingOrientationChanged&&(identical(other.orientation, orientation) || other.orientation == orientation));
}


@override
int get hashCode {
    return Object.hash(runtimeType,orientation);
}

@override
String toString() {
    return 'OnboardingEvent.orientationChanged(orientation: $orientation)';
}


}

/// @nodoc
abstract mixin class $OnboardingOrientationChangedCopyWith<$Res> implements $OnboardingEventCopyWith<$Res> {
  factory $OnboardingOrientationChangedCopyWith(OnboardingOrientationChanged value, $Res Function(OnboardingOrientationChanged) _then) = _$OnboardingOrientationChangedCopyWithImpl;
@useResult
$Res call({
 SexualOrientation? orientation
});




}
/// @nodoc
class _$OnboardingOrientationChangedCopyWithImpl<$Res>
    implements $OnboardingOrientationChangedCopyWith<$Res> {
  _$OnboardingOrientationChangedCopyWithImpl(this._self, this._then);

  final OnboardingOrientationChanged _self;
  final $Res Function(OnboardingOrientationChanged) _then;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? orientation = freezed,}) {
  return _then(OnboardingOrientationChanged(
freezed == orientation ? _self.orientation : orientation // ignore: cast_nullable_to_non_nullable
as SexualOrientation?,
  ));
}


}

/// @nodoc


class OnboardingBirthDateChanged implements OnboardingEvent {
  const OnboardingBirthDateChanged(this.birthDate);
  

 final  DateTime birthDate;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingBirthDateChangedCopyWith<OnboardingBirthDateChanged> get copyWith => _$OnboardingBirthDateChangedCopyWithImpl<OnboardingBirthDateChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingBirthDateChanged&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate));
}


@override
int get hashCode {
    return Object.hash(runtimeType,birthDate);
}

@override
String toString() {
    return 'OnboardingEvent.birthDateChanged(birthDate: $birthDate)';
}


}

/// @nodoc
abstract mixin class $OnboardingBirthDateChangedCopyWith<$Res> implements $OnboardingEventCopyWith<$Res> {
  factory $OnboardingBirthDateChangedCopyWith(OnboardingBirthDateChanged value, $Res Function(OnboardingBirthDateChanged) _then) = _$OnboardingBirthDateChangedCopyWithImpl;
@useResult
$Res call({
 DateTime birthDate
});




}
/// @nodoc
class _$OnboardingBirthDateChangedCopyWithImpl<$Res>
    implements $OnboardingBirthDateChangedCopyWith<$Res> {
  _$OnboardingBirthDateChangedCopyWithImpl(this._self, this._then);

  final OnboardingBirthDateChanged _self;
  final $Res Function(OnboardingBirthDateChanged) _then;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? birthDate = null,}) {
  return _then(OnboardingBirthDateChanged(
null == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc


class OnboardingBirthPlaceChanged implements OnboardingEvent {
  const OnboardingBirthPlaceChanged(this.birthPlace);
  

 final  BirthPlaceEntity birthPlace;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingBirthPlaceChangedCopyWith<OnboardingBirthPlaceChanged> get copyWith => _$OnboardingBirthPlaceChangedCopyWithImpl<OnboardingBirthPlaceChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingBirthPlaceChanged&&(identical(other.birthPlace, birthPlace) || other.birthPlace == birthPlace));
}


@override
int get hashCode {
    return Object.hash(runtimeType,birthPlace);
}

@override
String toString() {
    return 'OnboardingEvent.birthPlaceChanged(birthPlace: $birthPlace)';
}


}

/// @nodoc
abstract mixin class $OnboardingBirthPlaceChangedCopyWith<$Res> implements $OnboardingEventCopyWith<$Res> {
  factory $OnboardingBirthPlaceChangedCopyWith(OnboardingBirthPlaceChanged value, $Res Function(OnboardingBirthPlaceChanged) _then) = _$OnboardingBirthPlaceChangedCopyWithImpl;
@useResult
$Res call({
 BirthPlaceEntity birthPlace
});


$BirthPlaceEntityCopyWith<$Res> get birthPlace;

}
/// @nodoc
class _$OnboardingBirthPlaceChangedCopyWithImpl<$Res>
    implements $OnboardingBirthPlaceChangedCopyWith<$Res> {
  _$OnboardingBirthPlaceChangedCopyWithImpl(this._self, this._then);

  final OnboardingBirthPlaceChanged _self;
  final $Res Function(OnboardingBirthPlaceChanged) _then;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? birthPlace = null,}) {
  return _then(OnboardingBirthPlaceChanged(
null == birthPlace ? _self.birthPlace : birthPlace // ignore: cast_nullable_to_non_nullable
as BirthPlaceEntity,
  ));
}

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BirthPlaceEntityCopyWith<$Res> get birthPlace {
  
  return $BirthPlaceEntityCopyWith<$Res>(_self.birthPlace, (value) {
    return _then(_self.copyWith(birthPlace: value));
  });
}
}

/// @nodoc


class OnboardingBirthTimeKnowledgeChanged implements OnboardingEvent {
  const OnboardingBirthTimeKnowledgeChanged(this.knowledge);
  

 final  BirthTimeKnowledge knowledge;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingBirthTimeKnowledgeChangedCopyWith<OnboardingBirthTimeKnowledgeChanged> get copyWith => _$OnboardingBirthTimeKnowledgeChangedCopyWithImpl<OnboardingBirthTimeKnowledgeChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingBirthTimeKnowledgeChanged&&(identical(other.knowledge, knowledge) || other.knowledge == knowledge));
}


@override
int get hashCode {
    return Object.hash(runtimeType,knowledge);
}

@override
String toString() {
    return 'OnboardingEvent.birthTimeKnowledgeChanged(knowledge: $knowledge)';
}


}

/// @nodoc
abstract mixin class $OnboardingBirthTimeKnowledgeChangedCopyWith<$Res> implements $OnboardingEventCopyWith<$Res> {
  factory $OnboardingBirthTimeKnowledgeChangedCopyWith(OnboardingBirthTimeKnowledgeChanged value, $Res Function(OnboardingBirthTimeKnowledgeChanged) _then) = _$OnboardingBirthTimeKnowledgeChangedCopyWithImpl;
@useResult
$Res call({
 BirthTimeKnowledge knowledge
});




}
/// @nodoc
class _$OnboardingBirthTimeKnowledgeChangedCopyWithImpl<$Res>
    implements $OnboardingBirthTimeKnowledgeChangedCopyWith<$Res> {
  _$OnboardingBirthTimeKnowledgeChangedCopyWithImpl(this._self, this._then);

  final OnboardingBirthTimeKnowledgeChanged _self;
  final $Res Function(OnboardingBirthTimeKnowledgeChanged) _then;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? knowledge = null,}) {
  return _then(OnboardingBirthTimeKnowledgeChanged(
null == knowledge ? _self.knowledge : knowledge // ignore: cast_nullable_to_non_nullable
as BirthTimeKnowledge,
  ));
}


}

/// @nodoc


class OnboardingBirthTimeChanged implements OnboardingEvent {
  const OnboardingBirthTimeChanged(this.birthTime);
  

 final  TimeOfDay birthTime;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingBirthTimeChangedCopyWith<OnboardingBirthTimeChanged> get copyWith => _$OnboardingBirthTimeChangedCopyWithImpl<OnboardingBirthTimeChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingBirthTimeChanged&&(identical(other.birthTime, birthTime) || other.birthTime == birthTime));
}


@override
int get hashCode {
    return Object.hash(runtimeType,birthTime);
}

@override
String toString() {
    return 'OnboardingEvent.birthTimeChanged(birthTime: $birthTime)';
}


}

/// @nodoc
abstract mixin class $OnboardingBirthTimeChangedCopyWith<$Res> implements $OnboardingEventCopyWith<$Res> {
  factory $OnboardingBirthTimeChangedCopyWith(OnboardingBirthTimeChanged value, $Res Function(OnboardingBirthTimeChanged) _then) = _$OnboardingBirthTimeChangedCopyWithImpl;
@useResult
$Res call({
 TimeOfDay birthTime
});




}
/// @nodoc
class _$OnboardingBirthTimeChangedCopyWithImpl<$Res>
    implements $OnboardingBirthTimeChangedCopyWith<$Res> {
  _$OnboardingBirthTimeChangedCopyWithImpl(this._self, this._then);

  final OnboardingBirthTimeChanged _self;
  final $Res Function(OnboardingBirthTimeChanged) _then;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? birthTime = null,}) {
  return _then(OnboardingBirthTimeChanged(
null == birthTime ? _self.birthTime : birthTime // ignore: cast_nullable_to_non_nullable
as TimeOfDay,
  ));
}


}

/// @nodoc


class OnboardingBirthTimePeriodChanged implements OnboardingEvent {
  const OnboardingBirthTimePeriodChanged(this.period);
  

 final  AppTimePickerPeriod period;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingBirthTimePeriodChangedCopyWith<OnboardingBirthTimePeriodChanged> get copyWith => _$OnboardingBirthTimePeriodChangedCopyWithImpl<OnboardingBirthTimePeriodChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingBirthTimePeriodChanged&&(identical(other.period, period) || other.period == period));
}


@override
int get hashCode {
    return Object.hash(runtimeType,period);
}

@override
String toString() {
    return 'OnboardingEvent.birthTimePeriodChanged(period: $period)';
}


}

/// @nodoc
abstract mixin class $OnboardingBirthTimePeriodChangedCopyWith<$Res> implements $OnboardingEventCopyWith<$Res> {
  factory $OnboardingBirthTimePeriodChangedCopyWith(OnboardingBirthTimePeriodChanged value, $Res Function(OnboardingBirthTimePeriodChanged) _then) = _$OnboardingBirthTimePeriodChangedCopyWithImpl;
@useResult
$Res call({
 AppTimePickerPeriod period
});




}
/// @nodoc
class _$OnboardingBirthTimePeriodChangedCopyWithImpl<$Res>
    implements $OnboardingBirthTimePeriodChangedCopyWith<$Res> {
  _$OnboardingBirthTimePeriodChangedCopyWithImpl(this._self, this._then);

  final OnboardingBirthTimePeriodChanged _self;
  final $Res Function(OnboardingBirthTimePeriodChanged) _then;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? period = null,}) {
  return _then(OnboardingBirthTimePeriodChanged(
null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as AppTimePickerPeriod,
  ));
}


}

/// @nodoc


class OnboardingInterestToggled implements OnboardingEvent {
  const OnboardingInterestToggled({this.interest,  List<InterpretationDomain>? interests}): _interests = interests;
  

 final  InterpretationDomain? interest;
 final  List<InterpretationDomain>? _interests;
 List<InterpretationDomain>? get interests {
  final value = _interests;
  if (value == null) return null;
  if (_interests is EqualUnmodifiableListView) return _interests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingInterestToggledCopyWith<OnboardingInterestToggled> get copyWith => _$OnboardingInterestToggledCopyWithImpl<OnboardingInterestToggled>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingInterestToggled&&(identical(other.interest, interest) || other.interest == interest)&&const DeepCollectionEquality().equals(other.interests, _interests));
}


@override
int get hashCode {
    return Object.hash(runtimeType,interest,const DeepCollectionEquality().hash(_interests));
}

@override
String toString() {
    return 'OnboardingEvent.interestToggled(interest: $interest, interests: $interests)';
}


}

/// @nodoc
abstract mixin class $OnboardingInterestToggledCopyWith<$Res> implements $OnboardingEventCopyWith<$Res> {
  factory $OnboardingInterestToggledCopyWith(OnboardingInterestToggled value, $Res Function(OnboardingInterestToggled) _then) = _$OnboardingInterestToggledCopyWithImpl;
@useResult
$Res call({
 InterpretationDomain? interest, List<InterpretationDomain>? interests
});




}
/// @nodoc
class _$OnboardingInterestToggledCopyWithImpl<$Res>
    implements $OnboardingInterestToggledCopyWith<$Res> {
  _$OnboardingInterestToggledCopyWithImpl(this._self, this._then);

  final OnboardingInterestToggled _self;
  final $Res Function(OnboardingInterestToggled) _then;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? interest = freezed,Object? interests = freezed,}) {
  return _then(OnboardingInterestToggled(
interest: freezed == interest ? _self.interest : interest // ignore: cast_nullable_to_non_nullable
as InterpretationDomain?,interests: freezed == interests ? _self._interests : interests // ignore: cast_nullable_to_non_nullable
as List<InterpretationDomain>?,
  ));
}


}

/// @nodoc


class OnboardingReadingVoiceChanged implements OnboardingEvent {
  const OnboardingReadingVoiceChanged(this.voice);
  

 final  ReadingVoiceEnum voice;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingReadingVoiceChangedCopyWith<OnboardingReadingVoiceChanged> get copyWith => _$OnboardingReadingVoiceChangedCopyWithImpl<OnboardingReadingVoiceChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingReadingVoiceChanged&&(identical(other.voice, voice) || other.voice == voice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,voice);
}

@override
String toString() {
    return 'OnboardingEvent.readingVoiceChanged(voice: $voice)';
}


}

/// @nodoc
abstract mixin class $OnboardingReadingVoiceChangedCopyWith<$Res> implements $OnboardingEventCopyWith<$Res> {
  factory $OnboardingReadingVoiceChangedCopyWith(OnboardingReadingVoiceChanged value, $Res Function(OnboardingReadingVoiceChanged) _then) = _$OnboardingReadingVoiceChangedCopyWithImpl;
@useResult
$Res call({
 ReadingVoiceEnum voice
});




}
/// @nodoc
class _$OnboardingReadingVoiceChangedCopyWithImpl<$Res>
    implements $OnboardingReadingVoiceChangedCopyWith<$Res> {
  _$OnboardingReadingVoiceChangedCopyWithImpl(this._self, this._then);

  final OnboardingReadingVoiceChanged _self;
  final $Res Function(OnboardingReadingVoiceChanged) _then;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? voice = null,}) {
  return _then(OnboardingReadingVoiceChanged(
null == voice ? _self.voice : voice // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum,
  ));
}


}

/// @nodoc


class OnboardingReadingLengthChanged implements OnboardingEvent {
  const OnboardingReadingLengthChanged(this.length);
  

 final  ReadingDepthEnum length;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingReadingLengthChangedCopyWith<OnboardingReadingLengthChanged> get copyWith => _$OnboardingReadingLengthChangedCopyWithImpl<OnboardingReadingLengthChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingReadingLengthChanged&&(identical(other.length, length) || other.length == length));
}


@override
int get hashCode {
    return Object.hash(runtimeType,length);
}

@override
String toString() {
    return 'OnboardingEvent.readingLengthChanged(length: $length)';
}


}

/// @nodoc
abstract mixin class $OnboardingReadingLengthChangedCopyWith<$Res> implements $OnboardingEventCopyWith<$Res> {
  factory $OnboardingReadingLengthChangedCopyWith(OnboardingReadingLengthChanged value, $Res Function(OnboardingReadingLengthChanged) _then) = _$OnboardingReadingLengthChangedCopyWithImpl;
@useResult
$Res call({
 ReadingDepthEnum length
});




}
/// @nodoc
class _$OnboardingReadingLengthChangedCopyWithImpl<$Res>
    implements $OnboardingReadingLengthChangedCopyWith<$Res> {
  _$OnboardingReadingLengthChangedCopyWithImpl(this._self, this._then);

  final OnboardingReadingLengthChanged _self;
  final $Res Function(OnboardingReadingLengthChanged) _then;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? length = null,}) {
  return _then(OnboardingReadingLengthChanged(
null == length ? _self.length : length // ignore: cast_nullable_to_non_nullable
as ReadingDepthEnum,
  ));
}


}

/// @nodoc


class OnboardingProStatusChanged implements OnboardingEvent {
  const OnboardingProStatusChanged(this.isPro);
  

 final  bool isPro;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingProStatusChangedCopyWith<OnboardingProStatusChanged> get copyWith => _$OnboardingProStatusChangedCopyWithImpl<OnboardingProStatusChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingProStatusChanged&&(identical(other.isPro, isPro) || other.isPro == isPro));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isPro);
}

@override
String toString() {
    return 'OnboardingEvent.proStatusChanged(isPro: $isPro)';
}


}

/// @nodoc
abstract mixin class $OnboardingProStatusChangedCopyWith<$Res> implements $OnboardingEventCopyWith<$Res> {
  factory $OnboardingProStatusChangedCopyWith(OnboardingProStatusChanged value, $Res Function(OnboardingProStatusChanged) _then) = _$OnboardingProStatusChangedCopyWithImpl;
@useResult
$Res call({
 bool isPro
});




}
/// @nodoc
class _$OnboardingProStatusChangedCopyWithImpl<$Res>
    implements $OnboardingProStatusChangedCopyWith<$Res> {
  _$OnboardingProStatusChangedCopyWithImpl(this._self, this._then);

  final OnboardingProStatusChanged _self;
  final $Res Function(OnboardingProStatusChanged) _then;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? isPro = null,}) {
  return _then(OnboardingProStatusChanged(
null == isPro ? _self.isPro : isPro // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class OnboardingConsentChanged implements OnboardingEvent {
  const OnboardingConsentChanged(this.accepted);
  

 final  bool accepted;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingConsentChangedCopyWith<OnboardingConsentChanged> get copyWith => _$OnboardingConsentChangedCopyWithImpl<OnboardingConsentChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingConsentChanged&&(identical(other.accepted, accepted) || other.accepted == accepted));
}


@override
int get hashCode {
    return Object.hash(runtimeType,accepted);
}

@override
String toString() {
    return 'OnboardingEvent.consentChanged(accepted: $accepted)';
}


}

/// @nodoc
abstract mixin class $OnboardingConsentChangedCopyWith<$Res> implements $OnboardingEventCopyWith<$Res> {
  factory $OnboardingConsentChangedCopyWith(OnboardingConsentChanged value, $Res Function(OnboardingConsentChanged) _then) = _$OnboardingConsentChangedCopyWithImpl;
@useResult
$Res call({
 bool accepted
});




}
/// @nodoc
class _$OnboardingConsentChangedCopyWithImpl<$Res>
    implements $OnboardingConsentChangedCopyWith<$Res> {
  _$OnboardingConsentChangedCopyWithImpl(this._self, this._then);

  final OnboardingConsentChanged _self;
  final $Res Function(OnboardingConsentChanged) _then;

/// Create a copy of OnboardingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? accepted = null,}) {
  return _then(OnboardingConsentChanged(
null == accepted ? _self.accepted : accepted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class OnboardingContinueRequested implements OnboardingEvent {
  const OnboardingContinueRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingContinueRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OnboardingEvent.continueRequested()';
}


}




/// @nodoc
mixin _$OnboardingState {

 int get currentPage; UserEntity? get currentUser; String get name; Gender? get gender; SexualOrientation? get sexualOrientation; DateTime? get birthDate; BirthPlaceEntity? get birthPlace; String? get birthCity; String? get birthTimezone; double? get birthLatitude; double? get birthLongitude; BirthTimeKnowledge get birthTimeKnowledge; TimeOfDay? get birthTime; AppTimePickerPeriod get birthTimePeriod; bool get skipBirthTimePicker; List<InterpretationDomain> get interests; ReadingVoiceEnum get readingVoice; ReadingDepthEnum get readingLength; bool get isPro; bool get consentAccepted; AppBlocStatus get status; OnboardingCheckpoint? get submittingCheckpoint; OnboardingSubmitResult? get submitResult; AppFailure? get error;
/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingStateCopyWith<OnboardingState> get copyWith => _$OnboardingStateCopyWithImpl<OnboardingState>(this as OnboardingState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OnboardingState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingState&&(identical(other.currentPage, _this.currentPage) || other.currentPage == _this.currentPage)&&(identical(other.currentUser, _this.currentUser) || other.currentUser == _this.currentUser)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.sexualOrientation, _this.sexualOrientation) || other.sexualOrientation == _this.sexualOrientation)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.birthPlace, _this.birthPlace) || other.birthPlace == _this.birthPlace)&&(identical(other.birthCity, _this.birthCity) || other.birthCity == _this.birthCity)&&(identical(other.birthTimezone, _this.birthTimezone) || other.birthTimezone == _this.birthTimezone)&&(identical(other.birthLatitude, _this.birthLatitude) || other.birthLatitude == _this.birthLatitude)&&(identical(other.birthLongitude, _this.birthLongitude) || other.birthLongitude == _this.birthLongitude)&&(identical(other.birthTimeKnowledge, _this.birthTimeKnowledge) || other.birthTimeKnowledge == _this.birthTimeKnowledge)&&(identical(other.birthTime, _this.birthTime) || other.birthTime == _this.birthTime)&&(identical(other.birthTimePeriod, _this.birthTimePeriod) || other.birthTimePeriod == _this.birthTimePeriod)&&(identical(other.skipBirthTimePicker, _this.skipBirthTimePicker) || other.skipBirthTimePicker == _this.skipBirthTimePicker)&&const DeepCollectionEquality().equals(other.interests, _this.interests)&&(identical(other.readingVoice, _this.readingVoice) || other.readingVoice == _this.readingVoice)&&(identical(other.readingLength, _this.readingLength) || other.readingLength == _this.readingLength)&&(identical(other.isPro, _this.isPro) || other.isPro == _this.isPro)&&(identical(other.consentAccepted, _this.consentAccepted) || other.consentAccepted == _this.consentAccepted)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.submittingCheckpoint, _this.submittingCheckpoint) || other.submittingCheckpoint == _this.submittingCheckpoint)&&(identical(other.submitResult, _this.submitResult) || other.submitResult == _this.submitResult)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as OnboardingState;
  return Object.hashAll([runtimeType,_this.currentPage,_this.currentUser,_this.name,_this.gender,_this.sexualOrientation,_this.birthDate,_this.birthPlace,_this.birthCity,_this.birthTimezone,_this.birthLatitude,_this.birthLongitude,_this.birthTimeKnowledge,_this.birthTime,_this.birthTimePeriod,_this.skipBirthTimePicker,const DeepCollectionEquality().hash(_this.interests),_this.readingVoice,_this.readingLength,_this.isPro,_this.consentAccepted,_this.status,_this.submittingCheckpoint,_this.submitResult,_this.error]);
}

@override
String toString() {
  final _this = this as OnboardingState;
  return 'OnboardingState(currentPage: ${_this.currentPage}, currentUser: ${_this.currentUser}, name: ${_this.name}, gender: ${_this.gender}, sexualOrientation: ${_this.sexualOrientation}, birthDate: ${_this.birthDate}, birthPlace: ${_this.birthPlace}, birthCity: ${_this.birthCity}, birthTimezone: ${_this.birthTimezone}, birthLatitude: ${_this.birthLatitude}, birthLongitude: ${_this.birthLongitude}, birthTimeKnowledge: ${_this.birthTimeKnowledge}, birthTime: ${_this.birthTime}, birthTimePeriod: ${_this.birthTimePeriod}, skipBirthTimePicker: ${_this.skipBirthTimePicker}, interests: ${_this.interests}, readingVoice: ${_this.readingVoice}, readingLength: ${_this.readingLength}, isPro: ${_this.isPro}, consentAccepted: ${_this.consentAccepted}, status: ${_this.status}, submittingCheckpoint: ${_this.submittingCheckpoint}, submitResult: ${_this.submitResult}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $OnboardingStateCopyWith<$Res>  {
  factory $OnboardingStateCopyWith(OnboardingState value, $Res Function(OnboardingState) _then) = _$OnboardingStateCopyWithImpl;
@useResult
$Res call({
 int currentPage, UserEntity? currentUser, String name, Gender? gender, SexualOrientation? sexualOrientation, DateTime? birthDate, BirthPlaceEntity? birthPlace, String? birthCity, String? birthTimezone, double? birthLatitude, double? birthLongitude, BirthTimeKnowledge birthTimeKnowledge, TimeOfDay? birthTime, AppTimePickerPeriod birthTimePeriod, bool skipBirthTimePicker, List<InterpretationDomain> interests, ReadingVoiceEnum readingVoice, ReadingDepthEnum readingLength, bool isPro, bool consentAccepted, AppBlocStatus status, OnboardingCheckpoint? submittingCheckpoint, OnboardingSubmitResult? submitResult, AppFailure? error
});


$UserEntityCopyWith<$Res>? get currentUser;$BirthPlaceEntityCopyWith<$Res>? get birthPlace;$OnboardingSubmitResultCopyWith<$Res>? get submitResult;

}
/// @nodoc
class _$OnboardingStateCopyWithImpl<$Res>
    implements $OnboardingStateCopyWith<$Res> {
  _$OnboardingStateCopyWithImpl(this._self, this._then);

  final OnboardingState _self;
  final $Res Function(OnboardingState) _then;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentPage = null,Object? currentUser = freezed,Object? name = null,Object? gender = freezed,Object? sexualOrientation = freezed,Object? birthDate = freezed,Object? birthPlace = freezed,Object? birthCity = freezed,Object? birthTimezone = freezed,Object? birthLatitude = freezed,Object? birthLongitude = freezed,Object? birthTimeKnowledge = null,Object? birthTime = freezed,Object? birthTimePeriod = null,Object? skipBirthTimePicker = null,Object? interests = null,Object? readingVoice = null,Object? readingLength = null,Object? isPro = null,Object? consentAccepted = null,Object? status = null,Object? submittingCheckpoint = freezed,Object? submitResult = freezed,Object? error = freezed,}) {
  return _then(OnboardingState(
currentPage: null == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int,currentUser: freezed == currentUser ? _self.currentUser : currentUser // ignore: cast_nullable_to_non_nullable
as UserEntity?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,sexualOrientation: freezed == sexualOrientation ? _self.sexualOrientation : sexualOrientation // ignore: cast_nullable_to_non_nullable
as SexualOrientation?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,birthPlace: freezed == birthPlace ? _self.birthPlace : birthPlace // ignore: cast_nullable_to_non_nullable
as BirthPlaceEntity?,birthCity: freezed == birthCity ? _self.birthCity : birthCity // ignore: cast_nullable_to_non_nullable
as String?,birthTimezone: freezed == birthTimezone ? _self.birthTimezone : birthTimezone // ignore: cast_nullable_to_non_nullable
as String?,birthLatitude: freezed == birthLatitude ? _self.birthLatitude : birthLatitude // ignore: cast_nullable_to_non_nullable
as double?,birthLongitude: freezed == birthLongitude ? _self.birthLongitude : birthLongitude // ignore: cast_nullable_to_non_nullable
as double?,birthTimeKnowledge: null == birthTimeKnowledge ? _self.birthTimeKnowledge : birthTimeKnowledge // ignore: cast_nullable_to_non_nullable
as BirthTimeKnowledge,birthTime: freezed == birthTime ? _self.birthTime : birthTime // ignore: cast_nullable_to_non_nullable
as TimeOfDay?,birthTimePeriod: null == birthTimePeriod ? _self.birthTimePeriod : birthTimePeriod // ignore: cast_nullable_to_non_nullable
as AppTimePickerPeriod,skipBirthTimePicker: null == skipBirthTimePicker ? _self.skipBirthTimePicker : skipBirthTimePicker // ignore: cast_nullable_to_non_nullable
as bool,interests: null == interests ? _self.interests : interests // ignore: cast_nullable_to_non_nullable
as List<InterpretationDomain>,readingVoice: null == readingVoice ? _self.readingVoice : readingVoice // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum,readingLength: null == readingLength ? _self.readingLength : readingLength // ignore: cast_nullable_to_non_nullable
as ReadingDepthEnum,isPro: null == isPro ? _self.isPro : isPro // ignore: cast_nullable_to_non_nullable
as bool,consentAccepted: null == consentAccepted ? _self.consentAccepted : consentAccepted // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,submittingCheckpoint: freezed == submittingCheckpoint ? _self.submittingCheckpoint : submittingCheckpoint // ignore: cast_nullable_to_non_nullable
as OnboardingCheckpoint?,submitResult: freezed == submitResult ? _self.submitResult : submitResult // ignore: cast_nullable_to_non_nullable
as OnboardingSubmitResult?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}
/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserEntityCopyWith<$Res>? get currentUser {
    if (_self.currentUser == null) {
    return null;
  }

  return $UserEntityCopyWith<$Res>(_self.currentUser!, (value) {
    return _then(_self.copyWith(currentUser: value));
  });
}/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BirthPlaceEntityCopyWith<$Res>? get birthPlace {
    if (_self.birthPlace == null) {
    return null;
  }

  return $BirthPlaceEntityCopyWith<$Res>(_self.birthPlace!, (value) {
    return _then(_self.copyWith(birthPlace: value));
  });
}/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OnboardingSubmitResultCopyWith<$Res>? get submitResult {
    if (_self.submitResult == null) {
    return null;
  }

  return $OnboardingSubmitResultCopyWith<$Res>(_self.submitResult!, (value) {
    return _then(_self.copyWith(submitResult: value));
  });
}
}


/// Adds pattern-matching-related methods to [OnboardingState].
extension OnboardingStatePatterns on OnboardingState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OnboardingState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OnboardingState value)  $default,){
final _that = this;
switch (_that) {
case _OnboardingState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OnboardingState value)?  $default,){
final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int currentPage,  UserEntity? currentUser,  String name,  Gender? gender,  SexualOrientation? sexualOrientation,  DateTime? birthDate,  BirthPlaceEntity? birthPlace,  String? birthCity,  String? birthTimezone,  double? birthLatitude,  double? birthLongitude,  BirthTimeKnowledge birthTimeKnowledge,  TimeOfDay? birthTime,  AppTimePickerPeriod birthTimePeriod,  bool skipBirthTimePicker,  List<InterpretationDomain> interests,  ReadingVoiceEnum readingVoice,  ReadingDepthEnum readingLength,  bool isPro,  bool consentAccepted,  AppBlocStatus status,  OnboardingCheckpoint? submittingCheckpoint,  OnboardingSubmitResult? submitResult,  AppFailure? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
return $default(_that.currentPage,_that.currentUser,_that.name,_that.gender,_that.sexualOrientation,_that.birthDate,_that.birthPlace,_that.birthCity,_that.birthTimezone,_that.birthLatitude,_that.birthLongitude,_that.birthTimeKnowledge,_that.birthTime,_that.birthTimePeriod,_that.skipBirthTimePicker,_that.interests,_that.readingVoice,_that.readingLength,_that.isPro,_that.consentAccepted,_that.status,_that.submittingCheckpoint,_that.submitResult,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int currentPage,  UserEntity? currentUser,  String name,  Gender? gender,  SexualOrientation? sexualOrientation,  DateTime? birthDate,  BirthPlaceEntity? birthPlace,  String? birthCity,  String? birthTimezone,  double? birthLatitude,  double? birthLongitude,  BirthTimeKnowledge birthTimeKnowledge,  TimeOfDay? birthTime,  AppTimePickerPeriod birthTimePeriod,  bool skipBirthTimePicker,  List<InterpretationDomain> interests,  ReadingVoiceEnum readingVoice,  ReadingDepthEnum readingLength,  bool isPro,  bool consentAccepted,  AppBlocStatus status,  OnboardingCheckpoint? submittingCheckpoint,  OnboardingSubmitResult? submitResult,  AppFailure? error)  $default,) {final _that = this;
switch (_that) {
case _OnboardingState():
return $default(_that.currentPage,_that.currentUser,_that.name,_that.gender,_that.sexualOrientation,_that.birthDate,_that.birthPlace,_that.birthCity,_that.birthTimezone,_that.birthLatitude,_that.birthLongitude,_that.birthTimeKnowledge,_that.birthTime,_that.birthTimePeriod,_that.skipBirthTimePicker,_that.interests,_that.readingVoice,_that.readingLength,_that.isPro,_that.consentAccepted,_that.status,_that.submittingCheckpoint,_that.submitResult,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int currentPage,  UserEntity? currentUser,  String name,  Gender? gender,  SexualOrientation? sexualOrientation,  DateTime? birthDate,  BirthPlaceEntity? birthPlace,  String? birthCity,  String? birthTimezone,  double? birthLatitude,  double? birthLongitude,  BirthTimeKnowledge birthTimeKnowledge,  TimeOfDay? birthTime,  AppTimePickerPeriod birthTimePeriod,  bool skipBirthTimePicker,  List<InterpretationDomain> interests,  ReadingVoiceEnum readingVoice,  ReadingDepthEnum readingLength,  bool isPro,  bool consentAccepted,  AppBlocStatus status,  OnboardingCheckpoint? submittingCheckpoint,  OnboardingSubmitResult? submitResult,  AppFailure? error)?  $default,) {final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
return $default(_that.currentPage,_that.currentUser,_that.name,_that.gender,_that.sexualOrientation,_that.birthDate,_that.birthPlace,_that.birthCity,_that.birthTimezone,_that.birthLatitude,_that.birthLongitude,_that.birthTimeKnowledge,_that.birthTime,_that.birthTimePeriod,_that.skipBirthTimePicker,_that.interests,_that.readingVoice,_that.readingLength,_that.isPro,_that.consentAccepted,_that.status,_that.submittingCheckpoint,_that.submitResult,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _OnboardingState implements OnboardingState {
  const _OnboardingState({this.currentPage = 0, this.currentUser, this.name = '', this.gender, this.sexualOrientation, this.birthDate, this.birthPlace, this.birthCity, this.birthTimezone, this.birthLatitude, this.birthLongitude, this.birthTimeKnowledge = BirthTimeKnowledge.known, this.birthTime, this.birthTimePeriod = AppTimePickerPeriod.am, this.skipBirthTimePicker = false,  List<InterpretationDomain> interests = const <InterpretationDomain>[InterpretationDomain.spiritual], this.readingVoice = ReadingVoiceEnum.digitalSoulmate, this.readingLength = ReadingDepthEnum.brief, this.isPro = false, this.consentAccepted = false, this.status = AppBlocStatus.initial, this.submittingCheckpoint, this.submitResult, this.error}): _interests = interests;
  

@override@JsonKey() final  int currentPage;
@override final  UserEntity? currentUser;
@override@JsonKey() final  String name;
@override final  Gender? gender;
@override final  SexualOrientation? sexualOrientation;
@override final  DateTime? birthDate;
@override final  BirthPlaceEntity? birthPlace;
@override final  String? birthCity;
@override final  String? birthTimezone;
@override final  double? birthLatitude;
@override final  double? birthLongitude;
@override@JsonKey() final  BirthTimeKnowledge birthTimeKnowledge;
@override final  TimeOfDay? birthTime;
@override@JsonKey() final  AppTimePickerPeriod birthTimePeriod;
@override@JsonKey() final  bool skipBirthTimePicker;
 final  List<InterpretationDomain> _interests;
@override@JsonKey() List<InterpretationDomain> get interests {
  if (_interests is EqualUnmodifiableListView) return _interests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_interests);
}

@override@JsonKey() final  ReadingVoiceEnum readingVoice;
@override@JsonKey() final  ReadingDepthEnum readingLength;
@override@JsonKey() final  bool isPro;
@override@JsonKey() final  bool consentAccepted;
@override@JsonKey() final  AppBlocStatus status;
@override final  OnboardingCheckpoint? submittingCheckpoint;
@override final  OnboardingSubmitResult? submitResult;
@override final  AppFailure? error;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OnboardingStateCopyWith<_OnboardingState> get copyWith => __$OnboardingStateCopyWithImpl<_OnboardingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingState&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&(identical(other.currentUser, currentUser) || other.currentUser == currentUser)&&(identical(other.name, name) || other.name == name)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.sexualOrientation, sexualOrientation) || other.sexualOrientation == sexualOrientation)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.birthPlace, birthPlace) || other.birthPlace == birthPlace)&&(identical(other.birthCity, birthCity) || other.birthCity == birthCity)&&(identical(other.birthTimezone, birthTimezone) || other.birthTimezone == birthTimezone)&&(identical(other.birthLatitude, birthLatitude) || other.birthLatitude == birthLatitude)&&(identical(other.birthLongitude, birthLongitude) || other.birthLongitude == birthLongitude)&&(identical(other.birthTimeKnowledge, birthTimeKnowledge) || other.birthTimeKnowledge == birthTimeKnowledge)&&(identical(other.birthTime, birthTime) || other.birthTime == birthTime)&&(identical(other.birthTimePeriod, birthTimePeriod) || other.birthTimePeriod == birthTimePeriod)&&(identical(other.skipBirthTimePicker, skipBirthTimePicker) || other.skipBirthTimePicker == skipBirthTimePicker)&&const DeepCollectionEquality().equals(other.interests, _interests)&&(identical(other.readingVoice, readingVoice) || other.readingVoice == readingVoice)&&(identical(other.readingLength, readingLength) || other.readingLength == readingLength)&&(identical(other.isPro, isPro) || other.isPro == isPro)&&(identical(other.consentAccepted, consentAccepted) || other.consentAccepted == consentAccepted)&&(identical(other.status, status) || other.status == status)&&(identical(other.submittingCheckpoint, submittingCheckpoint) || other.submittingCheckpoint == submittingCheckpoint)&&(identical(other.submitResult, submitResult) || other.submitResult == submitResult)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,currentPage,currentUser,name,gender,sexualOrientation,birthDate,birthPlace,birthCity,birthTimezone,birthLatitude,birthLongitude,birthTimeKnowledge,birthTime,birthTimePeriod,skipBirthTimePicker,const DeepCollectionEquality().hash(_interests),readingVoice,readingLength,isPro,consentAccepted,status,submittingCheckpoint,submitResult,error]);
}

@override
String toString() {
    return 'OnboardingState(currentPage: $currentPage, currentUser: $currentUser, name: $name, gender: $gender, sexualOrientation: $sexualOrientation, birthDate: $birthDate, birthPlace: $birthPlace, birthCity: $birthCity, birthTimezone: $birthTimezone, birthLatitude: $birthLatitude, birthLongitude: $birthLongitude, birthTimeKnowledge: $birthTimeKnowledge, birthTime: $birthTime, birthTimePeriod: $birthTimePeriod, skipBirthTimePicker: $skipBirthTimePicker, interests: $interests, readingVoice: $readingVoice, readingLength: $readingLength, isPro: $isPro, consentAccepted: $consentAccepted, status: $status, submittingCheckpoint: $submittingCheckpoint, submitResult: $submitResult, error: $error)';
}


}

/// @nodoc
abstract mixin class _$OnboardingStateCopyWith<$Res> implements $OnboardingStateCopyWith<$Res> {
  factory _$OnboardingStateCopyWith(_OnboardingState value, $Res Function(_OnboardingState) _then) = __$OnboardingStateCopyWithImpl;
@override @useResult
$Res call({
 int currentPage, UserEntity? currentUser, String name, Gender? gender, SexualOrientation? sexualOrientation, DateTime? birthDate, BirthPlaceEntity? birthPlace, String? birthCity, String? birthTimezone, double? birthLatitude, double? birthLongitude, BirthTimeKnowledge birthTimeKnowledge, TimeOfDay? birthTime, AppTimePickerPeriod birthTimePeriod, bool skipBirthTimePicker, List<InterpretationDomain> interests, ReadingVoiceEnum readingVoice, ReadingDepthEnum readingLength, bool isPro, bool consentAccepted, AppBlocStatus status, OnboardingCheckpoint? submittingCheckpoint, OnboardingSubmitResult? submitResult, AppFailure? error
});


@override $UserEntityCopyWith<$Res>? get currentUser;@override $BirthPlaceEntityCopyWith<$Res>? get birthPlace;@override $OnboardingSubmitResultCopyWith<$Res>? get submitResult;

}
/// @nodoc
class __$OnboardingStateCopyWithImpl<$Res>
    implements _$OnboardingStateCopyWith<$Res> {
  __$OnboardingStateCopyWithImpl(this._self, this._then);

  final _OnboardingState _self;
  final $Res Function(_OnboardingState) _then;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentPage = null,Object? currentUser = freezed,Object? name = null,Object? gender = freezed,Object? sexualOrientation = freezed,Object? birthDate = freezed,Object? birthPlace = freezed,Object? birthCity = freezed,Object? birthTimezone = freezed,Object? birthLatitude = freezed,Object? birthLongitude = freezed,Object? birthTimeKnowledge = null,Object? birthTime = freezed,Object? birthTimePeriod = null,Object? skipBirthTimePicker = null,Object? interests = null,Object? readingVoice = null,Object? readingLength = null,Object? isPro = null,Object? consentAccepted = null,Object? status = null,Object? submittingCheckpoint = freezed,Object? submitResult = freezed,Object? error = freezed,}) {
  return _then(_OnboardingState(
currentPage: null == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int,currentUser: freezed == currentUser ? _self.currentUser : currentUser // ignore: cast_nullable_to_non_nullable
as UserEntity?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,sexualOrientation: freezed == sexualOrientation ? _self.sexualOrientation : sexualOrientation // ignore: cast_nullable_to_non_nullable
as SexualOrientation?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,birthPlace: freezed == birthPlace ? _self.birthPlace : birthPlace // ignore: cast_nullable_to_non_nullable
as BirthPlaceEntity?,birthCity: freezed == birthCity ? _self.birthCity : birthCity // ignore: cast_nullable_to_non_nullable
as String?,birthTimezone: freezed == birthTimezone ? _self.birthTimezone : birthTimezone // ignore: cast_nullable_to_non_nullable
as String?,birthLatitude: freezed == birthLatitude ? _self.birthLatitude : birthLatitude // ignore: cast_nullable_to_non_nullable
as double?,birthLongitude: freezed == birthLongitude ? _self.birthLongitude : birthLongitude // ignore: cast_nullable_to_non_nullable
as double?,birthTimeKnowledge: null == birthTimeKnowledge ? _self.birthTimeKnowledge : birthTimeKnowledge // ignore: cast_nullable_to_non_nullable
as BirthTimeKnowledge,birthTime: freezed == birthTime ? _self.birthTime : birthTime // ignore: cast_nullable_to_non_nullable
as TimeOfDay?,birthTimePeriod: null == birthTimePeriod ? _self.birthTimePeriod : birthTimePeriod // ignore: cast_nullable_to_non_nullable
as AppTimePickerPeriod,skipBirthTimePicker: null == skipBirthTimePicker ? _self.skipBirthTimePicker : skipBirthTimePicker // ignore: cast_nullable_to_non_nullable
as bool,interests: null == interests ? _self._interests : interests // ignore: cast_nullable_to_non_nullable
as List<InterpretationDomain>,readingVoice: null == readingVoice ? _self.readingVoice : readingVoice // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum,readingLength: null == readingLength ? _self.readingLength : readingLength // ignore: cast_nullable_to_non_nullable
as ReadingDepthEnum,isPro: null == isPro ? _self.isPro : isPro // ignore: cast_nullable_to_non_nullable
as bool,consentAccepted: null == consentAccepted ? _self.consentAccepted : consentAccepted // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,submittingCheckpoint: freezed == submittingCheckpoint ? _self.submittingCheckpoint : submittingCheckpoint // ignore: cast_nullable_to_non_nullable
as OnboardingCheckpoint?,submitResult: freezed == submitResult ? _self.submitResult : submitResult // ignore: cast_nullable_to_non_nullable
as OnboardingSubmitResult?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserEntityCopyWith<$Res>? get currentUser {
    if (_self.currentUser == null) {
    return null;
  }

  return $UserEntityCopyWith<$Res>(_self.currentUser!, (value) {
    return _then(_self.copyWith(currentUser: value));
  });
}/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BirthPlaceEntityCopyWith<$Res>? get birthPlace {
    if (_self.birthPlace == null) {
    return null;
  }

  return $BirthPlaceEntityCopyWith<$Res>(_self.birthPlace!, (value) {
    return _then(_self.copyWith(birthPlace: value));
  });
}/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OnboardingSubmitResultCopyWith<$Res>? get submitResult {
    if (_self.submitResult == null) {
    return null;
  }

  return $OnboardingSubmitResultCopyWith<$Res>(_self.submitResult!, (value) {
    return _then(_self.copyWith(submitResult: value));
  });
}
}

// dart format on
