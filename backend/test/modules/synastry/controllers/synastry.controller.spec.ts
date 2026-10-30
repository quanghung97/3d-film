// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import {
  BadRequestException,
  ForbiddenException,
  NotFoundException,
} from '@nestjs/common';

import { AppException } from '@common/exceptions';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { SynastryController } from '@/modules/synastry/controllers/synastry.controller';
import { SynastryService } from '@/modules/synastry/services/synastry.service';
import { SynastryWalletService } from '@/modules/synastry/services/synastry-wallet.service';
import { SynastryStreamService } from '@/modules/synastry/services/synastry-stream.service';
import { CreateTurnDto } from '@/modules/synastry/dto/create-turn.dto';
import { CreateProfileDto } from '@/modules/synastry/dto/create-profile.dto';

describe('SynastryController', () => {
  let controller: SynastryController;
  let synastry: any;
  let wallet: any;
  let stream: any;

  beforeEach(async () => {
    jest.clearAllMocks();
    synastry = {
      sendTurn: jest.fn().mockResolvedValue({ id: 't1', status: 'pending' }),
      createProfile: jest.fn().mockResolvedValue({ id: 'p1' }),
      getProfiles: jest.fn().mockResolvedValue([]),
      getTurns: jest
        .fn()
        .mockResolvedValue({ items: [], total: 0, page: 1, limit: 20 }),
      getTurn: jest.fn().mockResolvedValue({ id: 't1', status: 'pending' }),
      openTurn: jest.fn().mockResolvedValue({ id: 't1' }),
    };
    wallet = {
      getSnapshot: jest.fn().mockResolvedValue({
        turnsRemaining: 0,
        turnGrant: 1,
        profilesUsed: 0,
        profileCap: 5,
        tier: 'free',
        canCreateProfile: true,
        contentLocked: false,
      }),
    };

    stream = {
      assertStreamable: jest.fn().mockResolvedValue({ id: 't1' }),
      events: jest.fn().mockReturnValue(
        (async function* () {
          // no frames — the route closes the response immediately
        })(),
      ),
    };

    const moduleRef = await Test.createTestingModule({
      controllers: [SynastryController],
      providers: [
        { provide: SynastryService, useValue: synastry },
        { provide: SynastryWalletService, useValue: wallet },
        { provide: SynastryStreamService, useValue: stream },
      ],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();

    controller = moduleRef.get(SynastryController);
  });

  it('POST /synastry delegates to sendTurn', async () => {
    const dto = new CreateTurnDto();
    dto.profileId = 'p1';
    await controller.sendTurn('u1', dto);
    expect(synastry.sendTurn).toHaveBeenCalledWith('u1', dto, 'en');
  });

  it.each([
    ['en', { language: 'vi' }, 'vi'],
    ['vi-VN', { language: 'en' }, 'en'],
    ['vi-VN', undefined, 'vi'],
    ['fr', { language: 'unsupported' }, 'fr'],
  ])(
    'resolves timeline language from %s and the authenticated preference',
    async (language, user, expected) => {
      const dto = new CreateTurnDto();
      dto.profileId = 'p1';

      await controller.sendTurn('u1', dto, language, user);

      expect(synastry.sendTurn).toHaveBeenCalledWith('u1', dto, expected);
    },
  );

  it.each([
    ['vi', 'en', 'en'],
    ['en', 'vi', 'vi'],
  ])(
    'uses body language %s over authenticated language %s and i18n language %s',
    async (language, saved, i18nLanguage) => {
      const dto = Object.assign(new CreateTurnDto(), {
        profileId: 'p1',
        language,
      });

      await controller.sendTurn('u1', dto, i18nLanguage, { language: saved });

      expect(synastry.sendTurn).toHaveBeenCalledWith('u1', dto, language);
    },
  );

  it.each([
    'en',
    'es',
    'fr',
    'zh',
    'ja',
    'ko',
    'vi',
    'de',
    'ar',
    'id',
    'hi',
    'it',
    'nl',
    'pl',
    'pt',
    'ru',
    'th',
    'tr',
  ])(
    'preserves shared enum language %s across profile, normalized request and explicit body',
    async (language) => {
      const dto = Object.assign(new CreateTurnDto(), { profileId: 'p1' });
      await controller.sendTurn('u1', dto, 'en', { language });
      expect(synastry.sendTurn).toHaveBeenLastCalledWith('u1', dto, language);
      await controller.sendTurn('u1', dto, `${language.toUpperCase()}-XX`, {
        language: 'unsupported',
      });
      expect(synastry.sendTurn).toHaveBeenLastCalledWith('u1', dto, language);
      dto.language = language;
      await controller.sendTurn('u1', dto, 'vi', { language: 'en' });
      expect(synastry.sendTurn).toHaveBeenLastCalledWith('u1', dto, language);
    },
  );

  it('POST /synastry/profiles delegates to createProfile', async () => {
    const dto = new CreateProfileDto();
    dto.name = 'A';
    await controller.createProfile('u1', dto);
    expect(synastry.createProfile).toHaveBeenCalledWith('u1', dto);
  });

  // The list takes no query parameters at all: `astrologyMode` is captured on
  // POST and echoed back per profile, and the list always returns every saved
  // partner. Asserting the exact call shape keeps a filter from creeping back.
  it('GET /synastry/profiles delegates with the user id alone', async () => {
    await controller.getProfiles('u1');
    expect(synastry.getProfiles).toHaveBeenCalledWith('u1');
  });

  it('GET /synastry delegates to getTurns', async () => {
    const query = { page: 1, limit: 20, offset: 0 } as any;
    await controller.getTurns('u1', query);
    expect(synastry.getTurns).toHaveBeenCalledWith('u1', query);
  });

  it('GET /synastry/:id delegates to getTurn', async () => {
    await controller.getTurn('u1', { id: 't1' });
    expect(synastry.getTurn).toHaveBeenCalledWith('u1', 't1');
  });

  describe('GET /synastry/:id/events', () => {
    function makeResponse() {
      const listeners: Record<string, ((...args: unknown[]) => void)[]> = {};
      return {
        writeHead: jest.fn(),
        write: jest.fn().mockReturnValue(true),
        end: jest.fn(),
        on: jest.fn((event: string, cb: (...args: unknown[]) => void) => {
          (listeners[event] ??= []).push(cb);
        }),
        once: jest.fn(),
        removeListener: jest.fn(),
        writableEnded: false,
        destroyed: false,
      };
    }

    it('authorizes before committing the response to SSE', async () => {
      stream.assertStreamable.mockRejectedValue(new ForbiddenException());
      const response = makeResponse();

      await expect(
        controller.streamTurnEvents(
          'u1',
          { id: 't1' },
          { after: 0 },
          undefined,
          response as any,
        ),
      ).rejects.toBeInstanceOf(ForbiddenException);

      // A refusal must stay an ordinary HTTP error, not an opaque 200 stream.
      expect(response.writeHead).not.toHaveBeenCalled();
      expect(stream.events).not.toHaveBeenCalled();
    });

    it('writes each frame as an SSE event carrying its sequence as the id', async () => {
      stream.events.mockReturnValue(
        (async function* () {
          yield {
            sequence: 1,
            kind: 'text_delta',
            turnId: 't1',
            content: 'Hi',
          };
          yield { sequence: 2, kind: 'done', turnId: 't1' };
        })(),
      );
      const response = makeResponse();

      await controller.streamTurnEvents(
        'u1',
        { id: 't1' },
        { after: 0 },
        undefined,
        response as any,
      );

      expect(response.writeHead).toHaveBeenCalledWith(
        200,
        expect.objectContaining({ 'Content-Type': 'text/event-stream' }),
      );
      const frames = response.write.mock.calls.map(([chunk]) => chunk);
      expect(frames[0]).toContain('id: 1');
      expect(frames[0]).toContain('"content":"Hi"');
      expect(frames[1]).toContain('id: 2');
      expect(response.end).toHaveBeenCalled();
    });

    it('resumes from Last-Event-ID when no ?after is given', async () => {
      const response = makeResponse();

      await controller.streamTurnEvents(
        'u1',
        { id: 't1' },
        { after: 0 },
        '7',
        response as any,
      );

      expect(stream.events).toHaveBeenCalledWith(
        'u1',
        't1',
        7,
        expect.anything(),
      );
    });

    it('rejects a malformed Last-Event-ID', async () => {
      const response = makeResponse();

      await expect(
        controller.streamTurnEvents(
          'u1',
          { id: 't1' },
          { after: 0 },
          'not-a-number',
          response as any,
        ),
      ).rejects.toBeInstanceOf(BadRequestException);
    });
  });

  it('POST /synastry/:id/open delegates to openTurn', async () => {
    await controller.openTurn('u1', { id: 't1' });
    expect(synastry.openTurn).toHaveBeenCalledWith('u1', 't1');
  });

  it('GET /synastry/wallet delegates to ensureWallet', async () => {
    await controller.getWallet('u1');
    expect(wallet.getSnapshot).toHaveBeenCalledWith('u1');
  });

  it('propagates QUOTA-001 from sendTurn (→ 402 at the filter)', async () => {
    synastry.sendTurn.mockRejectedValue(new AppException('QUOTA-001', 402));
    await expect(
      controller.sendTurn('u1', new CreateTurnDto()),
    ).rejects.toMatchObject({
      code: 'QUOTA-001',
      status: 402,
    });
  });

  it('propagates AUTH-003 from sendTurn (→ 401 at the filter)', async () => {
    synastry.sendTurn.mockRejectedValue(new AppException('AUTH-003', 401));
    await expect(
      controller.sendTurn('u1', new CreateTurnDto()),
    ).rejects.toMatchObject({
      code: 'AUTH-003',
      status: 401,
    });
  });

  it('has NO edit/delete profile endpoints (profiles are immutable)', () => {
    expect(typeof (controller as any).updateProfile).toBe('undefined');
    expect(typeof (controller as any).deleteProfile).toBe('undefined');
  });
});
