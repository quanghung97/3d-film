// @ts-nocheck
import { jest } from '@jest/globals';
import {
  VedicGrpcClient,
  VedicGrpcTimeoutError,
} from '@/modules/vedic/services/vedic-grpc-client.service';

function setup() {
  const source = {
    next: jest.fn(() => new Promise(() => {})),
    return: jest.fn(async () => ({ done: true })),
    [Symbol.asyncIterator]() {
      return this;
    },
  };
  let callOptions;
  const client = {
    chat: jest.fn((_request, options) => {
      callOptions = options;
      return source;
    }),
    checkCusp: jest.fn((_request, options) => {
      callOptions = options;
      return new Promise(() => {});
    }),
  };
  const service = new VedicGrpcClient(client, {
    vedic: { grpcUnaryTimeoutMs: 5, grpcStreamIdleTimeoutMs: 5 },
  });
  return { source, client, service, options: () => callOptions };
}

describe('VedicGrpcClient cancellation', () => {
  it('aborts the native RPC and tears down the iterator on idle timeout', async () => {
    const f = setup();
    const it = f.service.chat({ message: 'hi' })[Symbol.asyncIterator]();
    await expect(it.next()).rejects.toBeInstanceOf(VedicGrpcTimeoutError);
    expect(f.options().signal.aborted).toBe(true);
    expect(f.source.return).toHaveBeenCalledTimes(1);
  });

  it('forwards consumer return to the source without timing out', async () => {
    const f = setup();
    f.source.next.mockResolvedValueOnce({
      done: false,
      value: { kind: 'text_delta', event: { content: 'hi' } },
    });
    for await (const _ of f.service.chat({ message: 'hi' })) break;
    expect(f.source.return).toHaveBeenCalledTimes(1);
    expect(f.options().signal.aborted).toBe(true);
  });

  it('propagates worker abort immediately even while the source is pending', async () => {
    const f = setup();
    const controller = new AbortController();
    const it = f.service
      .chat({ message: 'hi' }, { signal: controller.signal })
      [Symbol.asyncIterator]();
    const pending = it.next();
    controller.abort(new Error('worker timeout'));
    await expect(pending).rejects.toThrow('worker timeout');
    expect(f.options().signal.aborted).toBe(true);
    expect(f.source.return).toHaveBeenCalledTimes(1);
  });

  it('sets a native deadline and aborts unary I/O when timeout expires', async () => {
    const f = setup();
    await expect(f.service.checkCusp({})).rejects.toBeInstanceOf(
      VedicGrpcTimeoutError,
    );
    expect(f.options().signal.aborted).toBe(true);
    expect(f.options().deadline).toBeInstanceOf(Date);
  });
});
