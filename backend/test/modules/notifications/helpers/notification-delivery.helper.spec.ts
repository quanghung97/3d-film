// @ts-nocheck
import { notificationDeliveryIsStale } from '@/modules/notifications/helpers/notification-delivery.helper';

const user = {
  timezone: 'UTC',
  language: 'en',
  conversationMode: 'western',
  notificationPlanVersion: 4,
};
const now = Date.parse('2026-10-14T00:00:00Z');
describe('notification delivery context', () => {
  it('accepts a future expiry and matching revision', () => {
    expect(
      notificationDeliveryIsStale(
        {
          delivery: {
            expiresAt: '2026-10-15T00:00:00Z',
            context: { planningVersion: 4 },
          },
        },
        user,
        undefined,
        now,
      ),
    ).toBe(false);
  });
  it('rejects an old revision even when the chart identifier has not changed', () => {
    expect(
      notificationDeliveryIsStale(
        {
          delivery: { context: { chartId: 'same-chart', planningVersion: 3 } },
        },
        user,
        'same-chart',
        now,
      ),
    ).toBe(true);
  });
  it('accepts the initial revision on an account without explicit planning metadata', () => {
    expect(
      notificationDeliveryIsStale(
        { delivery: { context: { planningVersion: 0 } } },
        {},
        undefined,
        now,
      ),
    ).toBe(false);
  });
  it.each(['invalid', '2026-10-14T00:00:00Z', '2026-10-13T00:00:00Z'])(
    'rejects an invalid or elapsed expiry (%s)',
    (expiresAt) => {
      expect(
        notificationDeliveryIsStale(
          { delivery: { expiresAt } },
          user,
          undefined,
          now,
        ),
      ).toBe(true);
    },
  );
});
