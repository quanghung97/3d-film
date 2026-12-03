// @ts-nocheck
import { jest } from '@jest/globals';
import { status } from '@grpc/grpc-js';
import { VedicChartFilmController } from '@/modules/vedic/controllers/vedic-chart-film.controller';

it('forwards only the caller’s verified saved chart and the requested locale', async () => {
  const film = {
    requestFilm: jest
      .fn()
      .mockResolvedValue({ status: 'pending', retryAfterMs: 5000 }),
  };
  const identity = {
    getVerifiedChartRef: jest
      .fn()
      .mockResolvedValue({ customerId: 'customer', chartId: 'chart' }),
  };
  const controller = new VedicChartFilmController(film, identity);
  await expect(
    controller.requestFilm('user', { locale: 'vi', retry: true }),
  ).resolves.toEqual({
    status: 'pending',
    retryAfterMs: 5000,
  });
  expect(identity.getVerifiedChartRef).toHaveBeenCalledWith('user');
  expect(film.requestFilm).toHaveBeenCalledWith({
    customerId: 'customer',
    chartId: 'chart',
    locale: 'vi',
    retry: true,
  });
});

it('keeps a missing or unsupported Core chart distinct from a transport failure', async () => {
  const identity = {
    getVerifiedChartRef: jest
      .fn()
      .mockResolvedValue({ customerId: 'customer', chartId: 'chart' }),
  };
  const film = {
    requestFilm: jest
      .fn()
      .mockRejectedValueOnce({ code: status.NOT_FOUND, details: 'internal id' })
      .mockRejectedValueOnce({ code: status.FAILED_PRECONDITION })
      .mockRejectedValueOnce({ code: status.UNAVAILABLE }),
  };
  const controller = new VedicChartFilmController(film, identity);
  for (const response of [404, 412, 503]) {
    await expect(
      controller.requestFilm('user', { locale: 'en' }),
    ).rejects.toMatchObject({ status: response });
  }
});
