// @ts-nocheck
import { SynastryTurnDto } from '@/modules/synastry/dto/synastry-turn.dto';
import { SynastryTurnStatus } from '@/modules/synastry/enums';

describe('Synastry turn progress projection', () => {
  it.each([0, 45, 90])(
    'exposes milestone %s without protected content',
    (progressPercent) => {
      const result = SynastryTurnDto.fromEntity(
        {
          id: 't1',
          status: SynastryTurnStatus.PENDING,
          progressPercent,
          resultText: 'private reading',
          result: { private: true },
        },
        { hideResultText: true },
      );
      expect(result.progressPercent).toBe(progressPercent);
      expect(result.resultText).toBeUndefined();
      expect(result.result).toBeUndefined();
    },
  );

  it('projects answered legacy turns as complete', () => {
    expect(
      SynastryTurnDto.fromEntity({
        id: 't1',
        status: SynastryTurnStatus.ANSWERED_SEALED,
      }).progressPercent,
    ).toBe(100);
  });
});
