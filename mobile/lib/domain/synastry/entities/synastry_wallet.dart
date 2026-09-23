import 'package:json_annotation/json_annotation.dart';

/// Synastry entitlements do not have a Lifetime tier.
enum SynastryTier {
  @JsonValue('free')
  free,
  @JsonValue('pro')
  pro,
}

/// Cap and balance controls displayed before submitting a reading.
final class SynastryWallet {
  const SynastryWallet({
    required this.turnsRemaining,
    required this.turnGrant,
    required this.profilesUsed,
    required this.profileCap,
    required this.tier,
    required this.canCreateProfile,
    required this.contentLocked,
    this.lastTopupAt,
  });

  final int turnsRemaining;
  final int turnGrant;
  final int profilesUsed;
  final int profileCap;
  final SynastryTier tier;
  final bool canCreateProfile;
  final bool contentLocked;
  final DateTime? lastTopupAt;
}
