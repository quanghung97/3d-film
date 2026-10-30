// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'life_map_basic_info_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LifeMapSignInfoResponse {

/// Calculation system of the returned explanation.
 AstrologyMode get mode;/// Actual server-selected language, normally `vi` or `en`.
 String get language;/// Sign descriptions addressed by stable numeric IDs 1–12.
 List<LifeMapSignInfoItem> get items;
/// Create a copy of LifeMapSignInfoResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LifeMapSignInfoResponseCopyWith<LifeMapSignInfoResponse> get copyWith => _$LifeMapSignInfoResponseCopyWithImpl<LifeMapSignInfoResponse>(this as LifeMapSignInfoResponse, _$identity);

  /// Serializes this LifeMapSignInfoResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LifeMapSignInfoResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeMapSignInfoResponse&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.language, _this.language) || other.language == _this.language)&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LifeMapSignInfoResponse;
  return Object.hash(runtimeType,_this.mode,_this.language,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as LifeMapSignInfoResponse;
  return 'LifeMapSignInfoResponse(mode: ${_this.mode}, language: ${_this.language}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $LifeMapSignInfoResponseCopyWith<$Res>  {
  factory $LifeMapSignInfoResponseCopyWith(LifeMapSignInfoResponse value, $Res Function(LifeMapSignInfoResponse) _then) = _$LifeMapSignInfoResponseCopyWithImpl;
@useResult
$Res call({
 AstrologyMode mode, String language, List<LifeMapSignInfoItem> items
});




}
/// @nodoc
class _$LifeMapSignInfoResponseCopyWithImpl<$Res>
    implements $LifeMapSignInfoResponseCopyWith<$Res> {
  _$LifeMapSignInfoResponseCopyWithImpl(this._self, this._then);

  final LifeMapSignInfoResponse _self;
  final $Res Function(LifeMapSignInfoResponse) _then;

/// Create a copy of LifeMapSignInfoResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? language = null,Object? items = null,}) {
  return _then(LifeMapSignInfoResponse(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<LifeMapSignInfoItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [LifeMapSignInfoResponse].
extension LifeMapSignInfoResponsePatterns on LifeMapSignInfoResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LifeMapSignInfoResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LifeMapSignInfoResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LifeMapSignInfoResponse value)  $default,){
final _that = this;
switch (_that) {
case _LifeMapSignInfoResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LifeMapSignInfoResponse value)?  $default,){
final _that = this;
switch (_that) {
case _LifeMapSignInfoResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AstrologyMode mode,  String language,  List<LifeMapSignInfoItem> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LifeMapSignInfoResponse() when $default != null:
return $default(_that.mode,_that.language,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AstrologyMode mode,  String language,  List<LifeMapSignInfoItem> items)  $default,) {final _that = this;
switch (_that) {
case _LifeMapSignInfoResponse():
return $default(_that.mode,_that.language,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AstrologyMode mode,  String language,  List<LifeMapSignInfoItem> items)?  $default,) {final _that = this;
switch (_that) {
case _LifeMapSignInfoResponse() when $default != null:
return $default(_that.mode,_that.language,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LifeMapSignInfoResponse implements LifeMapSignInfoResponse {
  const _LifeMapSignInfoResponse({required this.mode, required this.language, required  List<LifeMapSignInfoItem> items}): _items = items;
  factory _LifeMapSignInfoResponse.fromJson(Map<String, dynamic> json) => _$LifeMapSignInfoResponseFromJson(json);

/// Calculation system of the returned explanation.
@override final  AstrologyMode mode;
/// Actual server-selected language, normally `vi` or `en`.
@override final  String language;
/// Sign descriptions addressed by stable numeric IDs 1–12.
 final  List<LifeMapSignInfoItem> _items;
/// Sign descriptions addressed by stable numeric IDs 1–12.
@override List<LifeMapSignInfoItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of LifeMapSignInfoResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LifeMapSignInfoResponseCopyWith<_LifeMapSignInfoResponse> get copyWith => __$LifeMapSignInfoResponseCopyWithImpl<_LifeMapSignInfoResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LifeMapSignInfoResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LifeMapSignInfoResponse&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.language, language) || other.language == language)&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mode,language,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'LifeMapSignInfoResponse(mode: $mode, language: $language, items: $items)';
}


}

/// @nodoc
abstract mixin class _$LifeMapSignInfoResponseCopyWith<$Res> implements $LifeMapSignInfoResponseCopyWith<$Res> {
  factory _$LifeMapSignInfoResponseCopyWith(_LifeMapSignInfoResponse value, $Res Function(_LifeMapSignInfoResponse) _then) = __$LifeMapSignInfoResponseCopyWithImpl;
@override @useResult
$Res call({
 AstrologyMode mode, String language, List<LifeMapSignInfoItem> items
});




}
/// @nodoc
class __$LifeMapSignInfoResponseCopyWithImpl<$Res>
    implements _$LifeMapSignInfoResponseCopyWith<$Res> {
  __$LifeMapSignInfoResponseCopyWithImpl(this._self, this._then);

  final _LifeMapSignInfoResponse _self;
  final $Res Function(_LifeMapSignInfoResponse) _then;

/// Create a copy of LifeMapSignInfoResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? language = null,Object? items = null,}) {
  return _then(_LifeMapSignInfoResponse(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<LifeMapSignInfoItem>,
  ));
}


}


/// @nodoc
mixin _$LifeMapSignInfoItem {

/// Numeric Aries=1 through Pisces=12; unknown values map to `unknown`.
@BasicInfoSignIdConverter() ZodiacSign get id;/// Localized catalog name, not a chart placement.
 String get name;/// Complete server-authored sign overview prose.
 String get meaning;
/// Create a copy of LifeMapSignInfoItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LifeMapSignInfoItemCopyWith<LifeMapSignInfoItem> get copyWith => _$LifeMapSignInfoItemCopyWithImpl<LifeMapSignInfoItem>(this as LifeMapSignInfoItem, _$identity);

  /// Serializes this LifeMapSignInfoItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LifeMapSignInfoItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeMapSignInfoItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.meaning, _this.meaning) || other.meaning == _this.meaning));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LifeMapSignInfoItem;
  return Object.hash(runtimeType,_this.id,_this.name,_this.meaning);
}

@override
String toString() {
  final _this = this as LifeMapSignInfoItem;
  return 'LifeMapSignInfoItem(id: ${_this.id}, name: ${_this.name}, meaning: ${_this.meaning})';
}


}

/// @nodoc
abstract mixin class $LifeMapSignInfoItemCopyWith<$Res>  {
  factory $LifeMapSignInfoItemCopyWith(LifeMapSignInfoItem value, $Res Function(LifeMapSignInfoItem) _then) = _$LifeMapSignInfoItemCopyWithImpl;
@useResult
$Res call({
@BasicInfoSignIdConverter() ZodiacSign id, String name, String meaning
});




}
/// @nodoc
class _$LifeMapSignInfoItemCopyWithImpl<$Res>
    implements $LifeMapSignInfoItemCopyWith<$Res> {
  _$LifeMapSignInfoItemCopyWithImpl(this._self, this._then);

  final LifeMapSignInfoItem _self;
  final $Res Function(LifeMapSignInfoItem) _then;

/// Create a copy of LifeMapSignInfoItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? meaning = null,}) {
  return _then(LifeMapSignInfoItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as ZodiacSign,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,meaning: null == meaning ? _self.meaning : meaning // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LifeMapSignInfoItem].
extension LifeMapSignInfoItemPatterns on LifeMapSignInfoItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LifeMapSignInfoItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LifeMapSignInfoItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LifeMapSignInfoItem value)  $default,){
final _that = this;
switch (_that) {
case _LifeMapSignInfoItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LifeMapSignInfoItem value)?  $default,){
final _that = this;
switch (_that) {
case _LifeMapSignInfoItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@BasicInfoSignIdConverter()  ZodiacSign id,  String name,  String meaning)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LifeMapSignInfoItem() when $default != null:
return $default(_that.id,_that.name,_that.meaning);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@BasicInfoSignIdConverter()  ZodiacSign id,  String name,  String meaning)  $default,) {final _that = this;
switch (_that) {
case _LifeMapSignInfoItem():
return $default(_that.id,_that.name,_that.meaning);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@BasicInfoSignIdConverter()  ZodiacSign id,  String name,  String meaning)?  $default,) {final _that = this;
switch (_that) {
case _LifeMapSignInfoItem() when $default != null:
return $default(_that.id,_that.name,_that.meaning);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LifeMapSignInfoItem implements LifeMapSignInfoItem {
  const _LifeMapSignInfoItem({@BasicInfoSignIdConverter() required this.id, required this.name, required this.meaning});
  factory _LifeMapSignInfoItem.fromJson(Map<String, dynamic> json) => _$LifeMapSignInfoItemFromJson(json);

/// Numeric Aries=1 through Pisces=12; unknown values map to `unknown`.
@override@BasicInfoSignIdConverter() final  ZodiacSign id;
/// Localized catalog name, not a chart placement.
@override final  String name;
/// Complete server-authored sign overview prose.
@override final  String meaning;

/// Create a copy of LifeMapSignInfoItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LifeMapSignInfoItemCopyWith<_LifeMapSignInfoItem> get copyWith => __$LifeMapSignInfoItemCopyWithImpl<_LifeMapSignInfoItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LifeMapSignInfoItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LifeMapSignInfoItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.meaning, meaning) || other.meaning == meaning));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,meaning);
}

@override
String toString() {
    return 'LifeMapSignInfoItem(id: $id, name: $name, meaning: $meaning)';
}


}

/// @nodoc
abstract mixin class _$LifeMapSignInfoItemCopyWith<$Res> implements $LifeMapSignInfoItemCopyWith<$Res> {
  factory _$LifeMapSignInfoItemCopyWith(_LifeMapSignInfoItem value, $Res Function(_LifeMapSignInfoItem) _then) = __$LifeMapSignInfoItemCopyWithImpl;
@override @useResult
$Res call({
@BasicInfoSignIdConverter() ZodiacSign id, String name, String meaning
});




}
/// @nodoc
class __$LifeMapSignInfoItemCopyWithImpl<$Res>
    implements _$LifeMapSignInfoItemCopyWith<$Res> {
  __$LifeMapSignInfoItemCopyWithImpl(this._self, this._then);

  final _LifeMapSignInfoItem _self;
  final $Res Function(_LifeMapSignInfoItem) _then;

/// Create a copy of LifeMapSignInfoItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? meaning = null,}) {
  return _then(_LifeMapSignInfoItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as ZodiacSign,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,meaning: null == meaning ? _self.meaning : meaning // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$LifeMapHouseInfoResponse {

/// Astrology system the texts describe.
 AstrologyMode get mode;/// Language code the backend served (`en` or `vi`).
 String get language;/// One entry per house.
 List<LifeMapHouseInfoItem> get items;
/// Create a copy of LifeMapHouseInfoResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LifeMapHouseInfoResponseCopyWith<LifeMapHouseInfoResponse> get copyWith => _$LifeMapHouseInfoResponseCopyWithImpl<LifeMapHouseInfoResponse>(this as LifeMapHouseInfoResponse, _$identity);

  /// Serializes this LifeMapHouseInfoResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LifeMapHouseInfoResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeMapHouseInfoResponse&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.language, _this.language) || other.language == _this.language)&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LifeMapHouseInfoResponse;
  return Object.hash(runtimeType,_this.mode,_this.language,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as LifeMapHouseInfoResponse;
  return 'LifeMapHouseInfoResponse(mode: ${_this.mode}, language: ${_this.language}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $LifeMapHouseInfoResponseCopyWith<$Res>  {
  factory $LifeMapHouseInfoResponseCopyWith(LifeMapHouseInfoResponse value, $Res Function(LifeMapHouseInfoResponse) _then) = _$LifeMapHouseInfoResponseCopyWithImpl;
@useResult
$Res call({
 AstrologyMode mode, String language, List<LifeMapHouseInfoItem> items
});




}
/// @nodoc
class _$LifeMapHouseInfoResponseCopyWithImpl<$Res>
    implements $LifeMapHouseInfoResponseCopyWith<$Res> {
  _$LifeMapHouseInfoResponseCopyWithImpl(this._self, this._then);

  final LifeMapHouseInfoResponse _self;
  final $Res Function(LifeMapHouseInfoResponse) _then;

/// Create a copy of LifeMapHouseInfoResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? language = null,Object? items = null,}) {
  return _then(LifeMapHouseInfoResponse(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<LifeMapHouseInfoItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [LifeMapHouseInfoResponse].
extension LifeMapHouseInfoResponsePatterns on LifeMapHouseInfoResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LifeMapHouseInfoResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LifeMapHouseInfoResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LifeMapHouseInfoResponse value)  $default,){
final _that = this;
switch (_that) {
case _LifeMapHouseInfoResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LifeMapHouseInfoResponse value)?  $default,){
final _that = this;
switch (_that) {
case _LifeMapHouseInfoResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AstrologyMode mode,  String language,  List<LifeMapHouseInfoItem> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LifeMapHouseInfoResponse() when $default != null:
return $default(_that.mode,_that.language,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AstrologyMode mode,  String language,  List<LifeMapHouseInfoItem> items)  $default,) {final _that = this;
switch (_that) {
case _LifeMapHouseInfoResponse():
return $default(_that.mode,_that.language,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AstrologyMode mode,  String language,  List<LifeMapHouseInfoItem> items)?  $default,) {final _that = this;
switch (_that) {
case _LifeMapHouseInfoResponse() when $default != null:
return $default(_that.mode,_that.language,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LifeMapHouseInfoResponse implements LifeMapHouseInfoResponse {
  const _LifeMapHouseInfoResponse({required this.mode, required this.language, required  List<LifeMapHouseInfoItem> items}): _items = items;
  factory _LifeMapHouseInfoResponse.fromJson(Map<String, dynamic> json) => _$LifeMapHouseInfoResponseFromJson(json);

/// Astrology system the texts describe.
@override final  AstrologyMode mode;
/// Language code the backend served (`en` or `vi`).
@override final  String language;
/// One entry per house.
 final  List<LifeMapHouseInfoItem> _items;
/// One entry per house.
@override List<LifeMapHouseInfoItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of LifeMapHouseInfoResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LifeMapHouseInfoResponseCopyWith<_LifeMapHouseInfoResponse> get copyWith => __$LifeMapHouseInfoResponseCopyWithImpl<_LifeMapHouseInfoResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LifeMapHouseInfoResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LifeMapHouseInfoResponse&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.language, language) || other.language == language)&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mode,language,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'LifeMapHouseInfoResponse(mode: $mode, language: $language, items: $items)';
}


}

/// @nodoc
abstract mixin class _$LifeMapHouseInfoResponseCopyWith<$Res> implements $LifeMapHouseInfoResponseCopyWith<$Res> {
  factory _$LifeMapHouseInfoResponseCopyWith(_LifeMapHouseInfoResponse value, $Res Function(_LifeMapHouseInfoResponse) _then) = __$LifeMapHouseInfoResponseCopyWithImpl;
@override @useResult
$Res call({
 AstrologyMode mode, String language, List<LifeMapHouseInfoItem> items
});




}
/// @nodoc
class __$LifeMapHouseInfoResponseCopyWithImpl<$Res>
    implements _$LifeMapHouseInfoResponseCopyWith<$Res> {
  __$LifeMapHouseInfoResponseCopyWithImpl(this._self, this._then);

  final _LifeMapHouseInfoResponse _self;
  final $Res Function(_LifeMapHouseInfoResponse) _then;

/// Create a copy of LifeMapHouseInfoResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? language = null,Object? items = null,}) {
  return _then(_LifeMapHouseInfoResponse(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<LifeMapHouseInfoItem>,
  ));
}


}


/// @nodoc
mixin _$LifeMapHouseInfoItem {

/// House number 1..12; other values decode to [AstrologyHouse.unknown].
@JsonKey(unknownEnumValue: AstrologyHouse.unknown) AstrologyHouse get id;/// Localized display name.
 String get name;/// Localized explanatory prose.
 String get meaning;
/// Create a copy of LifeMapHouseInfoItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LifeMapHouseInfoItemCopyWith<LifeMapHouseInfoItem> get copyWith => _$LifeMapHouseInfoItemCopyWithImpl<LifeMapHouseInfoItem>(this as LifeMapHouseInfoItem, _$identity);

  /// Serializes this LifeMapHouseInfoItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LifeMapHouseInfoItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeMapHouseInfoItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.meaning, _this.meaning) || other.meaning == _this.meaning));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LifeMapHouseInfoItem;
  return Object.hash(runtimeType,_this.id,_this.name,_this.meaning);
}

@override
String toString() {
  final _this = this as LifeMapHouseInfoItem;
  return 'LifeMapHouseInfoItem(id: ${_this.id}, name: ${_this.name}, meaning: ${_this.meaning})';
}


}

/// @nodoc
abstract mixin class $LifeMapHouseInfoItemCopyWith<$Res>  {
  factory $LifeMapHouseInfoItemCopyWith(LifeMapHouseInfoItem value, $Res Function(LifeMapHouseInfoItem) _then) = _$LifeMapHouseInfoItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: AstrologyHouse.unknown) AstrologyHouse id, String name, String meaning
});




}
/// @nodoc
class _$LifeMapHouseInfoItemCopyWithImpl<$Res>
    implements $LifeMapHouseInfoItemCopyWith<$Res> {
  _$LifeMapHouseInfoItemCopyWithImpl(this._self, this._then);

  final LifeMapHouseInfoItem _self;
  final $Res Function(LifeMapHouseInfoItem) _then;

/// Create a copy of LifeMapHouseInfoItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? meaning = null,}) {
  return _then(LifeMapHouseInfoItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as AstrologyHouse,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,meaning: null == meaning ? _self.meaning : meaning // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LifeMapHouseInfoItem].
extension LifeMapHouseInfoItemPatterns on LifeMapHouseInfoItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LifeMapHouseInfoItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LifeMapHouseInfoItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LifeMapHouseInfoItem value)  $default,){
final _that = this;
switch (_that) {
case _LifeMapHouseInfoItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LifeMapHouseInfoItem value)?  $default,){
final _that = this;
switch (_that) {
case _LifeMapHouseInfoItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: AstrologyHouse.unknown)  AstrologyHouse id,  String name,  String meaning)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LifeMapHouseInfoItem() when $default != null:
return $default(_that.id,_that.name,_that.meaning);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: AstrologyHouse.unknown)  AstrologyHouse id,  String name,  String meaning)  $default,) {final _that = this;
switch (_that) {
case _LifeMapHouseInfoItem():
return $default(_that.id,_that.name,_that.meaning);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: AstrologyHouse.unknown)  AstrologyHouse id,  String name,  String meaning)?  $default,) {final _that = this;
switch (_that) {
case _LifeMapHouseInfoItem() when $default != null:
return $default(_that.id,_that.name,_that.meaning);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LifeMapHouseInfoItem implements LifeMapHouseInfoItem {
  const _LifeMapHouseInfoItem({@JsonKey(unknownEnumValue: AstrologyHouse.unknown) required this.id, required this.name, required this.meaning});
  factory _LifeMapHouseInfoItem.fromJson(Map<String, dynamic> json) => _$LifeMapHouseInfoItemFromJson(json);

/// House number 1..12; other values decode to [AstrologyHouse.unknown].
@override@JsonKey(unknownEnumValue: AstrologyHouse.unknown) final  AstrologyHouse id;
/// Localized display name.
@override final  String name;
/// Localized explanatory prose.
@override final  String meaning;

/// Create a copy of LifeMapHouseInfoItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LifeMapHouseInfoItemCopyWith<_LifeMapHouseInfoItem> get copyWith => __$LifeMapHouseInfoItemCopyWithImpl<_LifeMapHouseInfoItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LifeMapHouseInfoItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LifeMapHouseInfoItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.meaning, meaning) || other.meaning == meaning));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,meaning);
}

@override
String toString() {
    return 'LifeMapHouseInfoItem(id: $id, name: $name, meaning: $meaning)';
}


}

/// @nodoc
abstract mixin class _$LifeMapHouseInfoItemCopyWith<$Res> implements $LifeMapHouseInfoItemCopyWith<$Res> {
  factory _$LifeMapHouseInfoItemCopyWith(_LifeMapHouseInfoItem value, $Res Function(_LifeMapHouseInfoItem) _then) = __$LifeMapHouseInfoItemCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: AstrologyHouse.unknown) AstrologyHouse id, String name, String meaning
});




}
/// @nodoc
class __$LifeMapHouseInfoItemCopyWithImpl<$Res>
    implements _$LifeMapHouseInfoItemCopyWith<$Res> {
  __$LifeMapHouseInfoItemCopyWithImpl(this._self, this._then);

  final _LifeMapHouseInfoItem _self;
  final $Res Function(_LifeMapHouseInfoItem) _then;

/// Create a copy of LifeMapHouseInfoItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? meaning = null,}) {
  return _then(_LifeMapHouseInfoItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as AstrologyHouse,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,meaning: null == meaning ? _self.meaning : meaning // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$LifeMapPlanetInfoResponse {

/// Astrology system the texts describe.
 AstrologyMode get mode;/// Language code the backend served (`en` or `vi`).
 String get language;/// One entry per planet.
 List<LifeMapPlanetInfoItem> get items;
/// Create a copy of LifeMapPlanetInfoResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LifeMapPlanetInfoResponseCopyWith<LifeMapPlanetInfoResponse> get copyWith => _$LifeMapPlanetInfoResponseCopyWithImpl<LifeMapPlanetInfoResponse>(this as LifeMapPlanetInfoResponse, _$identity);

  /// Serializes this LifeMapPlanetInfoResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LifeMapPlanetInfoResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeMapPlanetInfoResponse&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.language, _this.language) || other.language == _this.language)&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LifeMapPlanetInfoResponse;
  return Object.hash(runtimeType,_this.mode,_this.language,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as LifeMapPlanetInfoResponse;
  return 'LifeMapPlanetInfoResponse(mode: ${_this.mode}, language: ${_this.language}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $LifeMapPlanetInfoResponseCopyWith<$Res>  {
  factory $LifeMapPlanetInfoResponseCopyWith(LifeMapPlanetInfoResponse value, $Res Function(LifeMapPlanetInfoResponse) _then) = _$LifeMapPlanetInfoResponseCopyWithImpl;
@useResult
$Res call({
 AstrologyMode mode, String language, List<LifeMapPlanetInfoItem> items
});




}
/// @nodoc
class _$LifeMapPlanetInfoResponseCopyWithImpl<$Res>
    implements $LifeMapPlanetInfoResponseCopyWith<$Res> {
  _$LifeMapPlanetInfoResponseCopyWithImpl(this._self, this._then);

  final LifeMapPlanetInfoResponse _self;
  final $Res Function(LifeMapPlanetInfoResponse) _then;

/// Create a copy of LifeMapPlanetInfoResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? language = null,Object? items = null,}) {
  return _then(LifeMapPlanetInfoResponse(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<LifeMapPlanetInfoItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [LifeMapPlanetInfoResponse].
extension LifeMapPlanetInfoResponsePatterns on LifeMapPlanetInfoResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LifeMapPlanetInfoResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LifeMapPlanetInfoResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LifeMapPlanetInfoResponse value)  $default,){
final _that = this;
switch (_that) {
case _LifeMapPlanetInfoResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LifeMapPlanetInfoResponse value)?  $default,){
final _that = this;
switch (_that) {
case _LifeMapPlanetInfoResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AstrologyMode mode,  String language,  List<LifeMapPlanetInfoItem> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LifeMapPlanetInfoResponse() when $default != null:
return $default(_that.mode,_that.language,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AstrologyMode mode,  String language,  List<LifeMapPlanetInfoItem> items)  $default,) {final _that = this;
switch (_that) {
case _LifeMapPlanetInfoResponse():
return $default(_that.mode,_that.language,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AstrologyMode mode,  String language,  List<LifeMapPlanetInfoItem> items)?  $default,) {final _that = this;
switch (_that) {
case _LifeMapPlanetInfoResponse() when $default != null:
return $default(_that.mode,_that.language,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LifeMapPlanetInfoResponse implements LifeMapPlanetInfoResponse {
  const _LifeMapPlanetInfoResponse({required this.mode, required this.language, required  List<LifeMapPlanetInfoItem> items}): _items = items;
  factory _LifeMapPlanetInfoResponse.fromJson(Map<String, dynamic> json) => _$LifeMapPlanetInfoResponseFromJson(json);

/// Astrology system the texts describe.
@override final  AstrologyMode mode;
/// Language code the backend served (`en` or `vi`).
@override final  String language;
/// One entry per planet.
 final  List<LifeMapPlanetInfoItem> _items;
/// One entry per planet.
@override List<LifeMapPlanetInfoItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of LifeMapPlanetInfoResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LifeMapPlanetInfoResponseCopyWith<_LifeMapPlanetInfoResponse> get copyWith => __$LifeMapPlanetInfoResponseCopyWithImpl<_LifeMapPlanetInfoResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LifeMapPlanetInfoResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LifeMapPlanetInfoResponse&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.language, language) || other.language == language)&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mode,language,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'LifeMapPlanetInfoResponse(mode: $mode, language: $language, items: $items)';
}


}

/// @nodoc
abstract mixin class _$LifeMapPlanetInfoResponseCopyWith<$Res> implements $LifeMapPlanetInfoResponseCopyWith<$Res> {
  factory _$LifeMapPlanetInfoResponseCopyWith(_LifeMapPlanetInfoResponse value, $Res Function(_LifeMapPlanetInfoResponse) _then) = __$LifeMapPlanetInfoResponseCopyWithImpl;
@override @useResult
$Res call({
 AstrologyMode mode, String language, List<LifeMapPlanetInfoItem> items
});




}
/// @nodoc
class __$LifeMapPlanetInfoResponseCopyWithImpl<$Res>
    implements _$LifeMapPlanetInfoResponseCopyWith<$Res> {
  __$LifeMapPlanetInfoResponseCopyWithImpl(this._self, this._then);

  final _LifeMapPlanetInfoResponse _self;
  final $Res Function(_LifeMapPlanetInfoResponse) _then;

/// Create a copy of LifeMapPlanetInfoResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? language = null,Object? items = null,}) {
  return _then(_LifeMapPlanetInfoResponse(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<LifeMapPlanetInfoItem>,
  ));
}


}


/// @nodoc
mixin _$LifeMapPlanetInfoItem {

/// Lower-case planet id such as `sun` or `rahu`.
@BasicInfoPlanetIdConverter() AstrologyPlanet get id;/// Localized display name.
 String get name;/// Localized explanatory prose.
 String get meaning;
/// Create a copy of LifeMapPlanetInfoItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LifeMapPlanetInfoItemCopyWith<LifeMapPlanetInfoItem> get copyWith => _$LifeMapPlanetInfoItemCopyWithImpl<LifeMapPlanetInfoItem>(this as LifeMapPlanetInfoItem, _$identity);

  /// Serializes this LifeMapPlanetInfoItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LifeMapPlanetInfoItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeMapPlanetInfoItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.meaning, _this.meaning) || other.meaning == _this.meaning));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LifeMapPlanetInfoItem;
  return Object.hash(runtimeType,_this.id,_this.name,_this.meaning);
}

@override
String toString() {
  final _this = this as LifeMapPlanetInfoItem;
  return 'LifeMapPlanetInfoItem(id: ${_this.id}, name: ${_this.name}, meaning: ${_this.meaning})';
}


}

/// @nodoc
abstract mixin class $LifeMapPlanetInfoItemCopyWith<$Res>  {
  factory $LifeMapPlanetInfoItemCopyWith(LifeMapPlanetInfoItem value, $Res Function(LifeMapPlanetInfoItem) _then) = _$LifeMapPlanetInfoItemCopyWithImpl;
@useResult
$Res call({
@BasicInfoPlanetIdConverter() AstrologyPlanet id, String name, String meaning
});




}
/// @nodoc
class _$LifeMapPlanetInfoItemCopyWithImpl<$Res>
    implements $LifeMapPlanetInfoItemCopyWith<$Res> {
  _$LifeMapPlanetInfoItemCopyWithImpl(this._self, this._then);

  final LifeMapPlanetInfoItem _self;
  final $Res Function(LifeMapPlanetInfoItem) _then;

/// Create a copy of LifeMapPlanetInfoItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? meaning = null,}) {
  return _then(LifeMapPlanetInfoItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,meaning: null == meaning ? _self.meaning : meaning // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LifeMapPlanetInfoItem].
extension LifeMapPlanetInfoItemPatterns on LifeMapPlanetInfoItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LifeMapPlanetInfoItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LifeMapPlanetInfoItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LifeMapPlanetInfoItem value)  $default,){
final _that = this;
switch (_that) {
case _LifeMapPlanetInfoItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LifeMapPlanetInfoItem value)?  $default,){
final _that = this;
switch (_that) {
case _LifeMapPlanetInfoItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@BasicInfoPlanetIdConverter()  AstrologyPlanet id,  String name,  String meaning)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LifeMapPlanetInfoItem() when $default != null:
return $default(_that.id,_that.name,_that.meaning);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@BasicInfoPlanetIdConverter()  AstrologyPlanet id,  String name,  String meaning)  $default,) {final _that = this;
switch (_that) {
case _LifeMapPlanetInfoItem():
return $default(_that.id,_that.name,_that.meaning);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@BasicInfoPlanetIdConverter()  AstrologyPlanet id,  String name,  String meaning)?  $default,) {final _that = this;
switch (_that) {
case _LifeMapPlanetInfoItem() when $default != null:
return $default(_that.id,_that.name,_that.meaning);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LifeMapPlanetInfoItem implements LifeMapPlanetInfoItem {
  const _LifeMapPlanetInfoItem({@BasicInfoPlanetIdConverter() required this.id, required this.name, required this.meaning});
  factory _LifeMapPlanetInfoItem.fromJson(Map<String, dynamic> json) => _$LifeMapPlanetInfoItemFromJson(json);

/// Lower-case planet id such as `sun` or `rahu`.
@override@BasicInfoPlanetIdConverter() final  AstrologyPlanet id;
/// Localized display name.
@override final  String name;
/// Localized explanatory prose.
@override final  String meaning;

/// Create a copy of LifeMapPlanetInfoItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LifeMapPlanetInfoItemCopyWith<_LifeMapPlanetInfoItem> get copyWith => __$LifeMapPlanetInfoItemCopyWithImpl<_LifeMapPlanetInfoItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LifeMapPlanetInfoItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LifeMapPlanetInfoItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.meaning, meaning) || other.meaning == meaning));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,meaning);
}

@override
String toString() {
    return 'LifeMapPlanetInfoItem(id: $id, name: $name, meaning: $meaning)';
}


}

/// @nodoc
abstract mixin class _$LifeMapPlanetInfoItemCopyWith<$Res> implements $LifeMapPlanetInfoItemCopyWith<$Res> {
  factory _$LifeMapPlanetInfoItemCopyWith(_LifeMapPlanetInfoItem value, $Res Function(_LifeMapPlanetInfoItem) _then) = __$LifeMapPlanetInfoItemCopyWithImpl;
@override @useResult
$Res call({
@BasicInfoPlanetIdConverter() AstrologyPlanet id, String name, String meaning
});




}
/// @nodoc
class __$LifeMapPlanetInfoItemCopyWithImpl<$Res>
    implements _$LifeMapPlanetInfoItemCopyWith<$Res> {
  __$LifeMapPlanetInfoItemCopyWithImpl(this._self, this._then);

  final _LifeMapPlanetInfoItem _self;
  final $Res Function(_LifeMapPlanetInfoItem) _then;

/// Create a copy of LifeMapPlanetInfoItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? meaning = null,}) {
  return _then(_LifeMapPlanetInfoItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,meaning: null == meaning ? _self.meaning : meaning // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
