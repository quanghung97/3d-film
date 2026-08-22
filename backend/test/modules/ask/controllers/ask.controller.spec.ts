// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';

import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { AskController } from '@/modules/ask/controllers/ask.controller';
import { AskService } from '@/modules/ask/services/ask.service';
import { CreateTurnDto } from '@/modules/ask/dto/create-turn.dto';
import { ReportTurnDto } from '@/modules/ask/dto/report-turn.dto';

describe('AskController', () => {
  let controller: AskController;
  let service: any;

  beforeEach(async () => {
    jest.clearAllMocks();
    service = {
      sendAsk: jest.fn().mockResolvedValue({ id: 't1', status: 'pending' }),
      listTurns: jest
        .fn()
        .mockResolvedValue({ items: [], total: 0, page: 1, limit: 20 }),
      openEnvelope: jest.fn().mockResolvedValue({ id: 't1' }),
      report: jest.fn().mockResolvedValue({ id: 'r1', reason: 'x' }),
    };

    const moduleRef = await Test.createTestingModule({
      controllers: [AskController],
      providers: [{ provide: AskService, useValue: service }],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();

    controller = moduleRef.get(AskController);
  });

  it('POST /ask/turns delegates to sendAsk with the caller id', async () => {
    const dto = new CreateTurnDto();
    dto.question = 'q';
    await controller.sendAsk('u1', dto);
    expect(service.sendAsk).toHaveBeenCalledWith('u1', dto);
  });

  it('GET /ask/turns delegates to listTurns with pagination', async () => {
    const query = { page: 2, limit: 10, offset: 10 } as any;
    await controller.listTurns('u1', query);
    expect(service.listTurns).toHaveBeenCalledWith('u1', query);
  });

  it('POST /ask/turns/:id/open delegates to openEnvelope', async () => {
    await controller.openEnvelope('u1', { id: 't1' });
    expect(service.openEnvelope).toHaveBeenCalledWith('u1', 't1');
  });

  it('POST /ask/turns/:id/report delegates to report', async () => {
    const dto = new ReportTurnDto();
    dto.reason = 'off-topic';
    await controller.report('u1', { id: 't1' }, dto);
    expect(service.report).toHaveBeenCalledWith('u1', 't1', dto);
  });
});
