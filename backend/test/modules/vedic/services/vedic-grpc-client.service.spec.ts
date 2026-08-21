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
  let mockClient: { chat: jest.Mock; rectifyBirthTime: jest.Mock };

  beforeEach(async () => {
    mockClient = {
      chat: jest.fn(),
      rectifyBirthTime: jest.fn(),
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
});
