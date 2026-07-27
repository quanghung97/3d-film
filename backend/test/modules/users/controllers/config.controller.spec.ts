// @ts-nocheck
import { Test } from '@nestjs/testing';

import { ConfigController } from '@/modules/users/controllers/config.controller';
import { UsersService } from '@/modules/users/services/users.service';

describe('ConfigController', () => {
  let controller: ConfigController;

  beforeEach(async () => {
    const moduleRef = await Test.createTestingModule({
      controllers: [ConfigController],
      providers: [
        {
          provide: UsersService,
          useValue: {
            getAppConfig: () => ({
              default_language: 'en',
              min_app_version: '1.0.0',
              feature_flags: {},
            }),
          },
        },
      ],
    }).compile();
    controller = moduleRef.get(ConfigController);
  });

  it('returns the public bootstrap config from UsersService.getAppConfig', () => {
    const result = controller.getAppConfig();
    expect(result).toEqual({
      default_language: 'en',
      min_app_version: '1.0.0',
      feature_flags: {},
    });
  });
});
