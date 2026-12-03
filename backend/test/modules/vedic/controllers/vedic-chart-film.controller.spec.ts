// @ts-nocheck
import { jest } from '@jest/globals';
import { status } from '@grpc/grpc-js';
import { validateSync } from 'class-validator';
import { VedicChartFilmController } from '@/modules/vedic/controllers/vedic-chart-film.controller';
import { ChartFilmDto } from '@/modules/vedic/dto/chart-film.dto';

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

it('accepts all Film languages and preserves a Western mode for Core', async () => {
  const requestFilm = jest.fn().mockResolvedValue({ status: 'pending' });
  const getVerifiedChartRef = jest
    .fn()
    .mockResolvedValue({ customerId: 'owner', chartId: 'saved' });
  const controller = new VedicChartFilmController(
    { requestFilm },
    { getVerifiedChartRef },
  );
  for (const locale of ['en', 'es', 'fr', 'ja', 'ko', 'vi', 'zh', 'de']) {
    const dto = Object.assign(new ChartFilmDto(), { locale, mode: 'western' });
    expect(validateSync(dto)).toEqual([]);
    await controller.requestFilm('user', dto);
    expect(requestFilm).toHaveBeenLastCalledWith({
      customerId: 'owner',
      chartId: 'saved',
      mode: 'western',
      locale,
    });
  }
  expect(
    validateSync(
      Object.assign(new ChartFilmDto(), { locale: 'en', mode: 'other' }),
    ),
  ).toHaveLength(1);
});
