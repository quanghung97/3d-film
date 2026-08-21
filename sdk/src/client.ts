import { join } from 'node:path';
import * as grpc from '@grpc/grpc-js';
import { loadInterpretationPackage } from './grpc-loader';
import { mapGrpcError } from './errors';
import type {
  ChatEvent,
  ChatErrorCode,
  ChatRequest,
  ChatStatusLabel,
  CheckCuspRequest,
  CheckCuspResponse,
  CompatibilityNarrativeRequest,
  DailyGuidanceRequest,
  DeepDiveEvent,
  DeepDiveRequest,
  ListPersonasResponse,
  MundaneReadingRequest,
  MuhurtaQuality,
  MuhurtaRequest,
  MuhurtaResponse,
  NatalActivation,
  PersonaSummary,
  PersonalizedCalendarRequest,
  PersonalizedCalendarResponse,
  PlanetTransitFact,
  RectificationEvent,
  RectificationResultEvent,
  RectifyBirthTimeRequest,
  TaraBala,
  TimeWindow,
  TransitAspectFact,
} from './types';

const DEFAULT_PROTO_PATH = join(__dirname, '..', 'proto', 'interpretation-chat.proto');

export interface JyotishClientOptions {
  /**
   * gRPC authority. May be a bare host (`localhost`), `host:port`, or a full
   * `http(s)://...` URL (e.g. a devtunnel). A full `https://` URL is treated
   * as TLS-terminated at the public edge — its scheme/path are stripped to a
   * `host:port` authority and SSL credentials are used.
   */
  host: string;
  /** Port when `host` is a bare host. Ignored when `host` is a full URL
   *  (the URL's own port, or 443/80, is used). */
  port?: number;
  /** Force TLS for a bare host (e.g. `host:443` over TLS). Defaults to false. */
  useTls?: boolean;
  /** Override the proto path (mainly for tests pointing at a fixture). */
  protoPath?: string;
}

/** Raw gRPC wire payload for `ChatRequest` (camelCase, proto-loader default). */
interface WireChatRequest {
  sessionId?: string;
  customerId?: string;
  message: string;
  mode?: string;
  language?: string;
  responseLength?: string;
  personaId?: string;
  currentTimezone?: string;
  currentLatitude?: number;
  currentLongitude?: number;
}

/** Raw gRPC wire payload for `ChatEvent` (oneof resolved to a single key). */
interface WireChatEvent {
  sessionStarted?: { sessionId: string };
  status?: { label: string };
  textDelta?: { content: string };
  reasoningDelta?: { content: string };
  error?: { code: string; message: string };
  done?: {
    sessionId: string;
    tokenUsage: { prompt: number; completion: number; total: number };
    usageDetails?: {
      promptTokens: number;
      completionTokens: number;
      totalTokens: number;
      cost: number;
      isByok: boolean;
      cachedTokens: number;
      reasoningTokens: number;
    };
  };
}

/**
 * Client for `InterpretationChatService.Chat`. Attaches the API key as
 * `authorization: Bearer <apiKey>` gRPC metadata on every call, required by
 * the backend's `GrpcApiKeyInterceptor`.
 */
export class JyotishClient {
  private readonly stub: grpc.Client;

  constructor(
    private readonly apiKey: string,
    opts: JyotishClientOptions,
  ) {
    const pkg = loadInterpretationPackage(opts.protoPath ?? DEFAULT_PROTO_PATH);
    const ServiceCtor = (pkg as any).InterpretationChatService as new (
      address: string,
      credentials: grpc.ChannelCredentials,
    ) => grpc.Client;
    const { target, credentials } = this.resolveTarget(opts);
    this.stub = new ServiceCtor(target, credentials);
  }

