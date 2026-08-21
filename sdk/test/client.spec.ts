import { status as GrpcStatus } from '@grpc/grpc-js';
import { JyotishClient } from '../src/client';
import { JyotishAuthError, JyotishInternalError } from '../src/errors';
import { startMockServer, MockServer } from './fixtures/mock-server';
import type { DeepDiveEvent } from '../src/types';

describe('JyotishClient', () => {
  let server: MockServer;
  let client: JyotishClient;

  beforeEach(async () => {
    server = await startMockServer();
    client = new JyotishClient('sk_live_test_key', { host: '127.0.0.1', port: server.port });
  });

  afterEach(async () => {
    await server.shutdown();
  });

  it('yields session_started -> status -> text_delta -> done for a first turn', async () => {
    server.setHandler(() => ({
      events: [
        { sessionStarted: { sessionId: 'sess-1' } },
        { status: { label: 'reading_chart' } },
        { status: { label: 'synthesizing' } },
        { textDelta: { content: 'Hello ' } },
        { textDelta: { content: 'world' } },
        { status: { label: 'completed' } },
        {
          done: {
            sessionId: 'sess-1',
            tokenUsage: { prompt: 10, completion: 5, total: 15 },
          },
        },
      ],
    }));

    const kinds: string[] = [];
    for await (const event of client.chat({
      customerId: 'cust-1',
      message: 'Sự nghiệp của tôi thế nào?',
      mode: 'vedic',
      language: 'vi',
    })) {
      kinds.push(event.kind);
    }

    expect(kinds).toEqual([
      'session_started',
      'status',
      'status',
      'text_delta',
      'text_delta',
      'status',
      'done',
    ]);
  });

  it('sends the API key as Bearer metadata on the authorization header', async () => {
    server.setHandler(() => ({ events: [{ done: { sessionId: 's', tokenUsage: { prompt: 0, completion: 0, total: 0 } } }] }));

    for await (const _event of client.chat({ customerId: 'cust-1', message: 'hi' })) {
      // drain
    }

    const authValues = server.lastMetadata?.get('authorization');
    expect(authValues).toEqual(['Bearer sk_live_test_key']);
  });

  it('sends customerId on the wire and never a birth field (follow-up turn reuses session, no birth exists to send)', async () => {
    server.setHandler(({ request }) => {
      expect(request.sessionId).toBe('sess-1');
      expect(request.customerId).toBe('cust-1');
      // birth is no longer a field on ChatRequest/WireChatRequest — assert
      // the client never maps it onto the outgoing wire request.
      expect(request.birth).toBeUndefined();
      return { events: [{ done: { sessionId: 'sess-1', tokenUsage: { prompt: 1, completion: 1, total: 2 } } }] };
    });

    const events = [];
    for await (const event of client.chat({ sessionId: 'sess-1', customerId: 'cust-1', message: 'Còn về tài chính?' })) {
      events.push(event);
    }
    expect(events).toHaveLength(1);
    expect(events[0].kind).toBe('done');
  });

  it('maps an UNAUTHENTICATED stream error to JyotishAuthError', async () => {
    server.setHandler(() => ({
      error: { code: GrpcStatus.UNAUTHENTICATED, message: 'Invalid or revoked API key' },
    }));

    await expect(async () => {
      for await (const _event of client.chat({ customerId: 'cust-1', message: 'hi' })) {
        // drain
      }
    }).rejects.toBeInstanceOf(JyotishAuthError);
  });

  it('maps an INTERNAL stream error to JyotishInternalError', async () => {
    server.setHandler(() => ({
      error: { code: GrpcStatus.INTERNAL, message: 'boom' },
    }));

    await expect(async () => {
      for await (const _event of client.chat({ customerId: 'cust-1', message: 'hi' })) {
        // drain
      }
    }).rejects.toBeInstanceOf(JyotishInternalError);
  });

  it('sends responseLength/personaId/currentTimezone on the wire for chat', async () => {
    server.setHandler(({ request }) => {
      expect(request.responseLength).toBe('short');
      expect(request.personaId).toBe('classical-jyotishi');
      expect(request.currentTimezone).toBe('America/New_York');
      return { events: [{ done: { sessionId: 's', tokenUsage: { prompt: 0, completion: 0, total: 0 } } }] };
    });

    for await (const _event of client.chat({
      customerId: 'cust-1',
      message: 'hi',
      responseLength: 'short',
      personaId: 'classical-jyotishi',
      currentTimezone: 'America/New_York',
    })) {
      // drain
    }
  });

  it('sends currentLatitude/currentLongitude on the wire for chat (first turn)', async () => {
    server.setHandler(({ request }) => {
      expect(request.currentLatitude).toBe(10.8231);
      expect(request.currentLongitude).toBe(106.6297);
      expect(request.currentTimezone).toBe('Asia/Ho_Chi_Minh');
      return { events: [{ done: { sessionId: 's', tokenUsage: { prompt: 0, completion: 0, total: 0 } } }] };
    });

    for await (const _event of client.chat({
      customerId: 'cust-1',
      message: 'giờ tốt hôm nay?',
      currentTimezone: 'Asia/Ho_Chi_Minh',
      currentLatitude: 10.8231,
      currentLongitude: 106.6297,
    })) {
      // drain
    }
  });

  it('streams DeepDiveEvents and sends personaId/currentTimezone on the wire', async () => {
    server.setHandlerFor('DeepDive', ({ request }) => {
      expect(request.topic).toBe('career');
      expect(request.personaId).toBe('practical-coach');
      expect(request.currentTimezone).toBe('Asia/Ho_Chi_Minh');
      return {
        events: [
          { sessionStarted: { sessionId: 'd-1' } },
          { textDelta: { content: 'Career…' } },
          { done: { sessionId: 'd-1', tokenUsage: { prompt: 1, completion: 1, total: 2 } } },
        ],
      };
    });

    const events: DeepDiveEvent[] = [];
    for await (const event of client.deepDive({
      customerId: 'cust-1',
      topic: 'career',
      personaId: 'practical-coach',
      currentTimezone: 'Asia/Ho_Chi_Minh',
    })) {
      events.push(event);
    }

    expect(events.map((e) => e.kind)).toEqual(['session_started', 'text_delta', 'done']);
  });

  it('dailyGuidance streams DeepDiveEvents (reuses the deep-dive mapping)', async () => {
    server.setHandlerFor('DailyGuidance', () => ({
      events: [
        { status: { label: 'reading_chart' } },
        { textDelta: { content: 'Today…' } },
        { done: { sessionId: 'g-1', tokenUsage: { prompt: 1, completion: 1, total: 2 } } },
      ],
    }));

    const events: DeepDiveEvent[] = [];
    for await (const event of client.dailyGuidance({ customerId: 'cust-1' })) {
      events.push(event);
    }
    expect(events.map((e) => e.kind)).toEqual(['status', 'text_delta', 'done']);
  });

  it('mundaneReading streams DeepDiveEvents (reuses the deep-dive mapping)', async () => {
    server.setHandlerFor('MundaneReading', ({ request }) => {
      expect(request.from).toBe('2026-07-01T00:00:00Z');
      expect(request.to).toBe('2026-07-31T00:00:00Z');
      expect(request.mode).toBe('vedic');
      return {
        events: [
          { status: { label: 'synthesizing' } },
          { textDelta: { content: 'The period ahead…' } },
          { done: { sessionId: 'inline', tokenUsage: { prompt: 0, completion: 0, total: 0 } } },
        ],
      };
    });

    const events: DeepDiveEvent[] = [];
    for await (const event of client.mundaneReading({
      from: '2026-07-01T00:00:00Z',
      to: '2026-07-31T00:00:00Z',
      mode: 'vedic',
    })) {
      events.push(event);
    }
    expect(events.map((e) => e.kind)).toEqual(['status', 'text_delta', 'done']);
  });

  it('compatibilityNarrative streams DeepDiveEvents', async () => {
    server.setHandlerFor('CompatibilityNarrative', ({ request }) => {
      expect(request.compatibilityId).toBe('comp-1');
      return {
        events: [
          { textDelta: { content: 'You two…' } },
          { done: { sessionId: 'c-1', tokenUsage: { prompt: 1, completion: 1, total: 2 } } },
        ],
      };
    });

    const events: DeepDiveEvent[] = [];
    for await (const event of client.compatibilityNarrative({ compatibilityId: 'comp-1' })) {
      events.push(event);
    }
    expect(events.map((e) => e.kind)).toEqual(['text_delta', 'done']);
  });

  it('compatibilityNarrative carries windowPreset on the wire request when present', async () => {
    let capturedWindowPreset: unknown;
    server.setHandlerFor('CompatibilityNarrative', ({ request }) => {
      capturedWindowPreset = request.windowPreset;
      return {
        events: [{ done: { sessionId: 'c-1', tokenUsage: { prompt: 0, completion: 0, total: 0 } } }],
      };
    });

    for await (const _event of client.compatibilityNarrative({
      compatibilityId: 'comp-1',
      windowPreset: '3y',
    })) {
      // drain the stream
    }

    expect(capturedWindowPreset).toBe('3y');
  });

  it('listPersonas resolves with the persona catalog from a unary response', async () => {
    server.setHandlerFor('ListPersonas', () => ({
      response: {
        personas: [
          { id: 'digital-soulmate', label: 'Digital Soulmate', description: 'A calm mirror.' },
          { id: 'warm-friend', label: 'Warm Friend', description: 'A close friend.' },
        ],
      },
    }));

    const personas = await client.listPersonas();
    expect(personas).toEqual([
      { id: 'digital-soulmate', label: 'Digital Soulmate', description: 'A calm mirror.' },
      { id: 'warm-friend', label: 'Warm Friend', description: 'A close friend.' },
    ]);
  });

  it('listPersonas rejects with a typed error on a unary gRPC failure', async () => {
    server.setHandlerFor('ListPersonas', () => ({
      error: { code: GrpcStatus.UNAUTHENTICATED, message: 'bad key' },
    }));

    await expect(client.listPersonas()).rejects.toBeInstanceOf(JyotishAuthError);
  });

  it('listPersonas resolves with an empty array when the response omits personas', async () => {
    server.setHandlerFor('ListPersonas', () => ({ response: {} }));
    expect(await client.listPersonas()).toEqual([]);
  });

  it('personalizedCalendar maps the unary response field-for-field to a plain object', async () => {
    server.setHandlerFor('PersonalizedCalendar', ({ request }) => {
      expect(request.customerId).toBe('cust-1');
      expect(request.from).toBe('2026-08-01');
      expect(request.to).toBe('2026-08-31');
      expect(request.mode).toBe('vedic');
      expect(request.language).toBe('vi');
      expect(request.currentTimezone).toBe('Asia/Ho_Chi_Minh');
      return {
        response: {
          days: [
            {
              date: '2026-08-01',
              panchanga: {
                tithiName: 'Shukla Panchami',
                tithiIndex: 5,
                vara: 'Thứ Bảy',
                nakshatra: 'Rohini',
                nakshatraLord: 'Moon',
                yoga: 'Siddhi',
                karana: 'Bava',
              },
              personal: {
                taraBala: { taraName: 'Sampat', nature: 'favorable' },
                chandraBala: { houseFromNatalMoon: 3, favorable: true },
                supportive: ['Sampat Tara Bala is favorable today.'],
                cautions: [],
                explanation: 'Favorable Tara Bala and favorable Chandra Bala both support today.',
              },
              transits: [
                {
                  planet: 'Jupiter',
                  sign: 'Taurus',
                  degree: '14°22\'',
                  nakshatra: 'Rohini',
                  nakshatraLord: 'Moon',
                  houseFromLagna: 5,
                  houseType: 'Trikona',
                  retrograde: false,
                },
              ],
              natalActivations: [
                {
                  transitPlanet: 'Jupiter',
                  targetHouse: 9,
                  targetPlanet: 'Sun',
                  targetIsLagna: false,
                  aspectStrength: 'strong',
                },
              ],
              transitAspects: [
                {
                  planetA: 'Jupiter',
                  planetB: 'Saturn',
                  phase: 'applying',
                  orb: 2.5,
                  strength: 'Strong',
                },
              ],
              dasha: {
                mahadashaLord: 'Venus',
                antardashaLord: 'Jupiter',
                pratyantardashaLord: 'Saturn',
              },
            },
          ],
        },
      };
    });

    const result = await client.personalizedCalendar({
      customerId: 'cust-1',
      from: '2026-08-01',
      to: '2026-08-31',
      mode: 'vedic',
      language: 'vi',
      currentTimezone: 'Asia/Ho_Chi_Minh',
    });

    expect(result).toEqual({
      days: [
        {
          date: '2026-08-01',
          panchanga: {
            tithiName: 'Shukla Panchami',
            tithiIndex: 5,
            vara: 'Thứ Bảy',
            nakshatra: 'Rohini',
            nakshatraLord: 'Moon',
            yoga: 'Siddhi',
            karana: 'Bava',
          },
          personal: {
            taraBala: { taraName: 'Sampat', nature: 'favorable' },
            chandraBala: { houseFromNatalMoon: 3, favorable: true },
            supportive: ['Sampat Tara Bala is favorable today.'],
            cautions: [],
            explanation: 'Favorable Tara Bala and favorable Chandra Bala both support today.',
          },
          transits: [
            {
              planet: 'Jupiter',
              sign: 'Taurus',
              degree: '14°22\'',
              nakshatra: 'Rohini',
              nakshatraLord: 'Moon',
              houseFromLagna: 5,
              houseType: 'Trikona',
              retrograde: false,
            },
          ],
          natalActivations: [
            {
              transitPlanet: 'Jupiter',
              targetHouse: 9,
              targetPlanet: 'Sun',
              targetIsLagna: false,
              aspectStrength: 'strong',
            },
          ],
          transitAspects: [
            {
              planetA: 'Jupiter',
              planetB: 'Saturn',
              phase: 'applying',
              orb: 2.5,
              strength: 'Strong',
            },
          ],
          dasha: {
            mahadashaLord: 'Venus',
            antardashaLord: 'Jupiter',
            pratyantardashaLord: 'Saturn',
          },
        },
      ],
    });
  });

  it('muhurta maps the public request to the wire snake_case shape, including currentLatitude/currentLongitude', async () => {
    server.setHandlerFor('Muhurta', ({ request }) => {
      expect(request.customerId).toBe('cust-1');
      expect(request.date).toBe('2026-08-12');
      expect(request.purpose).toBe('Business');
      expect(request.mode).toBe('vedic');
      expect(request.language).toBe('vi');
      expect(request.currentTimezone).toBe('Asia/Ho_Chi_Minh');
      expect(request.currentLatitude).toBe(10.7769);
      expect(request.currentLongitude).toBe(106.7009);
      return { response: { available: false, windows: [] } };
    });

    await client.muhurta({
      customerId: 'cust-1',
      date: '2026-08-12',
      purpose: 'Business',
      mode: 'vedic',
      language: 'vi',
      currentTimezone: 'Asia/Ho_Chi_Minh',
      currentLatitude: 10.7769,
      currentLongitude: 106.7009,
    });
  });

  it('muhurta maps the unary response field-for-field to a plain object (round-trip)', async () => {
    server.setHandlerFor('Muhurta', () => ({
      response: {
        available: true,
        sunriseTime: '05:32',
        sunsetTime: '18:32',
        windows: [
          {
            startTime: '09:00',
            endTime: '09:30',
            quality: 'HighlySuitable',
            supportiveReasons: ['Tara Bala: Sampat (favorable)', 'Chandra Bala: house 3 from natal Moon (favorable)'],
            cautionReasons: [],
            infoTags: ['Pradosh Kaal'],
          },
          {
            startTime: '14:15',
            endTime: '14:45',
            quality: 'Caution',
            supportiveReasons: [],
            cautionReasons: ['Tara Bala: Vipat (unfavorable)'],
            infoTags: [],
          },
        ],
      },
    }));

    const result = await client.muhurta({
      customerId: 'cust-1',
      date: '2026-08-12',
      purpose: 'Business',
      mode: 'vedic',
      language: 'vi',
      currentTimezone: 'Asia/Ho_Chi_Minh',
      currentLatitude: 10.7769,
      currentLongitude: 106.7009,
    });

    expect(result).toEqual({
      available: true,
      sunriseTime: '05:32',
      sunsetTime: '18:32',
      windows: [
        {
          startTime: '09:00',
          endTime: '09:30',
          quality: 'HighlySuitable',
          supportiveReasons: ['Tara Bala: Sampat (favorable)', 'Chandra Bala: house 3 from natal Moon (favorable)'],
          cautionReasons: [],
          infoTags: ['Pradosh Kaal'],
        },
        {
          startTime: '14:15',
          endTime: '14:45',
          quality: 'Caution',
          supportiveReasons: [],
          cautionReasons: ['Tara Bala: Vipat (unfavorable)'],
          infoTags: [],
        },
      ],
    });
  });
});
