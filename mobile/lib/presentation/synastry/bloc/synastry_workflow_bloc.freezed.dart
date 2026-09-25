// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'synastry_workflow_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SynastryWorkflowEvent implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'SynastryWorkflowEvent'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryWorkflowEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'SynastryWorkflowEvent()';
}


}

/// @nodoc
class $SynastryWorkflowEventCopyWith<$Res>  {
$SynastryWorkflowEventCopyWith(SynastryWorkflowEvent _, $Res Function(SynastryWorkflowEvent) __);
}


/// Adds pattern-matching-related methods to [SynastryWorkflowEvent].
extension SynastryWorkflowEventPatterns on SynastryWorkflowEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SynastryWorkflowStarted value)?  started,TResult Function( SynastryWorkflowRefreshed value)?  refreshed,TResult Function( SynastryWorkflowProfileSelected value)?  profileSelected,TResult Function( SynastryWorkflowProfileOpened value)?  profileOpened,TResult Function( SynastryWorkflowIntentSelected value)?  intentSelected,TResult Function( SynastryWorkflowWindowSelected value)?  windowSelected,TResult Function( SynastryWorkflowPartnerSaved value)?  partnerSaved,TResult Function( SynastryWorkflowModeSelected value)?  modeSelected,TResult Function( SynastryWorkflowSubmissionRequested value)?  submissionRequested,TResult Function( SynastryWorkflowProfileCreated value)?  profileCreated,TResult Function( SynastryWorkflowSubmissionHandled value)?  submissionHandled,TResult Function( SynastryWorkflowPendingTurnPolled value)?  pendingTurnPolled,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SynastryWorkflowStarted() when started != null:
return started(_that);case SynastryWorkflowRefreshed() when refreshed != null:
return refreshed(_that);case SynastryWorkflowProfileSelected() when profileSelected != null:
return profileSelected(_that);case SynastryWorkflowProfileOpened() when profileOpened != null:
return profileOpened(_that);case SynastryWorkflowIntentSelected() when intentSelected != null:
return intentSelected(_that);case SynastryWorkflowWindowSelected() when windowSelected != null:
return windowSelected(_that);case SynastryWorkflowPartnerSaved() when partnerSaved != null:
return partnerSaved(_that);case SynastryWorkflowModeSelected() when modeSelected != null:
return modeSelected(_that);case SynastryWorkflowSubmissionRequested() when submissionRequested != null:
return submissionRequested(_that);case SynastryWorkflowProfileCreated() when profileCreated != null:
return profileCreated(_that);case SynastryWorkflowSubmissionHandled() when submissionHandled != null:
return submissionHandled(_that);case SynastryWorkflowPendingTurnPolled() when pendingTurnPolled != null:
return pendingTurnPolled(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SynastryWorkflowStarted value)  started,required TResult Function( SynastryWorkflowRefreshed value)  refreshed,required TResult Function( SynastryWorkflowProfileSelected value)  profileSelected,required TResult Function( SynastryWorkflowProfileOpened value)  profileOpened,required TResult Function( SynastryWorkflowIntentSelected value)  intentSelected,required TResult Function( SynastryWorkflowWindowSelected value)  windowSelected,required TResult Function( SynastryWorkflowPartnerSaved value)  partnerSaved,required TResult Function( SynastryWorkflowModeSelected value)  modeSelected,required TResult Function( SynastryWorkflowSubmissionRequested value)  submissionRequested,required TResult Function( SynastryWorkflowProfileCreated value)  profileCreated,required TResult Function( SynastryWorkflowSubmissionHandled value)  submissionHandled,required TResult Function( SynastryWorkflowPendingTurnPolled value)  pendingTurnPolled,}){
final _that = this;
switch (_that) {
case SynastryWorkflowStarted():
return started(_that);case SynastryWorkflowRefreshed():
return refreshed(_that);case SynastryWorkflowProfileSelected():
return profileSelected(_that);case SynastryWorkflowProfileOpened():
return profileOpened(_that);case SynastryWorkflowIntentSelected():
return intentSelected(_that);case SynastryWorkflowWindowSelected():
return windowSelected(_that);case SynastryWorkflowPartnerSaved():
return partnerSaved(_that);case SynastryWorkflowModeSelected():
return modeSelected(_that);case SynastryWorkflowSubmissionRequested():
return submissionRequested(_that);case SynastryWorkflowProfileCreated():
return profileCreated(_that);case SynastryWorkflowSubmissionHandled():
return submissionHandled(_that);case SynastryWorkflowPendingTurnPolled():
return pendingTurnPolled(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SynastryWorkflowStarted value)?  started,TResult? Function( SynastryWorkflowRefreshed value)?  refreshed,TResult? Function( SynastryWorkflowProfileSelected value)?  profileSelected,TResult? Function( SynastryWorkflowProfileOpened value)?  profileOpened,TResult? Function( SynastryWorkflowIntentSelected value)?  intentSelected,TResult? Function( SynastryWorkflowWindowSelected value)?  windowSelected,TResult? Function( SynastryWorkflowPartnerSaved value)?  partnerSaved,TResult? Function( SynastryWorkflowModeSelected value)?  modeSelected,TResult? Function( SynastryWorkflowSubmissionRequested value)?  submissionRequested,TResult? Function( SynastryWorkflowProfileCreated value)?  profileCreated,TResult? Function( SynastryWorkflowSubmissionHandled value)?  submissionHandled,TResult? Function( SynastryWorkflowPendingTurnPolled value)?  pendingTurnPolled,}){
final _that = this;
switch (_that) {
case SynastryWorkflowStarted() when started != null:
return started(_that);case SynastryWorkflowRefreshed() when refreshed != null:
return refreshed(_that);case SynastryWorkflowProfileSelected() when profileSelected != null:
return profileSelected(_that);case SynastryWorkflowProfileOpened() when profileOpened != null:
return profileOpened(_that);case SynastryWorkflowIntentSelected() when intentSelected != null:
return intentSelected(_that);case SynastryWorkflowWindowSelected() when windowSelected != null:
return windowSelected(_that);case SynastryWorkflowPartnerSaved() when partnerSaved != null:
return partnerSaved(_that);case SynastryWorkflowModeSelected() when modeSelected != null:
return modeSelected(_that);case SynastryWorkflowSubmissionRequested() when submissionRequested != null:
return submissionRequested(_that);case SynastryWorkflowProfileCreated() when profileCreated != null:
return profileCreated(_that);case SynastryWorkflowSubmissionHandled() when submissionHandled != null:
return submissionHandled(_that);case SynastryWorkflowPendingTurnPolled() when pendingTurnPolled != null:
return pendingTurnPolled(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  refreshed,TResult Function( String profileId)?  profileSelected,TResult Function( String profileId)?  profileOpened,TResult Function( SynastryRelationshipIntent intent)?  intentSelected,TResult Function( SynastryWindowPreset windowPreset)?  windowSelected,TResult Function( CreateSynastryProfile input,  SynastryRelationshipIntent intent,  SynastryWindowPreset windowPreset)?  partnerSaved,TResult Function( AstrologyMode astrologyMode)?  modeSelected,TResult Function()?  submissionRequested,TResult Function( CreateSynastryProfile input)?  profileCreated,TResult Function()?  submissionHandled,TResult Function()?  pendingTurnPolled,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SynastryWorkflowStarted() when started != null:
return started();case SynastryWorkflowRefreshed() when refreshed != null:
return refreshed();case SynastryWorkflowProfileSelected() when profileSelected != null:
return profileSelected(_that.profileId);case SynastryWorkflowProfileOpened() when profileOpened != null:
return profileOpened(_that.profileId);case SynastryWorkflowIntentSelected() when intentSelected != null:
return intentSelected(_that.intent);case SynastryWorkflowWindowSelected() when windowSelected != null:
return windowSelected(_that.windowPreset);case SynastryWorkflowPartnerSaved() when partnerSaved != null:
return partnerSaved(_that.input,_that.intent,_that.windowPreset);case SynastryWorkflowModeSelected() when modeSelected != null:
return modeSelected(_that.astrologyMode);case SynastryWorkflowSubmissionRequested() when submissionRequested != null:
return submissionRequested();case SynastryWorkflowProfileCreated() when profileCreated != null:
return profileCreated(_that.input);case SynastryWorkflowSubmissionHandled() when submissionHandled != null:
return submissionHandled();case SynastryWorkflowPendingTurnPolled() when pendingTurnPolled != null:
return pendingTurnPolled();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  refreshed,required TResult Function( String profileId)  profileSelected,required TResult Function( String profileId)  profileOpened,required TResult Function( SynastryRelationshipIntent intent)  intentSelected,required TResult Function( SynastryWindowPreset windowPreset)  windowSelected,required TResult Function( CreateSynastryProfile input,  SynastryRelationshipIntent intent,  SynastryWindowPreset windowPreset)  partnerSaved,required TResult Function( AstrologyMode astrologyMode)  modeSelected,required TResult Function()  submissionRequested,required TResult Function( CreateSynastryProfile input)  profileCreated,required TResult Function()  submissionHandled,required TResult Function()  pendingTurnPolled,}) {final _that = this;
switch (_that) {
case SynastryWorkflowStarted():
return started();case SynastryWorkflowRefreshed():
return refreshed();case SynastryWorkflowProfileSelected():
return profileSelected(_that.profileId);case SynastryWorkflowProfileOpened():
return profileOpened(_that.profileId);case SynastryWorkflowIntentSelected():
return intentSelected(_that.intent);case SynastryWorkflowWindowSelected():
return windowSelected(_that.windowPreset);case SynastryWorkflowPartnerSaved():
return partnerSaved(_that.input,_that.intent,_that.windowPreset);case SynastryWorkflowModeSelected():
return modeSelected(_that.astrologyMode);case SynastryWorkflowSubmissionRequested():
return submissionRequested();case SynastryWorkflowProfileCreated():
return profileCreated(_that.input);case SynastryWorkflowSubmissionHandled():
return submissionHandled();case SynastryWorkflowPendingTurnPolled():
return pendingTurnPolled();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  refreshed,TResult? Function( String profileId)?  profileSelected,TResult? Function( String profileId)?  profileOpened,TResult? Function( SynastryRelationshipIntent intent)?  intentSelected,TResult? Function( SynastryWindowPreset windowPreset)?  windowSelected,TResult? Function( CreateSynastryProfile input,  SynastryRelationshipIntent intent,  SynastryWindowPreset windowPreset)?  partnerSaved,TResult? Function( AstrologyMode astrologyMode)?  modeSelected,TResult? Function()?  submissionRequested,TResult? Function( CreateSynastryProfile input)?  profileCreated,TResult? Function()?  submissionHandled,TResult? Function()?  pendingTurnPolled,}) {final _that = this;
switch (_that) {
case SynastryWorkflowStarted() when started != null:
return started();case SynastryWorkflowRefreshed() when refreshed != null:
return refreshed();case SynastryWorkflowProfileSelected() when profileSelected != null:
return profileSelected(_that.profileId);case SynastryWorkflowProfileOpened() when profileOpened != null:
return profileOpened(_that.profileId);case SynastryWorkflowIntentSelected() when intentSelected != null:
return intentSelected(_that.intent);case SynastryWorkflowWindowSelected() when windowSelected != null:
return windowSelected(_that.windowPreset);case SynastryWorkflowPartnerSaved() when partnerSaved != null:
return partnerSaved(_that.input,_that.intent,_that.windowPreset);case SynastryWorkflowModeSelected() when modeSelected != null:
return modeSelected(_that.astrologyMode);case SynastryWorkflowSubmissionRequested() when submissionRequested != null:
return submissionRequested();case SynastryWorkflowProfileCreated() when profileCreated != null:
return profileCreated(_that.input);case SynastryWorkflowSubmissionHandled() when submissionHandled != null:
return submissionHandled();case SynastryWorkflowPendingTurnPolled() when pendingTurnPolled != null:
return pendingTurnPolled();case _:
  return null;

}
}

}

