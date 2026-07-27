// @ts-nocheck
import { subscriptionSchema } from '@/modules/payment/entities/subscription.entity';
import { planSchema } from '@/modules/payment/entities/plan.entity';
import { webhookEventSchema } from '@/modules/payment/entities/webhook-event.entity';
import { subscriptionOwnershipLogSchema } from '@/modules/payment/entities/subscription-ownership-log.entity';

describe('Payment Entities', () => {
  it('subscription schema has unique (provider, providerSubscriptionId)', () => {
    const unique = subscriptionSchema.meta.uniques ?? [];
    const composite = unique.find(
      (u) =>
        u.properties.includes('provider') &&
        u.properties.includes('providerSubscriptionId'),
    );
    expect(composite).toBeDefined();
  });

  it('plan schema has unique slug', () => {
    const unique = planSchema.meta.uniques ?? [];
    const slugUnique = unique.find((u) => u.properties.includes('slug'));
    expect(slugUnique).toBeDefined();
  });

  it('webhook_event schema has unique (provider, eventId)', () => {
    const unique = webhookEventSchema.meta.uniques ?? [];
    const composite = unique.find(
      (u) =>
        u.properties.includes('provider') && u.properties.includes('eventId'),
    );
    expect(composite).toBeDefined();
  });

  it('subscription has (user_id, status) index', () => {
    const indexes = subscriptionSchema.meta.indexes ?? [];
    const idx = indexes.find(
      (i) => i.properties.includes('userId') && i.properties.includes('status'),
    );
    expect(idx).toBeDefined();
  });

  it('all schemas instantiate without error', () => {
    expect(subscriptionSchema).toBeDefined();
    expect(planSchema).toBeDefined();
    expect(webhookEventSchema).toBeDefined();
    expect(subscriptionOwnershipLogSchema).toBeDefined();
  });
});
