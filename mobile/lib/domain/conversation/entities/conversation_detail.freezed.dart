// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_detail.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConversationSettings {

/// Server-owned astrology mode.
 AstrologyMode get mode;/// Server-owned assistant persona identifier.
 ConversationPersona get personaId;/// Language selected for the first turn.
 ConversationLanguage get language;/// Optional first-turn latitude.
 double? get currentLatitude;/// Optional first-turn longitude.
 double? get currentLongitude;
/// Create a copy of ConversationSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationSettingsCopyWith<ConversationSettings> get copyWith => _$ConversationSettingsCopyWithImpl<ConversationSettings>(this as ConversationSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ConversationSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationSettings&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.personaId, _this.personaId) || other.personaId == _this.personaId)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.currentLatitude, _this.currentLatitude) || other.currentLatitude == _this.currentLatitude)&&(identical(other.currentLongitude, _this.currentLongitude) || other.currentLongitude == _this.currentLongitude));
}


@override
int get hashCode {
  final _this = this as ConversationSettings;
  return Object.hash(runtimeType,_this.mode,_this.personaId,_this.language,_this.currentLatitude,_this.currentLongitude);
}

@override
String toString() {
  final _this = this as ConversationSettings;
  return 'ConversationSettings(mode: ${_this.mode}, personaId: ${_this.personaId}, language: ${_this.language}, currentLatitude: ${_this.currentLatitude}, currentLongitude: ${_this.currentLongitude})';
}


}

/// @nodoc
abstract mixin class $ConversationSettingsCopyWith<$Res>  {
  factory $ConversationSettingsCopyWith(ConversationSettings value, $Res Function(ConversationSettings) _then) = _$ConversationSettingsCopyWithImpl;
@useResult
$Res call({
 AstrologyMode mode, ConversationPersona personaId, ConversationLanguage language, double? currentLatitude, double? currentLongitude
});




}
/// @nodoc
class _$ConversationSettingsCopyWithImpl<$Res>
    implements $ConversationSettingsCopyWith<$Res> {
  _$ConversationSettingsCopyWithImpl(this._self, this._then);

  final ConversationSettings _self;
  final $Res Function(ConversationSettings) _then;

/// Create a copy of ConversationSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? personaId = null,Object? language = null,Object? currentLatitude = freezed,Object? currentLongitude = freezed,}) {
  return _then(ConversationSettings(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,personaId: null == personaId ? _self.personaId : personaId // ignore: cast_nullable_to_non_nullable
as ConversationPersona,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as ConversationLanguage,currentLatitude: freezed == currentLatitude ? _self.currentLatitude : currentLatitude // ignore: cast_nullable_to_non_nullable
as double?,currentLongitude: freezed == currentLongitude ? _self.currentLongitude : currentLongitude // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [ConversationSettings].
extension ConversationSettingsPatterns on ConversationSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationSettings value)  $default,){
final _that = this;
switch (_that) {
case _ConversationSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationSettings value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AstrologyMode mode,  ConversationPersona personaId,  ConversationLanguage language,  double? currentLatitude,  double? currentLongitude)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationSettings() when $default != null:
return $default(_that.mode,_that.personaId,_that.language,_that.currentLatitude,_that.currentLongitude);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AstrologyMode mode,  ConversationPersona personaId,  ConversationLanguage language,  double? currentLatitude,  double? currentLongitude)  $default,) {final _that = this;
switch (_that) {
case _ConversationSettings():
return $default(_that.mode,_that.personaId,_that.language,_that.currentLatitude,_that.currentLongitude);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AstrologyMode mode,  ConversationPersona personaId,  ConversationLanguage language,  double? currentLatitude,  double? currentLongitude)?  $default,) {final _that = this;
switch (_that) {
case _ConversationSettings() when $default != null:
return $default(_that.mode,_that.personaId,_that.language,_that.currentLatitude,_that.currentLongitude);case _:
  return null;

}
}

}

/// @nodoc