  /**
   * Resolves a gRPC `host:port` target + matching credentials from the
   * constructor options. A full `http(s)://` URL host (e.g. a devtunnel) is
   * stripped to its hostname:port — grpc-js otherwise passes the raw string
   * to its DNS resolver as `dns:https://...`, which fails to parse — and uses
   * SSL credentials when the URL is `https:` (the tunnel terminates TLS at the
   * public edge).
   */
  private resolveTarget(opts: JyotishClientOptions): {
    target: string;
    credentials: grpc.ChannelCredentials;
  } {
    const { host, port, useTls } = opts;
    if (/^https?:\/\//i.test(host)) {
      const url = new URL(host);
      const isSecure = url.protocol === 'https:';
      const resolvedPort =
        port ?? (url.port ? Number(url.port) : isSecure ? 443 : 80);
      return {
        target: `${url.hostname}:${resolvedPort}`,
        credentials: isSecure
          ? grpc.credentials.createSsl()
          : grpc.credentials.createInsecure(),
      };
    }

    const resolvedPort = port ? Number(port) : undefined;
    // TỰ ĐỘNG BẬT TLS NẾU CỔNG LÀ 443 HOẶC useTls = true
    const shouldForceTls = useTls || resolvedPort === 443;

    return {
      target: port ? `${host}:${port}` : host,
      credentials: shouldForceTls
        ? grpc.credentials.createSsl()
        : grpc.credentials.createInsecure(),
    };
  }

  chat(request: ChatRequest): AsyncIterable<ChatEvent> {
    const metadata = new grpc.Metadata();
    metadata.set('authorization', `Bearer ${this.apiKey}`);

    const wireRequest: WireChatRequest = {
      sessionId: request.sessionId,
      customerId: request.customerId,
      message: request.message,
      mode: request.mode,
      language: request.language,
      responseLength: request.responseLength,
      personaId: request.personaId,
      currentTimezone: request.currentTimezone,
      currentLatitude: request.currentLatitude,
      currentLongitude: request.currentLongitude,
    };

    const call = (this.stub as any).Chat(wireRequest, metadata) as grpc.ClientReadableStream<WireChatEvent>;

    return toAsyncIterable(call);
  }

  deepDive(request: DeepDiveRequest): AsyncIterable<DeepDiveEvent> {
    const metadata = new grpc.Metadata();
    metadata.set('authorization', `Bearer ${this.apiKey}`);

    const wireRequest: WireDeepDiveRequest = {
      sessionId: request.sessionId,
      customerId: request.customerId,
      topic: request.topic,
      mode: request.mode,
      language: request.language,
      personaId: request.personaId,
      currentTimezone: request.currentTimezone,
    };

    const call = (this.stub as any).DeepDive(wireRequest, metadata) as grpc.ClientReadableStream<WireDeepDiveEvent>;

    return toDeepDiveAsyncIterable(call);
  }

  /**
   * Streams the couple-compatibility narrative for a saved
   * `compatibility_id`. The response reuses `DeepDiveEvent`, so the wire→event
   * mapping is identical to `deepDive()`.
   */
  compatibilityNarrative(request: CompatibilityNarrativeRequest): AsyncIterable<DeepDiveEvent> {
    const metadata = new grpc.Metadata();
    metadata.set('authorization', `Bearer ${this.apiKey}`);

    const wireRequest: WireCompatibilityNarrativeRequest = {
      compatibilityId: request.compatibilityId,
      mode: request.mode,
      language: request.language,
      customerId: request.customerId,
      personaId: request.personaId,
      windowPreset: request.windowPreset,
    };

    const call = (this.stub as any).CompatibilityNarrative(
      wireRequest,
      metadata,
    ) as grpc.ClientReadableStream<WireDeepDiveEvent>;

    return toDeepDiveAsyncIterable(call);
  }

  /**
   * Streams the daily-muhurta guidance narrative. The response reuses
   * `DeepDiveEvent`, so the wire→event mapping is identical to `deepDive()`.
   */
  dailyGuidance(request: DailyGuidanceRequest): AsyncIterable<DeepDiveEvent> {
    const metadata = new grpc.Metadata();
    metadata.set('authorization', `Bearer ${this.apiKey}`);

    const wireRequest: WireDailyGuidanceRequest = {
      customerId: request.customerId,
      mode: request.mode,
      language: request.language,
      personaId: request.personaId,
      currentTimezone: request.currentTimezone,
    };

    const call = (this.stub as any).DailyGuidance(
      wireRequest,
      metadata,
    ) as grpc.ClientReadableStream<WireDeepDiveEvent>;

    return toDeepDiveAsyncIterable(call);
  }

