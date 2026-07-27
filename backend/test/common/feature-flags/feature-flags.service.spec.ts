// @ts-nocheck
import 'reflect-metadata';
import { Test } from '@nestjs/testing';
import { FeatureFlagsService } from '@/common/feature-flags/feature-flags.service';

describe('FeatureFlagsService', () => {
  let service: FeatureFlagsService;

  beforeEach(async () => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        {
          provide: FeatureFlagsService,
          useFactory: () => new FeatureFlagsService('dev'),
        },
      ],
    }).compile();
    service = moduleRef.get(FeatureFlagsService);
  });

  it('returns all flags', () => {
    const flags = service.getAllFlags();
    expect(flags).toHaveProperty('checkout-v2');
    expect(flags).toHaveProperty('admin-panel');
    expect(flags['admin-panel']).toBe(true);
  });

  it('sets and gets a flag', () => {
    service.setFlag('new-feature', true);
    expect(service.getFlag('new-feature')).toBe(true);
  });

  it('returns false for a missing flag', () => {
    expect(service.getFlag('nonexistent')).toBe(false);
  });
});
