// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pratyantardasha_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PratyantardashaResponse {

/// Computed periods in chronological order; wire spelling is
/// `pratyantardasas`.
 List<PratyantardashaItem> get pratyantardasas;
/// Create a copy of PratyantardashaResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PratyantardashaResponseCopyWith<PratyantardashaResponse> get copyWith => _$PratyantardashaResponseCopyWithImpl<PratyantardashaResponse>(this as PratyantardashaResponse, _$identity);

  /// Serializes this PratyantardashaResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PratyantardashaResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PratyantardashaResponse&&const DeepCollectionEquality().equals(other.pratyantardasas, _this.pratyantardasas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PratyantardashaResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.pratyantardasas));
}

@override
String toString() {
  final _this = this as PratyantardashaResponse;
  return 'PratyantardashaResponse(pratyantardasas: ${_this.pratyantardasas})';
}


}

/// @nodoc
abstract mixin class $PratyantardashaResponseCopyWith<$Res>  {
  factory $PratyantardashaResponseCopyWith(PratyantardashaResponse value, $Res Function(PratyantardashaResponse) _then) = _$PratyantardashaResponseCopyWithImpl;
@useResult
$Res call({
 List<PratyantardashaItem> pratyantardasas
});




}
/// @nodoc
class _$PratyantardashaResponseCopyWithImpl<$Res>
    implements $PratyantardashaResponseCopyWith<$Res> {
  _$PratyantardashaResponseCopyWithImpl(this._self, this._then);

  final PratyantardashaResponse _self;
  final $Res Function(PratyantardashaResponse) _then;

/// Create a copy of PratyantardashaResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pratyantardasas = null,}) {
  return _then(PratyantardashaResponse(
pratyantardasas: null == pratyantardasas ? _self.pratyantardasas : pratyantardasas // ignore: cast_nullable_to_non_nullable
as List<PratyantardashaItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [PratyantardashaResponse].
extension PratyantardashaResponsePatterns on PratyantardashaResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PratyantardashaResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PratyantardashaResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PratyantardashaResponse value)  $default,){
final _that = this;
switch (_that) {
case _PratyantardashaResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PratyantardashaResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PratyantardashaResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PratyantardashaItem> pratyantardasas)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PratyantardashaResponse() when $default != null:
return $default(_that.pratyantardasas);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PratyantardashaItem> pratyantardasas)  $default,) {final _that = this;
switch (_that) {
case _PratyantardashaResponse():
return $default(_that.pratyantardasas);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PratyantardashaItem> pratyantardasas)?  $default,) {final _that = this;
switch (_that) {
case _PratyantardashaResponse() when $default != null:
return $default(_that.pratyantardasas);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PratyantardashaResponse implements PratyantardashaResponse {
  const _PratyantardashaResponse({required  List<PratyantardashaItem> pratyantardasas}): _pratyantardasas = pratyantardasas;
  factory _PratyantardashaResponse.fromJson(Map<String, dynamic> json) => _$PratyantardashaResponseFromJson(json);

/// Computed periods in chronological order; wire spelling is
/// `pratyantardasas`.
 final  List<PratyantardashaItem> _pratyantardasas;
/// Computed periods in chronological order; wire spelling is
/// `pratyantardasas`.
@override List<PratyantardashaItem> get pratyantardasas {
  if (_pratyantardasas is EqualUnmodifiableListView) return _pratyantardasas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pratyantardasas);
}


/// Create a copy of PratyantardashaResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PratyantardashaResponseCopyWith<_PratyantardashaResponse> get copyWith => __$PratyantardashaResponseCopyWithImpl<_PratyantardashaResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PratyantardashaResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PratyantardashaResponse&&const DeepCollectionEquality().equals(other.pratyantardasas, _pratyantardasas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_pratyantardasas));
}

@override
String toString() {
    return 'PratyantardashaResponse(pratyantardasas: $pratyantardasas)';
}


}

/// @nodoc
abstract mixin class _$PratyantardashaResponseCopyWith<$Res> implements $PratyantardashaResponseCopyWith<$Res> {
  factory _$PratyantardashaResponseCopyWith(_PratyantardashaResponse value, $Res Function(_PratyantardashaResponse) _then) = __$PratyantardashaResponseCopyWithImpl;
@override @useResult
$Res call({
 List<PratyantardashaItem> pratyantardasas
});




}
/// @nodoc
class __$PratyantardashaResponseCopyWithImpl<$Res>
    implements _$PratyantardashaResponseCopyWith<$Res> {
  __$PratyantardashaResponseCopyWithImpl(this._self, this._then);

  final _PratyantardashaResponse _self;
  final $Res Function(_PratyantardashaResponse) _then;

/// Create a copy of PratyantardashaResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pratyantardasas = null,}) {
  return _then(_PratyantardashaResponse(
pratyantardasas: null == pratyantardasas ? _self._pratyantardasas : pratyantardasas // ignore: cast_nullable_to_non_nullable
as List<PratyantardashaItem>,
  ));
}


}


/// @nodoc
mixin _$PratyantardashaItem {

/// Ruling planet. The wire accepts the canonical names plus the "North
/// Node" and "South Node" aliases, which decode to Rahu and Ketu.
 AstrologyPlanet get planet;/// First day of the period as a `YYYY-MM-DD` calendar date.
 String get startDate;/// End of the period as a `YYYY-MM-DD` calendar date.
 String get endDate;/// Optional localized Markdown or plain text, keyed by language code.
/// Missing or null when the backend has no interpretation for this period.
 Map<String, String>? get meaning;
/// Create a copy of PratyantardashaItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PratyantardashaItemCopyWith<PratyantardashaItem> get copyWith => _$PratyantardashaItemCopyWithImpl<PratyantardashaItem>(this as PratyantardashaItem, _$identity);

  /// Serializes this PratyantardashaItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PratyantardashaItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PratyantardashaItem&&(identical(other.planet, _this.planet) || other.planet == _this.planet)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&const DeepCollectionEquality().equals(other.meaning, _this.meaning));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PratyantardashaItem;
  return Object.hash(runtimeType,_this.planet,_this.startDate,_this.endDate,const DeepCollectionEquality().hash(_this.meaning));
}

