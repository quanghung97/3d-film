import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { SynastryWallet } from '../entities/synastry-wallet.entity';
import { SynastryTier } from '../enums';

/** Current wallet pool state for a user. */
export class SynastryWalletDto {
  @ApiProperty()
  turnsRemaining!: number;

  @ApiProperty()
  turnGrant!: number;

  @ApiProperty()
  profilesUsed!: number;

  @ApiProperty()
  profileCap!: number;

  @ApiProperty({
    enum: SynastryTier,
    description:
      'Authorization-bearing wallet tier; clients reject unknown values instead of granting an allowance.',
  })
  tier!: SynastryTier;

  @ApiProperty()
  canCreateProfile!: boolean;

  @ApiProperty()
  contentLocked!: boolean;

  @ApiPropertyOptional()
  lastTopupAt?: Date;

  static fromEntity(
    w: SynastryWallet,
    tier: SynastryTier,
    turnGrant: number,
    profileCap: number,
    turnsRemaining: number,
    lastTopupAt?: Date,
  ): SynastryWalletDto {
    const d = new SynastryWalletDto();
    d.turnsRemaining = turnsRemaining;
    d.turnGrant = turnGrant;
    d.profilesUsed = w.profilesUsed;
    d.profileCap = profileCap;
    d.tier = tier;
    d.canCreateProfile = !w.contentLocked && w.profilesUsed < profileCap;
    d.contentLocked = w.contentLocked;
    d.lastTopupAt = lastTopupAt;
    return d;
  }
}