/// @nodoc


class SynastryWorkflowStarted with DiagnosticableTreeMixin implements SynastryWorkflowEvent {
  const SynastryWorkflowStarted();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'SynastryWorkflowEvent.started'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryWorkflowStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'SynastryWorkflowEvent.started()';
}


}




/// @nodoc


class SynastryWorkflowRefreshed with DiagnosticableTreeMixin implements SynastryWorkflowEvent {
  const SynastryWorkflowRefreshed();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'SynastryWorkflowEvent.refreshed'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryWorkflowRefreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'SynastryWorkflowEvent.refreshed()';
}


}




/// @nodoc


class SynastryWorkflowProfileSelected with DiagnosticableTreeMixin implements SynastryWorkflowEvent {
  const SynastryWorkflowProfileSelected(this.profileId);
  

 final  String profileId;

/// Create a copy of SynastryWorkflowEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryWorkflowProfileSelectedCopyWith<SynastryWorkflowProfileSelected> get copyWith => _$SynastryWorkflowProfileSelectedCopyWithImpl<SynastryWorkflowProfileSelected>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'SynastryWorkflowEvent.profileSelected'))
    ..add(DiagnosticsProperty('profileId', profileId));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryWorkflowProfileSelected&&(identical(other.profileId, profileId) || other.profileId == profileId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,profileId);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'SynastryWorkflowEvent.profileSelected(profileId: $profileId)';
}


}