  /**
   * Streams a one-shot mundane (Medini Jyotish) period reading. The response
   * reuses `DeepDiveEvent`, so the wire→event mapping is identical to
   * `deepDive()`/`dailyGuidance()`.
   */
  mundaneReading(request: MundaneReadingRequest): AsyncIterable<DeepDiveEvent> {
    const metadata = new grpc.Metadata();
    metadata.set('authorization', `Bearer ${this.apiKey}`);

    const wireRequest: WireMundaneReadingRequest = {
      from: request.from,
      to: request.to,
      timezone: request.timezone,
      mode: request.mode,
      topic: request.topic,
      personaId: request.personaId,
      language: request.language,
    };

    const call = (this.stub as any).MundaneReading(
      wireRequest,
      metadata,
    ) as grpc.ClientReadableStream<WireDeepDiveEvent>;

    return toDeepDiveAsyncIterable(call);
  }

  /**
   * Unary call — resolves once with the full persona catalog rather than
   * streaming. Rejects with a typed `JyotishError` on gRPC failure.
   */
  listPersonas(): Promise<PersonaSummary[]> {
    const metadata = new grpc.Metadata();
    metadata.set('authorization', `Bearer ${this.apiKey}`);

    return new Promise((resolve, reject) => {
      (this.stub as any).ListPersonas(
        {},
        metadata,
        (err: grpc.ServiceError | null, response: WireListPersonasResponse) => {
          if (err) {
            reject(mapGrpcError(err));
            return;
          }
          resolve(response?.personas ?? []);
        },
      );
    });
  }

  rectifyBirthTime(request: RectifyBirthTimeRequest): AsyncIterable<RectificationEvent> {
    const metadata = new grpc.Metadata();
    metadata.set('authorization', `Bearer ${this.apiKey}`);

    const wireRequest: WireRectifyBirthTimeRequest = {
      sessionId: request.sessionId,
      date: request.date,
      place: request.place,
      latitude: request.latitude,
      longitude: request.longitude,
      timezone: request.timezone,
      gender: request.gender,
      sexualOrientation: request.sexualOrientation,
      mode: request.mode,
      language: request.language,
      knownTime: request.knownTime,
      estimatedWindow: request.estimatedWindow,
      message: request.message,
      customerId: request.customerId,
    };

    const call = (this.stub as any).RectifyBirthTime(
      wireRequest,
      metadata,
    ) as grpc.ClientReadableStream<WireRectificationEvent>;

    return toRectificationAsyncIterable(call);
  }

  /**
   * Cheap, LLM-free cusp-proximity check — unary, resolves once with
   * whether the given known time is ambiguous. Never starts a
   * rectification session.
   */
  checkCusp(request: CheckCuspRequest): Promise<CheckCuspResponse> {
    const metadata = new grpc.Metadata();
    metadata.set('authorization', `Bearer ${this.apiKey}`);

    const wireRequest: WireCheckCuspRequest = {
      date: request.date,
      place: request.place,
      latitude: request.latitude,
      longitude: request.longitude,
      timezone: request.timezone,
      gender: request.gender,
      sexualOrientation: request.sexualOrientation,
      mode: request.mode,
      knownTime: request.knownTime,
    };

    return new Promise((resolve, reject) => {
      (this.stub as any).CheckCusp(
        wireRequest,
        metadata,
        (err: grpc.ServiceError | null, response: WireCheckCuspResponse) => {
          if (err) {
            reject(mapGrpcError(err));
            return;
          }
          resolve({
            needsQa: response.needsQa,
            ascSign: response.ascSign,
            confidenceTier: response.confidenceTier as CheckCuspResponse['confidenceTier'],
          });
        },
      );
    });
  }