@override
String toString() {
  final _this = this as PratyantardashaItem;
  return 'PratyantardashaItem(planet: ${_this.planet}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, meaning: ${_this.meaning})';
}


}

/// @nodoc
abstract mixin class $PratyantardashaItemCopyWith<$Res>  {
  factory $PratyantardashaItemCopyWith(PratyantardashaItem value, $Res Function(PratyantardashaItem) _then) = _$PratyantardashaItemCopyWithImpl;
@useResult
$Res call({
 AstrologyPlanet planet, String startDate, String endDate, Map<String, String>? meaning
});




}
/// @nodoc
class _$PratyantardashaItemCopyWithImpl<$Res>
    implements $PratyantardashaItemCopyWith<$Res> {
  _$PratyantardashaItemCopyWithImpl(this._self, this._then);

  final PratyantardashaItem _self;
  final $Res Function(PratyantardashaItem) _then;

/// Create a copy of PratyantardashaItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? planet = null,Object? startDate = null,Object? endDate = null,Object? meaning = freezed,}) {
  return _then(PratyantardashaItem(
planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String,meaning: freezed == meaning ? _self.meaning : meaning // ignore: cast_nullable_to_non_nullable
as Map<String, String>?,
  ));
}

}


/// Adds pattern-matching-related methods to [PratyantardashaItem].
extension PratyantardashaItemPatterns on PratyantardashaItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PratyantardashaItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PratyantardashaItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PratyantardashaItem value)  $default,){
final _that = this;
switch (_that) {
case _PratyantardashaItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PratyantardashaItem value)?  $default,){
final _that = this;
switch (_that) {
case _PratyantardashaItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AstrologyPlanet planet,  String startDate,  String endDate,  Map<String, String>? meaning)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PratyantardashaItem() when $default != null:
return $default(_that.planet,_that.startDate,_that.endDate,_that.meaning);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AstrologyPlanet planet,  String startDate,  String endDate,  Map<String, String>? meaning)  $default,) {final _that = this;
switch (_that) {
case _PratyantardashaItem():
return $default(_that.planet,_that.startDate,_that.endDate,_that.meaning);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AstrologyPlanet planet,  String startDate,  String endDate,  Map<String, String>? meaning)?  $default,) {final _that = this;
switch (_that) {
case _PratyantardashaItem() when $default != null:
return $default(_that.planet,_that.startDate,_that.endDate,_that.meaning);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PratyantardashaItem implements PratyantardashaItem {
  const _PratyantardashaItem({required this.planet, required this.startDate, required this.endDate,  Map<String, String>? meaning}): _meaning = meaning;
  factory _PratyantardashaItem.fromJson(Map<String, dynamic> json) => _$PratyantardashaItemFromJson(json);

/// Ruling planet. The wire accepts the canonical names plus the "North
/// Node" and "South Node" aliases, which decode to Rahu and Ketu.
@override final  AstrologyPlanet planet;
/// First day of the period as a `YYYY-MM-DD` calendar date.
@override final  String startDate;
/// End of the period as a `YYYY-MM-DD` calendar date.
@override final  String endDate;
/// Optional localized Markdown or plain text, keyed by language code.
/// Missing or null when the backend has no interpretation for this period.
 final  Map<String, String>? _meaning;
/// Optional localized Markdown or plain text, keyed by language code.
/// Missing or null when the backend has no interpretation for this period.
@override Map<String, String>? get meaning {
  final value = _meaning;
  if (value == null) return null;
  if (_meaning is EqualUnmodifiableMapView) return _meaning;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of PratyantardashaItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PratyantardashaItemCopyWith<_PratyantardashaItem> get copyWith => __$PratyantardashaItemCopyWithImpl<_PratyantardashaItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PratyantardashaItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PratyantardashaItem&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&const DeepCollectionEquality().equals(other.meaning, _meaning));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,planet,startDate,endDate,const DeepCollectionEquality().hash(_meaning));
}

@override
String toString() {
    return 'PratyantardashaItem(planet: $planet, startDate: $startDate, endDate: $endDate, meaning: $meaning)';
}


}

/// @nodoc
abstract mixin class _$PratyantardashaItemCopyWith<$Res> implements $PratyantardashaItemCopyWith<$Res> {
  factory _$PratyantardashaItemCopyWith(_PratyantardashaItem value, $Res Function(_PratyantardashaItem) _then) = __$PratyantardashaItemCopyWithImpl;
@override @useResult
$Res call({
 AstrologyPlanet planet, String startDate, String endDate, Map<String, String>? meaning
});




}
/// @nodoc
class __$PratyantardashaItemCopyWithImpl<$Res>
    implements _$PratyantardashaItemCopyWith<$Res> {
  __$PratyantardashaItemCopyWithImpl(this._self, this._then);

  final _PratyantardashaItem _self;
  final $Res Function(_PratyantardashaItem) _then;

/// Create a copy of PratyantardashaItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? planet = null,Object? startDate = null,Object? endDate = null,Object? meaning = freezed,}) {
  return _then(_PratyantardashaItem(
planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String,meaning: freezed == meaning ? _self._meaning : meaning // ignore: cast_nullable_to_non_nullable
as Map<String, String>?,
  ));
}


}

// dart format on