/// @nodoc
abstract mixin class $SynastryWorkflowProfileSelectedCopyWith<$Res> implements $SynastryWorkflowEventCopyWith<$Res> {
  factory $SynastryWorkflowProfileSelectedCopyWith(SynastryWorkflowProfileSelected value, $Res Function(SynastryWorkflowProfileSelected) _then) = _$SynastryWorkflowProfileSelectedCopyWithImpl;
@useResult
$Res call({
 String profileId
});




}
/// @nodoc
class _$SynastryWorkflowProfileSelectedCopyWithImpl<$Res>
    implements $SynastryWorkflowProfileSelectedCopyWith<$Res> {
  _$SynastryWorkflowProfileSelectedCopyWithImpl(this._self, this._then);

  final SynastryWorkflowProfileSelected _self;
  final $Res Function(SynastryWorkflowProfileSelected) _then;

/// Create a copy of SynastryWorkflowEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? profileId = null,}) {
  return _then(SynastryWorkflowProfileSelected(
null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SynastryWorkflowProfileOpened with DiagnosticableTreeMixin implements SynastryWorkflowEvent {
  const SynastryWorkflowProfileOpened(this.profileId);
  

 final  String profileId;

/// Create a copy of SynastryWorkflowEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryWorkflowProfileOpenedCopyWith<SynastryWorkflowProfileOpened> get copyWith => _$SynastryWorkflowProfileOpenedCopyWithImpl<SynastryWorkflowProfileOpened>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'SynastryWorkflowEvent.profileOpened'))
    ..add(DiagnosticsProperty('profileId', profileId));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryWorkflowProfileOpened&&(identical(other.profileId, profileId) || other.profileId == profileId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,profileId);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'SynastryWorkflowEvent.profileOpened(profileId: $profileId)';
}


}

/// @nodoc
abstract mixin class $SynastryWorkflowProfileOpenedCopyWith<$Res> implements $SynastryWorkflowEventCopyWith<$Res> {
  factory $SynastryWorkflowProfileOpenedCopyWith(SynastryWorkflowProfileOpened value, $Res Function(SynastryWorkflowProfileOpened) _then) = _$SynastryWorkflowProfileOpenedCopyWithImpl;
@useResult
$Res call({
 String profileId
});




}
/// @nodoc
class _$SynastryWorkflowProfileOpenedCopyWithImpl<$Res>
    implements $SynastryWorkflowProfileOpenedCopyWith<$Res> {
  _$SynastryWorkflowProfileOpenedCopyWithImpl(this._self, this._then);

  final SynastryWorkflowProfileOpened _self;
  final $Res Function(SynastryWorkflowProfileOpened) _then;

/// Create a copy of SynastryWorkflowEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? profileId = null,}) {
  return _then(SynastryWorkflowProfileOpened(
null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SynastryWorkflowIntentSelected with DiagnosticableTreeMixin implements SynastryWorkflowEvent {
  const SynastryWorkflowIntentSelected(this.intent);
  

 final  SynastryRelationshipIntent intent;

/// Create a copy of SynastryWorkflowEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryWorkflowIntentSelectedCopyWith<SynastryWorkflowIntentSelected> get copyWith => _$SynastryWorkflowIntentSelectedCopyWithImpl<SynastryWorkflowIntentSelected>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'SynastryWorkflowEvent.intentSelected'))
    ..add(DiagnosticsProperty('intent', intent));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryWorkflowIntentSelected&&(identical(other.intent, intent) || other.intent == intent));
}


@override
int get hashCode {
    return Object.hash(runtimeType,intent);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'SynastryWorkflowEvent.intentSelected(intent: $intent)';
}


}

/// @nodoc
abstract mixin class $SynastryWorkflowIntentSelectedCopyWith<$Res> implements $SynastryWorkflowEventCopyWith<$Res> {
  factory $SynastryWorkflowIntentSelectedCopyWith(SynastryWorkflowIntentSelected value, $Res Function(SynastryWorkflowIntentSelected) _then) = _$SynastryWorkflowIntentSelectedCopyWithImpl;
@useResult
$Res call({
 SynastryRelationshipIntent intent
});




}
/// @nodoc
class _$SynastryWorkflowIntentSelectedCopyWithImpl<$Res>
    implements $SynastryWorkflowIntentSelectedCopyWith<$Res> {
  _$SynastryWorkflowIntentSelectedCopyWithImpl(this._self, this._then);

  final SynastryWorkflowIntentSelected _self;
  final $Res Function(SynastryWorkflowIntentSelected) _then;

/// Create a copy of SynastryWorkflowEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? intent = null,}) {
  return _then(SynastryWorkflowIntentSelected(
null == intent ? _self.intent : intent // ignore: cast_nullable_to_non_nullable
as SynastryRelationshipIntent,
  ));
}


}

/// @nodoc


class SynastryWorkflowWindowSelected with DiagnosticableTreeMixin implements SynastryWorkflowEvent {
  const SynastryWorkflowWindowSelected(this.windowPreset);
  

 final  SynastryWindowPreset windowPreset;

/// Create a copy of SynastryWorkflowEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryWorkflowWindowSelectedCopyWith<SynastryWorkflowWindowSelected> get copyWith => _$SynastryWorkflowWindowSelectedCopyWithImpl<SynastryWorkflowWindowSelected>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'SynastryWorkflowEvent.windowSelected'))
    ..add(DiagnosticsProperty('windowPreset', windowPreset));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryWorkflowWindowSelected&&(identical(other.windowPreset, windowPreset) || other.windowPreset == windowPreset));
}


@override
int get hashCode {
    return Object.hash(runtimeType,windowPreset);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'SynastryWorkflowEvent.windowSelected(windowPreset: $windowPreset)';
}


}