  /**
   * Unary call — resolves with one month of day-by-day personalized planet
   * scores. Cheap, LLM-free computation (no LLM narrative, unlike the
   * streaming methods); rejects with a typed `JyotishError` on gRPC failure.
   */
  personalizedCalendar(request: PersonalizedCalendarRequest): Promise<PersonalizedCalendarResponse> {
    const metadata = new grpc.Metadata();
    metadata.set('authorization', `Bearer ${this.apiKey}`);

    const wireRequest: WirePersonalizedCalendarRequest = {
      customerId: request.customerId,
      from: request.from,
      to: request.to,
      mode: request.mode,
      language: request.language,
      currentTimezone: request.currentTimezone,
    };

    return new Promise((resolve, reject) => {
      (this.stub as any).PersonalizedCalendar(
        wireRequest,
        metadata,
        (err: grpc.ServiceError | null, response: WirePersonalizedCalendarResponse) => {
          if (err) {
            reject(mapGrpcError(err));
            return;
          }
          resolve({
            days: response.days.map((day) => ({
              date: day.date,
              panchanga: {
                tithiName: day.panchanga.tithiName,
                tithiIndex: day.panchanga.tithiIndex,
                vara: day.panchanga.vara,
                nakshatra: day.panchanga.nakshatra,
                nakshatraLord: day.panchanga.nakshatraLord,
                yoga: day.panchanga.yoga,
                karana: day.panchanga.karana,
              },
              personal: {
                taraBala: {
                  taraName: day.personal.taraBala.taraName,
                  nature: day.personal.taraBala.nature as TaraBala['nature'],
                },
                chandraBala: {
                  houseFromNatalMoon: day.personal.chandraBala.houseFromNatalMoon,
                  favorable: day.personal.chandraBala.favorable,
                },
                supportive: day.personal.supportive,
                cautions: day.personal.cautions,
                explanation: day.personal.explanation,
              },
              transits: day.transits.map((transit) => ({
                planet: transit.planet,
                sign: transit.sign,
                degree: transit.degree,
                nakshatra: transit.nakshatra,
                nakshatraLord: transit.nakshatraLord,
                houseFromLagna: transit.houseFromLagna,
                houseType: transit.houseType as PlanetTransitFact['houseType'],
                retrograde: transit.retrograde,
              })),
              natalActivations: day.natalActivations.map((activation) => ({
                transitPlanet: activation.transitPlanet,
                targetHouse: activation.targetHouse,
                targetPlanet: activation.targetPlanet,
                targetIsLagna: activation.targetIsLagna,
                aspectStrength: activation.aspectStrength as NatalActivation['aspectStrength'],
              })),
              transitAspects: day.transitAspects.map((aspect) => ({
                planetA: aspect.planetA,
                planetB: aspect.planetB,
                phase: aspect.phase as TransitAspectFact['phase'],
                orb: aspect.orb,
                strength: aspect.strength,
              })),
              dasha: {
                mahadashaLord: day.dasha.mahadashaLord,
                antardashaLord: day.dasha.antardashaLord,
                pratyantardashaLord: day.dasha.pratyantardashaLord,
              },
            })),
          });
        },
      );
    });
  }

  /**
   * Unary call — resolves with one day's good/bad time windows for a
   * purpose, ranked by Tara Bala/Chandra Bala/purpose nature-group match.
   * Cheap, LLM-free computation, like `personalizedCalendar()`; rejects with
   * a typed `JyotishError` on gRPC failure.
   */
  muhurta(request: MuhurtaRequest): Promise<MuhurtaResponse> {
    const metadata = new grpc.Metadata();
    metadata.set('authorization', `Bearer ${this.apiKey}`);

    const wireRequest: WireMuhurtaRequest = {
      customerId: request.customerId,
      date: request.date,
      purpose: request.purpose,
      mode: request.mode,
      language: request.language,
      currentTimezone: request.currentTimezone,
      currentLatitude: request.currentLatitude,
      currentLongitude: request.currentLongitude,
    };

    return new Promise((resolve, reject) => {
      (this.stub as any).Muhurta(
        wireRequest,
        metadata,
        (err: grpc.ServiceError | null, response: WireMuhurtaResponse) => {
          if (err) {
            reject(mapGrpcError(err));
            return;
          }
          resolve({
            available: response.available,
            sunriseTime: response.sunriseTime,
            sunsetTime: response.sunsetTime,
            windows: response.windows.map((window) => ({
              startTime: window.startTime,
              endTime: window.endTime,
              quality: window.quality as MuhurtaQuality,
              supportiveReasons: window.supportiveReasons,
              cautionReasons: window.cautionReasons,
              infoTags: window.infoTags,
            })),
          });
        },
      );
    });
  }
}

