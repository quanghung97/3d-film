// @ts-nocheck
import { Test } from '@nestjs/testing';
import { HealthController } from '@/modules/health/controllers/health.controller';

describe('HealthController', () => {
  let controller: HealthController;

  beforeEach(async () => {
    const moduleRef = await Test.createTestingModule({
      controllers: [HealthController],
    }).compile();
    controller = moduleRef.get(HealthController);
  });

  it('returns { status: "ok" } on GET /health', () => {
    const result = controller.check();
    expect(result).toEqual({ status: 'ok' });
  });
});
