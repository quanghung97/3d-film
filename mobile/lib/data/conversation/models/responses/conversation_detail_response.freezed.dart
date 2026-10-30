// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_detail_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ConversationDetailResponse {

/// Stable backend conversation identifier.
 String get id;/// Server-derived conversation title.
 String get title;/// Immutable first-turn settings.
 ConversationSettingsResponse get settings;/// Cursor-paginated messages.
 ConversationMessagePageResponse get messages;/// Timestamp of the latest persisted message.
 DateTime get lastMessageAt;/// Server-created Conversation timestamp.
 DateTime get createdAt;/// Optional last-read timestamp.
 DateTime? get lastReadAt;/// The Home transit the conversation was started from, under `transit`;
/// null for an ordinary conversation.
 ConversationTransitResponse? get transit;
/// Create a copy of ConversationDetailResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationDetailResponseCopyWith<ConversationDetailResponse> get copyWith => _$ConversationDetailResponseCopyWithImpl<ConversationDetailResponse>(this as ConversationDetailResponse, _$identity);

  /// Serializes this ConversationDetailResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ConversationDetailResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationDetailResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.settings, _this.settings) || other.settings == _this.settings)&&(identical(other.messages, _this.messages) || other.messages == _this.messages)&&(identical(other.lastMessageAt, _this.lastMessageAt) || other.lastMessageAt == _this.lastMessageAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.lastReadAt, _this.lastReadAt) || other.lastReadAt == _this.lastReadAt)&&(identical(other.transit, _this.transit) || other.transit == _this.transit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ConversationDetailResponse;
  return Object.hash(runtimeType,_this.id,_this.title,_this.settings,_this.messages,_this.lastMessageAt,_this.createdAt,_this.lastReadAt,_this.transit);
}

@override
String toString() {
  final _this = this as ConversationDetailResponse;
  return 'ConversationDetailResponse(id: ${_this.id}, title: ${_this.title}, settings: ${_this.settings}, messages: ${_this.messages}, lastMessageAt: ${_this.lastMessageAt}, createdAt: ${_this.createdAt}, lastReadAt: ${_this.lastReadAt}, transit: ${_this.transit})';
}


}

/// @nodoc
abstract mixin class $ConversationDetailResponseCopyWith<$Res>  {
  factory $ConversationDetailResponseCopyWith(ConversationDetailResponse value, $Res Function(ConversationDetailResponse) _then) = _$ConversationDetailResponseCopyWithImpl;
@useResult
$Res call({
 String id, String title, ConversationSettingsResponse settings, ConversationMessagePageResponse messages, DateTime lastMessageAt, DateTime createdAt, DateTime? lastReadAt, ConversationTransitResponse? transit
});


$ConversationSettingsResponseCopyWith<$Res> get settings;$ConversationMessagePageResponseCopyWith<$Res> get messages;$ConversationTransitResponseCopyWith<$Res>? get transit;

}
/// @nodoc
class _$ConversationDetailResponseCopyWithImpl<$Res>
    implements $ConversationDetailResponseCopyWith<$Res> {
  _$ConversationDetailResponseCopyWithImpl(this._self, this._then);

  final ConversationDetailResponse _self;
  final $Res Function(ConversationDetailResponse) _then;

/// Create a copy of ConversationDetailResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? settings = null,Object? messages = null,Object? lastMessageAt = null,Object? createdAt = null,Object? lastReadAt = freezed,Object? transit = freezed,}) {
  return _then(ConversationDetailResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as ConversationSettingsResponse,messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as ConversationMessagePageResponse,lastMessageAt: null == lastMessageAt ? _self.lastMessageAt : lastMessageAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastReadAt: freezed == lastReadAt ? _self.lastReadAt : lastReadAt // ignore: cast_nullable_to_non_nullable
as DateTime?,transit: freezed == transit ? _self.transit : transit // ignore: cast_nullable_to_non_nullable
as ConversationTransitResponse?,
  ));
}
/// Create a copy of ConversationDetailResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationSettingsResponseCopyWith<$Res> get settings {
  
  return $ConversationSettingsResponseCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}/// Create a copy of ConversationDetailResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationMessagePageResponseCopyWith<$Res> get messages {
  
  return $ConversationMessagePageResponseCopyWith<$Res>(_self.messages, (value) {
    return _then(_self.copyWith(messages: value));
  });
}/// Create a copy of ConversationDetailResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationTransitResponseCopyWith<$Res>? get transit {
    if (_self.transit == null) {
    return null;
  }

  return $ConversationTransitResponseCopyWith<$Res>(_self.transit!, (value) {
    return _then(_self.copyWith(transit: value));
  });
}
}


