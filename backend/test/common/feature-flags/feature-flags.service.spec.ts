// @ts-nocheck
import 'reflect-metadata';
import { Test } from '@nestjs/testing';
import { FeatureFlagsService } from '@/common/feature-flags/feature-flags.service';
import { mapNodeEnvToFeatureFlagsEnv } from '@/common/feature-flags/feature-flags.module';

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

describe('mapNodeEnvToFeatureFlagsEnv', () => {
  it('maps production -> prod', () => {
    expect(mapNodeEnvToFeatureFlagsEnv('production')).toBe('prod');
  });

  it('maps staging -> staging', () => {
    expect(mapNodeEnvToFeatureFlagsEnv('staging')).toBe('staging');
  });

  it('maps development -> dev', () => {
    expect(mapNodeEnvToFeatureFlagsEnv('development')).toBe('dev');
  });

  it('falls back to dev for an unrecognized value (e.g. test)', () => {
    expect(mapNodeEnvToFeatureFlagsEnv('test')).toBe('dev');
  });
});
