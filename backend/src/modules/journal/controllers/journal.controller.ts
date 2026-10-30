import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
  Post,
  Query,
  UseGuards,
  HttpCode,
  HttpStatus,
  Headers,
  Req,
} from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOperation,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { CurrentUserId } from '@common/decorators';

import type { Request } from 'express';
import { JournalPinReauthService } from '../services/journal-pin-reauth.service';
import { JournalService } from '../services/journal.service';
import {
  CalendarMonthQueryDto,
  ChangePinDto,
  CreateJournalEntryDto,
  JournalEntryIdParamDto,
  JournalLeaseDto,
  ListJournalEntriesQueryDto,
  ResetPinDto,
  ReauthPinDto,
  SetAiOptinDto,
  SetPinDto,
  JournalPinStatusDto,
  UnlockDto,
  UpdateJournalEntryDto,
} from '../dto';

/**
 * F04 Journal routes (docs/srs/04-features/F04-journal.md). All routes require a
 * valid JWT (JwtAuthGuard); PIN-set/unlock/reset own the PIN lifecycle and the
 * entry CRUD endpoints require the PIN to have been set (journal is never
 * paywalled — PRIN-003).
 */
@ApiTags('Journal')
@ApiBearerAuth()
@Controller('journal')
@UseGuards(JwtAuthGuard)
export class JournalController {
  constructor(
    private readonly journalService: JournalService,
    private readonly pinReauth: JournalPinReauthService,
  ) {}

