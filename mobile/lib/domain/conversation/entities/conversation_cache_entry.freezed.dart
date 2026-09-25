// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_cache_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConversationCacheEntry {

/// Backend conversation identifier.
 String get conversationId;/// Local cache write timestamp used only for diagnostics/eviction context.
 DateTime get updatedAt;/// Cached summary; null is allowed only for a temporary accepted seed.
 ConversationSummary? get summary;/// Cached detail metadata, when a server snapshot has been received.
 ConversationDetail? get detail;/// Chronological newest messages retained for this conversation.
 List<ConversationMessage> get messages;/// Opaque cursor for the next older page.
 String? get olderCursor;/// Whether the server reports another older page.
 bool get hasOlderMessages;/// Accepted command seed awaiting authoritative detail reconciliation.
 ConversationAcceptedSeed? get acceptedSeed;
/// Create a copy of ConversationCacheEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationCacheEntryCopyWith<ConversationCacheEntry> get copyWith => _$ConversationCacheEntryCopyWithImpl<ConversationCacheEntry>(this as ConversationCacheEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ConversationCacheEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationCacheEntry&&(identical(other.conversationId, _this.conversationId) || other.conversationId == _this.conversationId)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.detail, _this.detail) || other.detail == _this.detail)&&const DeepCollectionEquality().equals(other.messages, _this.messages)&&(identical(other.olderCursor, _this.olderCursor) || other.olderCursor == _this.olderCursor)&&(identical(other.hasOlderMessages, _this.hasOlderMessages) || other.hasOlderMessages == _this.hasOlderMessages)&&(identical(other.acceptedSeed, _this.acceptedSeed) || other.acceptedSeed == _this.acceptedSeed));
}


@override
int get hashCode {
  final _this = this as ConversationCacheEntry;
  return Object.hash(runtimeType,_this.conversationId,_this.updatedAt,_this.summary,_this.detail,const DeepCollectionEquality().hash(_this.messages),_this.olderCursor,_this.hasOlderMessages,_this.acceptedSeed);
}

@override
String toString() {
  final _this = this as ConversationCacheEntry;
  return 'ConversationCacheEntry(conversationId: ${_this.conversationId}, updatedAt: ${_this.updatedAt}, summary: ${_this.summary}, detail: ${_this.detail}, messages: ${_this.messages}, olderCursor: ${_this.olderCursor}, hasOlderMessages: ${_this.hasOlderMessages}, acceptedSeed: ${_this.acceptedSeed})';
}


}

/// @nodoc
abstract mixin class $ConversationCacheEntryCopyWith<$Res>  {
  factory $ConversationCacheEntryCopyWith(ConversationCacheEntry value, $Res Function(ConversationCacheEntry) _then) = _$ConversationCacheEntryCopyWithImpl;
@useResult
$Res call({
 String conversationId, DateTime updatedAt, ConversationSummary? summary, ConversationDetail? detail, List<ConversationMessage> messages, String? olderCursor, bool hasOlderMessages, ConversationAcceptedSeed? acceptedSeed
});


$ConversationSummaryCopyWith<$Res>? get summary;$ConversationDetailCopyWith<$Res>? get detail;$ConversationAcceptedSeedCopyWith<$Res>? get acceptedSeed;

}
/// @nodoc
class _$ConversationCacheEntryCopyWithImpl<$Res>
    implements $ConversationCacheEntryCopyWith<$Res> {
  _$ConversationCacheEntryCopyWithImpl(this._self, this._then);

  final ConversationCacheEntry _self;
  final $Res Function(ConversationCacheEntry) _then;

/// Create a copy of ConversationCacheEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? conversationId = null,Object? updatedAt = null,Object? summary = freezed,Object? detail = freezed,Object? messages = null,Object? olderCursor = freezed,Object? hasOlderMessages = null,Object? acceptedSeed = freezed,}) {
  return _then(ConversationCacheEntry(
conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as ConversationSummary?,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as ConversationDetail?,messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as List<ConversationMessage>,olderCursor: freezed == olderCursor ? _self.olderCursor : olderCursor // ignore: cast_nullable_to_non_nullable
as String?,hasOlderMessages: null == hasOlderMessages ? _self.hasOlderMessages : hasOlderMessages // ignore: cast_nullable_to_non_nullable
as bool,acceptedSeed: freezed == acceptedSeed ? _self.acceptedSeed : acceptedSeed // ignore: cast_nullable_to_non_nullable
as ConversationAcceptedSeed?,
  ));
}
/// Create a copy of ConversationCacheEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationSummaryCopyWith<$Res>? get summary {
    if (_self.summary == null) {
    return null;
  }

  return $ConversationSummaryCopyWith<$Res>(_self.summary!, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of ConversationCacheEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationDetailCopyWith<$Res>? get detail {
    if (_self.detail == null) {
    return null;
  }

  return $ConversationDetailCopyWith<$Res>(_self.detail!, (value) {
    return _then(_self.copyWith(detail: value));
  });
}/// Create a copy of ConversationCacheEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationAcceptedSeedCopyWith<$Res>? get acceptedSeed {
    if (_self.acceptedSeed == null) {
    return null;
  }

  return $ConversationAcceptedSeedCopyWith<$Res>(_self.acceptedSeed!, (value) {
    return _then(_self.copyWith(acceptedSeed: value));
  });
}
}