/** Raw gRPC wire payload for `RectifyBirthTimeRequest` (camelCase, proto-loader default). */
interface WireRectifyBirthTimeRequest {
  sessionId?: string;
  date?: string;
  place?: string;
  latitude?: number;
  longitude?: number;
  timezone?: string;
  gender?: string;
  sexualOrientation?: string;
  mode?: string;
  language?: string;
  knownTime?: string;
  estimatedWindow?: TimeWindow;
  message?: string;
  customerId?: string;
}

/** Raw gRPC wire payload for `RectificationEvent` (oneof resolved to a single key). */
interface WireRectificationEvent {
  sessionStarted?: { sessionId: string };
  status?: { label: string };
  textDelta?: { content: string };
  reasoningDelta?: { content: string };
  result?: {
    ascSign: string;
    narrowedWindow?: TimeWindow;
    confidenceTier: string;
    remainingCandidateCount: number;
    rationale: string;
    truncated: boolean;
    finalTime: string;
    ascendantPada?: number;
    ascendantQuarter?: number;
    ascendantNakshatra?: string;
    ascendantLunarMansion?: string;
    ascendantResolutionPhase?: string;
  };
  error?: { code: string; message: string };
}

/** Raw gRPC wire payload for `CheckCuspRequest` (camelCase, proto-loader default). */
interface WireCheckCuspRequest {
  date: string;
  place: string;
  latitude?: number;
  longitude?: number;
  timezone?: string;
  gender: string;
  sexualOrientation?: string;
  mode?: string;
  knownTime: string;
}

/**
 * Raw gRPC wire payload for `CheckCuspResponse` (camelCase, proto-loader
 * default). Note: proto-loader camelCases `needs_qa` to `needsQa`
 * (lowercase "a"), not `needsQA` — must match exactly.
 */
interface WireCheckCuspResponse {
  needsQa: boolean;
  ascSign: string;
  confidenceTier: string;
}

/** Raw gRPC wire payload for `PersonalizedCalendarRequest` (camelCase, proto-loader default). */
interface WirePersonalizedCalendarRequest {
  customerId: string;
  from: string;
  to: string;
  mode?: string;
  language?: string;
  currentTimezone?: string;
}

/** Raw gRPC wire payload for `PersonalizedCalendarResponse` (camelCase, proto-loader default). */
interface WirePersonalizedCalendarResponse {
  days: WirePersonalizedCalendarDay[];
}

/** Raw gRPC wire payload for one `PersonalizedCalendarDay`. */
interface WirePersonalizedCalendarDay {
  date: string;
  panchanga: WirePanchangaFacts;
  personal: WirePersonalPanchanga;
  transits: WirePlanetTransitFact[];
  natalActivations: WireNatalActivation[];
  transitAspects: WireTransitAspectFact[];
  dasha: WireDashaContext;
}

/** Raw gRPC wire payload for one `PanchangaFacts`. */
interface WirePanchangaFacts {
  tithiName: string;
  tithiIndex: number;
  vara: string;
  nakshatra: string;
  nakshatraLord: string;
  yoga: string;
  karana: string;
}

/**
 * Raw gRPC wire payload for one `PersonalPanchanga`. `taraBala.nature` stays
 * a plain wire string here — the public `TaraNature` union is applied during
 * mapping.
 */
