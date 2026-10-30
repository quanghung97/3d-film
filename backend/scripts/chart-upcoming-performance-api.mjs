import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
import { AsyncLocalStorage } from 'node:async_hooks';

const require = createRequire(import.meta.url);

/** Real Home/SDK path with mutable fixture reads; no ORM or AppModule startup. */
export async function startChartUpcomingApiHarness({ config, users }) {
  const nonblank = (value) =>
    typeof value === 'string' && value.trim().length > 0;
  if (
    !config ||
    !nonblank(config.restBaseUrl) ||
    !nonblank(config.partnerApiKey) ||
    !nonblank(config.grpcHost) ||
    !Number.isInteger(config.grpcPort) ||
    config.grpcPort < 1 ||
    config.grpcPort > 65535 ||
    typeof config.grpcUseTls !== 'boolean' ||
    ![config.restTimeoutMs, config.grpcTimeoutMs].every(
      (value) => Number.isFinite(value) && value > 0,
    )
  )
    throw new Error('Complete REST and gRPC harness configuration is required');
  let restUrl;
  try {
    restUrl = new URL(config.restBaseUrl);
  } catch {
    /* rejected below */
  }
  if (!restUrl || !['http:', 'https:'].includes(restUrl.protocol)) {
    throw new Error('restBaseUrl must be an HTTP or HTTPS URL');
  }
  if (!(users instanceof Map) || !users.size) {
    throw new Error('users must be a nonempty fixture Map');
  }
  for (const [userId, fixture] of users) {
    if (
      !fixture ||
      userId !== fixture.userId ||
      ![fixture.userId, fixture.customerId, fixture.currentTimezone].every(
        nonblank,
      ) ||
      (fixture.chartId !== null && !nonblank(fixture.chartId)) ||
      !['vedic', 'western'].includes(fixture.mode) ||
      !['en', 'vi'].includes(fixture.language)
    )
      throw new Error(
        'Fixtures require matching user IDs and complete chart settings',
      );
    try {
      new Intl.DateTimeFormat('en', { timeZone: fixture.currentTimezone });
    } catch {
      throw new Error('Fixture timezone is invalid');
    }
  }

  // This isolated process loads source directly and never reads a deployment .env.
  process.env.TS_NODE_PROJECT = fileURLToPath(
    new URL('../tsconfig.json', import.meta.url),
  );
  require('ts-node/register/transpile-only');
  require('tsconfig-paths/register');
  require('reflect-metadata');
  const { Test } = require('@nestjs/testing');
  const { ConfigService } = require('@nestjs/config');
  const { EntityManager } = require('@mikro-orm/postgresql');
  const { getLoggerToken } = require('nestjs-pino');
  const { JyotishClient } = require('public-vedic-sdk');
  const { finalize } = require('rxjs');
  const { configureApp } = require('../src/app.setup');
  const {
    JwtAuthGuard,
  } = require('../src/common/security/guards/jwt-auth.guard');
  const {
    HomeController,
  } = require('../src/modules/home/controllers/home.controller');
  const { HomeService } = require('../src/modules/home/services/home.service');
  const {
    UpcomingTransitsService,
  } = require('../src/modules/home/services/upcoming-transits.service');
  const {
    UpcomingTransitCacheService,
  } = require('../src/modules/home/services/upcoming-transit-cache.service');
  const {
    TransitNewsService,
  } = require('../src/modules/home/services/transit-news.service');
  const {
    LifeMapService,
  } = require('../src/modules/life-map/services/life-map.service');
  const {
    VedicGrpcClient,
    VedicGrpcTimeoutError,
    JYOTISH_CLIENT,
  } = require('../src/modules/vedic/services/vedic-grpc-client.service');
  const {
    VedicRestClient,
  } = require('../src/modules/vedic/services/vedic-rest-client.service');
  const {
    BirthData,
  } = require('../src/modules/identity/entities/birth-data.entity');
  const { User } = require('../src/modules/users/entities/user.entity');
  const {
    CustomerChartResolverService,
  } = require('../src/modules/identity/services/customer-chart-resolver.service');
  const telemetry = {
    findOneCalls: 0,
    forbiddenOrmCalls: 0,
    grpcCalls: 0,
    grpcCallbacks: 0,
    grpcErrors: 0,
    grpcInFlight: 0,
    maxGrpcInFlight: 0,
    idMatchChecks: 0,
    idMismatchCount: 0,
    connectionReadyMs: 0,
    appStarted: 0,
    appCompleted: 0,
    appInFlight: 0,
    maxAppInFlight: 0,
  };
  const forbidden = () => {
    telemetry.forbiddenOrmCalls++;
    throw new Error('ORM operation is forbidden in this harness');
  };
  const em = new Proxy(
    {
      async findOne(entity, where) {
        telemetry.findOneCalls++;
        const fixture = users.get(
          entity === BirthData ? where?.ownerUserId : where?.id,
        );
        if (!fixture || ![BirthData, User].includes(entity)) return forbidden();
        return entity === BirthData
          ? {
              ownerUserId: fixture.userId,
              customerId: fixture.customerId,
              chartId: fixture.chartId,
            }
          : {
              id: fixture.userId,
              conversationMode: fixture.mode,
              timezone: fixture.currentTimezone,
              language: fixture.language,
            };
      },
    },
    {
      get(object, property) {
        if (Object.hasOwn(object, property)) return object[property];
        // Nest probes lifecycle hooks and Promise assimilation during DI setup.
        if (
          typeof property === 'symbol' ||
          [
            'then',
            'onModuleInit',
            'onModuleDestroy',
            'onApplicationBootstrap',
            'beforeApplicationShutdown',
            'onApplicationShutdown',
          ].includes(property)
        )
          return undefined;
        return forbidden;
      },
    },
  );
  const requestContext = new AsyncLocalStorage();
  const sdk = new JyotishClient(config.partnerApiKey, {
    host: config.grpcHost,
    port: config.grpcPort,
    useTls: config.grpcUseTls,
  });
  const safeError = (message) =>
    Object.assign(new Error(message), { code: 13 });
  const callUpcoming = sdk.stub.UpcomingTransits.bind(sdk.stub);
  // Bound the native deadline by the harness budget while preserving an earlier
  // VedicGrpcClient deadline; SDK mapping and authentication stay real.
  sdk.stub.UpcomingTransits = (request, metadata, callOptions, callback) => {
    if (typeof callOptions === 'function') {
      callback = callOptions;
      callOptions = {};
    }
    const requestedDeadline =
      callOptions?.deadline instanceof Date
        ? callOptions.deadline.getTime()
        : (callOptions?.deadline ?? Infinity);
    const fixture = requestContext.getStore();
    telemetry.idMatchChecks++;
    if (
      !fixture ||
      !fixture.chartId ||
      request.customerId !== fixture.customerId ||
      request.chartId !== fixture.chartId ||
      request.mode !== fixture.mode ||
      request.currentTimezone !== fixture.currentTimezone ||
      request.language !== fixture.language ||
      request.horizonDays !== 30 ||
      request.cursor ||
      request.lookbackDays != null
    ) {
      telemetry.idMismatchCount++;
      callback(safeError('Fixture request mismatch'));
      return;
    }
    fixture.grpcCalls = (fixture.grpcCalls ?? 0) + 1;
    telemetry.grpcCalls++;
    telemetry.maxGrpcInFlight = Math.max(
      telemetry.maxGrpcInFlight,
      ++telemetry.grpcInFlight,
    );
    const completed = (error, response) => {
      telemetry.grpcCallbacks++;
      telemetry.grpcInFlight--;
      fixture.grpcStatus = Number.isInteger(error?.code)
        ? error.code
        : error
          ? 13
          : 0;
      if (error) telemetry.grpcErrors++;
      try {
        callback(error, response);
      } catch {
        fixture.mappingFailure = true;
        if (!error) telemetry.grpcErrors++;
        callback(safeError('SDK response mapping failed'));
      }
    };
    return callUpcoming(
      request,
      metadata,
      {
        ...callOptions,
        deadline: Math.min(
          Date.now() + config.grpcTimeoutMs,
          requestedDeadline,
        ),
      },
      completed,
    );
  };
  let app;
  const close = async () => {
    sdk.stub.close();
    await new Promise((resolve) => setImmediate(resolve));
    await app?.close();
    await new Promise((resolve) => setImmediate(resolve));
  };
  try {
    const moduleRef = await Test.createTestingModule({
      controllers: [HomeController],
      providers: [
        HomeService,
        UpcomingTransitsService,
        VedicGrpcClient,
        VedicRestClient,
        { provide: JYOTISH_CLIENT, useValue: sdk },
        {
          provide: 'APP_CONFIG',
          useValue: {
            vedic: {
              ...config,
              grpcUnaryTimeoutMs: config.grpcTimeoutMs,
              grpcStreamIdleTimeoutMs: config.grpcTimeoutMs,
            },
          },
        },
        { provide: EntityManager, useValue: em },
        {
          provide: UpcomingTransitCacheService,
          // Measure each Core call without persistent cache or database IO.
          useValue: {
            getOrFetch(_userId, _sourceVersion, _request, fetch) {
              return fetch();
            },
          },
        },
        ...[
          CustomerChartResolverService,
          LifeMapService,
          TransitNewsService,
        ].map((provide) => ({ provide, useValue: {} })),
        {
          provide: getLoggerToken(UpcomingTransitsService.name),
          useValue: {
            warn() {},
            error(details) {
              if (details?.err instanceof VedicGrpcTimeoutError) {
                const fixture = requestContext.getStore();
                if (fixture) fixture.grpcTimedOut = true;
              }
            },
          },
        },
        {
          provide: ConfigService,
          useValue: new ConfigService({
            API_PREFIX: '/api/v1',
            NODE_ENV: 'test',
          }),
        },
      ],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({
        canActivate(context) {
          const request = context.switchToHttp().getRequest();
          const userId = request.headers['x-performance-user'];
          if (!users.has(userId)) return false;
          request.user = { userId };
          return true;
        },
      })
      .compile();
    app = moduleRef.createNestApplication({ logger: false });
    configureApp(app);
    app.use((request, _response, next) => {
      requestContext.run(
        users.get(request.headers['x-performance-user']),
        next,
      );
    });
    app.useGlobalInterceptors({
      intercept(_context, next) {
        telemetry.appStarted++;
        telemetry.maxAppInFlight = Math.max(
          telemetry.maxAppInFlight,
          ++telemetry.appInFlight,
        );
        return next.handle().pipe(
          finalize(() => {
            telemetry.appCompleted++;
            telemetry.appInFlight--;
          }),
        );
      },
    });
    await app.listen(0, '127.0.0.1', 4096);
    const readyStarted = performance.now();
    await new Promise((resolve, reject) =>
      sdk.stub.waitForReady(Date.now() + config.grpcTimeoutMs, (error) =>
        error
          ? reject(new Error('gRPC channel did not become ready'))
          : resolve(),
      ),
    );
    telemetry.connectionReadyMs = performance.now() - readyStarted;
    return {
      url: await app.getUrl(),
      rest: moduleRef.get(VedicRestClient),
      telemetry,
      close,
    };
  } catch (error) {
    await close();
    throw error;
  }
}
