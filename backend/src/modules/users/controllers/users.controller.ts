import { randomBytes } from 'crypto';

import {
  BadRequestException,
  Body,
  Controller,
  Delete,
  Headers,
  HttpCode,
  HttpStatus,
  Patch,
  Req,
  UseGuards,
} from '@nestjs/common';
import type { Request } from 'express';
import {
  ApiBearerAuth,
  ApiHeader,
  ApiOperation,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';

import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { CurrentUserId } from '@common/decorators/current-user.decorator';
import { AccountDeletionService } from '@/modules/account-deletion/services/account-deletion.service';
import type { DeletionAcceptedResponse } from '@/modules/account-deletion/interfaces';
import { UsersService } from '../services/users.service';
import { UpdateInterpretationPreferencesDto } from '../dto';
import type { CanonicalUserSnapshot } from '../interfaces';

/**
 * Minimum idempotency-key length. The contract requires >=128 bits of entropy;
 * base64url-encoding 16 bytes yields 22 chars, so anything shorter cannot carry
 * it. After the first call every session is revoked, making this key the only
 * handle the client has on its own deletion — a guessable one would let someone
 * else resolve another user's request.
 */
const MIN_IDEMPOTENCY_KEY_LENGTH = 22;

/**
 * Dev API hosts (e.g. api-astara-dev.example.com) skip the recovery window.
 * Reads the raw Host header: `request.hostname` honours X-Forwarded-Host
 * (trust proxy is on), which a client could set to opt into erasure.
 */
const isDevApiHost = (request?: Request): boolean =>
  /-dev(\.|:|$)/i.test(request?.headers?.host ?? '');

@ApiTags('Users')
@ApiBearerAuth()
@Controller('users')
@UseGuards(JwtAuthGuard)
export class UsersController {
  constructor(
    private readonly usersService: UsersService,
    private readonly accountDeletion: AccountDeletionService,
  ) {}

  @Delete('me')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Delete the signed-in account using the configured recovery policy',
    description:
      'Every accepted deletion revokes all sessions. By default, application data ' +
      'is retained for 30 days, until scheduledDeletionAt. Other positive grace-period ' +
      'values use that many seconds, except exactly 15: this value performs permanent ' +
      'erasure in the request transaction without a recovery window, scheduler or queue. ' +
      'Immediate deletion returns 200 only after erasure and residue certification; ' +
      'it omits scheduledDeletionAt. Retrying a pending deferred request in this mode ' +
      'erases it immediately instead of replaying its old deadline. Unfinished non-pending ' +
      'requests return 503 rather than reporting completed erasure. ' +
      'If ACCOUNT_PURGE_ENABLED is false it returns 503 ' +
      'without deactivating the account. Any erasure failure rolls back the transaction. ' +
      'For deferred deletion, signing in before the deadline requires explicit ' +
      'reactivation consent; confirmation cancels deletion. Otherwise the account ' +
      'remains inactive until the scheduler and worker permanently erase its data.\n\n' +
      'Deleting does NOT cancel an active App Store / Google Play subscription ' +
      '— the store owns that billing relationship and the user must cancel it ' +
      'there. Quota consumption survives within its current window, so ' +
      'deleting and re-registering does not reset it; no content is restored.\n\n' +
      'Send an `Idempotency-Key` header: sessions are revoked by the time a ' +
      'retry could be sent, so that key is the only way to resolve a lost ' +
      'response. Generate it with >=128 bits of entropy and persist it before ' +
      'the first attempt. It is optional only for backward compatibility with ' +
      'already-shipped clients — omit it and the server mints one, which means ' +
      'a lost response CANNOT be recovered.',
  })
  @ApiHeader({
    name: 'Idempotency-Key',
    required: false,
    description:
      'Client-generated, cryptographically random, >=128 bits. Reused verbatim ' +
      'on every retry. Only its hash is stored. Omitted only by legacy clients.',
  })
  @ApiResponse({ status: 200, description: 'account_deleted' })
  @ApiResponse({
    status: 400,
    description: 'Idempotency-Key supplied but shorter than 22 characters',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({
    status: 503,
    description:
      'Immediate deletion requested while ACCOUNT_PURGE_ENABLED is false',
  })
  deleteAccount(
    @CurrentUserId() userId: string,
    @Headers('idempotency-key') idempotencyKey?: string,
    @Req() request?: Request,
  ): Promise<DeletionAcceptedResponse> {
    const key = idempotencyKey?.trim();
    const eraseNow = isDevApiHost(request);

    // No header: an already-shipped client. Mint a key rather than reject —
    // rejecting would remove the ability to delete an account from every user
    // who has not yet updated, and deletion is exactly the operation that must
    // never become unreachable. Such a caller forfeits the retry-after-
    // revocation guarantee (it has nothing to resend), but its deletion works
    // exactly as that app version already expects.
    if (!key) {
      return this.accountDeletion.requestDeletion(
        userId,
        randomBytes(32).toString('base64url'),
        new Date(),
        eraseNow,
      );
    }

    // A SUPPLIED key is honoured on retry, so it must carry real entropy:
    // after the first call every session is revoked, leaving that key as the
    // only handle on the deletion. A guessable one would let someone else
    // resolve another user's request.
    if (key.length < MIN_IDEMPOTENCY_KEY_LENGTH) {
      throw new BadRequestException(
        `Idempotency-Key must be at least ${MIN_IDEMPOTENCY_KEY_LENGTH} characters`,
      );
    }
    return this.accountDeletion.requestDeletion(
      userId,
      key,
      new Date(),
      eraseNow,
    );
  }

  @Patch('me/interpretation-preferences')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Update astrology mode and reading preferences (partial)',
  })
  @ApiResponse({ status: 200, description: 'updated user profile' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  updateInterpretationPreferences(
    @CurrentUserId() userId: string,
    @Body() dto: UpdateInterpretationPreferencesDto,
  ): Promise<CanonicalUserSnapshot> {
    return this.usersService.updateInterpretationPreferences(userId, dto);
  }
}