interface WirePersonalPanchanga {
  taraBala: WireTaraBala;
  chandraBala: WireChandraBala;
  supportive: string[];
  cautions: string[];
  explanation: string;
}

/** Raw gRPC wire payload for one `TaraBala`. */
interface WireTaraBala {
  taraName: string;
  nature: string;
}

/** Raw gRPC wire payload for one `ChandraBala`. */
interface WireChandraBala {
  houseFromNatalMoon: number;
  favorable: boolean;
}

/**
 * Raw gRPC wire payload for one `PlanetTransitFact`. `houseType` stays a
 * plain wire string here — the public `HouseType` union is applied during
 * mapping.
 */
interface WirePlanetTransitFact {
  planet: string;
  sign: string;
  degree: string;
  nakshatra: string;
  nakshatraLord: string;
  houseFromLagna: number;
  houseType: string;
  retrograde: boolean;
}

/**
 * Raw gRPC wire payload for one `NatalActivation`. `aspectStrength` stays a
 * plain wire string here — the public `NatalActivationAspectStrength` union
 * is applied during mapping.
 */
interface WireNatalActivation {
  transitPlanet: string;
  targetHouse: number;
  targetPlanet: string;
  targetIsLagna: boolean;
  aspectStrength: string;
}

/**
 * Raw gRPC wire payload for one `TransitAspectFact`. `phase` stays a plain
 * wire string here — the public `TransitAspectPhase` union is applied during
 * mapping.
 */
interface WireTransitAspectFact {
  planetA: string;
  planetB: string;
  phase: string;
  orb: number;
  strength: string;
}

/** Raw gRPC wire payload for one `DashaContext`. */
interface WireDashaContext {
  mahadashaLord: string;
  antardashaLord: string;
  pratyantardashaLord: string;
}

/**
 * Raw gRPC wire payload for `MuhurtaRequest` (camelCase, proto-loader
 * default). `currentLatitude`/`currentLongitude` stay `number | undefined`
 * here — proto3 `optional double` surfaces as `undefined` when unset, never
 * coerced to `0`.
 */
interface WireMuhurtaRequest {
  customerId: string;
  date: string;
  purpose: string;
  mode?: string;
  language?: string;
  currentTimezone?: string;
  currentLatitude?: number;
  currentLongitude?: number;
}

/** Raw gRPC wire payload for `MuhurtaResponse`. */
interface WireMuhurtaResponse {
  available: boolean;
  windows: WireMuhurtaWindow[];
  sunriseTime: string;
  sunsetTime: string;
}

/**
 * Raw gRPC wire payload for one `MuhurtaWindow`. `quality` stays a plain
 * wire string here — the public `MuhurtaQuality` union is applied during
 * mapping.
 */
interface WireMuhurtaWindow {
  startTime: string;
  endTime: string;
  quality: string;
  supportiveReasons: string[];
  cautionReasons: string[];
  infoTags: string[];
}

/** Raw gRPC wire payload for `DeepDiveRequest` (camelCase, proto-loader default). */
interface WireDeepDiveRequest {
  sessionId?: string;
  customerId?: string;
  topic: string;
  mode?: string;
  language?: string;
  personaId?: string;
  currentTimezone?: string;
}

/** Raw gRPC wire payload for `CompatibilityNarrativeRequest`. */
interface WireCompatibilityNarrativeRequest {
  compatibilityId: string;
  mode?: string;
  language?: string;
  customerId?: string;
  personaId?: string;
  windowPreset?: string;
}

/** Raw gRPC wire payload for `DailyGuidanceRequest`. */
interface WireDailyGuidanceRequest {
  customerId?: string;
  mode?: string;
  language?: string;
  personaId?: string;
  currentTimezone?: string;
}

/** Raw gRPC wire payload for `MundaneReadingRequest`. */
interface WireMundaneReadingRequest {
  from: string;
  to: string;
  timezone?: string;
  mode?: string;
  topic?: string;
  personaId?: string;
  language?: string;
}

