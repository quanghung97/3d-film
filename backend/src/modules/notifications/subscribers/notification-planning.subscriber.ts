import type { EventArgs, EventSubscriber } from '@mikro-orm/core';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { notificationPlanInvalidation } from '../helpers/notification-planning.helper';

const USER_SOURCE_FIELDS = [
  'timezone',
  'language',
  'conversationMode',
  'deletedAt',
  'deletionState',
];
const BIRTH_SOURCE_FIELDS = [
  'ownerUserId',
  'chartId',
  'customerId',
  'chartResult',
  'deletedAt',
];

/** Lifecycle hooks use the source flush's transaction, including implicit ones. */
export class NotificationPlanningSubscriber implements EventSubscriber<
  User | BirthData
> {
  getSubscribedEntities() {
    return [User, BirthData];
  }

  async afterCreate(args: EventArgs<User | BirthData>): Promise<void> {
    // New users are already due via their schema default.
    if (args.entity instanceof BirthData) await this.invalidate(args);
  }

  async afterUpdate(args: EventArgs<User | BirthData>): Promise<void> {
    const fields =
      args.entity instanceof User ? USER_SOURCE_FIELDS : BIRTH_SOURCE_FIELDS;
    if (fields.some((field) => field in args.changeSet!.payload)) {
      await this.invalidate(args);
    }
  }

  async afterDelete(args: EventArgs<User | BirthData>): Promise<void> {
    if (args.entity instanceof BirthData) await this.invalidate(args);
  }

  private async invalidate(args: EventArgs<User | BirthData>): Promise<void> {
    const ids =
      args.entity instanceof User
        ? [args.entity.id]
        : [
            args.entity.ownerUserId,
            (args.changeSet?.originalEntity as BirthData | undefined)
              ?.ownerUserId,
          ];
    const owners = [...new Set(ids.filter((id): id is string => !!id))];
    if (!owners.length) return;

    // Native metadata writes avoid recursive flushes and extra updated_at writes.
    // Increment in SQL so concurrent chart/profile edits cannot lose a revision.
    await args.em.nativeUpdate(
      User,
      { id: { $in: owners } },
      notificationPlanInvalidation(),
      { filters: false },
    );
  }
}
