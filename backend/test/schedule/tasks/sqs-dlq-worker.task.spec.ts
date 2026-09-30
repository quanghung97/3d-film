// @ts-nocheck
import { SqsDlqWorkerTask } from '@/common/sqs/schedules/sqs-dlq-worker.task';

describe('SQS DLQ quarantine', () => {
  it('has no scheduled automatic redelivery method', () => {
    expect('pollDlq' in SqsDlqWorkerTask.prototype).toBe(false);
  });
});
