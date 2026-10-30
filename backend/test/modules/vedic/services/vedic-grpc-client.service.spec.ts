// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { JyotishError } from 'public-vedic-sdk';
import {
  VedicGrpcClient,
  VedicGrpcTimeoutError,
  JYOTISH_CLIENT,
} from '@/modules/vedic/services/vedic-grpc-client.service';
import { personalizedCalendarFixture } from '../fixtures/personalized-calendar.fixture';

// HIGH-25 (report2.md §5.11): kept small so a deliberately-hung mock call
// (see the timeout specs below) fails fast instead of hitting Jest's own
// test timeout — a synchronously/microtask-resolved mock always wins the
// race against setTimeout regardless of how small this is, so it doesn't
// affect any of the happy-path assertions above.
const APP_CONFIG = {
  vedic: {
    grpcHost: 'localhost',
    grpcPort: 50051,
    grpcUseTls: false,
    partnerApiKey: 'sk_test_key',
    restBaseUrl: 'http://localhost:3000/api/v1',
    grpcUnaryTimeoutMs: 50,
    grpcStreamIdleTimeoutMs: 50,
  },
};

describe('VedicGrpcClient', () => {
  let service: VedicGrpcClient;
  let mockClient: {
    chat: jest.Mock;
    rectifyBirthTime: jest.Mock;
    deepDive: jest.Mock;
    compatibilityNarrative: jest.Mock;
    personalizedCalendar: jest.Mock;
    upcomingTransits: jest.Mock;
    muhurta: jest.Mock;
  };

  beforeEach(async () => {
    mockClient = {
      chat: jest.fn(),
      rectifyBirthTime: jest.fn(),
      deepDive: jest.fn(),
      compatibilityNarrative: jest.fn(),
      personalizedCalendar: jest.fn(),
      upcomingTransits: jest.fn(),
      muhurta: jest.fn(),
    };

    const moduleRef = await Test.createTestingModule({
      providers: [
        VedicGrpcClient,
        { provide: JYOTISH_CLIENT, useValue: mockClient },
        { provide: 'APP_CONFIG', useValue: APP_CONFIG },
      ],
    }).compile();
    service = moduleRef.get(VedicGrpcClient);
  });

  it('chat() lets the underlying JyotishError throw out of the for-await…of loop', async () => {
    async function* fakeStream() {
      yield { kind: 'session_started', event: { sessionId: 's1' } };
      throw new JyotishError(14, 'transport failure', 'MODEL_UNAVAILABLE');
    }
    mockClient.chat.mockImplementation(fakeStream);

    const drain = async () => {
      for await (const _event of service.chat({
        customerId: 'cust-1',
        message: 'hi',
      })) {
        // drain the stream
      }
    };

    let caught: unknown;
    try {
      await drain();
    } catch (err) {
      caught = err;
    }

    expect(caught).toBeInstanceOf(JyotishError);
    expect((caught as Error).message).toBe('transport failure');
    expect((caught as JyotishError).details).toBe('MODEL_UNAVAILABLE');
    expect(mockClient.chat).toHaveBeenCalledWith(
      {
        customerId: 'cust-1',
        message: 'hi',
      },
      expect.objectContaining({ signal: expect.any(AbortSignal) }),
    );
  });

  it('rectifyBirthTime() lets the underlying JyotishError throw out of the for-await…of loop', async () => {
    async function* fakeStream() {
      yield { kind: 'status', event: { label: 'reading_chart' } };
      throw new JyotishError(13, 'internal failure');
    }
    mockClient.rectifyBirthTime.mockImplementation(fakeStream);

    const drain = async () => {
      for await (const _event of service.rectifyBirthTime({
        date: '2000-01-01',
        place: 'Hanoi',
        gender: 'male',
        knownTime: '10:00:00',
      })) {
        // drain the stream
      }
    };

    let caught: unknown;
    try {
      await drain();
    } catch (err) {
      caught = err;
    }

    expect(caught).toBeInstanceOf(JyotishError);
    expect((caught as Error).message).toBe('internal failure');
  });

  it('deepDive() returns the client deepDive result unchanged', async () => {
    async function* fakeStream() {
      yield { kind: 'session_started', event: { sessionId: 's2' } };
      yield { kind: 'text_delta', event: { content: 'hello' } };
      yield { kind: 'done', event: { sessionId: 's2' } };
    }
    mockClient.deepDive.mockImplementation(fakeStream);

    const req = { customerId: 'cust-2', topic: 'career' };
    const events: unknown[] = [];
    for await (const ev of service.deepDive(req)) {
      events.push(ev);
    }

    expect(events).toEqual([
      { kind: 'session_started', event: { sessionId: 's2' } },
      { kind: 'text_delta', event: { content: 'hello' } },
      { kind: 'done', event: { sessionId: 's2' } },
    ]);
    expect(mockClient.deepDive).toHaveBeenCalledWith(
      req,
      expect.objectContaining({ signal: expect.any(AbortSignal) }),
    );
  });

  it('compatibilityNarrative() returns the client compatibilityNarrative result unchanged', async () => {
    async function* fakeStream() {
      yield { kind: 'session_started', event: { sessionId: 's3' } };
      yield { kind: 'done', event: { sessionId: 's3' } };
    }
    mockClient.compatibilityNarrative.mockImplementation(fakeStream);

    const req = {
      compatibilityId: 'compat-1',
      windowPreset: '1y' as const,
      language: 'vi',
    };
    const events: unknown[] = [];
    for await (const ev of service.compatibilityNarrative(req)) {
      events.push(ev);
    }

    expect(events).toEqual([
      { kind: 'session_started', event: { sessionId: 's3' } },
      { kind: 'done', event: { sessionId: 's3' } },
    ]);
    expect(mockClient.compatibilityNarrative).toHaveBeenCalledWith(
      req,
      expect.objectContaining({ signal: expect.any(AbortSignal) }),
    );
  });

  it('personalizedCalendar() returns the client result unchanged', async () => {
    const result = personalizedCalendarFixture();
    mockClient.personalizedCalendar.mockResolvedValue(result);

    const req = {
      customerId: 'cust-4',
      chartId: 'chart-4',
      from: '2026-08-01',
      to: '2026-08-31',
      mode: 'vedic' as const,
      language: 'vi',
    };
    const out = await service.personalizedCalendar(req);

    expect(out).toEqual(result);
    expect(mockClient.personalizedCalendar).toHaveBeenCalledWith(
      req,
      expect.objectContaining({ signal: expect.any(AbortSignal) }),
    );
  });

  it('upcomingTransits() forwards the request and returns the client page unchanged', async () => {
    const page = {
      cards: [{ id: 'card-1', kind: 'event' }],
      nextCursor: 'cursor-2',
      asOfUtc: '2026-10-04T00:00:00.000Z',
    };
    mockClient.upcomingTransits.mockResolvedValue(page);

    const req = {
      customerId: 'cust-6',
      chartId: 'chart-6',
      horizonDays: 90 as const,
      mode: 'western' as const,
      currentTimezone: 'Asia/Ho_Chi_Minh',
      language: 'vi',
      cursor: 'cursor-1',
    };
    const out = await service.upcomingTransits(req);

    expect(out).toEqual(page);
    expect(mockClient.upcomingTransits).toHaveBeenCalledWith(
      req,
      expect.objectContaining({ signal: expect.any(AbortSignal) }),
    );
  });

  it('upcomingTransits() preserves the SDK error and stale cursor details', async () => {
    const error = new JyotishError(
      3,
      '3 INVALID_ARGUMENT: UPCOMING_CURSOR_STALE',
      'UPCOMING_CURSOR_STALE',
    );
    mockClient.upcomingTransits.mockRejectedValue(error);

    const result = service.upcomingTransits({
      customerId: 'cust-6',
      chartId: 'chart-6',
      horizonDays: 90,
      cursor: 'stale-cursor',
    });

    await expect(result).rejects.toBe(error);
    await expect(result).rejects.toMatchObject({
      code: 3,
      message: '3 INVALID_ARGUMENT: UPCOMING_CURSOR_STALE',
      details: 'UPCOMING_CURSOR_STALE',
    });
    expect(mockClient.upcomingTransits).toHaveBeenCalledTimes(1);
  });

  it('muhurta() returns the client result unchanged', async () => {
    const result = {
      available: true,
      windows: [],
      sunriseTime: '05:30',
      sunsetTime: '18:45',
    };
    mockClient.muhurta.mockResolvedValue(result);

    const req = {
      customerId: 'cust-5',
      chartId: 'chart-5',
      date: '2026-08-15',
      purpose: 'marriage',
      mode: 'vedic' as const,
      language: 'vi',
      currentLatitude: 21.0285,
      currentLongitude: 105.8542,
    };
    const out = await service.muhurta(req);

    expect(out).toEqual(result);
    expect(mockClient.muhurta).toHaveBeenCalledWith(
      req,
      expect.objectContaining({ signal: expect.any(AbortSignal) }),
    );
  });

  it('deepDive() lets the underlying JyotishError throw out of the for-await…of loop', async () => {
    async function* fakeStream() {
      yield { kind: 'session_started', event: { sessionId: 's2' } };
      throw new JyotishError(14, 'deep dive transport failure');
    }
    mockClient.deepDive.mockImplementation(fakeStream);

    const drain = async () => {
      for await (const _event of service.deepDive({
        customerId: 'cust-2',
        topic: 'career',
      })) {
        // drain the stream
      }
    };

    let caught: unknown;
    try {
      await drain();
    } catch (err) {
      caught = err;
    }

    expect(caught).toBeInstanceOf(JyotishError);
    expect((caught as Error).message).toBe('deep dive transport failure');
  });

  // HIGH-25 (report2.md §5.11): unary calls race a flat deadline.
  it('personalizedCalendar() rejects with VedicGrpcTimeoutError when the call never settles', async () => {
    mockClient.personalizedCalendar.mockReturnValue(new Promise(() => {})); // hangs forever

    await expect(
      service.personalizedCalendar({
        customerId: 'cust-4',
        chartId: 'chart-4',
        from: '2026-08-01',
        to: '2026-08-31',
        mode: 'vedic' as const,
        language: 'vi',
      }),
    ).rejects.toBeInstanceOf(VedicGrpcTimeoutError);
  });

  it('upcomingTransits() rejects with VedicGrpcTimeoutError when the call never settles', async () => {
    mockClient.upcomingTransits.mockReturnValue(new Promise(() => {})); // hangs forever

    await expect(
      service.upcomingTransits({
        customerId: 'cust-6',
        chartId: 'chart-6',
        horizonDays: 90 as const,
        mode: 'vedic' as const,
      }),
    ).rejects.toBeInstanceOf(VedicGrpcTimeoutError);
  });

  // HIGH-25 (report2.md §5.11): streaming calls use an IDLE timeout — reset
  // on every yielded event — so only a stalled connection (no next event at
  // all within the window) times out, not a legitimately long generation.
  it('chat() rejects with VedicGrpcTimeoutError when the stream stalls (no event within the idle window)', async () => {
    const stalledStream = {
      [Symbol.asyncIterator]() {
        let calls = 0;
        return {
          next: () => {
            calls += 1;
            if (calls === 1) {
              return Promise.resolve({
                value: { kind: 'session_started', event: { sessionId: 's1' } },
                done: false,
              });
            }
            return new Promise(() => {}); // never resolves — simulates a hung connection
          },
        };
      },
    };
    mockClient.chat.mockReturnValue(stalledStream);

    const drain = async () => {
      const events: unknown[] = [];
      for await (const event of service.chat({
        customerId: 'cust-1',
        message: 'hi',
      })) {
        events.push(event);
      }
      return events;
    };

    await expect(drain()).rejects.toBeInstanceOf(VedicGrpcTimeoutError);
  });
});
