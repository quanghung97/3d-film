// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'onboarding_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( OnboardingPageChanged value)?  pageChanged,TResult Function( OnboardingNameChanged value)?  nameChanged,TResult Function( OnboardingGenderChanged value)?  genderChanged,TResult Function( OnboardingOrientationChanged value)?  orientationChanged,required TResult orElse(),}){
final _that = this;
switch (_that) {
case OnboardingPageChanged() when pageChanged != null:
return pageChanged(_that);case OnboardingNameChanged() when nameChanged != null:
return nameChanged(_that);case OnboardingGenderChanged() when genderChanged != null:
return genderChanged(_that);case OnboardingOrientationChanged() when orientationChanged != null:
return orientationChanged(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( OnboardingPageChanged value)  pageChanged,required TResult Function( OnboardingNameChanged value)  nameChanged,required TResult Function( OnboardingGenderChanged value)  genderChanged,required TResult Function( OnboardingOrientationChanged value)  orientationChanged,}){
final _that = this;
switch (_that) {
case OnboardingPageChanged():
return pageChanged(_that);case OnboardingNameChanged():
return nameChanged(_that);case OnboardingGenderChanged():
return genderChanged(_that);case OnboardingOrientationChanged():
return orientationChanged(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( OnboardingPageChanged value)?  pageChanged,TResult? Function( OnboardingNameChanged value)?  nameChanged,TResult? Function( OnboardingGenderChanged value)?  genderChanged,TResult? Function( OnboardingOrientationChanged value)?  orientationChanged,}){
final _that = this;
switch (_that) {
case OnboardingPageChanged() when pageChanged != null:
return pageChanged(_that);case OnboardingNameChanged() when nameChanged != null:
return nameChanged(_that);case OnboardingGenderChanged() when genderChanged != null:
return genderChanged(_that);case OnboardingOrientationChanged() when orientationChanged != null:
return orientationChanged(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int index)?  pageChanged,TResult Function( String name)?  nameChanged,TResult Function( Gender gender)?  genderChanged,TResult Function( SexualOrientation orientation)?  orientationChanged,required TResult orElse(),}) {final _that = this;
switch (_that) {
case OnboardingPageChanged() when pageChanged != null:
return pageChanged(_that.index);case OnboardingNameChanged() when nameChanged != null:
return nameChanged(_that.name);case OnboardingGenderChanged() when genderChanged != null:
return genderChanged(_that.gender);case OnboardingOrientationChanged() when orientationChanged != null:
return orientationChanged(_that.orientation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int index)  pageChanged,required TResult Function( String name)  nameChanged,required TResult Function( Gender gender)  genderChanged,required TResult Function( SexualOrientation orientation)  orientationChanged,}) {final _that = this;
switch (_that) {
case OnboardingPageChanged():
return pageChanged(_that.index);case OnboardingNameChanged():
return nameChanged(_that.name);case OnboardingGenderChanged():
return genderChanged(_that.gender);case OnboardingOrientationChanged():
return orientationChanged(_that.orientation);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int index)?  pageChanged,TResult? Function( String name)?  nameChanged,TResult? Function( Gender gender)?  genderChanged,TResult? Function( SexualOrientation orientation)?  orientationChanged,}) {final _that = this;
switch (_that) {
case OnboardingPageChanged() when pageChanged != null:
return pageChanged(_that.index);case OnboardingNameChanged() when nameChanged != null:
return nameChanged(_that.name);case OnboardingGenderChanged() when genderChanged != null:
return genderChanged(_that.gender);case OnboardingOrientationChanged() when orientationChanged != null:
return orientationChanged(_that.orientation);case _:
  return null;

}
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
int get hashCode => Object.hash(runtimeType,index);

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
int get hashCode => Object.hash(runtimeType,name);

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


 final  Gender gender;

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
int get hashCode => Object.hash(runtimeType,gender);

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
 Gender gender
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
@pragma('vm:prefer-inline') $Res call({Object? gender = null,}) {
  return _then(OnboardingGenderChanged(
null == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender,
  ));
}


}

/// @nodoc


class OnboardingOrientationChanged implements OnboardingEvent {
  const OnboardingOrientationChanged(this.orientation);


 final  SexualOrientation orientation;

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
int get hashCode => Object.hash(runtimeType,orientation);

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
 SexualOrientation orientation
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
@pragma('vm:prefer-inline') $Res call({Object? orientation = null,}) {
  return _then(OnboardingOrientationChanged(
null == orientation ? _self.orientation : orientation // ignore: cast_nullable_to_non_nullable
as SexualOrientation,
  ));
}


}

