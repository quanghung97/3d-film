// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { JyotishError } from 'public-vedic-sdk';
import {
  VedicGrpcClient,
  JYOTISH_CLIENT,
} from '@/modules/vedic/services/vedic-grpc-client.service';

describe('VedicGrpcClient', () => {
  let service: VedicGrpcClient;
  let mockClient: {
    chat: jest.Mock;
    rectifyBirthTime: jest.Mock;
    deepDive: jest.Mock;
    compatibilityNarrative: jest.Mock;
    personalizedCalendar: jest.Mock;
    muhurta: jest.Mock;
  };

  beforeEach(async () => {
    mockClient = {
      chat: jest.fn(),
      rectifyBirthTime: jest.fn(),
      deepDive: jest.fn(),
      compatibilityNarrative: jest.fn(),
      personalizedCalendar: jest.fn(),
      muhurta: jest.fn(),
    };

    const moduleRef = await Test.createTestingModule({
      providers: [
        VedicGrpcClient,
        { provide: JYOTISH_CLIENT, useValue: mockClient },
      ],
    }).compile();
    service = moduleRef.get(VedicGrpcClient);
  });

  it('chat() lets the underlying JyotishError throw out of the for-await…of loop', async () => {
    async function* fakeStream() {
      yield { kind: 'session_started', event: { sessionId: 's1' } };
      throw new JyotishError(14, 'transport failure');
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
    expect(mockClient.chat).toHaveBeenCalledWith({
      customerId: 'cust-1',
      message: 'hi',
    });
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
    expect(mockClient.deepDive).toHaveBeenCalledWith(req);
  });

  it('compatibilityNarrative() returns the client compatibilityNarrative result unchanged', async () => {
    async function* fakeStream() {
      yield { kind: 'session_started', event: { sessionId: 's3' } };
      yield { kind: 'done', event: { sessionId: 's3' } };
    }
    mockClient.compatibilityNarrative.mockImplementation(fakeStream);

    const req = { compatibilityId: 'compat-1', windowPreset: '1y' as const };
    const events: unknown[] = [];
    for await (const ev of service.compatibilityNarrative(req)) {
      events.push(ev);
    }

    expect(events).toEqual([
      { kind: 'session_started', event: { sessionId: 's3' } },
      { kind: 'done', event: { sessionId: 's3' } },
    ]);
    expect(mockClient.compatibilityNarrative).toHaveBeenCalledWith(req);
  });

  it('personalizedCalendar() returns the client result unchanged', async () => {
    const result = {
      days: [
        {
          date: '2026-08-01',
          panchanga: {} as never,
          personal: {} as never,
          transits: [],
          natalActivations: [],
          transitAspects: [],
          dasha: {} as never,
        },
      ],
    };
    mockClient.personalizedCalendar.mockResolvedValue(result);

    const req = {
      customerId: 'cust-4',
      from: '2026-08-01',
      to: '2026-08-31',
      mode: 'vedic' as const,
      language: 'vi',
    };
    const out = await service.personalizedCalendar(req);

    expect(out).toEqual(result);
    expect(mockClient.personalizedCalendar).toHaveBeenCalledWith(req);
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
      date: '2026-08-15',
      purpose: 'marriage',
      mode: 'vedic' as const,
      language: 'vi',
      currentLatitude: 21.0285,
      currentLongitude: 105.8542,
    };
    const out = await service.muhurta(req);

    expect(out).toEqual(result);
    expect(mockClient.muhurta).toHaveBeenCalledWith(req);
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
});
