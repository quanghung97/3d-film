// @ts-nocheck
import { ConfigService } from '@nestjs/config';
import { parseLaneConfigs, resolveAwsRegion } from '@/common/sqs/sqs.module';
import { SQS_LANE_CONFIGS } from '@/common/sqs/constants';

// Minimal fake ConfigService: returns the value for a key, else undefined.
function fakeConfig(values: Record<string, string>): ConfigService {
  return { get: (key: string) => values[key] } as unknown as ConfigService;
}

describe('parseLaneConfigs', () => {
  it('parses configured lane QUEUE NAMES into ordered [high, normal, low]', () => {
    const lanes = parseLaneConfigs(
      fakeConfig({
        SQS_JOBS_HIGH_QUEUE_NAME: 'jobs-high',
        SQS_JOBS_NORMAL_QUEUE_NAME: 'jobs-normal',
        SQS_JOBS_LOW_QUEUE_NAME: 'jobs-low',
      }),
    );
    expect(lanes.map((l) => l.lane)).toEqual(['high', 'normal', 'low']);
    // Each lane carries a QUEUE NAME, not a full URL. The URL is resolved at
    // runtime via GetQueueUrl (SQS_ENDPOINT + name) — never pasted in env.
    expect(lanes[0].queueName).toBe('jobs-high');
    expect(lanes[1].queueName).toBe('jobs-normal');
    expect(lanes[2].queueName).toBe('jobs-low');
  });

  it('omits a lane whose QUEUE NAME env is unset (only configured lanes appear)', () => {
    const lanes = parseLaneConfigs(
      fakeConfig({
        SQS_JOBS_NORMAL_QUEUE_NAME: 'jobs-normal',
      }),
    );
    expect(lanes.map((l) => l.lane)).toEqual(['normal']);
  });

  it('uses normal and low without provisioning a high queue', () => {
    expect(
      parseLaneConfigs(
        fakeConfig({
          SQS_JOBS_NORMAL_QUEUE_NAME: 'jobs-normal',
          SQS_JOBS_LOW_QUEUE_NAME: 'jobs-low',
        }),
      ).map((lane) => lane.lane),
    ).toEqual(['normal', 'low']);
  });

  it('throws at boot when all lane QUEUE NAMEs are unset', () => {
    expect(() => parseLaneConfigs(fakeConfig({}))).toThrow(/no SQS lane/i);
  });

  it('throws at boot when NORMAL lane QUEUE NAME is unset but others are set', () => {
    expect(() =>
      parseLaneConfigs(
        fakeConfig({
          SQS_JOBS_HIGH_QUEUE_NAME: 'jobs-high',
          SQS_JOBS_LOW_QUEUE_NAME: 'jobs-low',
        }),
      ),
    ).toThrow(/NORMAL/i);
  });
});

describe('SQS region', () => {
  it('rejects missing and blank AWS_REGION before creating the SQS client', () => {
    expect(() => resolveAwsRegion(fakeConfig({}))).toThrow(/AWS_REGION/);
    expect(() => resolveAwsRegion(fakeConfig({ AWS_REGION: '  ' }))).toThrow(
      /AWS_REGION/,
    );
  });

  it('uses a configured AWS_REGION', () => {
    expect(resolveAwsRegion(fakeConfig({ AWS_REGION: 'ap-southeast-1' }))).toBe(
      'ap-southeast-1',
    );
  });
});

describe('SQS_LANE_CONFIGS token', () => {
  it('is exported as a stable string token', () => {
    expect(SQS_LANE_CONFIGS).toBe('SQS_LANE_CONFIGS');
  });
});
