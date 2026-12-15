// @ts-nocheck
import { jest } from '@jest/globals';
import { status } from '@grpc/grpc-js';
import { NotFoundException } from '@nestjs/common';
import { getSqsJobMetadata } from '@common/sqs/decorators';
import { PrepareChartFilmJob } from '@/worker/jobs/handlers/prepare-chart-film.job';

const command = {
  userId: '17dd9066-9120-4d18-8b06-b4b969342022',
  chartId: 'saved-chart',
  locale: 'vi',
  mode: 'western',
  expiresAt: Date.now() + 60_000,
};
const ready = {
  status: 'ready',
  manifest: { filmId: 'film-1', status: 'committed', locale: 'vi' },
};

function harness() {
  const requestFilm = jest.fn().mockResolvedValue(ready);
  const getVerifiedChartRef = jest.fn().mockResolvedValue({
    chartId: command.chartId,
    customerId: 'owner-customer',
  });
  const dispatch = jest.fn().mockResolvedValue(undefined);
  const dispatchPending = jest.fn().mockResolvedValue(undefined);
  const recordIntent = jest.fn().mockResolvedValue('notification-1');
  const tx = {};
  const em = { fork: () => ({ transactional: (work) => work(tx) }) };
  const job = new PrepareChartFilmJob(
    { requestFilm },
    { getVerifiedChartRef },
    { dispatch },
    { recordIntent, dispatchPending },
    em,
  );
  return {
    job,
    requestFilm,
    getVerifiedChartRef,
    dispatch,
    dispatchPending,
    recordIntent,
    tx,
  };
}

it('polls via SQS without restarting Core, then publishes a deduplicated notification', async () => {
  const h = harness();
  h.requestFilm.mockResolvedValueOnce({
    status: 'pending',
    retryAfterMs: 7500,
  });
  await h.job.handle(command);
  expect(h.dispatch).toHaveBeenCalledWith('prepare-chart-film', command, {
    delaySeconds: 8,
  });
  expect(h.recordIntent).not.toHaveBeenCalled();
  await h.job.handle(command);
  expect(h.requestFilm).toHaveBeenLastCalledWith({
    chartId: command.chartId,
    customerId: 'owner-customer',
    locale: 'vi',
    mode: 'western',
  });
  expect(h.recordIntent).toHaveBeenCalledWith(h.tx, command.userId, {
    dedupKey: 'film-ready:film-1',
    dueAt: expect.any(Date),
    payload: {
      userId: command.userId,
      type: 'film-ready',
      titleKey: 'notifications.film-ready.title',
      bodyKey: 'notifications.film-ready.body',
      data: { delivery: { context: { chartId: command.chartId } } },
    },
  });
  expect(h.dispatchPending).toHaveBeenCalledWith(['notification-1']);
  h.recordIntent.mockResolvedValueOnce(null);
  await h.job.handle(command);
  expect(h.dispatchPending).toHaveBeenCalledTimes(1);
});

it('drops expired, changed and deleted chart work before using Core', async () => {
  const h = harness();
  await h.job.handle({ ...command, expiresAt: 0 });
  h.getVerifiedChartRef.mockResolvedValueOnce({ chartId: 'new-chart' });
  await h.job.handle(command);
  h.getVerifiedChartRef.mockRejectedValueOnce(new NotFoundException());
  await h.job.handle(command);
  expect(h.requestFilm).not.toHaveBeenCalled();
  expect(h.recordIntent).not.toHaveBeenCalled();
});

it('keeps the selected locale on generation failures and retries transport failures through SQS', async () => {
  const h = harness();
  h.requestFilm.mockResolvedValueOnce({ status: 'failed' });
  await h.job.handle(command);
  expect(h.requestFilm).toHaveBeenCalledTimes(1);
  expect(h.requestFilm).toHaveBeenLastCalledWith(
    expect.objectContaining({ locale: 'vi' }),
  );
  expect(h.dispatch).not.toHaveBeenCalled();
  expect(h.recordIntent).not.toHaveBeenCalled();
  h.requestFilm.mockRejectedValueOnce({ code: status.UNAVAILABLE });
  await expect(h.job.handle(command)).rejects.toMatchObject({
    code: status.UNAVAILABLE,
  });
});

it('rejects malformed routing fields and does not notify for failed or uncommitted results', async () => {
  const h = harness();
  const schema = getSqsJobMetadata(PrepareChartFilmJob).payloadSchema;
  expect(schema.safeParse(command).success).toBe(true);
  expect(schema.safeParse({ ...command, mode: 'invalid' }).success).toBe(false);
  h.requestFilm.mockResolvedValueOnce({ status: 'failed' });
  await h.job.handle({ ...command, locale: 'en' });
  h.requestFilm.mockResolvedValueOnce({
    status: 'ready',
    manifest: { filmId: 'film-1' },
  });
  await h.job.handle(command);
  h.requestFilm.mockResolvedValueOnce({
    ...ready,
    manifest: { ...ready.manifest, locale: 'en' },
  });
  await h.job.handle(command);
  expect(h.recordIntent).not.toHaveBeenCalled();
});