/// Adds pattern-matching-related methods to [ConversationCacheEntry].
extension ConversationCacheEntryPatterns on ConversationCacheEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationCacheEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationCacheEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationCacheEntry value)  $default,){
final _that = this;
switch (_that) {
case _ConversationCacheEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationCacheEntry value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationCacheEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String conversationId,  DateTime updatedAt,  ConversationSummary? summary,  ConversationDetail? detail,  List<ConversationMessage> messages,  String? olderCursor,  bool hasOlderMessages,  ConversationAcceptedSeed? acceptedSeed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationCacheEntry() when $default != null:
return $default(_that.conversationId,_that.updatedAt,_that.summary,_that.detail,_that.messages,_that.olderCursor,_that.hasOlderMessages,_that.acceptedSeed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String conversationId,  DateTime updatedAt,  ConversationSummary? summary,  ConversationDetail? detail,  List<ConversationMessage> messages,  String? olderCursor,  bool hasOlderMessages,  ConversationAcceptedSeed? acceptedSeed)  $default,) {final _that = this;
switch (_that) {
case _ConversationCacheEntry():
return $default(_that.conversationId,_that.updatedAt,_that.summary,_that.detail,_that.messages,_that.olderCursor,_that.hasOlderMessages,_that.acceptedSeed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String conversationId,  DateTime updatedAt,  ConversationSummary? summary,  ConversationDetail? detail,  List<ConversationMessage> messages,  String? olderCursor,  bool hasOlderMessages,  ConversationAcceptedSeed? acceptedSeed)?  $default,) {final _that = this;
switch (_that) {
case _ConversationCacheEntry() when $default != null:
return $default(_that.conversationId,_that.updatedAt,_that.summary,_that.detail,_that.messages,_that.olderCursor,_that.hasOlderMessages,_that.acceptedSeed);case _:
  return null;

}
}

}

/// @nodoc


class _ConversationCacheEntry implements ConversationCacheEntry {
  const _ConversationCacheEntry({required this.conversationId, required this.updatedAt, this.summary, this.detail,  List<ConversationMessage> messages = const <ConversationMessage>[], this.olderCursor, this.hasOlderMessages = false, this.acceptedSeed}): _messages = messages;
  

/// Backend conversation identifier.
@override final  String conversationId;
/// Local cache write timestamp used only for diagnostics/eviction context.
@override final  DateTime updatedAt;
/// Cached summary; null is allowed only for a temporary accepted seed.
@override final  ConversationSummary? summary;
/// Cached detail metadata, when a server snapshot has been received.
@override final  ConversationDetail? detail;
/// Chronological newest messages retained for this conversation.
 final  List<ConversationMessage> _messages;
/// Chronological newest messages retained for this conversation.
@override@JsonKey() List<ConversationMessage> get messages {
  if (_messages is EqualUnmodifiableListView) return _messages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_messages);
}

/// Opaque cursor for the next older page.
@override final  String? olderCursor;
/// Whether the server reports another older page.
@override@JsonKey() final  bool hasOlderMessages;
/// Accepted command seed awaiting authoritative detail reconciliation.
@override final  ConversationAcceptedSeed? acceptedSeed;

/// Create a copy of ConversationCacheEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationCacheEntryCopyWith<_ConversationCacheEntry> get copyWith => __$ConversationCacheEntryCopyWithImpl<_ConversationCacheEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationCacheEntry&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.detail, detail) || other.detail == detail)&&const DeepCollectionEquality().equals(other.messages, _messages)&&(identical(other.olderCursor, olderCursor) || other.olderCursor == olderCursor)&&(identical(other.hasOlderMessages, hasOlderMessages) || other.hasOlderMessages == hasOlderMessages)&&(identical(other.acceptedSeed, acceptedSeed) || other.acceptedSeed == acceptedSeed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,conversationId,updatedAt,summary,detail,const DeepCollectionEquality().hash(_messages),olderCursor,hasOlderMessages,acceptedSeed);
}