/** Raw gRPC wire payload for `PersonaSummary` (one ListPersonas catalog entry). */
interface WirePersonaSummary {
  id: string;
  label: string;
  description: string;
}

/** Raw gRPC wire payload for `ListPersonasResponse`. */
interface WireListPersonasResponse {
  personas: WirePersonaSummary[];
}

/** Raw gRPC wire payload for `DeepDiveEvent` (oneof resolved to a single key). */
interface WireDeepDiveEvent {
  sessionStarted?: { sessionId: string };
  status?: { label: string };
  textDelta?: { content: string };
  reasoningDelta?: { content: string };
  error?: { code: string; message: string };
  done?: {
    sessionId: string;
    tokenUsage: { prompt: number; completion: number; total: number };
  };
}

function toAsyncIterable(call: grpc.ClientReadableStream<WireChatEvent>): AsyncIterable<ChatEvent> {
  return {
    [Symbol.asyncIterator](): AsyncIterator<ChatEvent> {
      const queue: ChatEvent[] = [];
      const errors: unknown[] = [];
      let ended = false;
      let waiter: (() => void) | null = null;

      const wake = () => {
        if (waiter) {
          const w = waiter;
          waiter = null;
          w();
        }
      };

      call.on('data', (wireEvent: WireChatEvent) => {
        queue.push(toChatEvent(wireEvent));
        wake();
      });
      call.on('error', (err: grpc.ServiceError) => {
        errors.push(mapGrpcError(err));
        wake();
      });
      call.on('end', () => {
        ended = true;
        wake();
      });

      return {
        async next(): Promise<IteratorResult<ChatEvent>> {
          while (queue.length === 0 && errors.length === 0 && !ended) {
            await new Promise<void>((resolve) => {
              waiter = resolve;
            });
          }
          if (queue.length > 0) {
            return { value: queue.shift() as ChatEvent, done: false };
          }
          if (errors.length > 0) {
            throw errors.shift();
          }
          return { value: undefined, done: true };
        },
      };
    },
  };
}

function toDeepDiveAsyncIterable(call: grpc.ClientReadableStream<WireDeepDiveEvent>): AsyncIterable<DeepDiveEvent> {
  return {
    [Symbol.asyncIterator](): AsyncIterator<DeepDiveEvent> {
      const queue: DeepDiveEvent[] = [];
      const errors: unknown[] = [];
      let ended = false;
      let waiter: (() => void) | null = null;

      const wake = () => {
        if (waiter) {
          const w = waiter;
          waiter = null;
          w();
        }
      };

      call.on('data', (wireEvent: WireDeepDiveEvent) => {
        queue.push(toDeepDiveEvent(wireEvent));
        wake();
      });
      call.on('error', (err: grpc.ServiceError) => {
        errors.push(mapGrpcError(err));
        wake();
      });
      call.on('end', () => {
        ended = true;
        wake();
      });

      return {
        async next(): Promise<IteratorResult<DeepDiveEvent>> {
          while (queue.length === 0 && errors.length === 0 && !ended) {
            await new Promise<void>((resolve) => {
              waiter = resolve;
            });
          }
          if (queue.length > 0) {
            return { value: queue.shift() as DeepDiveEvent, done: false };
          }
          if (errors.length > 0) {
            throw errors.shift();
          }
          return { value: undefined, done: true };
        },
      };
    },
  };
}

function toDeepDiveEvent(wireEvent: WireDeepDiveEvent): DeepDiveEvent {
  if (wireEvent.sessionStarted) {
    return { kind: 'session_started', event: wireEvent.sessionStarted };
  }
  if (wireEvent.status) {
    return {
      kind: 'status',
      event: { label: wireEvent.status.label as ChatStatusLabel },
    };
  }
  if (wireEvent.textDelta) {
    return { kind: 'text_delta', event: wireEvent.textDelta };
  }
  if (wireEvent.reasoningDelta) {
    return { kind: 'reasoning_delta', event: wireEvent.reasoningDelta };
  }
  if (wireEvent.error) {
    return {
      kind: 'error',
      event: { code: wireEvent.error.code as ChatErrorCode, message: wireEvent.error.message },
    };
  }
  if (wireEvent.done) {
    return { kind: 'done', event: wireEvent.done };
  }
  throw new Error(`Received a DeepDiveEvent with no recognized payload: ${JSON.stringify(wireEvent)}`);
}

