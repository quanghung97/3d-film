// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { I18nService } from 'nestjs-i18n';

import { VedicBasicInfoService } from '@/modules/vedic/services/vedic-basic-info.service';

describe('VedicBasicInfoService', () => {
  it('observes source changes on consecutive catalog requests', async () => {
    const original = { name: 'Original house', meaning: 'Original meaning' };
    const updated = { name: 'Updated house', meaning: 'Updated meaning' };
    const translate = jest
      .fn()
      .mockReturnValueOnce({ houses: { 1: original } })
      .mockReturnValueOnce({ houses: { 1: updated } });
    const moduleRef = await Test.createTestingModule({
      providers: [
        VedicBasicInfoService,
        { provide: I18nService, useValue: { translate } },
      ],
    }).compile();
    const service = moduleRef.get(VedicBasicInfoService);
    const query = { mode: 'vedic', ids: [1] };

    expect(service.getCatalog('houses', query, 'en')).toEqual({
      mode: 'vedic',
      language: 'en',
      items: [{ id: 1, ...original }],
    });
    expect(service.getCatalog('houses', query, 'en')).toEqual({
      mode: 'vedic',
      language: 'en',
      items: [{ id: 1, ...updated }],
    });
    expect(translate).toHaveBeenCalledTimes(2);
    expect(translate).toHaveBeenNthCalledWith(1, 'basic-info-vedic', {
      lang: 'en',
    });
    expect(translate).toHaveBeenNthCalledWith(2, 'basic-info-vedic', {
      lang: 'en',
    });
  });
});
