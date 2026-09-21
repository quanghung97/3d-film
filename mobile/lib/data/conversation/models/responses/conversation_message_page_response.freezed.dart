// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_message_page_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ConversationMessagePageResponse {

/// Messages returned in server response order.
 List<ConversationMessageResponse> get data;/// Cursor metadata for older-message pagination.
 ApiPaginationMeta get meta;
/// Create a copy of ConversationMessagePageResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationMessagePageResponseCopyWith<ConversationMessagePageResponse> get copyWith => _$ConversationMessagePageResponseCopyWithImpl<ConversationMessagePageResponse>(this as ConversationMessagePageResponse, _$identity);

  /// Serializes this ConversationMessagePageResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ConversationMessagePageResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationMessagePageResponse&&const DeepCollectionEquality().equals(other.data, _this.data)&&(identical(other.meta, _this.meta) || other.meta == _this.meta));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ConversationMessagePageResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.data),_this.meta);
}

@override
String toString() {
  final _this = this as ConversationMessagePageResponse;
  return 'ConversationMessagePageResponse(data: ${_this.data}, meta: ${_this.meta})';
}


}

/// @nodoc
abstract mixin class $ConversationMessagePageResponseCopyWith<$Res>  {
  factory $ConversationMessagePageResponseCopyWith(ConversationMessagePageResponse value, $Res Function(ConversationMessagePageResponse) _then) = _$ConversationMessagePageResponseCopyWithImpl;
@useResult
$Res call({
 List<ConversationMessageResponse> data, ApiPaginationMeta meta
});


$ApiPaginationMetaCopyWith<$Res> get meta;

}
/// @nodoc
class _$ConversationMessagePageResponseCopyWithImpl<$Res>
    implements $ConversationMessagePageResponseCopyWith<$Res> {
  _$ConversationMessagePageResponseCopyWithImpl(this._self, this._then);

  final ConversationMessagePageResponse _self;
  final $Res Function(ConversationMessagePageResponse) _then;

/// Create a copy of ConversationMessagePageResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = null,Object? meta = null,}) {
  return _then(ConversationMessagePageResponse(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<ConversationMessageResponse>,meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as ApiPaginationMeta,
  ));
}
/// Create a copy of ConversationMessagePageResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ApiPaginationMetaCopyWith<$Res> get meta {
  
  return $ApiPaginationMetaCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}
}


/// Adds pattern-matching-related methods to [ConversationMessagePageResponse].
extension ConversationMessagePageResponsePatterns on ConversationMessagePageResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationMessagePageResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationMessagePageResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationMessagePageResponse value)  $default,){
final _that = this;
switch (_that) {
case _ConversationMessagePageResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationMessagePageResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationMessagePageResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ConversationMessageResponse> data,  ApiPaginationMeta meta)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationMessagePageResponse() when $default != null:
return $default(_that.data,_that.meta);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ConversationMessageResponse> data,  ApiPaginationMeta meta)  $default,) {final _that = this;
switch (_that) {
case _ConversationMessagePageResponse():
return $default(_that.data,_that.meta);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ConversationMessageResponse> data,  ApiPaginationMeta meta)?  $default,) {final _that = this;
switch (_that) {
case _ConversationMessagePageResponse() when $default != null:
return $default(_that.data,_that.meta);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ConversationMessagePageResponse implements ConversationMessagePageResponse {
  const _ConversationMessagePageResponse({required  List<ConversationMessageResponse> data, required this.meta}): _data = data;
  factory _ConversationMessagePageResponse.fromJson(Map<String, dynamic> json) => _$ConversationMessagePageResponseFromJson(json);

/// Messages returned in server response order.
 final  List<ConversationMessageResponse> _data;
/// Messages returned in server response order.
@override List<ConversationMessageResponse> get data {
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_data);
}

/// Cursor metadata for older-message pagination.
@override final  ApiPaginationMeta meta;

/// Create a copy of ConversationMessagePageResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationMessagePageResponseCopyWith<_ConversationMessagePageResponse> get copyWith => __$ConversationMessagePageResponseCopyWithImpl<_ConversationMessagePageResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConversationMessagePageResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationMessagePageResponse&&const DeepCollectionEquality().equals(other.data, _data)&&(identical(other.meta, meta) || other.meta == meta));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_data),meta);
}

@override
String toString() {
    return 'ConversationMessagePageResponse(data: $data, meta: $meta)';
}


}

/// @nodoc
abstract mixin class _$ConversationMessagePageResponseCopyWith<$Res> implements $ConversationMessagePageResponseCopyWith<$Res> {
  factory _$ConversationMessagePageResponseCopyWith(_ConversationMessagePageResponse value, $Res Function(_ConversationMessagePageResponse) _then) = __$ConversationMessagePageResponseCopyWithImpl;
@override @useResult
$Res call({
 List<ConversationMessageResponse> data, ApiPaginationMeta meta
});


@override $ApiPaginationMetaCopyWith<$Res> get meta;

}
/// @nodoc
class __$ConversationMessagePageResponseCopyWithImpl<$Res>
    implements _$ConversationMessagePageResponseCopyWith<$Res> {
  __$ConversationMessagePageResponseCopyWithImpl(this._self, this._then);

  final _ConversationMessagePageResponse _self;
  final $Res Function(_ConversationMessagePageResponse) _then;

/// Create a copy of ConversationMessagePageResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,Object? meta = null,}) {
  return _then(_ConversationMessagePageResponse(
data: null == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<ConversationMessageResponse>,meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as ApiPaginationMeta,
  ));
}

/// Create a copy of ConversationMessagePageResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ApiPaginationMetaCopyWith<$Res> get meta {
  
  return $ApiPaginationMetaCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}
}

// dart format on