/// @nodoc
abstract mixin class $SynastryWorkflowWindowSelectedCopyWith<$Res> implements $SynastryWorkflowEventCopyWith<$Res> {
  factory $SynastryWorkflowWindowSelectedCopyWith(SynastryWorkflowWindowSelected value, $Res Function(SynastryWorkflowWindowSelected) _then) = _$SynastryWorkflowWindowSelectedCopyWithImpl;
@useResult
$Res call({
 SynastryWindowPreset windowPreset
});




}
/// @nodoc
class _$SynastryWorkflowWindowSelectedCopyWithImpl<$Res>
    implements $SynastryWorkflowWindowSelectedCopyWith<$Res> {
  _$SynastryWorkflowWindowSelectedCopyWithImpl(this._self, this._then);

  final SynastryWorkflowWindowSelected _self;
  final $Res Function(SynastryWorkflowWindowSelected) _then;

/// Create a copy of SynastryWorkflowEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? windowPreset = null,}) {
  return _then(SynastryWorkflowWindowSelected(
null == windowPreset ? _self.windowPreset : windowPreset // ignore: cast_nullable_to_non_nullable
as SynastryWindowPreset,
  ));
}


}

/// @nodoc


class SynastryWorkflowPartnerSaved with DiagnosticableTreeMixin implements SynastryWorkflowEvent {
  const SynastryWorkflowPartnerSaved({required this.input, required this.intent, required this.windowPreset});
  

 final  CreateSynastryProfile input;
 final  SynastryRelationshipIntent intent;
 final  SynastryWindowPreset windowPreset;

/// Create a copy of SynastryWorkflowEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryWorkflowPartnerSavedCopyWith<SynastryWorkflowPartnerSaved> get copyWith => _$SynastryWorkflowPartnerSavedCopyWithImpl<SynastryWorkflowPartnerSaved>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'SynastryWorkflowEvent.partnerSaved'))
    ..add(DiagnosticsProperty('input', input))..add(DiagnosticsProperty('intent', intent))..add(DiagnosticsProperty('windowPreset', windowPreset));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryWorkflowPartnerSaved&&(identical(other.input, input) || other.input == input)&&(identical(other.intent, intent) || other.intent == intent)&&(identical(other.windowPreset, windowPreset) || other.windowPreset == windowPreset));
}


@override
int get hashCode {
    return Object.hash(runtimeType,input,intent,windowPreset);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'SynastryWorkflowEvent.partnerSaved(input: $input, intent: $intent, windowPreset: $windowPreset)';
}


}

/// @nodoc
abstract mixin class $SynastryWorkflowPartnerSavedCopyWith<$Res> implements $SynastryWorkflowEventCopyWith<$Res> {
  factory $SynastryWorkflowPartnerSavedCopyWith(SynastryWorkflowPartnerSaved value, $Res Function(SynastryWorkflowPartnerSaved) _then) = _$SynastryWorkflowPartnerSavedCopyWithImpl;
@useResult
$Res call({
 CreateSynastryProfile input, SynastryRelationshipIntent intent, SynastryWindowPreset windowPreset
});




}
/// @nodoc
class _$SynastryWorkflowPartnerSavedCopyWithImpl<$Res>
    implements $SynastryWorkflowPartnerSavedCopyWith<$Res> {
  _$SynastryWorkflowPartnerSavedCopyWithImpl(this._self, this._then);

  final SynastryWorkflowPartnerSaved _self;
  final $Res Function(SynastryWorkflowPartnerSaved) _then;

/// Create a copy of SynastryWorkflowEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? input = null,Object? intent = null,Object? windowPreset = null,}) {
  return _then(SynastryWorkflowPartnerSaved(
input: null == input ? _self.input : input // ignore: cast_nullable_to_non_nullable
as CreateSynastryProfile,intent: null == intent ? _self.intent : intent // ignore: cast_nullable_to_non_nullable
as SynastryRelationshipIntent,windowPreset: null == windowPreset ? _self.windowPreset : windowPreset // ignore: cast_nullable_to_non_nullable
as SynastryWindowPreset,
  ));
}


}

/// @nodoc


class SynastryWorkflowModeSelected with DiagnosticableTreeMixin implements SynastryWorkflowEvent {
  const SynastryWorkflowModeSelected(this.astrologyMode);
  

