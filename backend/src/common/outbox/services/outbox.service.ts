import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { OutboxMessage } from '../entities';
import { OutboxStatus } from '../enums';

/**
 * Writes transactional-outbox rows. The producer calls `enqueue(tx, ...)` INSIDE
 * its own `em.transactional(...)` so the outbox row and the business row commit
 * atomically — closing the "committed the write, then crashed before dispatch"
 * gap that a bare `JobDispatcher.dispatch()` after commit still has.
 *
 * Publishing PENDING rows to SQS is the relay's job (OutboxRelay), not this
 * service's — this service only owns the write side.
 */
@Injectable()
export class OutboxService {
  /**
   * Persist an outbox row on the CALLER's transaction manager.
   *
   * @param tx      The EntityManager of the surrounding `em.transactional(tx => ...)`.
   *                Passing the ambient `em` (no open tx) defeats the atomicity guarantee.
   * @param type    The @SqsJob wire `type` the relay will dispatch by.
   * @param payload IDs + primitives only — never an entity or a live EM/tx.
   * @param subjectUserId Owning account for deletion targeting when applicable.
   */
  enqueue(
    tx: EntityManager,
    type: string,
    payload: Record<string, unknown>,
    subjectUserId?: string,
  ): void {
    const row = tx.create(
      OutboxMessage,
      {
        type,
        payload,
        status: OutboxStatus.PENDING,
        attempts: 0,
        subjectUserId,
      },
      { partial: true },
    );
    tx.persist(row);
  }
}