/// @nodoc
mixin _$OnboardingState {

 int get currentPage; String get name; Gender get gender; SexualOrientation get sexualOrientation;
/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingStateCopyWith<OnboardingState> get copyWith => _$OnboardingStateCopyWithImpl<OnboardingState>(this as OnboardingState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingState&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&(identical(other.name, name) || other.name == name)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.sexualOrientation, sexualOrientation) || other.sexualOrientation == sexualOrientation));
}


@override
int get hashCode => Object.hash(runtimeType,currentPage,name,gender,sexualOrientation);

@override
String toString() {
  return 'OnboardingState(currentPage: $currentPage, name: $name, gender: $gender, sexualOrientation: $sexualOrientation)';
}


}

/// @nodoc
abstract mixin class $OnboardingStateCopyWith<$Res>  {
  factory $OnboardingStateCopyWith(OnboardingState value, $Res Function(OnboardingState) _then) = _$OnboardingStateCopyWithImpl;
@useResult
$Res call({
 int currentPage, String name, Gender gender, SexualOrientation sexualOrientation
});




}
/// @nodoc
class _$OnboardingStateCopyWithImpl<$Res>
    implements $OnboardingStateCopyWith<$Res> {
  _$OnboardingStateCopyWithImpl(this._self, this._then);

  final OnboardingState _self;
  final $Res Function(OnboardingState) _then;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentPage = null,Object? name = null,Object? gender = null,Object? sexualOrientation = null,}) {
  return _then(_self.copyWith(
currentPage: null == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,gender: null == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender,sexualOrientation: null == sexualOrientation ? _self.sexualOrientation : sexualOrientation // ignore: cast_nullable_to_non_nullable
as SexualOrientation,
  ));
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int currentPage,  String name,  Gender gender,  SexualOrientation sexualOrientation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
return $default(_that.currentPage,_that.name,_that.gender,_that.sexualOrientation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int currentPage,  String name,  Gender gender,  SexualOrientation sexualOrientation)  $default,) {final _that = this;
switch (_that) {
case _OnboardingState():
return $default(_that.currentPage,_that.name,_that.gender,_that.sexualOrientation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int currentPage,  String name,  Gender gender,  SexualOrientation sexualOrientation)?  $default,) {final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
return $default(_that.currentPage,_that.name,_that.gender,_that.sexualOrientation);case _:
  return null;

}
}

}

/// @nodoc


class _OnboardingState implements OnboardingState {
  const _OnboardingState({this.currentPage = 0, this.name = '', this.gender = Gender.male, this.sexualOrientation = SexualOrientation.bisexual});


@override@JsonKey() final  int currentPage;
@override@JsonKey() final  String name;
@override@JsonKey() final  Gender gender;
@override@JsonKey() final  SexualOrientation sexualOrientation;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OnboardingStateCopyWith<_OnboardingState> get copyWith => __$OnboardingStateCopyWithImpl<_OnboardingState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingState&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&(identical(other.name, name) || other.name == name)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.sexualOrientation, sexualOrientation) || other.sexualOrientation == sexualOrientation));
}


@override
int get hashCode => Object.hash(runtimeType,currentPage,name,gender,sexualOrientation);

@override
String toString() {
  return 'OnboardingState(currentPage: $currentPage, name: $name, gender: $gender, sexualOrientation: $sexualOrientation)';
}


}

/// @nodoc
abstract mixin class _$OnboardingStateCopyWith<$Res> implements $OnboardingStateCopyWith<$Res> {
  factory _$OnboardingStateCopyWith(_OnboardingState value, $Res Function(_OnboardingState) _then) = __$OnboardingStateCopyWithImpl;
@override @useResult
$Res call({
 int currentPage, String name, Gender gender, SexualOrientation sexualOrientation
});




}
/// @nodoc
class __$OnboardingStateCopyWithImpl<$Res>
    implements _$OnboardingStateCopyWith<$Res> {
  __$OnboardingStateCopyWithImpl(this._self, this._then);

  final _OnboardingState _self;
  final $Res Function(_OnboardingState) _then;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentPage = null,Object? name = null,Object? gender = null,Object? sexualOrientation = null,}) {
  return _then(_OnboardingState(
currentPage: null == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,gender: null == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender,sexualOrientation: null == sexualOrientation ? _self.sexualOrientation : sexualOrientation // ignore: cast_nullable_to_non_nullable
as SexualOrientation,
  ));
}


}

// dart format on
