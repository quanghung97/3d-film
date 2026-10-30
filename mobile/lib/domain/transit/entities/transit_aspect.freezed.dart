// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transit_aspect.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransitAspect {

/// The partner's identity for this pair and aspect. Stable per cycle, but
/// the same pair recurs across windows — address rows by [identityKey].
 String? get pairKey;/// The planet casting the aspect.
 AstrologyPlanet? get aspectingPlanet;/// The planet receiving it.
 AstrologyPlanet? get aspectedPlanet;/// The sign [aspectingPlanet] occupies.
 ZodiacSign? get aspectingSign;/// The sign [aspectedPlanet] occupies.
 ZodiacSign? get aspectedSign;/// The whole-sign Drishti house, 1–12. The structured form of the
/// partner's `aspectType` prose, and what the Vedic headline renders.
 int? get aspectHouse;/// The Western wording for the same fact, derived by the backend from
/// [aspectHouse]. Not a longitude-based calculation — see the enum.
 WesternEquivalentAspectType? get westernEquivalentAspectType;/// Whether [aspectingPlanet] is retrograde, shown as `℞`.
 bool? get aspectingRetrograde;/// Whether [aspectedPlanet] is retrograde, shown as `℞`.
 bool? get aspectedRetrograde;/// When the aspect comes into range, in device-local time; null if unknown.
 DateTime? get entryAt;/// The exact Drishti moment, in device-local time. Western mode labels
/// this "Peak" rather than "Exact", because it is not the exact moment of
/// a degree-based Western aspect. Null if unknown.
 DateTime? get exactAt;/// When the aspect passes out of range, in device-local time; null while
/// no exit time is known.
 DateTime? get exitAt;/// Optional Markdown description supplied by the transit feed.
 String? get description;
/// Create a copy of TransitAspect
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitAspectCopyWith<TransitAspect> get copyWith => _$TransitAspectCopyWithImpl<TransitAspect>(this as TransitAspect, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransitAspect;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitAspect&&(identical(other.pairKey, _this.pairKey) || other.pairKey == _this.pairKey)&&(identical(other.aspectingPlanet, _this.aspectingPlanet) || other.aspectingPlanet == _this.aspectingPlanet)&&(identical(other.aspectedPlanet, _this.aspectedPlanet) || other.aspectedPlanet == _this.aspectedPlanet)&&(identical(other.aspectingSign, _this.aspectingSign) || other.aspectingSign == _this.aspectingSign)&&(identical(other.aspectedSign, _this.aspectedSign) || other.aspectedSign == _this.aspectedSign)&&(identical(other.aspectHouse, _this.aspectHouse) || other.aspectHouse == _this.aspectHouse)&&(identical(other.westernEquivalentAspectType, _this.westernEquivalentAspectType) || other.westernEquivalentAspectType == _this.westernEquivalentAspectType)&&(identical(other.aspectingRetrograde, _this.aspectingRetrograde) || other.aspectingRetrograde == _this.aspectingRetrograde)&&(identical(other.aspectedRetrograde, _this.aspectedRetrograde) || other.aspectedRetrograde == _this.aspectedRetrograde)&&(identical(other.entryAt, _this.entryAt) || other.entryAt == _this.entryAt)&&(identical(other.exactAt, _this.exactAt) || other.exactAt == _this.exactAt)&&(identical(other.exitAt, _this.exitAt) || other.exitAt == _this.exitAt)&&(identical(other.description, _this.description) || other.description == _this.description));
}


@override
int get hashCode {
  final _this = this as TransitAspect;
  return Object.hash(runtimeType,_this.pairKey,_this.aspectingPlanet,_this.aspectedPlanet,_this.aspectingSign,_this.aspectedSign,_this.aspectHouse,_this.westernEquivalentAspectType,_this.aspectingRetrograde,_this.aspectedRetrograde,_this.entryAt,_this.exactAt,_this.exitAt,_this.description);
}

