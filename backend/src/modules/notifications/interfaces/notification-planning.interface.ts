/** IDs and primitives only; chart data stays in PostgreSQL. */
export type NotificationPlanningCommand = {
  userId: string;
  version: number;
  leaseToken: string;
};
