import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { SynastryWallet } from '../entities/synastry-wallet.entity';

/** Current wallet pool state for a user. */
export class SynastryWalletDto {
  @ApiProperty()
  turnsRemaining!: number;

  @ApiProperty()
  profilesUsed!: number;

  @ApiProperty()
  contentLocked!: boolean;

  @ApiPropertyOptional()
  lastTopupAt?: Date;

  static fromEntity(w: SynastryWallet): SynastryWalletDto {
    const d = new SynastryWalletDto();
    d.turnsRemaining = w.turnsRemaining;
    d.profilesUsed = w.profilesUsed;
    d.contentLocked = w.contentLocked;
    d.lastTopupAt = w.lastTopupAt;
    return d;
  }
}
