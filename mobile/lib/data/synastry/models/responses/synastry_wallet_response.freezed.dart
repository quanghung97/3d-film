// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'synastry_wallet_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SynastryWalletResponse {

/// Accumulated unspent turns, not capped by [turnGrant].
 int get turnsRemaining;/// Base allowance for this tier (Free 1, Pro 4).
 int get turnGrant;/// Number of saved partner profiles already used.
 int get profilesUsed;/// Tier-derived partner profile cap (Free 1, Pro 4).
 int get profileCap;/// Only `free` and `pro` are valid Synastry tiers; unknown values fail
/// closed instead of granting an allowance.
 SynastryTier get tier;/// Whether the backend will accept another partner profile.
 bool get canCreateProfile;/// Whether previous reading content is locked after entitlement loss.
 bool get contentLocked;/// Date of the last annual top-up, if any.
 DateTime? get lastTopupAt;
/// Create a copy of SynastryWalletResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryWalletResponseCopyWith<SynastryWalletResponse> get copyWith => _$SynastryWalletResponseCopyWithImpl<SynastryWalletResponse>(this as SynastryWalletResponse, _$identity);

  /// Serializes this SynastryWalletResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SynastryWalletResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryWalletResponse&&(identical(other.turnsRemaining, _this.turnsRemaining) || other.turnsRemaining == _this.turnsRemaining)&&(identical(other.turnGrant, _this.turnGrant) || other.turnGrant == _this.turnGrant)&&(identical(other.profilesUsed, _this.profilesUsed) || other.profilesUsed == _this.profilesUsed)&&(identical(other.profileCap, _this.profileCap) || other.profileCap == _this.profileCap)&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.canCreateProfile, _this.canCreateProfile) || other.canCreateProfile == _this.canCreateProfile)&&(identical(other.contentLocked, _this.contentLocked) || other.contentLocked == _this.contentLocked)&&(identical(other.lastTopupAt, _this.lastTopupAt) || other.lastTopupAt == _this.lastTopupAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SynastryWalletResponse;
  return Object.hash(runtimeType,_this.turnsRemaining,_this.turnGrant,_this.profilesUsed,_this.profileCap,_this.tier,_this.canCreateProfile,_this.contentLocked,_this.lastTopupAt);
}

@override
String toString() {
  final _this = this as SynastryWalletResponse;
  return 'SynastryWalletResponse(turnsRemaining: ${_this.turnsRemaining}, turnGrant: ${_this.turnGrant}, profilesUsed: ${_this.profilesUsed}, profileCap: ${_this.profileCap}, tier: ${_this.tier}, canCreateProfile: ${_this.canCreateProfile}, contentLocked: ${_this.contentLocked}, lastTopupAt: ${_this.lastTopupAt})';
}


}

