import type { User } from '@/modules/users/entities/user.entity';

/** Both release and delivery check the same immutable snapshot context. */
export function notificationDeliveryIsStale(
  data: Record<string, unknown> | undefined,
  user: Pick<
    User,
    'timezone' | 'language' | 'conversationMode' | 'notificationPlanVersion'
  >,
  chartId?: string,
  now = Date.now(),
): boolean {
  const delivery = data?.delivery as
    | { expiresAt?: string; context?: Record<string, unknown> }
    | undefined;
  if (delivery?.expiresAt) {
    const expiry = Date.parse(delivery.expiresAt);
    if (!Number.isFinite(expiry) || expiry <= now) return true;
  }
  const context = delivery?.context;
  if (!context) return false;
  return Boolean(
    (context.timezone && context.timezone !== (user.timezone ?? 'UTC')) ||
    (context.mode && context.mode !== (user.conversationMode ?? 'western')) ||
    (context.language && context.language !== (user.language ?? 'en')) ||
    (context.chartId && context.chartId !== chartId) ||
    (context.planningVersion !== undefined &&
      context.planningVersion !== (user.notificationPlanVersion ?? 0)),
  );
}