  @Post('pin/reauth')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Verify identity and issue a one-use PIN reset token',
  })
  reauthenticate(@CurrentUserId() userId: string, @Body() dto: ReauthPinDto) {
    return this.pinReauth.reauthenticate(userId, dto);
  }

  @Post('pin')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Set a journal PIN for the first time (hashed)' })
  @ApiResponse({ status: 200, description: 'PIN set' })
  @ApiResponse({
    status: 400,
    description: 'VAL-001 — PIN must be 6 digits and match confirmation',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  setPin(
    @CurrentUserId() userId: string,
    @Body() dto: SetPinDto,
    @Req() req: Request,
  ): Promise<{ set: true; leaseId: string }> {
    return this.journalService.setPin(userId, dto, this.sid(req));
  }

  @Get('pin/status')
  @ApiOperation({ summary: 'Read the current journal PIN gate status' })
  @ApiResponse({ status: 200, type: JournalPinStatusDto })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  getPinStatus(
    @CurrentUserId() userId: string,
    @Req() req: Request,
  ): Promise<JournalPinStatusDto> {
    return this.journalService.getPinStatus(userId, this.sid(req));
  }

  @Post('unlock')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Unlock the journal session with the PIN' })
  @ApiResponse({ status: 200, description: 'Unlocked' })
  @ApiResponse({
    status: 401,
    description: 'VAL-001 — wrong PIN (attempts left)',
  })
  @ApiResponse({
    status: 423,
    description: 'AUTH-004 — 3 wrong attempts → journal locked 3h',
  })
  unlock(
    @CurrentUserId() userId: string,
    @Body() dto: UnlockDto,
    @Req() req: Request,
  ): Promise<{ unlocked: true; leaseId: string }> {
    return this.journalService.unlock(userId, dto, this.sid(req));
  }

  @Post('lock')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Re-lock only the current journal lease' })
  lock(
    @CurrentUserId() userId: string,
    @Req() req: Request,
    @Body() dto: JournalLeaseDto,
  ) {
    return this.journalService.lock(userId, this.sid(req), dto.leaseId);
  }

  @Post('keepalive')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Extend the current journal lease by 60 idle minutes',
  })
  keepalive(
    @CurrentUserId() userId: string,
    @Req() req: Request,
    @Body() dto: JournalLeaseDto,
  ) {
    return this.journalService.keepalive(userId, this.sid(req), dto.leaseId);
  }

  @Patch('pin')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Change the journal PIN, proving knowledge of the current one',
  })
  @ApiResponse({ status: 200, description: 'PIN changed; session stays open' })
  @ApiResponse({
    status: 400,
    description:
      'VAL-001 — no PIN set yet, or the new PIN and confirmation differ',
  })
  @ApiResponse({
    status: 401,
    description: 'VAL-001 — wrong current PIN (counts toward the lockout)',
  })
  @ApiResponse({
    status: 423,
    description: 'AUTH-004 — journal locked after 3 wrong attempts',
  })
  changePin(
    @CurrentUserId() userId: string,
    @Body() dto: ChangePinDto,
  ): Promise<{ changed: true }> {
    return this.journalService.changePin(userId, dto);
  }

  @Post('pin/reset')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Forgot-PIN reset: re-auth permits overwriting the PIN',
  })
  @ApiResponse({ status: 200, description: 'PIN reset, lock cleared' })
  @ApiResponse({
    status: 400,
    description: 'VAL-001 — PIN must be 6 digits and match confirmation',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  resetPin(
    @CurrentUserId() userId: string,
    @Body() dto: ResetPinDto,
    @Req() req: Request,
  ): Promise<{ reset: true; leaseId: string }> {
    return this.journalService.resetPin(userId, dto, this.sid(req));
  }

  @Get('entries')
  @ApiOperation({ summary: 'List journal entries (paginated, owner-only)' })
  @ApiResponse({ status: 200, description: 'Paginated journal entries' })
  @ApiResponse({ status: 400, description: 'VAL-001 — journal PIN required' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  getEntries(
    @CurrentUserId() userId: string,
    @Query() query: ListJournalEntriesQueryDto,
    @Req() req: Request,
    @Headers('x-journal-lease-id') leaseId: string,
  ) {
    return this.journalService.getEntries(
      userId,
      query,
      this.sid(req),
      leaseId,
    );
  }

  @Get('calendar')
  @ApiOperation({ summary: "A month's journal day markers (owner-only)" })
  @ApiResponse({ status: 200, description: 'Days of the month with an entry' })
  @ApiResponse({ status: 400, description: 'VAL-001 — journal PIN required' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT / locked' })
  getCalendarMonth(
    @CurrentUserId() userId: string,
    @Query() query: CalendarMonthQueryDto,
    @Req() req: Request,
    @Headers('x-journal-lease-id') leaseId: string,
  ) {
    return this.journalService.getCalendarMonth(
      userId,
      query,
      this.sid(req),
      leaseId,
    );
  }

  @Post('entries')
  @ApiOperation({ summary: 'Create a journal entry (timestamp = now)' })
  @ApiResponse({ status: 201, description: 'Journal entry created' })
  @ApiResponse({
    status: 400,
    description: 'VAL-001 — empty body or backdated timestamp',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  createEntry(
    @CurrentUserId() userId: string,
    @Body() dto: CreateJournalEntryDto,
    @Req() req: Request,
    @Headers('x-journal-lease-id') leaseId: string,
  ) {
    return this.journalService.createEntry(userId, dto, this.sid(req), leaseId);
  }

  @Patch('entries/:id')
  @ApiOperation({ summary: 'Update a journal entry body (no backdate)' })
  @ApiResponse({ status: 200, description: 'Journal entry updated' })
  @ApiResponse({ status: 404, description: 'RES-001 — entry not found' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  updateEntry(
    @CurrentUserId() userId: string,
    @Param() { id }: JournalEntryIdParamDto,
    @Body() dto: UpdateJournalEntryDto,
    @Req() req: Request,
    @Headers('x-journal-lease-id') leaseId: string,
  ) {
    return this.journalService.updateEntry(
      userId,
      id,
      dto,
      this.sid(req),
      leaseId,
    );
  }

  @Delete('entries/:id')
  @ApiOperation({ summary: 'Hard-delete a journal entry (no undo)' })
  @ApiResponse({ status: 200, description: 'Journal entry deleted' })
  @ApiResponse({ status: 404, description: 'RES-001 — entry not found' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  deleteEntry(
    @CurrentUserId() userId: string,
    @Param() { id }: JournalEntryIdParamDto,
    @Req() req: Request,
    @Headers('x-journal-lease-id') leaseId: string,
  ): Promise<{ deleted: true }> {
    return this.journalService.deleteEntry(userId, id, this.sid(req), leaseId);
  }

  @Patch('ai-optin')
  @ApiOperation({
    summary: 'Set the AI journal-read opt-in to an explicit value (idempotent)',
  })
  @ApiResponse({ status: 200, description: 'The stored journal_ai_optin' })
  @ApiResponse({
    status: 400,
    description: 'VAL-001 — journal PIN required, or `enabled` missing',
  })
  @ApiResponse({ status: 401, description: 'AUTH-013 — journal re-locked' })
  setAiOptin(
    @CurrentUserId() userId: string,
    @Body() dto: SetAiOptinDto,
    @Req() req: Request,
    @Headers('x-journal-lease-id') leaseId: string,
  ): Promise<{ journalAiOptin: boolean }> {
    return this.journalService.setAiOptin(userId, dto, this.sid(req), leaseId);
  }

  private sid(req: Request): string | undefined {
    return (req as Request & { user?: { sid?: string } }).user?.sid;
  }
}
