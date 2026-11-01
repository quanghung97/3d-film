import {
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { SynastryWalletService } from './synastry-wallet.service';
import { SynastryTurn } from '../entities/synastry-turn.entity';
import { SynastryStreamEvent } from '../entities/synastry-stream-event.entity';
import { SynastryStreamEventKind, SynastryTurnStatus } from '../enums';
import { SynastryStreamEventDto } from '../dto';
import {
  SYNASTRY_STREAM_BATCH_SIZE,
  SYNASTRY_STREAM_POLL_INTERVAL_MS,
} from '../constants';

/**
 * Replays a SYNASTRY_TURN's narrative frames from PostgreSQL.
 *
 * Like `ConversationStreamService`, the generator is detached from the worker
 * that produces the frames: ending an HTTP response only stops this reader, it
 * never cancels the `synastry-reply` job.
 *
 * The stream may only open for a turn the caller already opened and that is
 * still unlocked:
 *
 *   - a sealed turn refuses — opening the envelope is `openTurn`'s job, and
 *     streaming around it would hand out the reading without the deliberate
 *     open the product (F-06) and the wallet both depend on;
 *   - a locked turn refuses — entitlement was lost after the fact;
 *   - any opened, unlocked turn is allowed to replay its persisted narrative
 *     frames; Free and Pro receive the same full projection.
 */
@Injectable()
export class SynastryStreamService {
  constructor(
    private readonly em: EntityManager,
    private readonly wallet: SynastryWalletService,
  ) {}

  /**
   * Authorize a stream before the response is committed to SSE, so a refusal
   * stays an ordinary HTTP error instead of an opaque 200 frame.
   */
  async assertStreamable(
    userId: string,
    turnId: string,
  ): Promise<SynastryTurn> {
    return this.assertOwnedStreamable(this.em.fork(), userId, turnId);
  }

  async *events(
    userId: string,
    turnId: string,
    after: number,
    signal?: AbortSignal,
  ): AsyncGenerator<SynastryStreamEventDto> {
    const em = this.em.fork();
    await this.assertOwnedStreamable(em, userId, turnId);
    let sequence = after;

    while (true) {
      if (signal?.aborted) return;
      const rows = await em.find(
        SynastryStreamEvent,
        { turnId, sequence: { $gt: sequence } },
        { limit: SYNASTRY_STREAM_BATCH_SIZE, orderBy: { sequence: 'ASC' } },
      );
      if (rows.length > 0) {
        for (const row of rows) {
          sequence = row.sequence;
          const event = SynastryStreamEventDto.fromEntity(row);
          yield event;
          if (this.isTerminal(event.kind)) return;
        }
        em.clear();
        continue;
      }

      // No new frames. A turn that is no longer generating will never produce
      // more, so stop rather than poll forever against a finished job.
      const current = await em.findOne(SynastryTurn, { id: turnId });
      if (!current || current.status === SynastryTurnStatus.FAILED) return;

      em.clear();
      await this.waitForPoll(signal);
    }
  }

  private async assertOwnedStreamable(
    em: EntityManager,
    userId: string,
    turnId: string,
  ): Promise<SynastryTurn> {
    const turn = await em.findOne(SynastryTurn, { id: turnId, userId });
    if (!turn) {
      throw new NotFoundException(`Synastry turn not found`);
    }
    if (
      turn.contentLocked ||
      turn.status === SynastryTurnStatus.ANSWERED_LOCKED
    ) {
      throw new ForbiddenException(`Synastry reading is locked`);
    }
    if (turn.status !== SynastryTurnStatus.ANSWERED_OPENED) {
      throw new ForbiddenException(`Synastry reading has not been opened`);
    }
    if (!(await this.wallet.isPremiumTier(userId))) {
      // Free receives its structured preview from REST; narrative frames are
      // entirely after the Yoni cutoff and must never cross this boundary.
      throw new ForbiddenException('Synastry narrative requires Pro');
    }
    return turn;
  }

  private isTerminal(kind: SynastryStreamEventKind): boolean {
    return (
      kind === SynastryStreamEventKind.DONE ||
      kind === SynastryStreamEventKind.ERROR
    );
  }

  private waitForPoll(signal?: AbortSignal): Promise<void> {
    return new Promise((resolve) => {
      const timer = setTimeout(() => {
        signal?.removeEventListener('abort', onAbort);
        resolve();
      }, SYNASTRY_STREAM_POLL_INTERVAL_MS);
      const onAbort = () => {
        clearTimeout(timer);
        resolve();
      };
      signal?.addEventListener('abort', onAbort, { once: true });
    });
  }
}
