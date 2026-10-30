import { readFileSync, existsSync } from 'node:fs';
import Module, { createRequire } from 'node:module';
import path from 'node:path';
import { parseEnv } from 'node:util';
import { performance } from 'node:perf_hooks';

// Keep both repositories' aliases and TS options independent in one process.
function sourceLoader(coreBackendPath) {
  const requireCore = createRequire(path.join(coreBackendPath, 'package.json'));
  const ts = requireCore('typescript');
  const configPath = path.join(coreBackendPath, 'tsconfig.json');
  const config = ts.readConfigFile(configPath, ts.sys.readFile);
  if (config.error)
    throw new Error('Cannot read Core TypeScript configuration');
  const options = ts.parseJsonConfigFileContent(
    config.config,
    ts.sys,
    coreBackendPath,
  ).options;
  const previousTs = Module._extensions['.ts'];
  const previousResolve = Module._resolveFilename;
  const isCore = (filename) =>
    filename?.startsWith(`${coreBackendPath}${path.sep}`);
  Module._extensions['.ts'] = function (module, filename) {
    if (!isCore(filename)) {
      if (previousTs) return previousTs(module, filename);
      throw new Error(`No TypeScript loader for ${filename}`);
    }
    const output = ts.transpileModule(readFileSync(filename, 'utf8'), {
      fileName: filename,
      compilerOptions: {
        ...options,
        module: ts.ModuleKind.CommonJS,
        sourceMap: false,
      },
    });
    module._compile(output.outputText, filename);
  };
  Module._resolveFilename = function (specifier, parent, ...rest) {
    if (isCore(parent?.filename)) {
      if (specifier.startsWith('@/'))
        specifier = path.join(coreBackendPath, 'src', specifier.slice(2));
      else if (specifier.startsWith('@common/'))
        specifier = path.join(
          coreBackendPath,
          'src/common',
          specifier.slice(8),
        );
    }
    return previousResolve.call(this, specifier, parent, ...rest);
  };
  return requireCore;
}

function randomBirths(count, seed) {
  let state = seed >>> 0;
  const next = () =>
    (state = (Math.imul(state, 1664525) + 1013904223) >>> 0) / 2 ** 32;
  const locations = [
    ['Ho Chi Minh City', 10.7769, 106.7009, 'Asia/Ho_Chi_Minh'],
    ['Delhi', 28.6139, 77.209, 'Asia/Kolkata'],
    ['London', 51.5074, -0.1278, 'Europe/London'],
    ['New York', 40.7128, -74.006, 'America/New_York'],
    ['Sydney', -33.8688, 151.2093, 'Australia/Sydney'],
    ['Tokyo', 35.6762, 139.6503, 'Asia/Tokyo'],
  ];
  return Array.from({ length: count }, (_, index) => {
    const date = new Date(
      Date.UTC(1950, 0, 1) + Math.floor(next() * 24000) * 86_400_000,
    );
    const seconds = Math.floor(next() * 86400);
    const [place, latitude, longitude, timezone] =
      locations[Math.floor(next() * locations.length)];
    return {
      customerId: `perf-customer-${seed}-${index}`,
      chartId: `perf-chart-${seed}-${index}`,
      date: date.toISOString().slice(0, 10),
      time: new Date(seconds * 1000).toISOString().slice(11, 19),
      place,
      latitude,
      longitude,
      timezone,
    };
  });
}