@override
String toString() {
    return 'ConversationCacheEntry(conversationId: $conversationId, updatedAt: $updatedAt, summary: $summary, detail: $detail, messages: $messages, olderCursor: $olderCursor, hasOlderMessages: $hasOlderMessages, acceptedSeed: $acceptedSeed)';
}


}

/// @nodoc
abstract mixin class _$ConversationCacheEntryCopyWith<$Res> implements $ConversationCacheEntryCopyWith<$Res> {
  factory _$ConversationCacheEntryCopyWith(_ConversationCacheEntry value, $Res Function(_ConversationCacheEntry) _then) = __$ConversationCacheEntryCopyWithImpl;
@override @useResult
$Res call({
 String conversationId, DateTime updatedAt, ConversationSummary? summary, ConversationDetail? detail, List<ConversationMessage> messages, String? olderCursor, bool hasOlderMessages, ConversationAcceptedSeed? acceptedSeed
});


@override $ConversationSummaryCopyWith<$Res>? get summary;@override $ConversationDetailCopyWith<$Res>? get detail;@override $ConversationAcceptedSeedCopyWith<$Res>? get acceptedSeed;

}
/// @nodoc
class __$ConversationCacheEntryCopyWithImpl<$Res>
    implements _$ConversationCacheEntryCopyWith<$Res> {
  __$ConversationCacheEntryCopyWithImpl(this._self, this._then);

  final _ConversationCacheEntry _self;
  final $Res Function(_ConversationCacheEntry) _then;

/// Create a copy of ConversationCacheEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? conversationId = null,Object? updatedAt = null,Object? summary = freezed,Object? detail = freezed,Object? messages = null,Object? olderCursor = freezed,Object? hasOlderMessages = null,Object? acceptedSeed = freezed,}) {
  return _then(_ConversationCacheEntry(
conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as ConversationSummary?,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as ConversationDetail?,messages: null == messages ? _self._messages : messages // ignore: cast_nullable_to_non_nullable
as List<ConversationMessage>,olderCursor: freezed == olderCursor ? _self.olderCursor : olderCursor // ignore: cast_nullable_to_non_nullable
as String?,hasOlderMessages: null == hasOlderMessages ? _self.hasOlderMessages : hasOlderMessages // ignore: cast_nullable_to_non_nullable
as bool,acceptedSeed: freezed == acceptedSeed ? _self.acceptedSeed : acceptedSeed // ignore: cast_nullable_to_non_nullable
as ConversationAcceptedSeed?,
  ));
}

/// Create a copy of ConversationCacheEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationSummaryCopyWith<$Res>? get summary {
    if (_self.summary == null) {
    return null;
  }

  return $ConversationSummaryCopyWith<$Res>(_self.summary!, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of ConversationCacheEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationDetailCopyWith<$Res>? get detail {
    if (_self.detail == null) {
    return null;
  }

  return $ConversationDetailCopyWith<$Res>(_self.detail!, (value) {
    return _then(_self.copyWith(detail: value));
  });
}/// Create a copy of ConversationCacheEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationAcceptedSeedCopyWith<$Res>? get acceptedSeed {
    if (_self.acceptedSeed == null) {
    return null;
  }

  return $ConversationAcceptedSeedCopyWith<$Res>(_self.acceptedSeed!, (value) {
    return _then(_self.copyWith(acceptedSeed: value));
  });
}
}

// dart format on
