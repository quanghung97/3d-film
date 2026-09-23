// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'synastry_wallet_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SynastryWalletResponse _$SynastryWalletResponseFromJson(
  Map<String, dynamic> json,
) => _SynastryWalletResponse(
  turnsRemaining: (json['turnsRemaining'] as num).toInt(),
  turnGrant: (json['turnGrant'] as num).toInt(),
  profilesUsed: (json['profilesUsed'] as num).toInt(),
  profileCap: (json['profileCap'] as num).toInt(),
  tier: $enumDecode(_$SynastryTierEnumMap, json['tier']),
  canCreateProfile: json['canCreateProfile'] as bool,
  contentLocked: json['contentLocked'] as bool,
  lastTopupAt: json['lastTopupAt'] == null
      ? null
      : DateTime.parse(json['lastTopupAt'] as String),
);

Map<String, dynamic> _$SynastryWalletResponseToJson(
  _SynastryWalletResponse instance,
) => <String, dynamic>{
  'turnsRemaining': instance.turnsRemaining,
  'turnGrant': instance.turnGrant,
  'profilesUsed': instance.profilesUsed,
  'profileCap': instance.profileCap,
  'tier': _$SynastryTierEnumMap[instance.tier]!,
  'canCreateProfile': instance.canCreateProfile,
  'contentLocked': instance.contentLocked,
  'lastTopupAt': instance.lastTopupAt?.toIso8601String(),
};

const _$SynastryTierEnumMap = {
  SynastryTier.free: 'free',
  SynastryTier.pro: 'pro',
};