/** Current production source; synthetic natal charts in memory; transit DB SELECTs only. */
export async function startCoreHarness({
  coreBackendPath,
  fixtures,
  fixtureCount = 1000,
  seed = 20261016,
  anchor = new Date(),
  statementTimeoutMs = 30000,
  onProgress,
} = {}) {
  coreBackendPath = path.resolve(coreBackendPath);
  const requireCore = sourceLoader(coreBackendPath);
  requireCore('reflect-metadata');
  const load = (relative, name) =>
    requireCore(path.join(coreBackendPath, 'src', relative))[name];
  const telemetry = {
    engineCalls: 0,
    engineCompleted: 0,
    engineErrors: 0,
    active: 0,
    maxActive: 0,
    upcomingComputations: 0,
    cancelledCalls: 0,
    dbQueries: 0,
    sourceSelects: 0,
    rejectedWriteQueries: 0,
    natalComputations: 0,
    chartCacheReads: 0,
    chartCacheWrites: 0,
    distinctNatalCharts: 0,
    resultCacheEnabled: false,
    readOnlyVerified: false,
    fixturePreparationMs: 0,
  };
  const logger = { info() {}, warn() {}, error() {}, debug() {}, log() {} };
  const WorkerPool = load(
    'modules/ephemeris/services/ephemeris-worker-pool.service.ts',
    'EphemerisWorkerPoolService',
  );
  const worker = new WorkerPool();
  // Natal preparation is outside timing; one real Swiss Ephemeris process bounds RAM.
  worker.pool = requireCore('workerpool').pool(
    path.join(
      coreBackendPath,
      'src/modules/ephemeris/workers/ephemeris.worker.ts',
    ),
    {
      maxWorkers: 1,
      workerType: 'process',
      forkOpts: {
        cwd: coreBackendPath,
        serialization: 'advanced',
        execArgv: [
          '-r',
          requireCore.resolve('ts-node/register/transpile-only'),
        ],
        env: {
          ...process.env,
          TS_NODE_PROJECT: path.join(coreBackendPath, 'tsconfig.json'),
        },
      },
    },
  );
  let orm;
  let server;
  try {
    const Ephemeris = load(
      'modules/ephemeris/services/ephemeris.service.ts',
      'EphemerisService',
    );
    const instances = new Map([[Ephemeris, new Ephemeris(logger, worker)]]);
    const resolve = (Constructor) => {
      if (!Constructor || Constructor === Object)
        throw new Error('Unsupported Core provider dependency');
      if (Constructor.name === 'PinoLogger') return logger;
      if (!instances.has(Constructor)) {
        instances.set(
          Constructor,
          new Constructor(
            ...(
              Reflect.getMetadata('design:paramtypes', Constructor) ?? []
            ).map(resolve),
          ),
        );
      }
      return instances.get(Constructor);
    };
    const computation = resolve(
      load(
        'modules/charts/services/chart-computation.service.ts',
        'ChartComputationService',
      ),
    );
    const { DateTime } = requireCore('luxon');
    const subjects = fixtures ?? randomBirths(fixtureCount, seed);
    const charts = new Map();
    const birthFingerprints = new Set();
    const started = performance.now();
    for (const subject of subjects) {
      const fingerprint = JSON.stringify([
        subject.date,
        subject.time,
        subject.latitude,
        subject.longitude,
        subject.timezone,
      ]);
      if (birthFingerprints.has(fingerprint))
        throw new Error('Duplicate natal birth input in performance fixtures');
      birthFingerprints.add(fingerprint);
      const utc = DateTime.fromISO(`${subject.date}T${subject.time}`, {
        zone: subject.timezone,
      })
        .toUTC()
        .toJSDate();
      const result = await computation.compute({
        birthDateIso: subject.date,
        birthTimeIso: subject.time,
        place: subject.place,
        latitude: subject.latitude,
        longitude: subject.longitude,
        timezone: subject.timezone,
        utc,
        mode: 'vedic',
        outputMode: 'full',
        gender: 'other',
        dashaReferenceDate: anchor,
      });
      telemetry.natalComputations++;
      telemetry.distinctNatalCharts = birthFingerprints.size;
      charts.set(subject.chartId, {
        id: subject.chartId,
        customerId: subject.customerId,
        timezone: subject.timezone,
        result,
      });
      if (
        telemetry.natalComputations % 100 === 0 ||
        telemetry.natalComputations === subjects.length
      ) {
        onProgress?.({
          stage: 'fixtures',
          prepared: telemetry.natalComputations,
          total: subjects.length,
        });
      }
    }
    telemetry.fixturePreparationMs = performance.now() - started;
    await worker.onModuleDestroy();

    const env = {};
    for (const filename of ['.env.production', '.env.development', '.env']) {
      const filenamePath = path.join(coreBackendPath, filename);
      if (existsSync(filenamePath))
        Object.assign(env, parseEnv(readFileSync(filenamePath, 'utf8')));
    }
    const { MikroORM, FlushMode } = requireCore('@mikro-orm/postgresql');
    orm = await MikroORM.init({
      host: env.DATABASE_HOST ?? 'localhost',
      port: Number(env.DATABASE_PORT ?? 5432),
      user: env.DATABASE_USER ?? 'postgres',
      password: env.DATABASE_PASSWORD ?? 'postgres',
      dbName: env.DATABASE_NAME ?? 'core_vedic',
      schema: 'public',
      entities: [
        load(
          'modules/panchanga/entities/panchanga-event.entity.ts',
          'panchangaEventSchema',
        ),
        load(
          'modules/panchanga/entities/transit-aspect-event.entity.ts',
          'transitAspectEventSchema',
        ),
      ],
      driverOptions: {
        ...(env.DATABASE_SSL === 'true'
          ? { ssl: { rejectUnauthorized: false } }
          : {}),
        options: `-c default_transaction_read_only=on -c statement_timeout=${statementTimeoutMs}`,
      },
      ensureDatabase: false,
      ensureIndexes: false,
      extensions: [],
      debug: false,
      metadataCache: { enabled: false },
      resultCache: { global: false },
      flushMode: FlushMode.COMMIT,
      onQuery(sql) {
        if (!/^\s*(?:select|show|with)\b/i.test(sql)) {
          telemetry.rejectedWriteQueries++;
          throw new Error(
            'Performance harness rejected a non-read SQL statement',
          );
        }
        telemetry.dbQueries++;
        if (/\b(?:panchanga_events|transit_aspect_events)\b/i.test(sql))
          telemetry.sourceSelects++;
        return sql;
      },
    });
    // Explicit SQL is needed to verify the server-enforced session setting.
    const [settings] = await orm.em
      .getConnection()
      .execute(
        "select current_setting('default_transaction_read_only') as read_only",
      );
    if (settings.read_only !== 'on')
      throw new Error('Core database connection is not read-only');
    telemetry.readOnlyVerified = true;
    const Query = load(
      'modules/panchanga/services/upcoming-transit-query.service.ts',
      'UpcomingTransitQueryService',
    );
    const Upcoming = load(
      'modules/charts/services/upcoming-transits.service.ts',
      'UpcomingTransitsService',
    );
    const Facts = load(
      'modules/charts/services/upcoming-transit-facts.service.ts',
      'UpcomingTransitFactsService',
    );
    const Rules = load(
      'modules/charts/services/upcoming-transit-rule.service.ts',
      'UpcomingTransitRuleService',
    );
    const Templates = load(
      'modules/charts/services/upcoming-transit-template.service.ts',
      'UpcomingTransitTemplateService',
    );
    const Notes = load(
      'modules/charts/services/upcoming-transit-astro-note.service.ts',
      'UpcomingTransitAstroNoteService',
    );
    const catalog = load(
      'modules/charts/services/upcoming-transit-template-release.ts',
      'loadUpcomingTransitTemplateRelease',
    )();
    const facts = resolve(Facts),
      rules = new Rules(),
      templates = new Templates(catalog),
      notes = new Notes();
    const Controller = load(
      'modules/interpretation/controllers/interpretation-grpc.controller.ts',
      'InterpretationGrpcController',
    );
    const grpc = requireCore('@grpc/grpc-js');
    const protoLoader = requireCore('@grpc/proto-loader');
    const definition = protoLoader.loadSync(
      path.join(
        coreBackendPath,
        'src/modules/interpretation/proto/interpretation-chat.proto',
      ),
    );
    const service =
      grpc.loadPackageDefinition(definition).core_vedic.interpretation.v1
        .InterpretationChatService.service;
    server = new grpc.Server();
    server.addService(service, {
      upcomingTransits: async (call, callback) => {
        telemetry.engineCalls++;
        telemetry.maxActive = Math.max(telemetry.maxActive, ++telemetry.active);
        let finished = false;
        call.on('cancelled', () => {
          if (!finished) telemetry.cancelledCalls++;
        });
        try {
          const em = orm.em.fork({ clear: true, flushMode: FlushMode.COMMIT });
          const upcomingTransitsService = new Upcoming(
            new Query(em),
            facts,
            rules,
            templates,
            notes,
          );
          const computeUpcoming = upcomingTransitsService.query.bind(
            upcomingTransitsService,
          );
          upcomingTransitsService.query = (...args) => {
            telemetry.upcomingComputations++;
            return computeUpcoming(...args);
          };
          const chartsResolver = {
            async findOwnedChart(customerId, chartId) {
              const chart = charts.get(chartId);
              if (!chart || chart.customerId !== customerId)
                throw new Error('Unknown in-memory chart');
              return chart;
            },
          };
          const response = await Controller.prototype.upcomingTransits.call(
            { charts: chartsResolver, upcomingTransitsService },
            call.request,
          );
          telemetry.engineCompleted++;
          callback(null, response);
        } catch (error) {
          telemetry.engineErrors++;
          callback({
            code: grpc.status.INTERNAL,
            details: String(error?.message ?? error).slice(0, 300),
          });
        } finally {
          finished = true;
          telemetry.active--;
        }
      },
    });
    const port = await new Promise((resolve, reject) =>
      server.bindAsync(
        '127.0.0.1:0',
        grpc.ServerCredentials.createInsecure(),
        (error, port) => (error ? reject(error) : resolve(port)),
      ),
    );
    return {
      target: `127.0.0.1:${port}`,
      fixtures: subjects.map(({ customerId, chartId, timezone }) => ({
        customerId,
        chartId,
        timezone,
        mode: 'vedic',
      })),
      telemetry,
      async close() {
        server.forceShutdown();
        await orm.close(true);
      },
    };
  } catch (error) {
    server?.forceShutdown();
    if (orm) await orm.close(true);
    await worker.onModuleDestroy();
    throw error;
  }
}
