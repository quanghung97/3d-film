// @ts-nocheck
import 'reflect-metadata';
import { jest } from '@jest/globals';
import { INestApplication, ValidationPipe } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import request from 'supertest';

import { validationExceptionFactory } from '@common/pipes';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { ConversationController } from '@/modules/conversation/controllers/conversation.controller';
import { ConversationService } from '@/modules/conversation/services/conversation.service';
import { ConversationStreamService } from '@/modules/conversation/services/conversation-stream.service';

const CONVERSATION_ID = '22222222-2222-4222-8222-222222222222';
const MESSAGE_ID = '33333333-3333-4333-8333-333333333332';
const URL = `/conversations/${CONVERSATION_ID}/read`;

describe('POST /conversations/:id/read (HTTP validation)', () => {
  let app: INestApplication;
  const conversation = { markRead: jest.fn() };

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      controllers: [ConversationController],
      providers: [
        { provide: ConversationService, useValue: conversation },
        { provide: ConversationStreamService, useValue: {} },
      ],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({
        canActivate: (ctx) => {
          ctx.switchToHttp().getRequest().user = { userId: 'u1' };
          return true;
        },
      })
      .compile();
    app = moduleRef.createNestApplication();
    // Same options as app.setup.ts.
    app.useGlobalPipes(
      new ValidationPipe({
        whitelist: true,
        transform: true,
        forbidNonWhitelisted: true,
        exceptionFactory: validationExceptionFactory,
      }),
    );
    await app.init();
  });

  beforeEach(() => conversation.markRead.mockReset().mockResolvedValue());
  afterAll(() => app.close());

  it('keeps the legacy no-body call at 204', async () => {
    await request(app.getHttpServer()).post(URL).expect(204);
    expect(conversation.markRead).toHaveBeenCalledWith(
      'u1',
      CONVERSATION_ID,
      undefined,
    );
  });

  it('accepts an empty JSON body and a UUID assistantMessageId', async () => {
    await request(app.getHttpServer()).post(URL).send({}).expect(204);
    await request(app.getHttpServer())
      .post(URL)
      .send({ assistantMessageId: MESSAGE_ID })
      .expect(204);
    expect(conversation.markRead).toHaveBeenLastCalledWith(
      'u1',
      CONVERSATION_ID,
      MESSAGE_ID,
    );
  });

  it('rejects a non-UUID id and unknown properties before the service runs', async () => {
    await request(app.getHttpServer())
      .post(URL)
      .send({ assistantMessageId: 'nope' })
      .expect(400);
    await request(app.getHttpServer()).post(URL).send({ extra: 1 }).expect(400);
    expect(conversation.markRead).not.toHaveBeenCalled();
  });

  it('documents the read body as optional with an optional UUID assistantMessageId', () => {
    const doc = SwaggerModule.createDocument(
      app,
      new DocumentBuilder().build(),
    );
    const op = doc.paths['/conversations/{conversationId}/read'].post;
    expect(op.requestBody?.required ?? false).toBe(false);

    const ref = op.requestBody.content['application/json'].schema.$ref;
    const schema = doc.components.schemas[ref.split('/').pop()];
    expect(schema.properties.assistantMessageId.format).toBe('uuid');
    expect(schema.required ?? []).not.toContain('assistantMessageId');
  });
});