class _ConversationSettings implements ConversationSettings {
  const _ConversationSettings({required this.mode, required this.personaId, required this.language, this.currentLatitude, this.currentLongitude});
  

/// Server-owned astrology mode.
@override final  AstrologyMode mode;
/// Server-owned assistant persona identifier.
@override final  ConversationPersona personaId;
/// Language selected for the first turn.
@override final  ConversationLanguage language;
/// Optional first-turn latitude.
@override final  double? currentLatitude;
/// Optional first-turn longitude.
@override final  double? currentLongitude;

/// Create a copy of ConversationSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationSettingsCopyWith<_ConversationSettings> get copyWith => __$ConversationSettingsCopyWithImpl<_ConversationSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationSettings&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.personaId, personaId) || other.personaId == personaId)&&(identical(other.language, language) || other.language == language)&&(identical(other.currentLatitude, currentLatitude) || other.currentLatitude == currentLatitude)&&(identical(other.currentLongitude, currentLongitude) || other.currentLongitude == currentLongitude));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode,personaId,language,currentLatitude,currentLongitude);
}

@override
String toString() {
    return 'ConversationSettings(mode: $mode, personaId: $personaId, language: $language, currentLatitude: $currentLatitude, currentLongitude: $currentLongitude)';
}


}

/// @nodoc
abstract mixin class _$ConversationSettingsCopyWith<$Res> implements $ConversationSettingsCopyWith<$Res> {
  factory _$ConversationSettingsCopyWith(_ConversationSettings value, $Res Function(_ConversationSettings) _then) = __$ConversationSettingsCopyWithImpl;
@override @useResult
$Res call({
 AstrologyMode mode, ConversationPersona personaId, ConversationLanguage language, double? currentLatitude, double? currentLongitude
});




}
/// @nodoc
class __$ConversationSettingsCopyWithImpl<$Res>
    implements _$ConversationSettingsCopyWith<$Res> {
  __$ConversationSettingsCopyWithImpl(this._self, this._then);

  final _ConversationSettings _self;
  final $Res Function(_ConversationSettings) _then;

/// Create a copy of ConversationSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? personaId = null,Object? language = null,Object? currentLatitude = freezed,Object? currentLongitude = freezed,}) {
  return _then(_ConversationSettings(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,personaId: null == personaId ? _self.personaId : personaId // ignore: cast_nullable_to_non_nullable
as ConversationPersona,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as ConversationLanguage,currentLatitude: freezed == currentLatitude ? _self.currentLatitude : currentLatitude // ignore: cast_nullable_to_non_nullable
as double?,currentLongitude: freezed == currentLongitude ? _self.currentLongitude : currentLongitude // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

/// @nodoc
mixin _$ConversationDetail {

/// Stable backend conversation identifier.
 String get id;/// Server-derived title, normally based on the first user message.
 String get title;/// Immutable context used by the backend generation worker.
 ConversationSettings get settings;/// Chronological page of messages returned by the backend.
 ConversationMessagePage get messages;/// Timestamp of the latest persisted message.
 DateTime get lastMessageAt;/// Server-created Conversation timestamp.
 DateTime get createdAt;/// Timestamp at which the user last viewed the Conversation.
 DateTime? get lastReadAt;/// The Home transit the conversation was started from, if any.
 ConversationTransit? get transit;
/// Create a copy of ConversationDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationDetailCopyWith<ConversationDetail> get copyWith => _$ConversationDetailCopyWithImpl<ConversationDetail>(this as ConversationDetail, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ConversationDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationDetail&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.settings, _this.settings) || other.settings == _this.settings)&&(identical(other.messages, _this.messages) || other.messages == _this.messages)&&(identical(other.lastMessageAt, _this.lastMessageAt) || other.lastMessageAt == _this.lastMessageAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.lastReadAt, _this.lastReadAt) || other.lastReadAt == _this.lastReadAt)&&(identical(other.transit, _this.transit) || other.transit == _this.transit));
}


@override
int get hashCode {
  final _this = this as ConversationDetail;
  return Object.hash(runtimeType,_this.id,_this.title,_this.settings,_this.messages,_this.lastMessageAt,_this.createdAt,_this.lastReadAt,_this.transit);
}

@override
String toString() {
  final _this = this as ConversationDetail;
  return 'ConversationDetail(id: ${_this.id}, title: ${_this.title}, settings: ${_this.settings}, messages: ${_this.messages}, lastMessageAt: ${_this.lastMessageAt}, createdAt: ${_this.createdAt}, lastReadAt: ${_this.lastReadAt}, transit: ${_this.transit})';
}


}

/// @nodoc
abstract mixin class $ConversationDetailCopyWith<$Res>  {
  factory $ConversationDetailCopyWith(ConversationDetail value, $Res Function(ConversationDetail) _then) = _$ConversationDetailCopyWithImpl;
@useResult
$Res call({
 String id, String title, ConversationSettings settings, ConversationMessagePage messages, DateTime lastMessageAt, DateTime createdAt, DateTime? lastReadAt, ConversationTransit? transit
});


$ConversationSettingsCopyWith<$Res> get settings;$ConversationMessagePageCopyWith<$Res> get messages;$ConversationTransitCopyWith<$Res>? get transit;

}
/// @nodoc
class _$ConversationDetailCopyWithImpl<$Res>
    implements $ConversationDetailCopyWith<$Res> {
  _$ConversationDetailCopyWithImpl(this._self, this._then);

  final ConversationDetail _self;
  final $Res Function(ConversationDetail) _then;

/// Create a copy of ConversationDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? settings = null,Object? messages = null,Object? lastMessageAt = null,Object? createdAt = null,Object? lastReadAt = freezed,Object? transit = freezed,}) {
  return _then(ConversationDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as ConversationSettings,messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as ConversationMessagePage,lastMessageAt: null == lastMessageAt ? _self.lastMessageAt : lastMessageAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastReadAt: freezed == lastReadAt ? _self.lastReadAt : lastReadAt // ignore: cast_nullable_to_non_nullable
as DateTime?,transit: freezed == transit ? _self.transit : transit // ignore: cast_nullable_to_non_nullable
as ConversationTransit?,
  ));
}
/// Create a copy of ConversationDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationSettingsCopyWith<$Res> get settings {
  
  return $ConversationSettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}/// Create a copy of ConversationDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationMessagePageCopyWith<$Res> get messages {
  
  return $ConversationMessagePageCopyWith<$Res>(_self.messages, (value) {
    return _then(_self.copyWith(messages: value));
  });
}/// Create a copy of ConversationDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationTransitCopyWith<$Res>? get transit {
    if (_self.transit == null) {
    return null;
  }

  return $ConversationTransitCopyWith<$Res>(_self.transit!, (value) {
    return _then(_self.copyWith(transit: value));
  });
}
}


