// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import type { FirebaseService as FirebaseServiceType } from '@common/firebase/firebase.service';
import { mockPinoLoggers } from '../../config/logger-stub';

const mockApp = { name: '[DEFAULT]' };
const mockMessaging = { send: jest.fn() };

const mockInitializeApp = jest.fn(() => mockApp);
const mockCert = jest.fn((serviceAccount) => serviceAccount);
const mockGetApps = jest.fn(() => []);
const mockGetMessaging = jest.fn(() => mockMessaging);

jest.unstable_mockModule('firebase-admin/app', () => ({
  initializeApp: mockInitializeApp,
  cert: mockCert,
  getApps: mockGetApps,
}));

jest.unstable_mockModule('firebase-admin/messaging', () => ({
  getMessaging: mockGetMessaging,
}));

// Dynamic import after mocks are set up
const { FirebaseService } =
  (await import('@common/firebase/firebase.service')) as {
    FirebaseService: typeof FirebaseServiceType;
  };

describe('FirebaseService', () => {
  const mockConfig = (credentialsBase64: string) => ({
    firebase: { credentialsBase64 },
  });

  const validBase64 = Buffer.from(
    JSON.stringify({
      type: 'service_account',
      project_id: 'test-project',
      private_key:
        '-----BEGIN PRIVATE KEY-----\nMOCK\n-----END PRIVATE KEY-----',
      client_email: 'test@test-project.iam.gserviceaccount.com',
    }),
  ).toString('base64');

  beforeEach(() => {
    jest.clearAllMocks();
    mockGetApps.mockReturnValue([]);
  });

  describe('onApplicationBootstrap', () => {
    it('initializes firebase-admin when credentialsBase64 is provided', async () => {
      const moduleRef = await Test.createTestingModule({
        providers: [
          FirebaseService,
          { provide: 'APP_CONFIG', useValue: mockConfig(validBase64) },
          ...mockPinoLoggers('FirebaseService'),
        ],
      }).compile();

      const service = moduleRef.get(FirebaseService);
      await service.onApplicationBootstrap();

      expect(mockInitializeApp).toHaveBeenCalledTimes(1);
      expect(mockCert).toHaveBeenCalledTimes(1);
      expect(mockCert).toHaveBeenCalledWith(
        JSON.parse(Buffer.from(validBase64, 'base64').toString('utf-8')),
      );
    });

    it('does not initialize firebase-admin when credentialsBase64 is empty', async () => {
      const moduleRef = await Test.createTestingModule({
        providers: [
          FirebaseService,
          { provide: 'APP_CONFIG', useValue: mockConfig('') },
          ...mockPinoLoggers('FirebaseService'),
        ],
      }).compile();

      const service = moduleRef.get(FirebaseService);
      await service.onApplicationBootstrap();

      expect(mockInitializeApp).not.toHaveBeenCalled();
    });

    it('does not initialize firebase-admin when credentialsBase64 is blank', async () => {
      const moduleRef = await Test.createTestingModule({
        providers: [
          FirebaseService,
          { provide: 'APP_CONFIG', useValue: mockConfig('   ') },
          ...mockPinoLoggers('FirebaseService'),
        ],
      }).compile();

      const service = moduleRef.get(FirebaseService);
      await service.onApplicationBootstrap();

      expect(mockInitializeApp).not.toHaveBeenCalled();
    });

    it('skips re-initialization when a Firebase app already exists', async () => {
      mockGetApps.mockReturnValue([mockApp]);

      const moduleRef = await Test.createTestingModule({
        providers: [
          FirebaseService,
          { provide: 'APP_CONFIG', useValue: mockConfig(validBase64) },
          ...mockPinoLoggers('FirebaseService'),
        ],
      }).compile();

      const service = moduleRef.get(FirebaseService);
      await service.onApplicationBootstrap();

      expect(mockInitializeApp).not.toHaveBeenCalled();
    });
  });

  describe('messaging', () => {
    it('returns the messaging instance after initialization', async () => {
      const moduleRef = await Test.createTestingModule({
        providers: [
          FirebaseService,
          { provide: 'APP_CONFIG', useValue: mockConfig(validBase64) },
          ...mockPinoLoggers('FirebaseService'),
        ],
      }).compile();

      const service = moduleRef.get(FirebaseService);
      await service.onApplicationBootstrap();

      const messaging = service.messaging();
      expect(mockGetMessaging).toHaveBeenCalledWith(mockApp);
      expect(messaging).toBe(mockMessaging);
    });

    it('throws when messaging is called before initialization', async () => {
      const moduleRef = await Test.createTestingModule({
        providers: [
          FirebaseService,
          { provide: 'APP_CONFIG', useValue: mockConfig(validBase64) },
          ...mockPinoLoggers('FirebaseService'),
        ],
      }).compile();

      const service = moduleRef.get(FirebaseService);
      expect(() => service.messaging()).toThrow(
        'Firebase app is not initialized',
      );
    });

    it('throws when credentials were empty so no init happened', async () => {
      const moduleRef = await Test.createTestingModule({
        providers: [
          FirebaseService,
          { provide: 'APP_CONFIG', useValue: mockConfig('') },
          ...mockPinoLoggers('FirebaseService'),
        ],
      }).compile();

      const service = moduleRef.get(FirebaseService);
      await service.onApplicationBootstrap();

      expect(() => service.messaging()).toThrow(
        'Firebase app is not initialized',
      );
    });
  });
});
