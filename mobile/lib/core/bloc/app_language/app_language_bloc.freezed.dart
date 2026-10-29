// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_language_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppLanguageEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppLanguageEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppLanguageEvent()';
}


}

/// @nodoc
class $AppLanguageEventCopyWith<$Res>  {
$AppLanguageEventCopyWith(AppLanguageEvent _, $Res Function(AppLanguageEvent) __);
}


/// Adds pattern-matching-related methods to [AppLanguageEvent].
extension AppLanguageEventPatterns on AppLanguageEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AppLanguageInitialRequested value)?  initialRequested,TResult Function( AppLanguageChanged value)?  languageChanged,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AppLanguageInitialRequested() when initialRequested != null:
return initialRequested(_that);case AppLanguageChanged() when languageChanged != null:
return languageChanged(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AppLanguageInitialRequested value)  initialRequested,required TResult Function( AppLanguageChanged value)  languageChanged,}){
final _that = this;
switch (_that) {
case AppLanguageInitialRequested():
return initialRequested(_that);case AppLanguageChanged():
return languageChanged(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AppLanguageInitialRequested value)?  initialRequested,TResult? Function( AppLanguageChanged value)?  languageChanged,}){
final _that = this;
switch (_that) {
case AppLanguageInitialRequested() when initialRequested != null:
return initialRequested(_that);case AppLanguageChanged() when languageChanged != null:
return languageChanged(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initialRequested,TResult Function( String languageCode)?  languageChanged,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AppLanguageInitialRequested() when initialRequested != null:
return initialRequested();case AppLanguageChanged() when languageChanged != null:
return languageChanged(_that.languageCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initialRequested,required TResult Function( String languageCode)  languageChanged,}) {final _that = this;
switch (_that) {
case AppLanguageInitialRequested():
return initialRequested();case AppLanguageChanged():
return languageChanged(_that.languageCode);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initialRequested,TResult? Function( String languageCode)?  languageChanged,}) {final _that = this;
switch (_that) {
case AppLanguageInitialRequested() when initialRequested != null:
return initialRequested();case AppLanguageChanged() when languageChanged != null:
return languageChanged(_that.languageCode);case _:
  return null;

}
}

}

/// @nodoc


class AppLanguageInitialRequested implements AppLanguageEvent {
  const AppLanguageInitialRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppLanguageInitialRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppLanguageEvent.initialRequested()';
}


}




/// @nodoc


class AppLanguageChanged implements AppLanguageEvent {
  const AppLanguageChanged(this.languageCode);
  

 final  String languageCode;

/// Create a copy of AppLanguageEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppLanguageChangedCopyWith<AppLanguageChanged> get copyWith => _$AppLanguageChangedCopyWithImpl<AppLanguageChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppLanguageChanged&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,languageCode);
}

@override
String toString() {
    return 'AppLanguageEvent.languageChanged(languageCode: $languageCode)';
}


}

/// @nodoc
abstract mixin class $AppLanguageChangedCopyWith<$Res> implements $AppLanguageEventCopyWith<$Res> {
  factory $AppLanguageChangedCopyWith(AppLanguageChanged value, $Res Function(AppLanguageChanged) _then) = _$AppLanguageChangedCopyWithImpl;
@useResult
$Res call({
 String languageCode
});




}
/// @nodoc
class _$AppLanguageChangedCopyWithImpl<$Res>
    implements $AppLanguageChangedCopyWith<$Res> {
  _$AppLanguageChangedCopyWithImpl(this._self, this._then);

  final AppLanguageChanged _self;
  final $Res Function(AppLanguageChanged) _then;

/// Create a copy of AppLanguageEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? languageCode = null,}) {
  return _then(AppLanguageChanged(
null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$AppLanguageState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppLanguageState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppLanguageState()';
}


}

/// @nodoc
class $AppLanguageStateCopyWith<$Res>  {
$AppLanguageStateCopyWith(AppLanguageState _, $Res Function(AppLanguageState) __);
}


/// Adds pattern-matching-related methods to [AppLanguageState].
extension AppLanguageStatePatterns on AppLanguageState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AppLanguageInitial value)?  initial,TResult Function( AppLanguageReady value)?  ready,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AppLanguageInitial() when initial != null:
return initial(_that);case AppLanguageReady() when ready != null:
return ready(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AppLanguageInitial value)  initial,required TResult Function( AppLanguageReady value)  ready,}){
final _that = this;
switch (_that) {
case AppLanguageInitial():
return initial(_that);case AppLanguageReady():
return ready(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AppLanguageInitial value)?  initial,TResult? Function( AppLanguageReady value)?  ready,}){
final _that = this;
switch (_that) {
case AppLanguageInitial() when initial != null:
return initial(_that);case AppLanguageReady() when ready != null:
return ready(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function( String languageCode,  int selectionRevision)?  ready,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AppLanguageInitial() when initial != null:
return initial();case AppLanguageReady() when ready != null:
return ready(_that.languageCode,_that.selectionRevision);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function( String languageCode,  int selectionRevision)  ready,}) {final _that = this;
switch (_that) {
case AppLanguageInitial():
return initial();case AppLanguageReady():
return ready(_that.languageCode,_that.selectionRevision);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function( String languageCode,  int selectionRevision)?  ready,}) {final _that = this;
switch (_that) {
case AppLanguageInitial() when initial != null:
return initial();case AppLanguageReady() when ready != null:
return ready(_that.languageCode,_that.selectionRevision);case _:
  return null;

}
}

}

/// @nodoc


class AppLanguageInitial implements AppLanguageState {
  const AppLanguageInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppLanguageInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AppLanguageState.initial()';
}


}




/// @nodoc


class AppLanguageReady implements AppLanguageState {
  const AppLanguageReady(this.languageCode, {this.selectionRevision = 0});
  

 final  String languageCode;
@JsonKey() final  int selectionRevision;

/// Create a copy of AppLanguageState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppLanguageReadyCopyWith<AppLanguageReady> get copyWith => _$AppLanguageReadyCopyWithImpl<AppLanguageReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppLanguageReady&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode)&&(identical(other.selectionRevision, selectionRevision) || other.selectionRevision == selectionRevision));
}


@override
int get hashCode {
    return Object.hash(runtimeType,languageCode,selectionRevision);
}

@override
String toString() {
    return 'AppLanguageState.ready(languageCode: $languageCode, selectionRevision: $selectionRevision)';
}


}

/// @nodoc
abstract mixin class $AppLanguageReadyCopyWith<$Res> implements $AppLanguageStateCopyWith<$Res> {
  factory $AppLanguageReadyCopyWith(AppLanguageReady value, $Res Function(AppLanguageReady) _then) = _$AppLanguageReadyCopyWithImpl;
@useResult
$Res call({
 String languageCode, int selectionRevision
});




}
/// @nodoc
class _$AppLanguageReadyCopyWithImpl<$Res>
    implements $AppLanguageReadyCopyWith<$Res> {
  _$AppLanguageReadyCopyWithImpl(this._self, this._then);

  final AppLanguageReady _self;
  final $Res Function(AppLanguageReady) _then;

/// Create a copy of AppLanguageState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? languageCode = null,Object? selectionRevision = null,}) {
  return _then(AppLanguageReady(
null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,selectionRevision: null == selectionRevision ? _self.selectionRevision : selectionRevision // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
