import { Inject, Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { OAuth2Client } from 'google-auth-library';
import { JwksClient } from 'jwks-rsa';
import * as jwt from 'jsonwebtoken';
import { createHmac } from 'crypto';

import type { AppConfig } from '@/config/app.config';
import { AppException } from '@common/exceptions';
import type { SocialIdentity } from '../interfaces';
import { SocialProvider } from '../enums';
import {
  APPLE_ISSUER,
  APPLE_JWKS_URI,
  FACEBOOK_DEBUG_TOKEN,
  FACEBOOK_GRAPH_ME,
  FACEBOOK_ISSUER,
  FACEBOOK_JWKS_URI,
} from '../constants';

/**
 * Verifies a mobile social `id_token` SERVER-SIDE per provider and returns the
 * stable provider user id + email. Any verification failure surfaces as
 * AUTH-005 (401) — the catalog code auth.md maps to "invalid/expired token".
 *
 * Each provider lives in its own private method so a branch can be swapped
 * without touching the others. This service is mocked in tests (no real
 * network).
 */

interface AppleClaims {
  sub: string;
  email?: string;
  email_verified?: boolean | string;
  is_private_email?: boolean | string;
}

interface FacebookLimitedClaims {
  sub: string;
  email?: string;
  email_verified?: boolean;
  name?: string;
  picture?: { data?: { url?: string } };
}

@Injectable()
export class SocialVerifierService {
  private readonly appleJwks: JwksClient;
  private readonly facebookJwks: JwksClient;

  constructor(
    @InjectPinoLogger(SocialVerifierService.name)
    private readonly logger: PinoLogger,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {
    this.appleJwks = new JwksClient({ jwksUri: APPLE_JWKS_URI, cache: true });
    this.facebookJwks = new JwksClient({
      jwksUri: FACEBOOK_JWKS_URI,
      cache: true,
    });
  }

  async verify(
    provider: SocialProvider,
    token: string,
  ): Promise<SocialIdentity> {
    try {
      switch (provider) {
        case SocialProvider.APPLE:
          return await this.verifyApple(token);
        case SocialProvider.GOOGLE:
          return await this.verifyGoogle(token);
        case SocialProvider.FACEBOOK:
          return await this.verifyFacebook(token);
        default:
          // Unknown provider — fail loud (DTO @IsEnum guards input, but never
          // resolve undefined from a non-exhaustive switch).
          throw new AppException('AUTH-005', 401);
      }
    } catch (error) {
      if (error instanceof AppException) throw error;
      // Never log the raw token — only the error message/stack.
      this.logger.warn(
        `Social verification failed for provider=${provider}: ${
          error instanceof Error ? error.message : String(error)
        }`,
      );
      throw new AppException('AUTH-005', 401);
    }
  }

  private async verifyApple(token: string): Promise<SocialIdentity> {
    const decoded = jwt.decode(token, { complete: true });
    const kid =
      decoded && typeof decoded === 'object' ? decoded.header.kid : undefined;
    if (!kid) throw new AppException('AUTH-005', 401);

    const signingKey = await this.appleJwks.getSigningKey(kid);
    const publicKey = signingKey.getPublicKey();

    const payload = jwt.verify(token, publicKey, {
      algorithms: ['RS256'],
      audience: this.config.apple.clientId,
      issuer: APPLE_ISSUER,
    }) as jwt.JwtPayload;

    const claims = payload as unknown as AppleClaims;
    const isRelay =
      claims.is_private_email === true || claims.is_private_email === 'true';

    return {
      providerUserId: String(payload.sub),
      email: typeof claims.email === 'string' ? claims.email : undefined,
      emailVerified:
        claims.email_verified === true || claims.email_verified === 'true'
          ? true
          : undefined,
      // Apple only exposes name/email on the FIRST authorization, so they are
      // normally absent here; the mobile may supply them out-of-band later.
      metadata: isRelay ? { isRelay: true } : undefined,
    };
  }

  private async verifyGoogle(token: string): Promise<SocialIdentity> {
    const clientId = this.config.google.clientId;
    const client = new OAuth2Client(clientId);
    const ticket = await client.verifyIdToken({
      idToken: token,
      audience: clientId,
    });
    const payload = ticket.getPayload();
    if (!payload?.sub) {
      throw new AppException('AUTH-005', 401);
    }
    return {
      providerUserId: payload.sub,
      email: payload.email,
      emailVerified:
        typeof payload.email_verified === 'boolean'
          ? payload.email_verified
          : undefined,
      displayName: payload.name,
      firstName: payload.given_name,
      lastName: payload.family_name,
      avatarUrl: payload.picture,
      locale: payload.locale,
      metadata: payload.hd ? { hostedDomain: payload.hd } : undefined,
    };
  }

  private async verifyFacebook(token: string): Promise<SocialIdentity> {
    // iOS 17.4+ Limited Login returns an OIDC JWT (header.payload.sig), not a
    // classic access token. A decodable JWT header routes to JWKS verification;
    // anything else falls back to the classic Graph debug_token flow (Android /
    // ATT-opted-in iOS).
    const decoded = jwt.decode(token, { complete: true });
    if (decoded && typeof decoded === 'object' && decoded.header.kid) {
      return this.verifyFacebookLimited(token, decoded.header.kid);
    }
    return this.verifyFacebookClassic(token);
  }

  private async verifyFacebookLimited(
    token: string,
    kid: string,
  ): Promise<SocialIdentity> {
    const signingKey = await this.facebookJwks.getSigningKey(kid);
    const publicKey = signingKey.getPublicKey();

    const payload = jwt.verify(token, publicKey, {
      algorithms: ['RS256'],
      audience: this.config.facebook.appId,
      issuer: FACEBOOK_ISSUER,
    }) as jwt.JwtPayload;

    const claims = payload as unknown as FacebookLimitedClaims;

    return {
      providerUserId: String(payload.sub),
      email: typeof claims.email === 'string' ? claims.email : undefined,
      emailVerified: claims.email_verified === true ? true : undefined,
      displayName: claims.name,
      avatarUrl: claims.picture?.data?.url,
    };
  }

  private async verifyFacebookClassic(token: string): Promise<SocialIdentity> {
    const appId = this.config.facebook.appId;
    const appSecret = this.config.facebook.appSecret;

    // 1. Bind the token to OUR app. Graph /me returns 200 for a token from ANY
    // Facebook app, so verify is_valid AND that it was issued for our app_id
    // first — otherwise a token minted by another app could spoof an account.
    // The documented access_token for debug_token is the app-access-token form
    // `APP_ID|APP_SECRET`.
    const debugRes = await fetch(
      `${FACEBOOK_DEBUG_TOKEN}?input_token=${encodeURIComponent(token)}` +
        `&access_token=${encodeURIComponent(`${appId}|${appSecret}`)}`,
    );
    if (!debugRes.ok) {
      throw new AppException('AUTH-005', 401);
    }
    const debug = (await debugRes.json()) as {
      data?: { is_valid?: boolean; app_id?: string };
    };
    if (debug.data?.is_valid !== true || debug.data?.app_id !== appId) {
      throw new AppException('AUTH-005', 401);
    }

    // 2. Token is valid and bound to us — fetch id + email (proof on /me).
    const proof = createHmac('sha256', appSecret).update(token).digest('hex');
    const res = await fetch(
      `${FACEBOOK_GRAPH_ME}${encodeURIComponent(token)}&appsecret_proof=${proof}`,
    );
    if (!res.ok) {
      throw new AppException('AUTH-005', 401);
    }
    const data = (await res.json()) as {
      id?: string;
      email?: string;
      name?: string;
      picture?: { data?: { url?: string } };
    };
    if (!data.id) {
      throw new AppException('AUTH-005', 401);
    }
    return {
      providerUserId: data.id,
      email: data.email,
      displayName: data.name,
      avatarUrl: data.picture?.data?.url,
    };
  }
}