 final  AstrologyMode astrologyMode;

/// Create a copy of SynastryWorkflowEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryWorkflowModeSelectedCopyWith<SynastryWorkflowModeSelected> get copyWith => _$SynastryWorkflowModeSelectedCopyWithImpl<SynastryWorkflowModeSelected>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'SynastryWorkflowEvent.modeSelected'))
    ..add(DiagnosticsProperty('astrologyMode', astrologyMode));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryWorkflowModeSelected&&(identical(other.astrologyMode, astrologyMode) || other.astrologyMode == astrologyMode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,astrologyMode);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'SynastryWorkflowEvent.modeSelected(astrologyMode: $astrologyMode)';
}


}

/// @nodoc
abstract mixin class $SynastryWorkflowModeSelectedCopyWith<$Res> implements $SynastryWorkflowEventCopyWith<$Res> {
  factory $SynastryWorkflowModeSelectedCopyWith(SynastryWorkflowModeSelected value, $Res Function(SynastryWorkflowModeSelected) _then) = _$SynastryWorkflowModeSelectedCopyWithImpl;
@useResult
$Res call({
 AstrologyMode astrologyMode
});




}
/// @nodoc
class _$SynastryWorkflowModeSelectedCopyWithImpl<$Res>
    implements $SynastryWorkflowModeSelectedCopyWith<$Res> {
  _$SynastryWorkflowModeSelectedCopyWithImpl(this._self, this._then);

  final SynastryWorkflowModeSelected _self;
  final $Res Function(SynastryWorkflowModeSelected) _then;

/// Create a copy of SynastryWorkflowEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? astrologyMode = null,}) {
  return _then(SynastryWorkflowModeSelected(
null == astrologyMode ? _self.astrologyMode : astrologyMode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,
  ));
}


}

/// @nodoc


class SynastryWorkflowSubmissionRequested with DiagnosticableTreeMixin implements SynastryWorkflowEvent {
  const SynastryWorkflowSubmissionRequested();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'SynastryWorkflowEvent.submissionRequested'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryWorkflowSubmissionRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'SynastryWorkflowEvent.submissionRequested()';
}


}




/// @nodoc


class SynastryWorkflowProfileCreated with DiagnosticableTreeMixin implements SynastryWorkflowEvent {
  const SynastryWorkflowProfileCreated(this.input);
  

 final  CreateSynastryProfile input;

/// Create a copy of SynastryWorkflowEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryWorkflowProfileCreatedCopyWith<SynastryWorkflowProfileCreated> get copyWith => _$SynastryWorkflowProfileCreatedCopyWithImpl<SynastryWorkflowProfileCreated>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'SynastryWorkflowEvent.profileCreated'))
    ..add(DiagnosticsProperty('input', input));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryWorkflowProfileCreated&&(identical(other.input, input) || other.input == input));
}


@override
int get hashCode {
    return Object.hash(runtimeType,input);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'SynastryWorkflowEvent.profileCreated(input: $input)';
}


}

/// @nodoc
abstract mixin class $SynastryWorkflowProfileCreatedCopyWith<$Res> implements $SynastryWorkflowEventCopyWith<$Res> {
  factory $SynastryWorkflowProfileCreatedCopyWith(SynastryWorkflowProfileCreated value, $Res Function(SynastryWorkflowProfileCreated) _then) = _$SynastryWorkflowProfileCreatedCopyWithImpl;
@useResult
$Res call({
 CreateSynastryProfile input
});




}
/// @nodoc
class _$SynastryWorkflowProfileCreatedCopyWithImpl<$Res>
    implements $SynastryWorkflowProfileCreatedCopyWith<$Res> {
  _$SynastryWorkflowProfileCreatedCopyWithImpl(this._self, this._then);

  final SynastryWorkflowProfileCreated _self;
  final $Res Function(SynastryWorkflowProfileCreated) _then;

/// Create a copy of SynastryWorkflowEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? input = null,}) {
  return _then(SynastryWorkflowProfileCreated(
null == input ? _self.input : input // ignore: cast_nullable_to_non_nullable
as CreateSynastryProfile,
  ));
}


}

/// @nodoc


class SynastryWorkflowSubmissionHandled with DiagnosticableTreeMixin implements SynastryWorkflowEvent {
  const SynastryWorkflowSubmissionHandled();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'SynastryWorkflowEvent.submissionHandled'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryWorkflowSubmissionHandled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'SynastryWorkflowEvent.submissionHandled()';
}


}




/// @nodoc


class SynastryWorkflowPendingTurnPolled with DiagnosticableTreeMixin implements SynastryWorkflowEvent {
  const SynastryWorkflowPendingTurnPolled();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'SynastryWorkflowEvent.pendingTurnPolled'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryWorkflowPendingTurnPolled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'SynastryWorkflowEvent.pendingTurnPolled()';
}


}




