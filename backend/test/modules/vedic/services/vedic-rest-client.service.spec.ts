// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import {
  VedicRestClient,
  VedicRestError,
} from '@/modules/vedic/services/vedic-rest-client.service';

const APP_CONFIG = {
  vedic: {
    grpcHost: 'localhost',
    grpcPort: 50051,
    grpcUseTls: false,
    partnerApiKey: 'sk_test_key',
    restBaseUrl: 'http://localhost:3000/api/v1',
    restTimeoutMs: 10000,
  },
};

describe('VedicRestClient', () => {
  let service: VedicRestClient;

  beforeEach(async () => {
    global.fetch = jest.fn();
    const moduleRef = await Test.createTestingModule({
      providers: [
        VedicRestClient,
        { provide: 'APP_CONFIG', useValue: APP_CONFIG },
      ],
    }).compile();
    service = moduleRef.get(VedicRestClient);
  });

  afterEach(() => {
    jest.restoreAllMocks();
  });

  it.each(['western', 'vedic'])(
    'forwards the timeline locale in %s mode and preserves upstream meaning',
    async (mode) => {
      const body = {
        partnerAChartId: 'chart-a',
        partnerBChartId: 'chart-b',
        mode,
        windowPreset: '3y',
        language: 'vi',
      };
      const timeline = {
        points: [{ meaning: 'Hai bạn dễ hiểu và quan tâm đến nhau.' }],
      };
      global.fetch.mockResolvedValue({ ok: true, json: async () => timeline });

      await expect(service.getDashaTimeline(body)).resolves.toEqual(timeline);
      expect(global.fetch).toHaveBeenCalledWith(
        'http://localhost:3000/api/v1/partner/compatibility/dasha-timeline',
        expect.objectContaining({
          method: 'POST',
          body: JSON.stringify(body),
          headers: {
            Authorization: 'Bearer sk_test_key',
            'Content-Type': 'application/json',
          },
        }),
      );
    },
  );

  it('loads the shared localized tips catalog with the partner key', async () => {
    const catalog = { tips: [{ id: 'jyotish-01', text: 'Một góc nhìn.' }] };
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: true,
      json: async () => catalog,
    });
    await expect(service.getVedicTips('vi')).resolves.toEqual(catalog.tips);
    expect(global.fetch).toHaveBeenCalledWith(
      'http://localhost:3000/api/v1/partner/vedic-tips',
      expect.objectContaining({
        headers: {
          Authorization: 'Bearer sk_test_key',
          'Accept-Language': 'vi',
        },
        signal: expect.any(AbortSignal),
      }),
    );
  });

  it.each(['western', 'vedic'])(
    'passes the requested %s tips mode without changing the locale or partner authentication',
    async (mode) => {
      const catalog = {
        tips: [{ id: `${mode}-tip`, text: 'A learning tip.' }],
      };
      global.fetch.mockResolvedValue({ ok: true, json: async () => catalog });
      await expect(service.getVedicTips('vi', mode)).resolves.toEqual(
        catalog.tips,
      );
      expect(global.fetch).toHaveBeenCalledWith(
        `http://localhost:3000/api/v1/partner/vedic-tips?mode=${mode}`,
        expect.objectContaining({
          headers: {
            Authorization: 'Bearer sk_test_key',
            'Accept-Language': 'vi',
          },
        }),
      );
    },
  );

  it('findOrCreateCustomer() POSTs /partner/customers with Bearer <PARTNER_API_KEY>', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: true,
      json: async () => ({ id: 'cust-1' }),
    });

    const id = await service.findOrCreateCustomer({
      name: 'Alice',
      gender: 'female',
    });

    expect(id).toBe('cust-1');
    expect(global.fetch).toHaveBeenCalledWith(
      'http://localhost:3000/api/v1/partner/customers',
      expect.objectContaining({
        method: 'POST',
        headers: expect.objectContaining({
          Authorization: 'Bearer sk_test_key',
          'Content-Type': 'application/json',
        }),
      }),
    );
  });

  it('calculateNumerology() sends mode and language in the partner POST body and preserves localized sections', async () => {
    const body = {
      fullName: 'Tran Quang Hung',
      day: 23,
      month: 8,
      year: 1989,
      mode: 'western',
      language: 'vi',
    };
    const number = {
      title: 'Số ngày sinh',
      planet: 'Mercury',
      planetLabel: 'Sao Thủy',
      digit: 5,
      rawValue: 23,
      meaning: 'Ý nghĩa số ngày sinh.',
      compoundMeaning: 'Ý nghĩa số kép.',
      profile: {
        planet: 'Mercury',
        overview: 'Tổng quan.',
        attributes: { finance: 8 },
        strengths: ['Giao tiếp'],
        challenges: ['Thiếu tập trung'],
        relationships: 'Mối quan hệ.',
      },
      sections: [
        { id: 'meaning', title: 'Ý nghĩa', paragraphs: ['Nội dung.'] },
        { id: 'strengths', title: 'Điểm mạnh', items: ['Giao tiếp'] },
        {
          id: 'attributes',
          title: 'Các khía cạnh',
          metrics: [{ id: 'finance', label: 'Tài chính', value: 8 }],
        },
      ],
    };
    const result = {
      mode: 'western',
      language: 'vi',
      birth: number,
      name: { ...number, title: 'Số tên' },
      life: { ...number, title: 'Số đường đời' },
      weekday: {
        title: 'Ngày sinh trong tuần',
        weekday: 'Wednesday',
        weekdayLabel: 'Thứ Tư',
        planet: 'Mercury',
        planetLabel: 'Sao Thủy',
        meaning: 'Ý nghĩa ngày trong tuần.',
        attributes: number.profile.attributes,
        strengths: ['Giao tiếp'],
        challenges: ['Thiếu tập trung'],
        relationships: 'Mối quan hệ.',
        sections: number.sections,
      },
    };
    global.fetch.mockResolvedValue({ ok: true, json: async () => result });

    await expect(service.calculateNumerology(body)).resolves.toEqual(result);
    expect(global.fetch).toHaveBeenCalledWith(
      'http://localhost:3000/api/v1/partner/numerology',
      {
        method: 'POST',
        headers: {
          Authorization: 'Bearer sk_test_key',
          'Content-Type': 'application/json',
        },
        body: JSON.stringify(body),
        signal: expect.any(AbortSignal),
      },
    );
  });

  it('calculateNumerology() keeps a date-only request and does not synthesize a name result', async () => {
    const body = { day: 23, month: 8, year: 1989 };
    const result = {
      mode: 'vedic',
      language: 'en',
      birth: { digit: 5, sections: [] },
      life: { digit: 4, sections: [] },
      weekday: { weekday: 'Wednesday', sections: [] },
    };
    global.fetch.mockResolvedValue({ ok: true, json: async () => result });

    const received = await service.calculateNumerology(body);
    expect(received).toEqual(result);
    expect(received).not.toHaveProperty('name');
    expect(JSON.parse(global.fetch.mock.calls[0][1].body)).toEqual(body);
    expect(JSON.parse(global.fetch.mock.calls[0][1].body)).not.toHaveProperty(
      'system',
    );
  });

  it('createChart() POSTs /partner/charts with Bearer <PARTNER_API_KEY>', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: true,
      json: async () => ({ id: 'chart-1', result: { ascSign: 'Leo' } }),
    });

    const result = await service.createChart({
      customerId: 'cust-1',
      date: '2000-01-01',
      time: '10:00:00',
      place: 'Hanoi',
      latitude: 21.0278,
      longitude: 105.8342,
      gender: 'female',
      mode: 'western',
    });

    expect(result).toEqual({ id: 'chart-1', result: { ascSign: 'Leo' } });
    expect(global.fetch).toHaveBeenCalledWith(
      'http://localhost:3000/api/v1/partner/charts',
      expect.objectContaining({
        method: 'POST',
        headers: expect.objectContaining({
          Authorization: 'Bearer sk_test_key',
          'Content-Type': 'application/json',
        }),
      }),
    );
  });

  it.each(['vedic', 'western'])(
    'refreshes %s signatures through the scoped POST route and preserves bilingual text',
    async (mode) => {
      const chart = {
        id: 'chart/old',
        result: {
          mode,
          signatures: [
            {
              content: {
                en: {
                  insight: 'Sun (will and vitality).',
                  question: 'How can I express this?',
                },
                vi: {
                  insight: 'Mặt Trời (ý chí và sức sống).',
                  question: 'Tôi có thể thể hiện điều này ra sao?',
                },
              },
            },
          ],
        },
      };
      global.fetch.mockResolvedValue({ ok: true, json: async () => chart });
      await expect(
        service.refreshChartSignatures('chart/old'),
      ).resolves.toEqual(chart);
      expect(global.fetch).toHaveBeenCalledWith(
        'http://localhost:3000/api/v1/partner/charts/chart%2Fold/signatures/refresh',
        expect.objectContaining({
          method: 'POST',
          headers: expect.objectContaining({
            Authorization: 'Bearer sk_test_key',
          }),
        }),
      );
    },
  );

  it('getChart() preserves the complete bilingual chart through the authenticated Core read', async () => {
    const chart = {
      id: 'chart-1',
      result: {
        mode: 'vedic',
        houses: [],
        signatures: [
          {
            content: {
              en: { insight: 'English', question: 'Why?' },
              vi: { insight: 'Tiếng Việt', question: 'Vì sao?' },
            },
            evidence: {
              energyCount: 3,
              specialAspects: [
                {
                  planet: 'Mars',
                  fromHouse: 3,
                  houseCount: 8,
                  strength: 'STRONG',
                },
              ],
            },
          },
        ],
      },
    };
    global.fetch.mockResolvedValue({ ok: true, json: async () => chart });
    await expect(service.getChart('chart-1')).resolves.toEqual(chart);
    expect(global.fetch).toHaveBeenCalledWith(
      'http://localhost:3000/api/v1/partner/charts/chart-1',
      expect.objectContaining({
        headers: { Authorization: 'Bearer sk_test_key' },
        signal: expect.any(AbortSignal),
      }),
    );
  });

  it('encodes the stored chart id as one URL path component', async () => {
    global.fetch.mockResolvedValue({
      ok: true,
      json: async () => ({ id: 'chart/1?#', result: {} }),
    });
    await service.getChart('chart/1?#');
    expect(global.fetch.mock.calls[0][0]).toBe(
      'http://localhost:3000/api/v1/partner/charts/chart%2F1%3F%23',
    );
  });

  it('propagates Core chart-read failures without substituting an empty snapshot', async () => {
    global.fetch.mockResolvedValue({
      ok: false,
      status: 404,
      text: async () =>
        JSON.stringify({ error: 'Chart missing', code: 'RES-001' }),
    });
    await expect(service.getChart('missing')).rejects.toMatchObject({
      status: 404,
      code: 'RES-001',
    });
  });

  it('computePratyantardasha() POSTs the Antardasha window and mode with the partner key', async () => {
    const body = {
      antarPlanet: 'North Node',
      antarStartDate: '2026-05-09',
      antarEndDate: '2028-08-14',
      mode: 'western',
    };
    const result = {
      pratyantardasas: [
        {
          planet: 'North Node',
          startDate: '2026-05-09',
          endDate: '2026-09-10',
        },
      ],
    };
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: true,
      json: async () => result,
    });

    await expect(service.computePratyantardasha(body)).resolves.toEqual(result);
    expect(global.fetch).toHaveBeenCalledWith(
      'http://localhost:3000/api/v1/partner/dasha/pratyantardasha',
      expect.objectContaining({
        method: 'POST',
        headers: expect.objectContaining({
          Authorization: 'Bearer sk_test_key',
        }),
        body: JSON.stringify(body),
        signal: expect.any(AbortSignal),
      }),
    );
  });

  it('computePratyantardasha() preserves partner errors for the caller', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: false,
      status: 400,
      text: async () =>
        JSON.stringify({ error: 'Invalid data', code: 'VAL-001' }),
    });
    await expect(
      service.computePratyantardasha({
        antarPlanet: 'Mercury',
        antarStartDate: '2026-05-09',
        antarEndDate: '2025-01-01',
      }),
    ).rejects.toMatchObject({
      name: 'VedicRestError',
      status: 400,
      code: 'VAL-001',
    });
  });

  it('preserves the Core status when a period error envelope omits its message', async () => {
    global.fetch.mockResolvedValue({
      ok: false,
      status: 503,
      text: async () => JSON.stringify({ code: 'CORE_UNAVAILABLE' }),
    });
    await expect(
      service.computePratyantardasha({
        antarPlanet: 'Mercury',
        antarStartDate: '2026-01-01',
        antarEndDate: '2027-01-01',
      }),
    ).rejects.toMatchObject({
      status: 503,
      code: 'CORE_UNAVAILABLE',
      message: '503 {"code":"CORE_UNAVAILABLE"}',
    });
  });

  it('normalizes non-Error period transport failures so planning can defer them', async () => {
    global.fetch.mockRejectedValue('Core connection closed');
    await expect(
      service.computePratyantardasha({
        antarPlanet: 'Mercury',
        antarStartDate: '2026-01-01',
        antarEndDate: '2027-01-01',
      }),
    ).rejects.toMatchObject({
      status: 503,
      message: expect.stringContaining('Core connection closed'),
    });
  });

  it.each(['vedic', 'western'])(
    'retains the saved partner B chart for %s timeline reuse',
    async (mode) => {
      (global.fetch as jest.Mock).mockResolvedValue({
        ok: true,
        json: async () => ({
          id: 'compat',
          partnerBChartId: 'saved-b',
          result: { mode },
        }),
      });
      const result = await service.createCompatibility({
        customerId: 'customer',
        partnerA: { chartId: 'a' },
        partnerB: { chartId: 'b' },
        mode,
      });
      expect(result.partnerBChartId).toBe('saved-b');
    },
  );

  it.each(['vedic', 'western'])(
    'forwards %s compatibility language and localized score display fields intact',
    async (mode) => {
      const body = {
        customerId: 'customer',
        partnerA: { chartId: 'a' },
        partnerB: { chartId: 'b' },
        mode,
        language: 'vi',
      };
      const result = {
        mode,
        ashtaKoota: {
          scores: [
            {
              factor: 'Social Archetype',
              vedicFactor: 'Varna',
              factorLabel: 'Vai trò xã hội',
              detail: 'Same varna',
              detailLabel: 'Cùng nhóm vai trò xã hội',
              score: 1,
              maxScore: 1,
            },
          ],
          total: 1,
          maxTotal: 36,
        },
        presentation: { language: 'vi' },
      };
      global.fetch.mockResolvedValue({
        ok: true,
        json: async () => ({ id: 'compat-vi', result }),
      });

      await expect(service.createCompatibility(body)).resolves.toMatchObject({
        compatibilityId: 'compat-vi',
        result,
      });
      expect(global.fetch).toHaveBeenCalledWith(
        'http://localhost:3000/api/v1/partner/compatibility',
        expect.objectContaining({ body: JSON.stringify(body) }),
      );
    },
  );

  it('createCompatibility() POSTs /partner/compatibility with Bearer <PARTNER_API_KEY>', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: true,
      json: async () => ({ id: 'compat-1', result: { score: 80 } }),
    });

    const result = await service.createCompatibility({
      customerId: 'cust-1',
      partnerA: { chartId: 'chart-a' },
      partnerB: { chartId: 'chart-b' },
    });

    expect(result).toEqual({
      compatibilityId: 'compat-1',
      result: { score: 80 },
    });
    expect(global.fetch).toHaveBeenCalledWith(
      'http://localhost:3000/api/v1/partner/compatibility',
      expect.objectContaining({
        method: 'POST',
        headers: expect.objectContaining({
          Authorization: 'Bearer sk_test_key',
          'Content-Type': 'application/json',
        }),
      }),
    );
  });

  it('customerExists() GETs /partner/customers/:id and returns true on 200', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: true,
      status: 200,
    });

    const exists = await service.customerExists('cust-1');

    expect(exists).toBe(true);
    expect(global.fetch).toHaveBeenCalledWith(
      'http://localhost:3000/api/v1/partner/customers/cust-1',
      expect.objectContaining({
        headers: expect.objectContaining({
          Authorization: 'Bearer sk_test_key',
        }),
      }),
    );
  });

  it('customerExists() returns false on 404 (not a thrown error)', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: false,
      status: 404,
      text: async () => 'Not Found',
    });

    const exists = await service.customerExists('cust-missing');

    expect(exists).toBe(false);
  });

  it('throws when the partner API returns a non-2xx response', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: false,
      status: 400,
      text: async () => 'gender must be one of the following values',
    });

    await expect(
      service.findOrCreateCustomer({ name: 'Bob', gender: 'male' }),
    ).rejects.toThrow('400');
  });

  it('throws a VedicRestError carrying the parsed status/code/message from the JSON error envelope', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: false,
      status: 429,
      text: async () =>
        JSON.stringify({
          error: 'Rate limit exceeded',
          code: 'QUOTA-001',
        }),
    });

    let caught: VedicRestError | undefined;
    try {
      await service.findOrCreateCustomer({ name: 'Bob', gender: 'male' });
    } catch (err) {
      caught = err as VedicRestError;
    }

    expect(caught).toBeInstanceOf(VedicRestError);
    expect(caught?.status).toBe(429);
    expect(caught?.code).toBe('QUOTA-001');
    expect(caught?.message).toBe('Rate limit exceeded');
  });

  it('getPanchangaEvents() GETs /partner/panchanga/events?from&to&timezone and maps JSON → PanchangaEvent[]', async () => {
    const eventsExpected = [
      {
        id: '71d480e5-a067-493a-a7ab-4499824daaa9',
        planet: 'Moon',
        eventType: 'Pada_Change',
        occursAtUtc: '2026-08-21T19:52:00.000Z',
        occursAtLocal: '2026-08-22T02:52:00.000+07:00',
        timezone: 'Asia/Ho_Chi_Minh',
        from: '2',
        to: '3',
        longitude: 233.41025866731496,
        sign: 'Scorpio',
        nakshatra: 'Jyeshtha',
        nakshatraLord: 'Mercury',
        pada: 3,
      },
    ];
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: true,
      json: async () => ({ data: eventsExpected }),
    });

    const from = '2026-08-01T00:00:00Z';
    const to = '2026-08-15T00:00:00Z';
    const events = await service.getPanchangaEvents({
      from,
      to,
      timezone: 'Asia/Ho_Chi_Minh',
    });

    expect(events).toEqual(eventsExpected);
    expect(global.fetch).toHaveBeenCalledWith(
      'http://localhost:3000/api/v1/partner/panchanga/events?from=2026-08-01T00%3A00%3A00Z&to=2026-08-15T00%3A00%3A00Z&timezone=Asia%2FHo_Chi_Minh&page=1&limit=100',
      expect.objectContaining({
        headers: expect.objectContaining({
          Authorization: 'Bearer sk_test_key',
        }),
      }),
    );
  });

  it('getPanchangaAspects() GETs /partner/panchanga/aspects?from&to and maps JSON → PanchangaAspect[]', async () => {
    const aspectsExpected = [
      {
        pairKey: 'Saturn:Venus:7th House',
        aspectingPlanet: 'Saturn',
        aspectedPlanet: 'Venus',
        aspectType: '7th House',
        aspectHouse: 7,
        entryAtUtc: '2026-08-20T11:37:00.000Z',
        entryAtLocal: '2026-08-20T18:37:00.000+07:00',
        exactAtUtc: '2026-08-21T12:43:00.000Z',
        exactAtLocal: '2026-08-21T19:43:00.000+07:00',
        exitAtUtc: '2026-08-22T14:04:00.000Z',
        exitAtLocal: '2026-08-22T21:04:00.000+07:00',
        timezone: 'Asia/Ho_Chi_Minh',
        orb: 0.00005670961417081344,
        aspectingRetrograde: true,
        aspectedRetrograde: false,
        aspectingSign: 'Pisces',
        aspectedSign: 'Virgo',
      },
    ];
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: true,
      json: async () => ({ data: aspectsExpected }),
    });

    const aspects = await service.getPanchangaAspects({
      from: '2026-08-01T00:00:00Z',
      to: '2026-08-15T00:00:00Z',
    });

    expect(aspects).toEqual(aspectsExpected);
    expect(global.fetch).toHaveBeenCalledWith(
      'http://localhost:3000/api/v1/partner/panchanga/aspects?from=2026-08-01T00%3A00%3A00Z&to=2026-08-15T00%3A00%3A00Z&page=1&limit=100',
      expect.objectContaining({
        headers: expect.objectContaining({
          Authorization: 'Bearer sk_test_key',
        }),
      }),
    );
  });

  it('getPanchangaEvents() forwards mode=western to the partner query string', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: true,
      json: async () => ({ data: [] }),
    });

    await service.getPanchangaEvents({
      from: '2026-08-01T00:00:00Z',
      to: '2026-08-15T00:00:00Z',
      mode: 'western',
    });

    expect(global.fetch).toHaveBeenCalledWith(
      'http://localhost:3000/api/v1/partner/panchanga/events?from=2026-08-01T00%3A00%3A00Z&to=2026-08-15T00%3A00%3A00Z&mode=western&page=1&limit=100',
      expect.objectContaining({
        headers: expect.objectContaining({
          Authorization: 'Bearer sk_test_key',
        }),
      }),
    );
  });

  it('getPanchangaAspects() forwards mode=vedic to the partner query string', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: true,
      json: async () => ({ data: [] }),
    });

    await service.getPanchangaAspects({
      from: '2026-08-01T00:00:00Z',
      to: '2026-08-15T00:00:00Z',
      mode: 'vedic',
    });

    expect(global.fetch).toHaveBeenCalledWith(
      'http://localhost:3000/api/v1/partner/panchanga/aspects?from=2026-08-01T00%3A00%3A00Z&to=2026-08-15T00%3A00%3A00Z&mode=vedic&page=1&limit=100',
      expect.objectContaining({
        headers: expect.objectContaining({
          Authorization: 'Bearer sk_test_key',
        }),
      }),
    );
  });

  it('getPanchangaEvents() throws a VedicRestError on non-2xx', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: false,
      status: 500,
      text: async () => 'internal error',
    });

    let caught: VedicRestError | undefined;
    try {
      await service.getPanchangaEvents({
        from: '2026-08-01T00:00:00Z',
        to: '2026-08-15T00:00:00Z',
      });
    } catch (err) {
      caught = err as VedicRestError;
    }

    expect(caught).toBeInstanceOf(VedicRestError);
    expect(caught?.status).toBe(500);
  });

  it('createCompatibility() sends inline partnerB birth data (not chartId)', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: true,
      json: async () => ({ id: 'compat-2', result: { score: 90 } }),
    });

    const result = await service.createCompatibility({
      customerId: 'cust-1',
      partnerA: { chartId: 'chart-a' },
      partnerB: {
        date: '1990-05-10',
        time: '08:30:00',
        place: 'Hanoi',
        latitude: 21.0285,
        longitude: 105.8542,
        timezone: 'Asia/Ho_Chi_Minh',
        gender: 'female',
      },
    });

    expect(result).toEqual({
      compatibilityId: 'compat-2',
      result: { score: 90 },
    });

    const sentBody = (global.fetch as jest.Mock).mock.calls[0][1].body;
    const parsed = JSON.parse(sentBody);
    expect(parsed.partnerA).toEqual({ chartId: 'chart-a' });
    expect(parsed.partnerB).toEqual({
      date: '1990-05-10',
      time: '08:30:00',
      place: 'Hanoi',
      latitude: 21.0285,
      longitude: 105.8542,
      timezone: 'Asia/Ho_Chi_Minh',
      gender: 'female',
    });
    expect(parsed.partnerB).not.toHaveProperty('chartId');
  });

  // HIGH-25 (report2.md §5.11): every fetch() now carries an explicit
  // per-call deadline via AbortSignal.timeout(config.vedic.restTimeoutMs).
  it('passes an AbortSignal.timeout() signal on every fetch call', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: true,
      json: async () => ({ id: 'cust-1' }),
    });

    await service.findOrCreateCustomer({ name: 'Alice', gender: 'female' });

    const init = (global.fetch as jest.Mock).mock.calls[0][1];
    expect(init.signal).toBeInstanceOf(AbortSignal);
  });

  it('normalizes a fetch timeout (AbortSignal.timeout TimeoutError) into a VedicRestError(504)', async () => {
    const timeoutError = new Error('The operation was aborted due to timeout');
    timeoutError.name = 'TimeoutError';
    (global.fetch as jest.Mock).mockRejectedValue(timeoutError);

    let caught: VedicRestError | undefined;
    try {
      await service.findOrCreateCustomer({ name: 'Bob', gender: 'male' });
    } catch (err) {
      caught = err as VedicRestError;
    }

    expect(caught).toBeInstanceOf(VedicRestError);
    expect(caught?.status).toBe(504);
    expect(caught?.message).toContain('timed out');
  });

  it('normalizes a non-timeout fetch error into a VedicRestError(503)', async () => {
    const networkError = new Error('network down');
    (global.fetch as jest.Mock).mockRejectedValue(networkError);

    let caught: VedicRestError | undefined;
    try {
      await service.findOrCreateCustomer({ name: 'Bob', gender: 'male' });
    } catch (err) {
      caught = err as VedicRestError;
    }

    expect(caught).toBeInstanceOf(VedicRestError);
    expect(caught?.status).toBe(503);
    expect(caught?.message).toContain('network down');
  });
});
