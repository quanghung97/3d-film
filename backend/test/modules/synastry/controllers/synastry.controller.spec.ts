// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { NotFoundException } from '@nestjs/common';

import { AppException } from '@common/exceptions';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { SynastryController } from '@/modules/synastry/controllers/synastry.controller';
import { SynastryService } from '@/modules/synastry/services/synastry.service';
import { SynastryWalletService } from '@/modules/synastry/services/synastry-wallet.service';
import { CreateTurnDto } from '@/modules/synastry/dto/create-turn.dto';
import { CreateProfileDto } from '@/modules/synastry/dto/create-profile.dto';

describe('SynastryController', () => {
  let controller: SynastryController;
  let synastry: any;
  let wallet: any;

  beforeEach(async () => {
    jest.clearAllMocks();
    synastry = {
      sendTurn: jest.fn().mockResolvedValue({ id: 't1', status: 'pending' }),
      createProfile: jest.fn().mockResolvedValue({ id: 'p1' }),
      getProfiles: jest.fn().mockResolvedValue([]),
      getTurns: jest
        .fn()
        .mockResolvedValue({ items: [], total: 0, page: 1, limit: 20 }),
      openTurn: jest.fn().mockResolvedValue({ id: 't1' }),
    };
    wallet = {
      getSnapshot: jest.fn().mockResolvedValue({
        turnsRemaining: 0,
        turnGrant: 1,
        profilesUsed: 0,
        profileCap: 1,
        tier: 'free',
        canCreateProfile: true,
        contentLocked: false,
      }),
    };

    const moduleRef = await Test.createTestingModule({
      controllers: [SynastryController],
      providers: [
        { provide: SynastryService, useValue: synastry },
        { provide: SynastryWalletService, useValue: wallet },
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
    expect(synastry.sendTurn).toHaveBeenCalledWith('u1', dto);
  });

  it('POST /synastry/profiles delegates to createProfile', async () => {
    const dto = new CreateProfileDto();
    dto.name = 'A';
    await controller.createProfile('u1', dto);
    expect(synastry.createProfile).toHaveBeenCalledWith('u1', dto);
  });

  it('GET /synastry/profiles delegates to getProfiles', async () => {
    await controller.getProfiles('u1');
    expect(synastry.getProfiles).toHaveBeenCalledWith('u1');
  });

  it('GET /synastry delegates to getTurns', async () => {
    const query = { page: 1, limit: 20, offset: 0 } as any;
    await controller.getTurns('u1', query);
    expect(synastry.getTurns).toHaveBeenCalledWith('u1', query);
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