/// @nodoc
mixin _$SynastryWorkflowState implements DiagnosticableTreeMixin {

/// Loading the tab's partners, wallet and paired readings.
 AppBlocStatus get status;/// Sending one reading request; independent of [status] and
/// [createProfileStatus] because all three can be in flight separately.
 AppBlocStatus get submitStatus;/// Saving a new partner from the one-step sheet.
 AppBlocStatus get createProfileStatus; List<SynastryProfile> get profiles; SynastryWallet? get wallet; String? get selectedProfileId; SynastryRelationshipIntent? get relationshipIntent; AstrologyMode get astrologyMode; SynastryWindowPreset get windowPreset;/// Newest reading per partner id, paired client-side for the F-03 list.
 Map<String, SynastryTurn> get latestTurns;/// Id of the partner the last creation saved, so the sheet closes only
/// after the API confirmed it.
 String? get profileCreatedId; SynastryTurn? get pendingTurn; ApiException? get error;
/// Create a copy of SynastryWorkflowState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryWorkflowStateCopyWith<SynastryWorkflowState> get copyWith => _$SynastryWorkflowStateCopyWithImpl<SynastryWorkflowState>(this as SynastryWorkflowState, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as SynastryWorkflowState;
  properties
    ..add(DiagnosticsProperty('type', 'SynastryWorkflowState'))
    ..add(DiagnosticsProperty('status', _this.status))..add(DiagnosticsProperty('submitStatus', _this.submitStatus))..add(DiagnosticsProperty('createProfileStatus', _this.createProfileStatus))..add(DiagnosticsProperty('profiles', _this.profiles))..add(DiagnosticsProperty('wallet', _this.wallet))..add(DiagnosticsProperty('selectedProfileId', _this.selectedProfileId))..add(DiagnosticsProperty('relationshipIntent', _this.relationshipIntent))..add(DiagnosticsProperty('astrologyMode', _this.astrologyMode))..add(DiagnosticsProperty('windowPreset', _this.windowPreset))..add(DiagnosticsProperty('latestTurns', _this.latestTurns))..add(DiagnosticsProperty('profileCreatedId', _this.profileCreatedId))..add(DiagnosticsProperty('pendingTurn', _this.pendingTurn))..add(DiagnosticsProperty('error', _this.error));
}

@override
bool operator ==(Object other) {
  final _this = this as SynastryWorkflowState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryWorkflowState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.submitStatus, _this.submitStatus) || other.submitStatus == _this.submitStatus)&&(identical(other.createProfileStatus, _this.createProfileStatus) || other.createProfileStatus == _this.createProfileStatus)&&const DeepCollectionEquality().equals(other.profiles, _this.profiles)&&(identical(other.wallet, _this.wallet) || other.wallet == _this.wallet)&&(identical(other.selectedProfileId, _this.selectedProfileId) || other.selectedProfileId == _this.selectedProfileId)&&(identical(other.relationshipIntent, _this.relationshipIntent) || other.relationshipIntent == _this.relationshipIntent)&&(identical(other.astrologyMode, _this.astrologyMode) || other.astrologyMode == _this.astrologyMode)&&(identical(other.windowPreset, _this.windowPreset) || other.windowPreset == _this.windowPreset)&&const DeepCollectionEquality().equals(other.latestTurns, _this.latestTurns)&&(identical(other.profileCreatedId, _this.profileCreatedId) || other.profileCreatedId == _this.profileCreatedId)&&(identical(other.pendingTurn, _this.pendingTurn) || other.pendingTurn == _this.pendingTurn)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as SynastryWorkflowState;
  return Object.hash(runtimeType,_this.status,_this.submitStatus,_this.createProfileStatus,const DeepCollectionEquality().hash(_this.profiles),_this.wallet,_this.selectedProfileId,_this.relationshipIntent,_this.astrologyMode,_this.windowPreset,const DeepCollectionEquality().hash(_this.latestTurns),_this.profileCreatedId,_this.pendingTurn,_this.error);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as SynastryWorkflowState;
  return 'SynastryWorkflowState(status: ${_this.status}, submitStatus: ${_this.submitStatus}, createProfileStatus: ${_this.createProfileStatus}, profiles: ${_this.profiles}, wallet: ${_this.wallet}, selectedProfileId: ${_this.selectedProfileId}, relationshipIntent: ${_this.relationshipIntent}, astrologyMode: ${_this.astrologyMode}, windowPreset: ${_this.windowPreset}, latestTurns: ${_this.latestTurns}, profileCreatedId: ${_this.profileCreatedId}, pendingTurn: ${_this.pendingTurn}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $SynastryWorkflowStateCopyWith<$Res>  {
  factory $SynastryWorkflowStateCopyWith(SynastryWorkflowState value, $Res Function(SynastryWorkflowState) _then) = _$SynastryWorkflowStateCopyWithImpl;
@useResult
$Res call({
 AppBlocStatus status, AppBlocStatus submitStatus, AppBlocStatus createProfileStatus, List<SynastryProfile> profiles, SynastryWallet? wallet, String? selectedProfileId, SynastryRelationshipIntent? relationshipIntent, AstrologyMode astrologyMode, SynastryWindowPreset windowPreset, Map<String, SynastryTurn> latestTurns, String? profileCreatedId, SynastryTurn? pendingTurn, ApiException? error
});




}
/// @nodoc
class _$SynastryWorkflowStateCopyWithImpl<$Res>
    implements $SynastryWorkflowStateCopyWith<$Res> {
  _$SynastryWorkflowStateCopyWithImpl(this._self, this._then);

  final SynastryWorkflowState _self;
  final $Res Function(SynastryWorkflowState) _then;

/// Create a copy of SynastryWorkflowState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? submitStatus = null,Object? createProfileStatus = null,Object? profiles = null,Object? wallet = freezed,Object? selectedProfileId = freezed,Object? relationshipIntent = freezed,Object? astrologyMode = null,Object? windowPreset = null,Object? latestTurns = null,Object? profileCreatedId = freezed,Object? pendingTurn = freezed,Object? error = freezed,}) {
  return _then(SynastryWorkflowState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,submitStatus: null == submitStatus ? _self.submitStatus : submitStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,createProfileStatus: null == createProfileStatus ? _self.createProfileStatus : createProfileStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,profiles: null == profiles ? _self.profiles : profiles // ignore: cast_nullable_to_non_nullable
as List<SynastryProfile>,wallet: freezed == wallet ? _self.wallet : wallet // ignore: cast_nullable_to_non_nullable
as SynastryWallet?,selectedProfileId: freezed == selectedProfileId ? _self.selectedProfileId : selectedProfileId // ignore: cast_nullable_to_non_nullable
as String?,relationshipIntent: freezed == relationshipIntent ? _self.relationshipIntent : relationshipIntent // ignore: cast_nullable_to_non_nullable
as SynastryRelationshipIntent?,astrologyMode: null == astrologyMode ? _self.astrologyMode : astrologyMode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,windowPreset: null == windowPreset ? _self.windowPreset : windowPreset // ignore: cast_nullable_to_non_nullable
as SynastryWindowPreset,latestTurns: null == latestTurns ? _self.latestTurns : latestTurns // ignore: cast_nullable_to_non_nullable
as Map<String, SynastryTurn>,profileCreatedId: freezed == profileCreatedId ? _self.profileCreatedId : profileCreatedId // ignore: cast_nullable_to_non_nullable
as String?,pendingTurn: freezed == pendingTurn ? _self.pendingTurn : pendingTurn // ignore: cast_nullable_to_non_nullable
as SynastryTurn?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}

}


