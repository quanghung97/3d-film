import { raw } from '@mikro-orm/core';

/** Include this metadata in native source updates, which bypass ORM hooks. */
export function notificationPlanInvalidation() {
  return {
    notificationNextPlanAt: new Date(),
    notificationPlanVersion: raw('notification_plan_version + 1'),
    notificationPlanLeaseToken: null,
    notificationPlanLeaseUntil: null,
    notificationPlanStartedAt: null,
    notificationPlanWakeupAt: null,
  };
}
