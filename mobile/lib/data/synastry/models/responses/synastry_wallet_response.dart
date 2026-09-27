import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';

part 'synastry_wallet_response.freezed.dart';
part 'synastry_wallet_response.g.dart';

@freezed
abstract class SynastryWalletResponse with _$SynastryWalletResponse {
  const factory SynastryWalletResponse({
    /// Accumulated unspent turns, not capped by [turnGrant].
    required int turnsRemaining,

    /// Base allowance for this tier (Free 1, Pro 4).
    required int turnGrant,

    /// Number of saved partner profiles already used.
    required int profilesUsed,

    /// Tier-derived partner profile cap (Free 1, Pro 4).
    required int profileCap,

    /// Only `free` and `pro` are valid Synastry tiers; unknown values fail
    /// closed instead of granting an allowance.
    required SynastryTier tier,

    /// Whether the backend will accept another partner profile.
    required bool canCreateProfile,

    /// Whether previous reading content is locked after entitlement loss.
    required bool contentLocked,

    /// Date of the last annual top-up, if any.
    DateTime? lastTopupAt,
  }) = _SynastryWalletResponse;

  factory SynastryWalletResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryWalletResponseFromJson(json);
}

extension SynastryWalletResponseMapping on SynastryWalletResponse {
  SynastryWallet toEntity() => SynastryWallet(
    turnsRemaining: turnsRemaining,
    turnGrant: turnGrant,
    profilesUsed: profilesUsed,
    profileCap: profileCap,
    tier: tier,
    canCreateProfile: canCreateProfile,
    contentLocked: contentLocked,
    lastTopupAt: lastTopupAt,
  );
}
