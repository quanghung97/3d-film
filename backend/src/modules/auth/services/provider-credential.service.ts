import { Inject, Injectable } from '@nestjs/common';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import * as jwt from 'jsonwebtoken';

import type { AppConfig } from '@/config/app.config';
import { SocialProvider } from '../enums';
import {
  APPLE_CLIENT_SECRET_TTL_SECONDS,
  APPLE_ISSUER,
  APPLE_REVOKE_URL,
  APPLE_TOKEN_URL,
} from '../constants';

/** What the exchange yields. Deliberately carries no echo of the input code. */
export interface ProviderCredential {
  refreshToken: string;
}

/**
 * Exchanges a provider AUTHORIZATION CODE for a provider REFRESH TOKEN, so the
 * account-deletion flow can later revoke the provider grant (App Store Review
 * Guideline 5.1.1(v) requires this for Sign in with Apple).
 *
 * Why a code and not the `id_token` we already receive: an id_token is a signed
 * assertion of identity: it is not a grant and cannot be exchanged for one.
 * Apple's `/auth/revoke` needs a refresh or access token, and the only way to
 * obtain either is the authorization-code exchange performed here.
 *
 * INERT UNTIL MOBILE SENDS A CODE. `authorization_code` is optional on the auth
 * DTOs, and `APPLE_TEAM_ID`/`APPLE_KEY_ID` are optional env vars — with either
 * missing this service no-ops. That is intentional: the backend half ships
 * first and starts capturing the moment the mobile release lands.
 *
 * FAILURE POLICY: capture must never break sign-in. Every failure path returns
 * `null` and logs at warn. Losing revocability for one identity is bad; failing
 * the user's login over it is worse.
 */
@Injectable()
export class ProviderCredentialService {
  constructor(
    @InjectPinoLogger(ProviderCredentialService.name)
    private readonly logger: PinoLogger,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {}

  /**
   * @returns the provider refresh token, or `null` when capture is impossible
   *          for ANY reason (unsupported provider, missing config, provider
   *          rejection, transport failure, or a response without a refresh
   *          token). Callers must treat `null` as "not revocable later", never
   *          as an error to surface.
   */
  async exchange(
    provider: SocialProvider,
    authorizationCode: string,
  ): Promise<ProviderCredential | null> {
    try {
      switch (provider) {
        case SocialProvider.APPLE:
          return await this.exchangeApple(authorizationCode);
        default:
          // Only Apple is in scope. App Store Review Guideline 5.1.1(v)
          // REQUIRES revoking a Sign in with Apple grant on account deletion;
          // Google and Facebook carry no equivalent obligation, so we do not
          // capture a credential we would never use. Deleting the account
          // still removes the identity row either way — the difference is
          // only whether the provider-side grant is additionally revoked.
          //
          // Never send an authorization code to a token endpoint we have no
          // revoke path for: that would exchange a live credential for no
          // purpose and give us a secret to store for nothing.
          return null;
      }
    } catch (err) {
      this.logger.warn(
        `provider credential capture failed for ${provider}: ${
          err instanceof Error ? err.message : String(err)
        }`,
      );
      return null;
    }
  }

  /**
   * Revoke a previously captured Apple grant. This is the obligation the whole
   * capture path exists to serve (App Store Review Guideline 5.1.1(v)).
   *
   * @returns `true` when Apple accepted the revocation. `false` means "not
   *          revoked, try again later" — the caller decides whether to retry
   *          or abandon. Never throws: a purge must not be blocked by a
   *          provider being unreachable.
   *
   * Apple returns 200 with an empty body on success. It also returns 400
   * `invalid_grant` for a token that is already dead — which IS the desired end
   * state, so that case counts as success rather than an endless retry.
   */
  async revokeApple(refreshToken: string): Promise<boolean> {
    const { clientId, teamId, keyId, signInPrivateKey } = this.config.apple;
    if (!clientId || !teamId || !keyId || !signInPrivateKey) {
      this.logger.warn(
        'apple revocation skipped: sign-in revocation config incomplete',
      );
      return false;
    }

    try {
      const clientSecret = this.buildAppleClientSecret(
        clientId,
        teamId,
        keyId,
        signInPrivateKey,
      );
      const res = await fetch(APPLE_REVOKE_URL, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: new URLSearchParams({
          client_id: clientId,
          client_secret: clientSecret,
          token: refreshToken,
          token_type_hint: 'refresh_token',
        }).toString(),
      });

      if (res.ok) return true;

      if (res.status === 400) {
        // Already revoked or expired. The grant is gone either way, which is
        // exactly what we wanted — retrying would never succeed.
        this.logger.warn(
          'apple revocation returned 400; treating the grant as already revoked',
        );
        return true;
      }

      this.logger.warn(`apple revocation rejected with status ${res.status}`);
      return false;
    } catch (err) {
      this.logger.warn(
        `apple revocation failed: ${
          err instanceof Error ? err.message : String(err)
        }`,
      );
      return false;
    }
  }

  private async exchangeApple(
    code: string,
  ): Promise<ProviderCredential | null> {
    const { clientId, teamId, keyId, signInPrivateKey } = this.config.apple;
    if (!clientId || !teamId || !keyId || !signInPrivateKey) {
      this.logger.debug(
        'apple credential capture skipped: sign-in revocation config incomplete',
      );
      return null;
    }

    const clientSecret = this.buildAppleClientSecret(
      clientId,
      teamId,
      keyId,
      signInPrivateKey,
    );

    return this.postForRefreshToken(APPLE_TOKEN_URL, {
      client_id: clientId,
      client_secret: clientSecret,
      code,
      grant_type: 'authorization_code',
    });
  }

  /**
   * The OAuth2 form-encoded token exchange. Kept separate from Apple's
   * credential construction so a second provider could be added later without
   * touching the transport — today only Apple needs it.
   */
  private async postForRefreshToken(
    url: string,
    form: Record<string, string>,
  ): Promise<ProviderCredential | null> {
    const res = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams(form).toString(),
    });

    if (!res.ok) {
      // Body may carry `error_description`, but it can echo the code — log the
      // status only.
      this.logger.warn(
        `provider token exchange rejected with status ${res.status}`,
      );
      return null;
    }

    const body = (await res.json()) as { refresh_token?: unknown };
    const refreshToken = body.refresh_token;
    if (typeof refreshToken !== 'string' || refreshToken.length === 0) {
      // Normal when the code was already redeemed: the provider returns an
      // access token with no refresh token. Not an error, just uncapturable.
      this.logger.warn(
        'provider token exchange returned no refresh token; identity will not be revocable',
      );
      return null;
    }

    return { refreshToken };
  }

  /**
   * Apple requires the `client_secret` to be an ES256 JWT signed with the
   * Sign in with Apple private key (`.p8`), issued by the team and scoped to
   * Apple's auth service. It is short-lived and minted per exchange.
   */
  private buildAppleClientSecret(
    clientId: string,
    teamId: string,
    keyId: string,
    privateKey: string,
  ): string {
    const now = Math.floor(Date.now() / 1000);
    return jwt.sign(
      {
        iss: teamId,
        iat: now,
        exp: now + APPLE_CLIENT_SECRET_TTL_SECONDS,
        aud: APPLE_ISSUER,
        sub: clientId,
      },
      privateKey,
      { algorithm: 'ES256', keyid: keyId },
    );
  }
}
