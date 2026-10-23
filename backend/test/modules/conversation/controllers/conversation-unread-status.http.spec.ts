// @ts-nocheck
import 'reflect-metadata';
import { jest } from '@jest/globals';
import { INestApplication, ValidationPipe } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { Test } from '@nestjs/testing';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { PassportModule, PassportStrategy } from '@nestjs/passport';
import { ExtractJwt, Strategy } from 'passport-jwt';
import { sign } from 'jsonwebtoken';
import request from 'supertest';

import { TransformInterceptor } from '@common/interceptors';
import { ConversationController } from '@/modules/conversation/controllers/conversation.controller';
import { ConversationService } from '@/modules/conversation/services/conversation.service';
import { ConversationStreamService } from '@/modules/conversation/services/conversation-stream.service';

const USER_ID = '11111111-1111-4111-8111-111111111111';
const SECRET = 'unread-status-http-test-only';
const URL = '/conversations/unread-status';

// Exercise the real JwtAuthGuard and JWT verification without a session database.
class TestJwtStrategy extends PassportStrategy(Strategy) {
  constructor() {
    super({
      jwtFromRequest: ExtractJwt.fromAuthHeaderAsBearerToken(),
      secretOrKey: SECRET,
    });
  }

  validate(payload) {
    return { userId: payload.sub };
  }
}

describe('GET /conversations/unread-status (HTTP contract)', () => {
  let app: INestApplication;
  const conversation = {
    getUnreadStatus: jest.fn(),
    getConversation: jest.fn(),
    markRead: jest.fn(),
  };
  const token = sign({ sub: USER_ID }, SECRET, { expiresIn: '1h' });

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [PassportModule],
      controllers: [ConversationController],
      providers: [
        TestJwtStrategy,
        { provide: ConversationService, useValue: conversation },
        { provide: ConversationStreamService, useValue: {} },
      ],
    }).compile();
    app = moduleRef.createNestApplication();
    app.useGlobalPipes(
      new ValidationPipe({ transform: true, whitelist: true }),
    );
    app.useGlobalInterceptors(new TransformInterceptor(new Reflector()));
    await app.init();
  });

  beforeEach(() => {
    jest.clearAllMocks();
    conversation.getUnreadStatus.mockResolvedValue({ hasUnreadReply: false });
  });
  afterAll(() => app.close());

  it.each([false, true])(
    'returns the normal envelope with hasUnreadReply=%s using the static route',
    async (hasUnreadReply) => {
      conversation.getUnreadStatus.mockResolvedValue({ hasUnreadReply });
      const response = await request(app.getHttpServer())
        .get(URL)
        .set('Authorization', `Bearer ${token}`)
        .expect(200);

      expect(response.body).toEqual({
        success: true,
        message: 'OK',
        data: { hasUnreadReply },
      });
      expect(conversation.getUnreadStatus).toHaveBeenCalledWith(USER_ID);
      expect(conversation.getConversation).not.toHaveBeenCalled();
      expect(conversation.markRead).not.toHaveBeenCalled();
    },
  );

  it.each([
    undefined,
    'Bearer invalid',
    `Bearer ${sign({ sub: USER_ID }, SECRET, { expiresIn: -1 })}`,
  ])(
    'rejects missing, invalid or expired authentication (%s) with 401',
    async (authorization) => {
      const call = request(app.getHttpServer()).get(URL);
      if (authorization) call.set('Authorization', authorization);
      await call.expect(401);
      expect(conversation.getUnreadStatus).not.toHaveBeenCalled();
      expect(conversation.getConversation).not.toHaveBeenCalled();
    },
  );

  it('documents a no-input authenticated status response and 401', () => {
    const doc = SwaggerModule.createDocument(
      app,
      new DocumentBuilder().addBearerAuth().build(),
    );
    const operation = doc.paths[URL]?.get;
    expect(operation).toBeDefined();
    expect(operation.parameters ?? []).toEqual([]);
    expect(operation.requestBody).toBeUndefined();
    expect(operation.security).toEqual([{ bearer: [] }]);
    expect(operation.responses['401']).toBeDefined();
    expect(
      operation.responses['200'].content['application/json'].schema,
    ).toMatchObject({
      type: 'object',
      properties: { hasUnreadReply: { type: 'boolean' } },
      required: ['hasUnreadReply'],
    });
  });
});
