import { DynamicModule, Global, Module } from '@nestjs/common';
import { DiscoveryModule } from '@nestjs/core';
import { SQSClient } from '@aws-sdk/client-sqs';
import { ConfigService } from '@nestjs/config';
import { getEnvVar } from '@common/helpers';
import {
  JobDispatcher,
  SqsWorkerService,
  SqsJobRegistry,
  SqsBootstrap,
  SqsFailedJobService,
  SqsQueueUrlResolver,
} from './services';
import { SQS_CLIENT, SQS_LANE_CONFIGS } from './constants';
import type { SqsLane, SqsLaneConfig } from './interfaces';

/**
 * Lane queue-NAME env var for each lane, in priority order (high → low). Ordering
 * here drives the worker's drain order. These are NAMES (e.g. `jobs-high`), not
 * full URLs — the URL is resolved at runtime via GetQueueUrl + SQS_ENDPOINT, so
 * the `http://…/000000000000/` prefix is never repeated per env var (lumina
 * pattern: SQS_JOBS_HIGH_QUEUE_NAME + shared SQS_ENDPOINT).
 */
const LANE_ENV: ReadonlyArray<{ lane: SqsLane; env: string }> = [
  { lane: 'high', env: 'SQS_JOBS_HIGH_QUEUE_NAME' },
  { lane: 'normal', env: 'SQS_JOBS_NORMAL_QUEUE_NAME' },
  { lane: 'low', env: 'SQS_JOBS_LOW_QUEUE_NAME' },
];

/**
 * Parse the lane queue-NAME env vars into ordered SqsLaneConfig[] (high → normal → low).
 *
 * Only lanes whose NAME env is set appear in the result — the worker/dispatcher
 * operate on exactly the lanes that are configured. NORMAL is required (it is the
 * dispatcher's default lane and must always resolve); HIGH/LOW are optional.
 *
 * Fail-fast at boot (same philosophy as parseSqsQueues): an empty/missing
 * configuration throws here inside the useFactory so the app refuses to boot
 * rather than surfacing an opaque AWS error on the first dispatch.
 */
export function resolveAwsRegion(configService: ConfigService): string {
  const region = getEnvVar(configService, 'AWS_REGION', '').trim();
  if (!region) {
    throw new Error('AWS_REGION is required to construct the SQS client');
  }
  return region;
}

export function parseLaneConfigs(
  configService: ConfigService,
): SqsLaneConfig[] {
  const lanes = LANE_ENV.flatMap(({ lane, env }) => {
    const queueName = configService.get<string>(env);
    return queueName ? [{ lane, queueName }] : [];
  });

  if (lanes.length === 0) {
    throw new Error(
      'No SQS lane queue names configured. Set SQS_JOBS_NORMAL_QUEUE_NAME (and ' +
        'SQS_JOBS_HIGH_QUEUE_NAME / SQS_JOBS_LOW_QUEUE_NAME as needed).',
    );
  }
  if (!lanes.some((l) => l.lane === 'normal')) {
    throw new Error(
      'SQS_JOBS_NORMAL_QUEUE_NAME is required (the dispatcher default lane) ' +
        'but is not set.',
    );
  }
  return lanes;
}

@Global()
@Module({})
export class SqsModule {
  static forRoot(): DynamicModule {
    return {
      module: SqsModule,
      imports: [DiscoveryModule],
      providers: [
        {
          provide: SQS_CLIENT,
          useFactory: (configService: ConfigService) => {
            const region = resolveAwsRegion(configService);
            const endpoint = getEnvVar<string | undefined>(
              configService,
              'SQS_ENDPOINT',
              undefined,
            );
            // Shared AWS credentials (SQS + S3). Only applied when both are
            // set; when empty (real AWS with an IAM role), omit `credentials`
            // so the SDK falls back to its default credential provider chain.
            const accessKeyId = getEnvVar(
              configService,
              'AWS_ACCESS_KEY_ID',
              '',
            );
            const secretAccessKey = getEnvVar(
              configService,
              'AWS_SECRET_ACCESS_KEY',
              '',
            );
            return new SQSClient({
              region,
              ...(endpoint ? { endpoint } : {}),
              ...(accessKeyId && secretAccessKey
                ? { credentials: { accessKeyId, secretAccessKey } }
                : {}),
            });
          },
          inject: [ConfigService],
        },
        {
          provide: SQS_LANE_CONFIGS,
          useFactory: parseLaneConfigs,
          inject: [ConfigService],
        },
        SqsJobRegistry,
        SqsBootstrap,
        JobDispatcher,
        SqsWorkerService,
        SqsFailedJobService,
        SqsQueueUrlResolver,
      ],
      exports: [
        SQS_CLIENT,
        SQS_LANE_CONFIGS,
        SqsJobRegistry,
        JobDispatcher,
        SqsFailedJobService,
        SqsQueueUrlResolver,
      ],
    };
  }
}