/// Adds pattern-matching-related methods to [ConversationDetailResponse].
extension ConversationDetailResponsePatterns on ConversationDetailResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationDetailResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationDetailResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationDetailResponse value)  $default,){
final _that = this;
switch (_that) {
case _ConversationDetailResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationDetailResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationDetailResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  ConversationSettingsResponse settings,  ConversationMessagePageResponse messages,  DateTime lastMessageAt,  DateTime createdAt,  DateTime? lastReadAt,  ConversationTransitResponse? transit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationDetailResponse() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  ConversationSettingsResponse settings,  ConversationMessagePageResponse messages,  DateTime lastMessageAt,  DateTime createdAt,  DateTime? lastReadAt,  ConversationTransitResponse? transit)  $default,) {final _that = this;
switch (_that) {
case _ConversationDetailResponse():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  ConversationSettingsResponse settings,  ConversationMessagePageResponse messages,  DateTime lastMessageAt,  DateTime createdAt,  DateTime? lastReadAt,  ConversationTransitResponse? transit)?  $default,) {final _that = this;
switch (_that) {
case _ConversationDetailResponse() when $default != null:
return $default(_that.id,_that.title,_that.settings,_that.messages,_that.lastMessageAt,_that.createdAt,_that.lastReadAt,_that.transit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ConversationDetailResponse implements ConversationDetailResponse {
  const _ConversationDetailResponse({required this.id, required this.title, required this.settings, required this.messages, required this.lastMessageAt, required this.createdAt, this.lastReadAt, this.transit});
  factory _ConversationDetailResponse.fromJson(Map<String, dynamic> json) => _$ConversationDetailResponseFromJson(json);

/// Stable backend conversation identifier.
@override final  String id;
/// Server-derived conversation title.
@override final  String title;
/// Immutable first-turn settings.
@override final  ConversationSettingsResponse settings;
/// Cursor-paginated messages.
@override final  ConversationMessagePageResponse messages;
/// Timestamp of the latest persisted message.
@override final  DateTime lastMessageAt;
/// Server-created Conversation timestamp.
@override final  DateTime createdAt;
/// Optional last-read timestamp.
@override final  DateTime? lastReadAt;
/// The Home transit the conversation was started from, under `transit`;
/// null for an ordinary conversation.
@override final  ConversationTransitResponse? transit;

/// Create a copy of ConversationDetailResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationDetailResponseCopyWith<_ConversationDetailResponse> get copyWith => __$ConversationDetailResponseCopyWithImpl<_ConversationDetailResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConversationDetailResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationDetailResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.settings, settings) || other.settings == settings)&&(identical(other.messages, messages) || other.messages == messages)&&(identical(other.lastMessageAt, lastMessageAt) || other.lastMessageAt == lastMessageAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.lastReadAt, lastReadAt) || other.lastReadAt == lastReadAt)&&(identical(other.transit, transit) || other.transit == transit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,settings,messages,lastMessageAt,createdAt,lastReadAt,transit);
}

@override
String toString() {
    return 'ConversationDetailResponse(id: $id, title: $title, settings: $settings, messages: $messages, lastMessageAt: $lastMessageAt, createdAt: $createdAt, lastReadAt: $lastReadAt, transit: $transit)';
}


}

/// @nodoc
abstract mixin class _$ConversationDetailResponseCopyWith<$Res> implements $ConversationDetailResponseCopyWith<$Res> {
  factory _$ConversationDetailResponseCopyWith(_ConversationDetailResponse value, $Res Function(_ConversationDetailResponse) _then) = __$ConversationDetailResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, ConversationSettingsResponse settings, ConversationMessagePageResponse messages, DateTime lastMessageAt, DateTime createdAt, DateTime? lastReadAt, ConversationTransitResponse? transit
});


@override $ConversationSettingsResponseCopyWith<$Res> get settings;@override $ConversationMessagePageResponseCopyWith<$Res> get messages;@override $ConversationTransitResponseCopyWith<$Res>? get transit;

}
/// @nodoc
class __$ConversationDetailResponseCopyWithImpl<$Res>
    implements _$ConversationDetailResponseCopyWith<$Res> {
  __$ConversationDetailResponseCopyWithImpl(this._self, this._then);

  final _ConversationDetailResponse _self;
  final $Res Function(_ConversationDetailResponse) _then;

/// Create a copy of ConversationDetailResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? settings = null,Object? messages = null,Object? lastMessageAt = null,Object? createdAt = null,Object? lastReadAt = freezed,Object? transit = freezed,}) {
  return _then(_ConversationDetailResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as ConversationSettingsResponse,messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as ConversationMessagePageResponse,lastMessageAt: null == lastMessageAt ? _self.lastMessageAt : lastMessageAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastReadAt: freezed == lastReadAt ? _self.lastReadAt : lastReadAt // ignore: cast_nullable_to_non_nullable
as DateTime?,transit: freezed == transit ? _self.transit : transit // ignore: cast_nullable_to_non_nullable
as ConversationTransitResponse?,
  ));
}

/// Create a copy of ConversationDetailResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationSettingsResponseCopyWith<$Res> get settings {
  
  return $ConversationSettingsResponseCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}/// Create a copy of ConversationDetailResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationMessagePageResponseCopyWith<$Res> get messages {
  
  return $ConversationMessagePageResponseCopyWith<$Res>(_self.messages, (value) {
    return _then(_self.copyWith(messages: value));
  });
}/// Create a copy of ConversationDetailResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationTransitResponseCopyWith<$Res>? get transit {
    if (_self.transit == null) {
    return null;
  }

  return $ConversationTransitResponseCopyWith<$Res>(_self.transit!, (value) {
    return _then(_self.copyWith(transit: value));
  });
}
}

// dart format on