@override
String toString() {
  final _this = this as TransitAspect;
  return 'TransitAspect(pairKey: ${_this.pairKey}, aspectingPlanet: ${_this.aspectingPlanet}, aspectedPlanet: ${_this.aspectedPlanet}, aspectingSign: ${_this.aspectingSign}, aspectedSign: ${_this.aspectedSign}, aspectHouse: ${_this.aspectHouse}, westernEquivalentAspectType: ${_this.westernEquivalentAspectType}, aspectingRetrograde: ${_this.aspectingRetrograde}, aspectedRetrograde: ${_this.aspectedRetrograde}, entryAt: ${_this.entryAt}, exactAt: ${_this.exactAt}, exitAt: ${_this.exitAt}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $TransitAspectCopyWith<$Res>  {
  factory $TransitAspectCopyWith(TransitAspect value, $Res Function(TransitAspect) _then) = _$TransitAspectCopyWithImpl;
@useResult
$Res call({
 String? pairKey, AstrologyPlanet? aspectingPlanet, AstrologyPlanet? aspectedPlanet, ZodiacSign? aspectingSign, ZodiacSign? aspectedSign, int? aspectHouse, WesternEquivalentAspectType? westernEquivalentAspectType, bool? aspectingRetrograde, bool? aspectedRetrograde, DateTime? entryAt, DateTime? exactAt, DateTime? exitAt, String? description
});




}
/// @nodoc
class _$TransitAspectCopyWithImpl<$Res>
    implements $TransitAspectCopyWith<$Res> {
  _$TransitAspectCopyWithImpl(this._self, this._then);

  final TransitAspect _self;
  final $Res Function(TransitAspect) _then;

/// Create a copy of TransitAspect
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pairKey = freezed,Object? aspectingPlanet = freezed,Object? aspectedPlanet = freezed,Object? aspectingSign = freezed,Object? aspectedSign = freezed,Object? aspectHouse = freezed,Object? westernEquivalentAspectType = freezed,Object? aspectingRetrograde = freezed,Object? aspectedRetrograde = freezed,Object? entryAt = freezed,Object? exactAt = freezed,Object? exitAt = freezed,Object? description = freezed,}) {
  return _then(TransitAspect(
pairKey: freezed == pairKey ? _self.pairKey : pairKey // ignore: cast_nullable_to_non_nullable
as String?,aspectingPlanet: freezed == aspectingPlanet ? _self.aspectingPlanet : aspectingPlanet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,aspectedPlanet: freezed == aspectedPlanet ? _self.aspectedPlanet : aspectedPlanet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,aspectingSign: freezed == aspectingSign ? _self.aspectingSign : aspectingSign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,aspectedSign: freezed == aspectedSign ? _self.aspectedSign : aspectedSign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,aspectHouse: freezed == aspectHouse ? _self.aspectHouse : aspectHouse // ignore: cast_nullable_to_non_nullable
as int?,westernEquivalentAspectType: freezed == westernEquivalentAspectType ? _self.westernEquivalentAspectType : westernEquivalentAspectType // ignore: cast_nullable_to_non_nullable
as WesternEquivalentAspectType?,aspectingRetrograde: freezed == aspectingRetrograde ? _self.aspectingRetrograde : aspectingRetrograde // ignore: cast_nullable_to_non_nullable
as bool?,aspectedRetrograde: freezed == aspectedRetrograde ? _self.aspectedRetrograde : aspectedRetrograde // ignore: cast_nullable_to_non_nullable
as bool?,entryAt: freezed == entryAt ? _self.entryAt : entryAt // ignore: cast_nullable_to_non_nullable
as DateTime?,exactAt: freezed == exactAt ? _self.exactAt : exactAt // ignore: cast_nullable_to_non_nullable
as DateTime?,exitAt: freezed == exitAt ? _self.exitAt : exitAt // ignore: cast_nullable_to_non_nullable
as DateTime?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TransitAspect].
extension TransitAspectPatterns on TransitAspect {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransitAspect value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransitAspect() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransitAspect value)  $default,){
final _that = this;
switch (_that) {
case _TransitAspect():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransitAspect value)?  $default,){
final _that = this;
switch (_that) {
case _TransitAspect() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? pairKey,  AstrologyPlanet? aspectingPlanet,  AstrologyPlanet? aspectedPlanet,  ZodiacSign? aspectingSign,  ZodiacSign? aspectedSign,  int? aspectHouse,  WesternEquivalentAspectType? westernEquivalentAspectType,  bool? aspectingRetrograde,  bool? aspectedRetrograde,  DateTime? entryAt,  DateTime? exactAt,  DateTime? exitAt,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransitAspect() when $default != null:
return $default(_that.pairKey,_that.aspectingPlanet,_that.aspectedPlanet,_that.aspectingSign,_that.aspectedSign,_that.aspectHouse,_that.westernEquivalentAspectType,_that.aspectingRetrograde,_that.aspectedRetrograde,_that.entryAt,_that.exactAt,_that.exitAt,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? pairKey,  AstrologyPlanet? aspectingPlanet,  AstrologyPlanet? aspectedPlanet,  ZodiacSign? aspectingSign,  ZodiacSign? aspectedSign,  int? aspectHouse,  WesternEquivalentAspectType? westernEquivalentAspectType,  bool? aspectingRetrograde,  bool? aspectedRetrograde,  DateTime? entryAt,  DateTime? exactAt,  DateTime? exitAt,  String? description)  $default,) {final _that = this;
switch (_that) {
case _TransitAspect():
return $default(_that.pairKey,_that.aspectingPlanet,_that.aspectedPlanet,_that.aspectingSign,_that.aspectedSign,_that.aspectHouse,_that.westernEquivalentAspectType,_that.aspectingRetrograde,_that.aspectedRetrograde,_that.entryAt,_that.exactAt,_that.exitAt,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? pairKey,  AstrologyPlanet? aspectingPlanet,  AstrologyPlanet? aspectedPlanet,  ZodiacSign? aspectingSign,  ZodiacSign? aspectedSign,  int? aspectHouse,  WesternEquivalentAspectType? westernEquivalentAspectType,  bool? aspectingRetrograde,  bool? aspectedRetrograde,  DateTime? entryAt,  DateTime? exactAt,  DateTime? exitAt,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _TransitAspect() when $default != null:
return $default(_that.pairKey,_that.aspectingPlanet,_that.aspectedPlanet,_that.aspectingSign,_that.aspectedSign,_that.aspectHouse,_that.westernEquivalentAspectType,_that.aspectingRetrograde,_that.aspectedRetrograde,_that.entryAt,_that.exactAt,_that.exitAt,_that.description);case _:
  return null;

}
}

}

/// @nodoc


class _TransitAspect extends TransitAspect {
  const _TransitAspect({this.pairKey, this.aspectingPlanet, this.aspectedPlanet, this.aspectingSign, this.aspectedSign, this.aspectHouse, this.westernEquivalentAspectType, this.aspectingRetrograde, this.aspectedRetrograde, this.entryAt, this.exactAt, this.exitAt, this.description}): super._();
  

/// The partner's identity for this pair and aspect. Stable per cycle, but
/// the same pair recurs across windows — address rows by [identityKey].
@override final  String? pairKey;
/// The planet casting the aspect.
@override final  AstrologyPlanet? aspectingPlanet;
/// The planet receiving it.
@override final  AstrologyPlanet? aspectedPlanet;
/// The sign [aspectingPlanet] occupies.
@override final  ZodiacSign? aspectingSign;
/// The sign [aspectedPlanet] occupies.
@override final  ZodiacSign? aspectedSign;
/// The whole-sign Drishti house, 1–12. The structured form of the
/// partner's `aspectType` prose, and what the Vedic headline renders.
@override final  int? aspectHouse;
/// The Western wording for the same fact, derived by the backend from
/// [aspectHouse]. Not a longitude-based calculation — see the enum.
@override final  WesternEquivalentAspectType? westernEquivalentAspectType;
/// Whether [aspectingPlanet] is retrograde, shown as `℞`.
@override final  bool? aspectingRetrograde;
/// Whether [aspectedPlanet] is retrograde, shown as `℞`.
@override final  bool? aspectedRetrograde;
/// When the aspect comes into range, in device-local time; null if unknown.
@override final  DateTime? entryAt;
/// The exact Drishti moment, in device-local time. Western mode labels
/// this "Peak" rather than "Exact", because it is not the exact moment of
/// a degree-based Western aspect. Null if unknown.
@override final  DateTime? exactAt;
/// When the aspect passes out of range, in device-local time; null while
/// no exit time is known.
@override final  DateTime? exitAt;
/// Optional Markdown description supplied by the transit feed.
@override final  String? description;

/// Create a copy of TransitAspect
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransitAspectCopyWith<_TransitAspect> get copyWith => __$TransitAspectCopyWithImpl<_TransitAspect>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitAspect&&(identical(other.pairKey, pairKey) || other.pairKey == pairKey)&&(identical(other.aspectingPlanet, aspectingPlanet) || other.aspectingPlanet == aspectingPlanet)&&(identical(other.aspectedPlanet, aspectedPlanet) || other.aspectedPlanet == aspectedPlanet)&&(identical(other.aspectingSign, aspectingSign) || other.aspectingSign == aspectingSign)&&(identical(other.aspectedSign, aspectedSign) || other.aspectedSign == aspectedSign)&&(identical(other.aspectHouse, aspectHouse) || other.aspectHouse == aspectHouse)&&(identical(other.westernEquivalentAspectType, westernEquivalentAspectType) || other.westernEquivalentAspectType == westernEquivalentAspectType)&&(identical(other.aspectingRetrograde, aspectingRetrograde) || other.aspectingRetrograde == aspectingRetrograde)&&(identical(other.aspectedRetrograde, aspectedRetrograde) || other.aspectedRetrograde == aspectedRetrograde)&&(identical(other.entryAt, entryAt) || other.entryAt == entryAt)&&(identical(other.exactAt, exactAt) || other.exactAt == exactAt)&&(identical(other.exitAt, exitAt) || other.exitAt == exitAt)&&(identical(other.description, description) || other.description == description));
}


@override
int get hashCode {
    return Object.hash(runtimeType,pairKey,aspectingPlanet,aspectedPlanet,aspectingSign,aspectedSign,aspectHouse,westernEquivalentAspectType,aspectingRetrograde,aspectedRetrograde,entryAt,exactAt,exitAt,description);
}

@override
String toString() {
    return 'TransitAspect(pairKey: $pairKey, aspectingPlanet: $aspectingPlanet, aspectedPlanet: $aspectedPlanet, aspectingSign: $aspectingSign, aspectedSign: $aspectedSign, aspectHouse: $aspectHouse, westernEquivalentAspectType: $westernEquivalentAspectType, aspectingRetrograde: $aspectingRetrograde, aspectedRetrograde: $aspectedRetrograde, entryAt: $entryAt, exactAt: $exactAt, exitAt: $exitAt, description: $description)';
}


}

