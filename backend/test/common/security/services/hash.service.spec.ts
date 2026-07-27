// @ts-nocheck
import { Test } from '@nestjs/testing';

import { HashService } from '@/common/security/services/hash.service';

describe('HashService', () => {
  let service: HashService;

  beforeEach(async () => {
    const moduleRef = await Test.createTestingModule({
      providers: [HashService],
    }).compile();
    service = moduleRef.get(HashService);
  });

  describe('hashPassword', () => {
    it('returns a hashed password', async () => {
      const hash = await service.hashPassword('my-password');
      expect(hash).toBeDefined();
      expect(typeof hash).toBe('string');
      // bcrypt hash starts with $2a$
      expect(hash).toMatch(/^\$2[aby]\$/);
    });
  });

  describe('comparePassword', () => {
    it('returns true for matching password', async () => {
      const hash = await service.hashPassword('my-password');
      const result = await service.comparePassword('my-password', hash);
      expect(result).toBe(true);
    });

    it('returns false for wrong password', async () => {
      const hash = await service.hashPassword('my-password');
      const result = await service.comparePassword('wrong-password', hash);
      expect(result).toBe(false);
    });
  });
});
