import { Inject, Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import {
  SQSClient,
  GetQueueUrlCommand,
  GetQueueUrlCommandOutput,
} from '@aws-sdk/client-sqs';
import { SQS_CLIENT } from '@common/sqs/constants';

/**
 * Resolves an SQS queue NAME to its URL via `GetQueueUrl` (the AWS-blessed way),
 * caching per process. This is the lumina `_url_cache` equivalent: callers carry
 * only a queue NAME (`jobs-high`), and the endpoint + account-id prefix are never
 * pasted per env var — `SQS_ENDPOINT` is set once on the SQSClient.
 *
 * Caching is important: every dispatch/receive would otherwise cost a round-trip
 * to resolve the URL. A resolved URL is stable for a queue's lifetime, so we
 * memoize it. There is no eviction — the lane set is fixed at boot.
 */
@Injectable()
export class SqsQueueUrlResolver {
  private readonly cache = new Map<string, string>();

  constructor(
    @InjectPinoLogger(SqsQueueUrlResolver.name)
    private readonly logger: PinoLogger,
    @Inject(SQS_CLIENT) private readonly sqs: SQSClient,
  ) {}

  /**
   * Resolve (and cache) the URL for a queue name. Concurrent callers for the
   * same cold name share one in-flight lookup.
   */
  async resolve(queueName: string): Promise<string> {
    const cached = this.cache.get(queueName);
    if (cached !== undefined) return cached;

    const res: GetQueueUrlCommandOutput = await this.sqs.send(
      new GetQueueUrlCommand({ QueueName: queueName }),
    );
    const url = res.QueueUrl;
    if (!url) {
      throw new Error(`GetQueueUrl returned no URL for queue "${queueName}"`);
    }
    this.cache.set(queueName, url);
    this.logger.debug(`Resolved queue "${queueName}" → ${url}`);
    return url;
  }
}
