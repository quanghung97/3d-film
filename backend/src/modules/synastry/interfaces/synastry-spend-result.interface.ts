import { SynastryWallet } from '../entities/synastry-wallet.entity';

/**
 * Result of `SynastryWalletService.spend()` — which wallet was touched, and
 * whether the turn drew from the free bucket (wallet) or the paid bucket
 * (the entitlement balance). `paidTurn` must be persisted on the created
 * `SynastryTurn` so a later refund credits the correct bucket back.
 */
export interface SynastrySpendResult {
  wallet: SynastryWallet;
  paidTurn: boolean;
  paidLineageId?: string;
}
