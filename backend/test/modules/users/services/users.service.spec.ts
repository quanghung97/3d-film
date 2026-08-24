// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { NotFoundException } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { UsersService } from '@/modules/users/services/users.service';
import { User } from '@/modules/users/entities/user.entity';
import { mockPinoLoggers } from '../../../config/logger-stub';

const USER_ID = '11111111-1111-1111-1111-111111111111';

/**
 * Build a fake EntityManager.
 */
function buildEm(
  options: {
    findOneImpl?: (entity: unknown, where: unknown) => unknown;
  } = {},
) {
  const em = {
    findOne: jest.fn((entity: unknown, where: unknown) =>
      Promise.resolve(options.findOneImpl?.(entity, where) ?? null),
    ),
    flush: jest.fn(() => Promise.resolve()),
  };

  return { em };
}

function buildService(em: unknown) {
  return Test.createTestingModule({
    providers: [
      UsersService,
      { provide: EntityManager, useValue: em },
      ...mockPinoLoggers('UsersService'),
    ],
  })
    .compile()
    .then((ref) => ref.get(UsersService));
}

describe('UsersService.deleteAccount', () => {
  it('soft-deletes via the managed entity so the updatedAt audit hook fires', async () => {
    const user: { id: string; deletedAt?: Date } = { id: USER_ID };
    const { em } = buildEm({
      findOneImpl: (entity) => (entity === User ? user : null),
    });
    const service = await buildService(em);

    const result = await service.deleteAccount(USER_ID);

    expect(result).toEqual({ status: 'account_deleted' });
    expect(em.findOne).toHaveBeenCalledWith(User, { id: USER_ID });
    expect(user.deletedAt).toBeInstanceOf(Date);
  });

  it('throws NotFoundException when the user does not exist', async () => {
    const { em } = buildEm();
    const service = await buildService(em);

    await expect(service.deleteAccount(USER_ID)).rejects.toThrow(
      NotFoundException,
    );
  });
});

describe('UsersService.getAppConfig', () => {
  it('returns the public bootstrap config shape', async () => {
    const { em } = buildEm();
    const service = await buildService(em);

    expect(service.getAppConfig()).toEqual({
      default_language: 'en',
      min_app_version: '1.0.0',
      feature_flags: {},
    });
  });
});
