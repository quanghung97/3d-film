import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
import { AsyncLocalStorage } from 'node:async_hooks';

const require = createRequire(import.meta.url);

/** Isolated local HTTP composition: real Home/SDK code, no ORM or AppModule. */
export async function startApiHarness({
  grpcTarget,
  fixtures,
  requestTimeoutMs = 10_000,
}) {
  const target = /^(127\.0\.0\.1|localhost|\[::1\]):([1-9]\d{0,4})$/.exec(
    grpcTarget,
  );
  if (!target || Number(target[2]) > 65535) {
    throw new Error('grpcTarget must be a loopback host:port');
  }
  if (!Number.isFinite(requestTimeoutMs) || requestTimeoutMs <= 0) {
    throw new RangeError('requestTimeoutMs must be positive and finite');
  }
  if (!Array.isArray(fixtures) || !fixtures.length) {
    throw new Error('fixtures must contain at least one local user');
  }
  const users = new Map();
  for (const fixture of fixtures) {
    if (
      !['userId', 'customerId', 'chartId', 'currentTimezone'].every(
        (field) => typeof fixture[field] === 'string' && fixture[field],
      ) ||
      !['vedic', 'western'].includes(fixture.mode) ||
      !['en', 'vi'].includes(fixture.language) ||
      users.has(fixture.userId)
    ) {
      throw new Error(
        'fixtures require unique userIds and complete chart settings',
      );
    }
    users.set(fixture.userId, Object.freeze({ ...fixture }));
  }

  // This module runs in its own process; never reads the deployment's .env.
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
    forbiddenEntityManagerCalls: 0,
    grpcCalls: 0,
    grpcCompleted: 0,
    grpcErrors: 0,
    appStarted: 0,
    appCompleted: 0,
    appInFlight: 0,
    maxAppInFlight: 0,
  };
  const forbidden = (operation) => {
    telemetry.forbiddenEntityManagerCalls++;
    throw new Error(
      `EntityManager.${String(operation)} is forbidden in this harness`,
    );
  };
  const em = new Proxy(
    {
      async findOne(entity, where) {
        telemetry.findOneCalls++;
        const userId = entity === BirthData ? where.ownerUserId : where.id;
        const fixture = users.get(userId);
        if (!fixture || ![BirthData, User].includes(entity))
          return forbidden('findOne');
        return Object.freeze(
          entity === BirthData
            ? {
                ownerUserId: userId,
                customerId: fixture.customerId,
                chartId: fixture.chartId,
              }
            : {
                id: userId,
                conversationMode: fixture.mode,
                timezone: fixture.currentTimezone,
                language: fixture.language,
              },
        );
      },
    },
    {
      get(object, property) {
        if (property in object) return object[property];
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
        return () => forbidden(property);
      },
    },
  );
  const requestContext = new AsyncLocalStorage();
  const sdk = new JyotishClient('local-performance-only', {
    host: `${target[1] === 'localhost' ? '127.0.0.1' : target[1]}:${target[2]}`,
    useTls: false,
  });
  // Preserve the SDK's native per-call options while recording transport telemetry.
  const callUpcoming = sdk.stub.UpcomingTransits.bind(sdk.stub);
  sdk.stub.UpcomingTransits = (request, metadata, options, callback) => {
    telemetry.grpcCalls++;
    const context = requestContext.getStore();
    if (context) context.pages++;
    return callUpcoming(
      request,
      metadata,
      {
        ...options,
        deadline: Math.min(
          Number(options.deadline ?? Infinity),
          Date.now() + requestTimeoutMs,
        ),
      },
      (error, response) => {
        telemetry.grpcCompleted++;
        if (error) telemetry.grpcErrors++;
        callback(error, response);
      },
    );
  };
  let app;
  try {
    const moduleRef = await Test.createTestingModule({
      controllers: [HomeController],
      providers: [
        HomeService,
        UpcomingTransitsService,
        VedicGrpcClient,
        { provide: JYOTISH_CLIENT, useValue: sdk },
        {
          provide: 'APP_CONFIG',
          useValue: {
            vedic: {
              grpcUnaryTimeoutMs: requestTimeoutMs,
              grpcStreamIdleTimeoutMs: requestTimeoutMs,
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
          VedicRestClient,
          CustomerChartResolverService,
          LifeMapService,
          TransitNewsService,
        ].map((provide) => ({ provide, useValue: {} })),
        {
          provide: getLoggerToken(UpcomingTransitsService.name),
          useValue: { warn() {}, error() {} },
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
    app.use((request, response, next) => {
      const context = { pages: 0 };
      const writeHead = response.writeHead;
      response.writeHead = function (...args) {
        this.setHeader('x-performance-grpc-pages', String(context.pages));
        return writeHead.apply(this, args);
      };
      requestContext.run(context, next);
    });
    app.useGlobalInterceptors({
      intercept(context, next) {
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
    // Nest's Express adapter forwards this native TCP backlog to http.Server.
    await app.listen(0, '127.0.0.1', 4096);
    return {
      url: await app.getUrl(),
      telemetry,
      async close() {
        sdk.stub.close();
        await app.close();
      },
    };
  } catch (error) {
    sdk.stub.close();
    await app?.close();
    throw error;
  }
}
