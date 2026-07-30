import { Inject, Injectable, OnApplicationBootstrap } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import type { AppConfig } from '@/config/app.config';
import { initializeApp, cert, getApps, App } from 'firebase-admin/app';
import { getMessaging, Messaging } from 'firebase-admin/messaging';

@Injectable()
export class FirebaseService implements OnApplicationBootstrap {
  private app: App | null = null;

  constructor(
    @InjectPinoLogger(FirebaseService.name) private readonly logger: PinoLogger,
    @Inject('APP_CONFIG') private readonly appConfig: AppConfig,
  ) {}

  async onApplicationBootstrap(): Promise<void> {
    const { credentialsBase64 } = this.appConfig.firebase;

    if (!credentialsBase64 || !credentialsBase64.trim()) {
      this.logger.warn(
        'FIREBASE_CREDENTIALS_BASE64 is not set — Firebase will not be initialized',
      );
      return;
    }

    try {
      const credentialsJson = Buffer.from(credentialsBase64, 'base64').toString(
        'utf-8',
      );
      const serviceAccount = JSON.parse(credentialsJson) as Record<
        string,
        unknown
      >;

      if (getApps().length === 0) {
        this.app = initializeApp({
          credential: cert(serviceAccount),
        });
        this.logger.info('Firebase app initialized successfully');
      } else {
        this.app = getApps()[0];
      }
    } catch (error) {
      this.logger.error('Failed to initialize Firebase app', error);
      throw error;
    }
  }

  messaging(): Messaging {
    if (!this.app) {
      throw new Error('Firebase app is not initialized');
    }
    return getMessaging(this.app);
  }
}
