// @ts-nocheck
import { NotificationType } from '@common/enums/notification-type.enum';

describe('NotificationType (Wave-2 additions)', () => {
  it('AHA_MOMENT_READY resolves to aha-moment-ready', () => {
    expect(NotificationType.AHA_MOMENT_READY).toBe('aha-moment-ready');
  });

  it('adds synastry notification types', () => {
    expect(NotificationType.SYNASTRY_ANSWERED).toBe('synastry-answered');
    expect(NotificationType.SYNASTRY_FAILED).toBe('synastry-failed');
  });

  it('does not drop existing types', () => {
    expect(NotificationType.ASK_ANSWERED).toBe('ask-answered');
    expect(NotificationType.ASK_FAILED).toBe('ask-failed');
  });
});
