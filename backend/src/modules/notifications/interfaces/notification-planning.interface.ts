/** IDs and primitives only; chart data stays in PostgreSQL. */
export type NotificationPlanningCommand = {
  userId: string;
  version: number;
  leaseToken: string;
};

/** Waiting for a durable cache result is distinct from a failed planning attempt. */
export type NotificationPlanningResult = boolean | 'waiting-calendar';
