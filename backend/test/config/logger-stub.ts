import { jest } from '@jest/globals';
import { getLoggerToken } from 'nestjs-pino';
import type { Provider } from '@nestjs/common';

/**
 * No-op PinoLogger stub for unit tests. Each migrated class injects
 * PinoLogger via @InjectPinoLogger(ClassName.name), so test modules must
 * provide a stub for every such token. Use `mockPinoLoggers(...names)` in
 * the providers array of `Test.createTestingModule`.
 */
export const pinoLoggerStub = () => ({
  trace: jest.fn(),
  debug: jest.fn(),
  info: jest.fn(),
  warn: jest.fn(),
  error: jest.fn(),
  fatal: jest.fn(),
  setContext: jest.fn(),
});

export function mockPinoLoggers(...contexts: string[]): Provider[] {
  return contexts.map((ctx) => ({
    provide: getLoggerToken(ctx),
    useValue: pinoLoggerStub(),
  }));
}