/// Adds pattern-matching-related methods to [ConversationDetail].
extension ConversationDetailPatterns on ConversationDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationDetail value)  $default,){
final _that = this;
switch (_that) {
case _ConversationDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationDetail value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  ConversationSettings settings,  ConversationMessagePage messages,  DateTime lastMessageAt,  DateTime createdAt,  DateTime? lastReadAt,  ConversationTransit? transit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationDetail() when $default != null:
return $default(_that.id,_that.title,_that.settings,_that.messages,_that.lastMessageAt,_that.createdAt,_that.lastReadAt,_that.transit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  ConversationSettings settings,  ConversationMessagePage messages,  DateTime lastMessageAt,  DateTime createdAt,  DateTime? lastReadAt,  ConversationTransit? transit)  $default,) {final _that = this;
switch (_that) {
case _ConversationDetail():
return $default(_that.id,_that.title,_that.settings,_that.messages,_that.lastMessageAt,_that.createdAt,_that.lastReadAt,_that.transit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  ConversationSettings settings,  ConversationMessagePage messages,  DateTime lastMessageAt,  DateTime createdAt,  DateTime? lastReadAt,  ConversationTransit? transit)?  $default,) {final _that = this;
switch (_that) {
case _ConversationDetail() when $default != null:
return $default(_that.id,_that.title,_that.settings,_that.messages,_that.lastMessageAt,_that.createdAt,_that.lastReadAt,_that.transit);case _:
  return null;

}
}

}

/// @nodoc


class _ConversationDetail implements ConversationDetail {
  const _ConversationDetail({required this.id, required this.title, required this.settings, required this.messages, required this.lastMessageAt, required this.createdAt, this.lastReadAt, this.transit});
  

/// Stable backend conversation identifier.
@override final  String id;
/// Server-derived title, normally based on the first user message.
@override final  String title;
/// Immutable context used by the backend generation worker.
@override final  ConversationSettings settings;
/// Chronological page of messages returned by the backend.
@override final  ConversationMessagePage messages;
/// Timestamp of the latest persisted message.
@override final  DateTime lastMessageAt;
/// Server-created Conversation timestamp.
@override final  DateTime createdAt;
/// Timestamp at which the user last viewed the Conversation.
@override final  DateTime? lastReadAt;
/// The Home transit the conversation was started from, if any.
@override final  ConversationTransit? transit;

/// Create a copy of ConversationDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationDetailCopyWith<_ConversationDetail> get copyWith => __$ConversationDetailCopyWithImpl<_ConversationDetail>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationDetail&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.settings, settings) || other.settings == settings)&&(identical(other.messages, messages) || other.messages == messages)&&(identical(other.lastMessageAt, lastMessageAt) || other.lastMessageAt == lastMessageAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.lastReadAt, lastReadAt) || other.lastReadAt == lastReadAt)&&(identical(other.transit, transit) || other.transit == transit));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,settings,messages,lastMessageAt,createdAt,lastReadAt,transit);
}

@override
String toString() {
    return 'ConversationDetail(id: $id, title: $title, settings: $settings, messages: $messages, lastMessageAt: $lastMessageAt, createdAt: $createdAt, lastReadAt: $lastReadAt, transit: $transit)';
}


}