function toRectificationAsyncIterable(
  call: grpc.ClientReadableStream<WireRectificationEvent>,
): AsyncIterable<RectificationEvent> {
  return {
    [Symbol.asyncIterator](): AsyncIterator<RectificationEvent> {
      const queue: RectificationEvent[] = [];
      const errors: unknown[] = [];
      let ended = false;
      let waiter: (() => void) | null = null;

      const wake = () => {
        if (waiter) {
          const w = waiter;
          waiter = null;
          w();
        }
      };

      call.on('data', (wireEvent: WireRectificationEvent) => {
        queue.push(toRectificationEvent(wireEvent));
        wake();
      });
      call.on('error', (err: grpc.ServiceError) => {
        errors.push(mapGrpcError(err));
        wake();
      });
      call.on('end', () => {
        ended = true;
        wake();
      });

      return {
        async next(): Promise<IteratorResult<RectificationEvent>> {
          while (queue.length === 0 && errors.length === 0 && !ended) {
            await new Promise<void>((resolve) => {
              waiter = resolve;
            });
          }
          if (queue.length > 0) {
            return { value: queue.shift() as RectificationEvent, done: false };
          }
          if (errors.length > 0) {
            throw errors.shift();
          }
          return { value: undefined, done: true };
        },
      };
    },
  };
}

function toRectificationEvent(wireEvent: WireRectificationEvent): RectificationEvent {
  if (wireEvent.sessionStarted) {
    return { kind: 'session_started', event: wireEvent.sessionStarted };
  }
  if (wireEvent.status) {
    return {
      kind: 'status',
      event: { label: wireEvent.status.label as ChatStatusLabel },
    };
  }
  if (wireEvent.textDelta) {
    return { kind: 'text_delta', event: wireEvent.textDelta };
  }
  if (wireEvent.reasoningDelta) {
    return { kind: 'reasoning_delta', event: wireEvent.reasoningDelta };
  }
  if (wireEvent.result) {
    const { confidenceTier, ascendantResolutionPhase, ...rest } = wireEvent.result;
    return {
      kind: 'result',
      event: {
        ...rest,
        confidenceTier: confidenceTier as RectificationResultEvent['confidenceTier'],
        ascendantResolutionPhase:
          ascendantResolutionPhase as RectificationResultEvent['ascendantResolutionPhase'],
      },
    };
  }
  if (wireEvent.error) {
    return {
      kind: 'error',
      event: { code: wireEvent.error.code as ChatErrorCode, message: wireEvent.error.message },
    };
  }
  throw new Error(`Received a RectificationEvent with no recognized payload: ${JSON.stringify(wireEvent)}`);
}

function toChatEvent(wireEvent: WireChatEvent): ChatEvent {
  if (wireEvent.sessionStarted) {
    return { kind: 'session_started', event: wireEvent.sessionStarted };
  }
  if (wireEvent.status) {
    return {
      kind: 'status',
      event: { label: wireEvent.status.label as ChatStatusLabel },
    };
  }
  if (wireEvent.textDelta) {
    return { kind: 'text_delta', event: wireEvent.textDelta };
  }
  if (wireEvent.reasoningDelta) {
    return { kind: 'reasoning_delta', event: wireEvent.reasoningDelta };
  }
  if (wireEvent.error) {
    return {
      kind: 'error',
      event: { code: wireEvent.error.code as ChatErrorCode, message: wireEvent.error.message },
    };
  }
  if (wireEvent.done) {
    return { kind: 'done', event: wireEvent.done };
  }
  throw new Error(`Received a ChatEvent with no recognized payload: ${JSON.stringify(wireEvent)}`);
}