/// @nodoc
abstract mixin class $SynastryWalletResponseCopyWith<$Res>  {
  factory $SynastryWalletResponseCopyWith(SynastryWalletResponse value, $Res Function(SynastryWalletResponse) _then) = _$SynastryWalletResponseCopyWithImpl;
@useResult
$Res call({
 int turnsRemaining, int turnGrant, int profilesUsed, int profileCap, SynastryTier tier, bool canCreateProfile, bool contentLocked, DateTime? lastTopupAt
});




}
/// @nodoc
class _$SynastryWalletResponseCopyWithImpl<$Res>
    implements $SynastryWalletResponseCopyWith<$Res> {
  _$SynastryWalletResponseCopyWithImpl(this._self, this._then);

  final SynastryWalletResponse _self;
  final $Res Function(SynastryWalletResponse) _then;

/// Create a copy of SynastryWalletResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? turnsRemaining = null,Object? turnGrant = null,Object? profilesUsed = null,Object? profileCap = null,Object? tier = null,Object? canCreateProfile = null,Object? contentLocked = null,Object? lastTopupAt = freezed,}) {
  return _then(SynastryWalletResponse(
turnsRemaining: null == turnsRemaining ? _self.turnsRemaining : turnsRemaining // ignore: cast_nullable_to_non_nullable
as int,turnGrant: null == turnGrant ? _self.turnGrant : turnGrant // ignore: cast_nullable_to_non_nullable
as int,profilesUsed: null == profilesUsed ? _self.profilesUsed : profilesUsed // ignore: cast_nullable_to_non_nullable
as int,profileCap: null == profileCap ? _self.profileCap : profileCap // ignore: cast_nullable_to_non_nullable
as int,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as SynastryTier,canCreateProfile: null == canCreateProfile ? _self.canCreateProfile : canCreateProfile // ignore: cast_nullable_to_non_nullable
as bool,contentLocked: null == contentLocked ? _self.contentLocked : contentLocked // ignore: cast_nullable_to_non_nullable
as bool,lastTopupAt: freezed == lastTopupAt ? _self.lastTopupAt : lastTopupAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [SynastryWalletResponse].
extension SynastryWalletResponsePatterns on SynastryWalletResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryWalletResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryWalletResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryWalletResponse value)  $default,){
final _that = this;
switch (_that) {
case _SynastryWalletResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryWalletResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryWalletResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int turnsRemaining,  int turnGrant,  int profilesUsed,  int profileCap,  SynastryTier tier,  bool canCreateProfile,  bool contentLocked,  DateTime? lastTopupAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryWalletResponse() when $default != null:
return $default(_that.turnsRemaining,_that.turnGrant,_that.profilesUsed,_that.profileCap,_that.tier,_that.canCreateProfile,_that.contentLocked,_that.lastTopupAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int turnsRemaining,  int turnGrant,  int profilesUsed,  int profileCap,  SynastryTier tier,  bool canCreateProfile,  bool contentLocked,  DateTime? lastTopupAt)  $default,) {final _that = this;
switch (_that) {
case _SynastryWalletResponse():
return $default(_that.turnsRemaining,_that.turnGrant,_that.profilesUsed,_that.profileCap,_that.tier,_that.canCreateProfile,_that.contentLocked,_that.lastTopupAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int turnsRemaining,  int turnGrant,  int profilesUsed,  int profileCap,  SynastryTier tier,  bool canCreateProfile,  bool contentLocked,  DateTime? lastTopupAt)?  $default,) {final _that = this;
switch (_that) {
case _SynastryWalletResponse() when $default != null:
return $default(_that.turnsRemaining,_that.turnGrant,_that.profilesUsed,_that.profileCap,_that.tier,_that.canCreateProfile,_that.contentLocked,_that.lastTopupAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SynastryWalletResponse implements SynastryWalletResponse {
  const _SynastryWalletResponse({required this.turnsRemaining, required this.turnGrant, required this.profilesUsed, required this.profileCap, required this.tier, required this.canCreateProfile, required this.contentLocked, this.lastTopupAt});
  factory _SynastryWalletResponse.fromJson(Map<String, dynamic> json) => _$SynastryWalletResponseFromJson(json);

/// Accumulated unspent turns, not capped by [turnGrant].
@override final  int turnsRemaining;
/// Base allowance for this tier (Free 1, Pro 4).
@override final  int turnGrant;
/// Number of saved partner profiles already used.
@override final  int profilesUsed;
/// Tier-derived partner profile cap (Free 1, Pro 4).
@override final  int profileCap;
/// Only `free` and `pro` are valid Synastry tiers; unknown values fail
/// closed instead of granting an allowance.
@override final  SynastryTier tier;
/// Whether the backend will accept another partner profile.
@override final  bool canCreateProfile;
/// Whether previous reading content is locked after entitlement loss.
@override final  bool contentLocked;
/// Date of the last annual top-up, if any.
@override final  DateTime? lastTopupAt;

/// Create a copy of SynastryWalletResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryWalletResponseCopyWith<_SynastryWalletResponse> get copyWith => __$SynastryWalletResponseCopyWithImpl<_SynastryWalletResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SynastryWalletResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryWalletResponse&&(identical(other.turnsRemaining, turnsRemaining) || other.turnsRemaining == turnsRemaining)&&(identical(other.turnGrant, turnGrant) || other.turnGrant == turnGrant)&&(identical(other.profilesUsed, profilesUsed) || other.profilesUsed == profilesUsed)&&(identical(other.profileCap, profileCap) || other.profileCap == profileCap)&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.canCreateProfile, canCreateProfile) || other.canCreateProfile == canCreateProfile)&&(identical(other.contentLocked, contentLocked) || other.contentLocked == contentLocked)&&(identical(other.lastTopupAt, lastTopupAt) || other.lastTopupAt == lastTopupAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,turnsRemaining,turnGrant,profilesUsed,profileCap,tier,canCreateProfile,contentLocked,lastTopupAt);
}

@override
String toString() {
    return 'SynastryWalletResponse(turnsRemaining: $turnsRemaining, turnGrant: $turnGrant, profilesUsed: $profilesUsed, profileCap: $profileCap, tier: $tier, canCreateProfile: $canCreateProfile, contentLocked: $contentLocked, lastTopupAt: $lastTopupAt)';
}


}

/// @nodoc
abstract mixin class _$SynastryWalletResponseCopyWith<$Res> implements $SynastryWalletResponseCopyWith<$Res> {
  factory _$SynastryWalletResponseCopyWith(_SynastryWalletResponse value, $Res Function(_SynastryWalletResponse) _then) = __$SynastryWalletResponseCopyWithImpl;
@override @useResult
$Res call({
 int turnsRemaining, int turnGrant, int profilesUsed, int profileCap, SynastryTier tier, bool canCreateProfile, bool contentLocked, DateTime? lastTopupAt
});




}
/// @nodoc
class __$SynastryWalletResponseCopyWithImpl<$Res>
    implements _$SynastryWalletResponseCopyWith<$Res> {
  __$SynastryWalletResponseCopyWithImpl(this._self, this._then);

  final _SynastryWalletResponse _self;
  final $Res Function(_SynastryWalletResponse) _then;

/// Create a copy of SynastryWalletResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? turnsRemaining = null,Object? turnGrant = null,Object? profilesUsed = null,Object? profileCap = null,Object? tier = null,Object? canCreateProfile = null,Object? contentLocked = null,Object? lastTopupAt = freezed,}) {
  return _then(_SynastryWalletResponse(
turnsRemaining: null == turnsRemaining ? _self.turnsRemaining : turnsRemaining // ignore: cast_nullable_to_non_nullable
as int,turnGrant: null == turnGrant ? _self.turnGrant : turnGrant // ignore: cast_nullable_to_non_nullable
as int,profilesUsed: null == profilesUsed ? _self.profilesUsed : profilesUsed // ignore: cast_nullable_to_non_nullable
as int,profileCap: null == profileCap ? _self.profileCap : profileCap // ignore: cast_nullable_to_non_nullable
as int,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as SynastryTier,canCreateProfile: null == canCreateProfile ? _self.canCreateProfile : canCreateProfile // ignore: cast_nullable_to_non_nullable
as bool,contentLocked: null == contentLocked ? _self.contentLocked : contentLocked // ignore: cast_nullable_to_non_nullable
as bool,lastTopupAt: freezed == lastTopupAt ? _self.lastTopupAt : lastTopupAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