/// @nodoc
abstract mixin class _$ConversationDetailCopyWith<$Res> implements $ConversationDetailCopyWith<$Res> {
  factory _$ConversationDetailCopyWith(_ConversationDetail value, $Res Function(_ConversationDetail) _then) = __$ConversationDetailCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, ConversationSettings settings, ConversationMessagePage messages, DateTime lastMessageAt, DateTime createdAt, DateTime? lastReadAt, ConversationTransit? transit
});


@override $ConversationSettingsCopyWith<$Res> get settings;@override $ConversationMessagePageCopyWith<$Res> get messages;@override $ConversationTransitCopyWith<$Res>? get transit;

}
/// @nodoc
class __$ConversationDetailCopyWithImpl<$Res>
    implements _$ConversationDetailCopyWith<$Res> {
  __$ConversationDetailCopyWithImpl(this._self, this._then);

  final _ConversationDetail _self;
  final $Res Function(_ConversationDetail) _then;

/// Create a copy of ConversationDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? settings = null,Object? messages = null,Object? lastMessageAt = null,Object? createdAt = null,Object? lastReadAt = freezed,Object? transit = freezed,}) {
  return _then(_ConversationDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as ConversationSettings,messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as ConversationMessagePage,lastMessageAt: null == lastMessageAt ? _self.lastMessageAt : lastMessageAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastReadAt: freezed == lastReadAt ? _self.lastReadAt : lastReadAt // ignore: cast_nullable_to_non_nullable
as DateTime?,transit: freezed == transit ? _self.transit : transit // ignore: cast_nullable_to_non_nullable
as ConversationTransit?,
  ));
}

/// Create a copy of ConversationDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationSettingsCopyWith<$Res> get settings {
  
  return $ConversationSettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}/// Create a copy of ConversationDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationMessagePageCopyWith<$Res> get messages {
  
  return $ConversationMessagePageCopyWith<$Res>(_self.messages, (value) {
    return _then(_self.copyWith(messages: value));
  });
}/// Create a copy of ConversationDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationTransitCopyWith<$Res>? get transit {
    if (_self.transit == null) {
    return null;
  }

  return $ConversationTransitCopyWith<$Res>(_self.transit!, (value) {
    return _then(_self.copyWith(transit: value));
  });
}
}

// dart format on