/// Adds pattern-matching-related methods to [SynastryWorkflowState].
extension SynastryWorkflowStatePatterns on SynastryWorkflowState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryWorkflowState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryWorkflowState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryWorkflowState value)  $default,){
final _that = this;
switch (_that) {
case _SynastryWorkflowState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryWorkflowState value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryWorkflowState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppBlocStatus status,  AppBlocStatus submitStatus,  AppBlocStatus createProfileStatus,  List<SynastryProfile> profiles,  SynastryWallet? wallet,  String? selectedProfileId,  SynastryRelationshipIntent? relationshipIntent,  AstrologyMode astrologyMode,  SynastryWindowPreset windowPreset,  Map<String, SynastryTurn> latestTurns,  String? profileCreatedId,  SynastryTurn? pendingTurn,  ApiException? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryWorkflowState() when $default != null:
return $default(_that.status,_that.submitStatus,_that.createProfileStatus,_that.profiles,_that.wallet,_that.selectedProfileId,_that.relationshipIntent,_that.astrologyMode,_that.windowPreset,_that.latestTurns,_that.profileCreatedId,_that.pendingTurn,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppBlocStatus status,  AppBlocStatus submitStatus,  AppBlocStatus createProfileStatus,  List<SynastryProfile> profiles,  SynastryWallet? wallet,  String? selectedProfileId,  SynastryRelationshipIntent? relationshipIntent,  AstrologyMode astrologyMode,  SynastryWindowPreset windowPreset,  Map<String, SynastryTurn> latestTurns,  String? profileCreatedId,  SynastryTurn? pendingTurn,  ApiException? error)  $default,) {final _that = this;
switch (_that) {
case _SynastryWorkflowState():
return $default(_that.status,_that.submitStatus,_that.createProfileStatus,_that.profiles,_that.wallet,_that.selectedProfileId,_that.relationshipIntent,_that.astrologyMode,_that.windowPreset,_that.latestTurns,_that.profileCreatedId,_that.pendingTurn,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppBlocStatus status,  AppBlocStatus submitStatus,  AppBlocStatus createProfileStatus,  List<SynastryProfile> profiles,  SynastryWallet? wallet,  String? selectedProfileId,  SynastryRelationshipIntent? relationshipIntent,  AstrologyMode astrologyMode,  SynastryWindowPreset windowPreset,  Map<String, SynastryTurn> latestTurns,  String? profileCreatedId,  SynastryTurn? pendingTurn,  ApiException? error)?  $default,) {final _that = this;
switch (_that) {
case _SynastryWorkflowState() when $default != null:
return $default(_that.status,_that.submitStatus,_that.createProfileStatus,_that.profiles,_that.wallet,_that.selectedProfileId,_that.relationshipIntent,_that.astrologyMode,_that.windowPreset,_that.latestTurns,_that.profileCreatedId,_that.pendingTurn,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _SynastryWorkflowState with DiagnosticableTreeMixin implements SynastryWorkflowState {
  const _SynastryWorkflowState({this.status = AppBlocStatus.initial, this.submitStatus = AppBlocStatus.initial, this.createProfileStatus = AppBlocStatus.initial,  List<SynastryProfile> profiles = const <SynastryProfile>[], this.wallet, this.selectedProfileId, this.relationshipIntent, this.astrologyMode = AstrologyMode.western, this.windowPreset = SynastryWindowPreset.threeYears,  Map<String, SynastryTurn> latestTurns = const <String, SynastryTurn>{}, this.profileCreatedId, this.pendingTurn, this.error}): _profiles = profiles,_latestTurns = latestTurns;
  

/// Loading the tab's partners, wallet and paired readings.
@override@JsonKey() final  AppBlocStatus status;
/// Sending one reading request; independent of [status] and
/// [createProfileStatus] because all three can be in flight separately.
@override@JsonKey() final  AppBlocStatus submitStatus;
/// Saving a new partner from the one-step sheet.
@override@JsonKey() final  AppBlocStatus createProfileStatus;
 final  List<SynastryProfile> _profiles;
@override@JsonKey() List<SynastryProfile> get profiles {
  if (_profiles is EqualUnmodifiableListView) return _profiles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_profiles);
}

@override final  SynastryWallet? wallet;
@override final  String? selectedProfileId;
@override final  SynastryRelationshipIntent? relationshipIntent;
@override@JsonKey() final  AstrologyMode astrologyMode;
@override@JsonKey() final  SynastryWindowPreset windowPreset;
/// Newest reading per partner id, paired client-side for the F-03 list.
 final  Map<String, SynastryTurn> _latestTurns;
/// Newest reading per partner id, paired client-side for the F-03 list.
@override@JsonKey() Map<String, SynastryTurn> get latestTurns {
  if (_latestTurns is EqualUnmodifiableMapView) return _latestTurns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_latestTurns);
}

/// Id of the partner the last creation saved, so the sheet closes only
/// after the API confirmed it.
@override final  String? profileCreatedId;
@override final  SynastryTurn? pendingTurn;
@override final  ApiException? error;

/// Create a copy of SynastryWorkflowState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryWorkflowStateCopyWith<_SynastryWorkflowState> get copyWith => __$SynastryWorkflowStateCopyWithImpl<_SynastryWorkflowState>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'SynastryWorkflowState'))
    ..add(DiagnosticsProperty('status', status))..add(DiagnosticsProperty('submitStatus', submitStatus))..add(DiagnosticsProperty('createProfileStatus', createProfileStatus))..add(DiagnosticsProperty('profiles', profiles))..add(DiagnosticsProperty('wallet', wallet))..add(DiagnosticsProperty('selectedProfileId', selectedProfileId))..add(DiagnosticsProperty('relationshipIntent', relationshipIntent))..add(DiagnosticsProperty('astrologyMode', astrologyMode))..add(DiagnosticsProperty('windowPreset', windowPreset))..add(DiagnosticsProperty('latestTurns', latestTurns))..add(DiagnosticsProperty('profileCreatedId', profileCreatedId))..add(DiagnosticsProperty('pendingTurn', pendingTurn))..add(DiagnosticsProperty('error', error));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryWorkflowState&&(identical(other.status, status) || other.status == status)&&(identical(other.submitStatus, submitStatus) || other.submitStatus == submitStatus)&&(identical(other.createProfileStatus, createProfileStatus) || other.createProfileStatus == createProfileStatus)&&const DeepCollectionEquality().equals(other.profiles, _profiles)&&(identical(other.wallet, wallet) || other.wallet == wallet)&&(identical(other.selectedProfileId, selectedProfileId) || other.selectedProfileId == selectedProfileId)&&(identical(other.relationshipIntent, relationshipIntent) || other.relationshipIntent == relationshipIntent)&&(identical(other.astrologyMode, astrologyMode) || other.astrologyMode == astrologyMode)&&(identical(other.windowPreset, windowPreset) || other.windowPreset == windowPreset)&&const DeepCollectionEquality().equals(other.latestTurns, _latestTurns)&&(identical(other.profileCreatedId, profileCreatedId) || other.profileCreatedId == profileCreatedId)&&(identical(other.pendingTurn, pendingTurn) || other.pendingTurn == pendingTurn)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,submitStatus,createProfileStatus,const DeepCollectionEquality().hash(_profiles),wallet,selectedProfileId,relationshipIntent,astrologyMode,windowPreset,const DeepCollectionEquality().hash(_latestTurns),profileCreatedId,pendingTurn,error);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'SynastryWorkflowState(status: $status, submitStatus: $submitStatus, createProfileStatus: $createProfileStatus, profiles: $profiles, wallet: $wallet, selectedProfileId: $selectedProfileId, relationshipIntent: $relationshipIntent, astrologyMode: $astrologyMode, windowPreset: $windowPreset, latestTurns: $latestTurns, profileCreatedId: $profileCreatedId, pendingTurn: $pendingTurn, error: $error)';
}


}

/// @nodoc
abstract mixin class _$SynastryWorkflowStateCopyWith<$Res> implements $SynastryWorkflowStateCopyWith<$Res> {
  factory _$SynastryWorkflowStateCopyWith(_SynastryWorkflowState value, $Res Function(_SynastryWorkflowState) _then) = __$SynastryWorkflowStateCopyWithImpl;
@override @useResult
$Res call({
 AppBlocStatus status, AppBlocStatus submitStatus, AppBlocStatus createProfileStatus, List<SynastryProfile> profiles, SynastryWallet? wallet, String? selectedProfileId, SynastryRelationshipIntent? relationshipIntent, AstrologyMode astrologyMode, SynastryWindowPreset windowPreset, Map<String, SynastryTurn> latestTurns, String? profileCreatedId, SynastryTurn? pendingTurn, ApiException? error
});




}
/// @nodoc
class __$SynastryWorkflowStateCopyWithImpl<$Res>
    implements _$SynastryWorkflowStateCopyWith<$Res> {
  __$SynastryWorkflowStateCopyWithImpl(this._self, this._then);

  final _SynastryWorkflowState _self;
  final $Res Function(_SynastryWorkflowState) _then;

/// Create a copy of SynastryWorkflowState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? submitStatus = null,Object? createProfileStatus = null,Object? profiles = null,Object? wallet = freezed,Object? selectedProfileId = freezed,Object? relationshipIntent = freezed,Object? astrologyMode = null,Object? windowPreset = null,Object? latestTurns = null,Object? profileCreatedId = freezed,Object? pendingTurn = freezed,Object? error = freezed,}) {
  return _then(_SynastryWorkflowState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,submitStatus: null == submitStatus ? _self.submitStatus : submitStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,createProfileStatus: null == createProfileStatus ? _self.createProfileStatus : createProfileStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,profiles: null == profiles ? _self._profiles : profiles // ignore: cast_nullable_to_non_nullable
as List<SynastryProfile>,wallet: freezed == wallet ? _self.wallet : wallet // ignore: cast_nullable_to_non_nullable
as SynastryWallet?,selectedProfileId: freezed == selectedProfileId ? _self.selectedProfileId : selectedProfileId // ignore: cast_nullable_to_non_nullable
as String?,relationshipIntent: freezed == relationshipIntent ? _self.relationshipIntent : relationshipIntent // ignore: cast_nullable_to_non_nullable
as SynastryRelationshipIntent?,astrologyMode: null == astrologyMode ? _self.astrologyMode : astrologyMode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,windowPreset: null == windowPreset ? _self.windowPreset : windowPreset // ignore: cast_nullable_to_non_nullable
as SynastryWindowPreset,latestTurns: null == latestTurns ? _self._latestTurns : latestTurns // ignore: cast_nullable_to_non_nullable
as Map<String, SynastryTurn>,profileCreatedId: freezed == profileCreatedId ? _self.profileCreatedId : profileCreatedId // ignore: cast_nullable_to_non_nullable
as String?,pendingTurn: freezed == pendingTurn ? _self.pendingTurn : pendingTurn // ignore: cast_nullable_to_non_nullable
as SynastryTurn?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}


}

// dart format on
