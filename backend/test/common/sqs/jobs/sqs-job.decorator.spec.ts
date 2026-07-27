// @ts-nocheck
import { SqsJob, getSqsJobMetadata } from '@common/sqs/decorators';

describe('SqsJob decorator', () => {
  describe('reads full metadata', () => {
    it('returns full metadata including timeout/unique when given full object', () => {
      @SqsJob({
        type: 'email',
        queue: 'email-queue',
        tries: 5,
        backoff: [10, 30, 60],
        timeout: 45,
        unique: true,
        uniqueBy: ['to'],
      })
      class EmailJob {}

      const meta = getSqsJobMetadata(EmailJob);
      expect(meta).toEqual({
        type: 'email',
        queue: 'email-queue',
        tries: 5,
        backoff: [10, 30, 60],
        timeout: 45,
        unique: true,
        uniqueBy: ['to'],
      });
    });
  });

  describe('defaults', () => {
    it('defaults tries=3, backoff=30, timeout=0, unique=false when omitted from object form', () => {
      @SqsJob({ type: 'sms', queue: 'sms-queue' })
      class SmsJob {}

      const meta = getSqsJobMetadata(SmsJob);
      expect(meta).toEqual({
        type: 'sms',
        queue: 'sms-queue',
        tries: 3,
        backoff: 30,
        timeout: 0,
        unique: false,
        uniqueBy: undefined,
      });
    });

    it('legacy string form defaults queue=type, tries=3, backoff=30, timeout=0, unique=false', () => {
      @SqsJob('notification')
      class NotificationJob {}

      const meta = getSqsJobMetadata(NotificationJob);
      expect(meta).toEqual({
        type: 'notification',
        queue: 'notification',
        tries: 3,
        backoff: 30,
        timeout: 0,
        unique: false,
      });
    });
  });
});