/// @nodoc
abstract mixin class _$TransitAspectCopyWith<$Res> implements $TransitAspectCopyWith<$Res> {
  factory _$TransitAspectCopyWith(_TransitAspect value, $Res Function(_TransitAspect) _then) = __$TransitAspectCopyWithImpl;
@override @useResult
$Res call({
 String? pairKey, AstrologyPlanet? aspectingPlanet, AstrologyPlanet? aspectedPlanet, ZodiacSign? aspectingSign, ZodiacSign? aspectedSign, int? aspectHouse, WesternEquivalentAspectType? westernEquivalentAspectType, bool? aspectingRetrograde, bool? aspectedRetrograde, DateTime? entryAt, DateTime? exactAt, DateTime? exitAt, String? description
});




}
/// @nodoc
class __$TransitAspectCopyWithImpl<$Res>
    implements _$TransitAspectCopyWith<$Res> {
  __$TransitAspectCopyWithImpl(this._self, this._then);

  final _TransitAspect _self;
  final $Res Function(_TransitAspect) _then;

/// Create a copy of TransitAspect
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pairKey = freezed,Object? aspectingPlanet = freezed,Object? aspectedPlanet = freezed,Object? aspectingSign = freezed,Object? aspectedSign = freezed,Object? aspectHouse = freezed,Object? westernEquivalentAspectType = freezed,Object? aspectingRetrograde = freezed,Object? aspectedRetrograde = freezed,Object? entryAt = freezed,Object? exactAt = freezed,Object? exitAt = freezed,Object? description = freezed,}) {
  return _then(_TransitAspect(
pairKey: freezed == pairKey ? _self.pairKey : pairKey // ignore: cast_nullable_to_non_nullable
as String?,aspectingPlanet: freezed == aspectingPlanet ? _self.aspectingPlanet : aspectingPlanet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,aspectedPlanet: freezed == aspectedPlanet ? _self.aspectedPlanet : aspectedPlanet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,aspectingSign: freezed == aspectingSign ? _self.aspectingSign : aspectingSign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,aspectedSign: freezed == aspectedSign ? _self.aspectedSign : aspectedSign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,aspectHouse: freezed == aspectHouse ? _self.aspectHouse : aspectHouse // ignore: cast_nullable_to_non_nullable
as int?,westernEquivalentAspectType: freezed == westernEquivalentAspectType ? _self.westernEquivalentAspectType : westernEquivalentAspectType // ignore: cast_nullable_to_non_nullable
as WesternEquivalentAspectType?,aspectingRetrograde: freezed == aspectingRetrograde ? _self.aspectingRetrograde : aspectingRetrograde // ignore: cast_nullable_to_non_nullable
as bool?,aspectedRetrograde: freezed == aspectedRetrograde ? _self.aspectedRetrograde : aspectedRetrograde // ignore: cast_nullable_to_non_nullable
as bool?,entryAt: freezed == entryAt ? _self.entryAt : entryAt // ignore: cast_nullable_to_non_nullable
as DateTime?,exactAt: freezed == exactAt ? _self.exactAt : exactAt // ignore: cast_nullable_to_non_nullable
as DateTime?,exitAt: freezed == exitAt ? _self.exitAt : exitAt // ignore: cast_nullable_to_non_nullable
as DateTime?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
