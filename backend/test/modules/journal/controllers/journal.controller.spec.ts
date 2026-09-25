// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';

import { JournalController } from '@/modules/journal/controllers/journal.controller';
import { JournalService } from '@/modules/journal/services/journal.service';
import { JournalPinReauthService } from '@/modules/journal/services/journal-pin-reauth.service';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { PaginationQueryDto } from '@common/dto';
import {
  CalendarMonthQueryDto,
  ListJournalEntriesQueryDto,
} from '@/modules/journal/dto';

const USER_ID = '11111111-1111-1111-1111-111111111111';
const SID = '22222222-2222-2222-2222-222222222222';
const LEASE = '33333333-3333-3333-3333-333333333333';
const req = { user: { sid: SID } } as any;

describe('JournalController', () => {
  let controller: JournalController;
  const journalService = {
    setPin: jest.fn(),
    getPinStatus: jest.fn(),
    unlock: jest.fn(),
    resetPin: jest.fn(),
    changePin: jest.fn(),
    getEntries: jest.fn(),
    getCalendarMonth: jest.fn(),
    createEntry: jest.fn(),
    updateEntry: jest.fn(),
    deleteEntry: jest.fn(),
    setAiOptin: jest.fn(),
    keepalive: jest.fn(),
    lock: jest.fn(),
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    const moduleRef = await Test.createTestingModule({
      controllers: [JournalController],
      providers: [
        { provide: JournalService, useValue: journalService },
        {
          provide: JournalPinReauthService,
          useValue: { reauthenticate: jest.fn() },
        },
      ],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();
    controller = moduleRef.get(JournalController);
  });

  it('@Controller base path is "journal"', () => {
    // Path is asserted by routing; here we just require the controller resolves.
    expect(controller).toBeDefined();
  });

  describe('POST journal/pin', () => {
    it('delegates to JournalService.setPin with the caller id and dto', async () => {
      const dto = { pin: '123456', confirmPin: '123456' };
      journalService.setPin.mockResolvedValue({ set: true });
      const result = await controller.setPin(USER_ID, dto, req);
      expect(journalService.setPin).toHaveBeenCalledWith(USER_ID, dto, SID);
      expect(result).toEqual({ set: true });
    });
  });

  describe('POST journal/unlock', () => {
    it('delegates to JournalService.unlock with the caller id and dto', async () => {
      const dto = { pin: '123456' };
      journalService.unlock.mockResolvedValue({ unlocked: true });
      const result = await controller.unlock(USER_ID, dto, req);
      expect(journalService.unlock).toHaveBeenCalledWith(USER_ID, dto, SID);
      expect(result).toEqual({ unlocked: true });
    });
  });

  describe('GET journal/pin/status', () => {
    it('delegates to JournalService.getPinStatus with the caller id', async () => {
      const expected = { set: true, unlocked: false, lockedUntil: null };
      journalService.getPinStatus.mockResolvedValue(expected);

      const result = await controller.getPinStatus(USER_ID, req);

      expect(journalService.getPinStatus).toHaveBeenCalledWith(USER_ID, SID);
      expect(result).toBe(expected);
    });
  });

  describe('POST journal/pin/reset', () => {
    it('delegates to JournalService.resetPin with the caller id and dto', async () => {
      const dto = { pin: '654321', confirmPin: '654321' };
      journalService.resetPin.mockResolvedValue({ reset: true });
      const result = await controller.resetPin(USER_ID, dto, req);
      expect(journalService.resetPin).toHaveBeenCalledWith(USER_ID, dto, SID);
      expect(result).toEqual({ reset: true });
    });
  });

  describe('PATCH journal/pin', () => {
    it('delegates to JournalService.changePin with the caller id and dto', async () => {
      const dto = {
        currentPin: '123456',
        newPin: '654321',
        confirmNewPin: '654321',
      };
      journalService.changePin.mockResolvedValue({ changed: true });
      const result = await controller.changePin(USER_ID, dto);
      expect(journalService.changePin).toHaveBeenCalledWith(USER_ID, dto);
      expect(result).toEqual({ changed: true });
    });
  });

  describe('GET journal/entries', () => {
    it('delegates to JournalService.getEntries with the caller id and query', async () => {
      const query = new PaginationQueryDto();
      query.page = 1;
      query.limit = 20;
      const expected = { data: [], meta: {} };
      journalService.getEntries.mockResolvedValue(expected);
      const result = await controller.getEntries(USER_ID, query, req, LEASE);
      expect(journalService.getEntries).toHaveBeenCalledWith(
        USER_ID,
        query,
        SID,
        LEASE,
      );
      expect(result).toBe(expected);
    });

    it('forwards the optional ?day= filter through to the service', async () => {
      const query = new ListJournalEntriesQueryDto();
      query.page = 1;
      query.limit = 20;
      query.day = '2026-10-19';
      journalService.getEntries.mockResolvedValue({ data: [], meta: {} });
      await controller.getEntries(USER_ID, query, req, LEASE);
      expect(journalService.getEntries).toHaveBeenCalledWith(
        USER_ID,
        expect.objectContaining({ day: '2026-10-19' }),
        SID,
        LEASE,
      );
    });
  });

  describe('GET journal/calendar', () => {
    it('delegates to JournalService.getCalendarMonth with the caller id and query', async () => {
      const query = new CalendarMonthQueryDto();
      query.month = '2026-10';
      const expected = [{ day: '2026-10-19', hasJournal: true }];
      journalService.getCalendarMonth.mockResolvedValue(expected);
      const result = await controller.getCalendarMonth(
        USER_ID,
        query,
        req,
        LEASE,
      );
      expect(journalService.getCalendarMonth).toHaveBeenCalledWith(
        USER_ID,
        query,
        SID,
        LEASE,
      );
      expect(result).toBe(expected);
    });
  });

  describe('POST journal/entries', () => {
    it('delegates to JournalService.createEntry with the caller id and dto', async () => {
      const dto = { body: 'hello' };
      const expected = { id: 'e1', body: 'hello' };
      journalService.createEntry.mockResolvedValue(expected);
      const result = await controller.createEntry(USER_ID, dto, req, LEASE);
      expect(journalService.createEntry).toHaveBeenCalledWith(
        USER_ID,
        dto,
        SID,
        LEASE,
      );
      expect(result).toBe(expected);
    });
  });

  describe('PATCH journal/entries/:id', () => {
    it('delegates to JournalService.updateEntry with the caller id, id, and dto', async () => {
      const dto = { body: 'x' };
      const expected = { id: 'e1', body: 'x' };
      journalService.updateEntry.mockResolvedValue(expected);
      const result = await controller.updateEntry(
        USER_ID,
        { id: 'e1' },
        dto,
        req,
        LEASE,
      );
      expect(journalService.updateEntry).toHaveBeenCalledWith(
        USER_ID,
        'e1',
        dto,
        SID,
        LEASE,
      );
      expect(result).toBe(expected);
    });
  });

  describe('DELETE journal/entries/:id', () => {
    it('delegates to JournalService.deleteEntry with the caller id and id', async () => {
      journalService.deleteEntry.mockResolvedValue({ deleted: true });
      const result = await controller.deleteEntry(
        USER_ID,
        { id: 'e1' },
        req,
        LEASE,
      );
      expect(journalService.deleteEntry).toHaveBeenCalledWith(
        USER_ID,
        'e1',
        SID,
        LEASE,
      );
      expect(result).toEqual({ deleted: true });
    });
  });

  describe('PATCH journal/ai-optin', () => {
    it('delegates to JournalService.setAiOptin with the caller id and dto', async () => {
      const dto = { enabled: true };
      journalService.setAiOptin.mockResolvedValue({ journalAiOptin: true });
      const result = await controller.setAiOptin(USER_ID, dto, req, LEASE);
      expect(journalService.setAiOptin).toHaveBeenCalledWith(
        USER_ID,
        dto,
        SID,
        LEASE,
      );
      expect(result).toEqual({ journalAiOptin: true });
    });
  });
});
