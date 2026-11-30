#!/usr/bin/env node
'use strict';

// Local simulator fixture only. This script creates one synthetic Astara user,
// persists a real Core Vedic dev chart, and issues a normal server-side session
// through AuthService. It never disables JWT/session validation or adds a route.

const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { execFileSync, spawn } = require('node:child_process');
const { randomBytes, randomUUID } = require('node:crypto');

const CONTAINER = 'astara-3d-postgres';
const DATABASE = 'astara_3d_test';
const PORT = 55432;
const API_PORT = 3005;
const LOCAL_SECRET_PATH = path.join(os.tmpdir(), 'astara-3d-local-secret');
const POSTGRES_IMAGE = 'docker.io/library/postgres:16-alpine';
const POSTGRES_VOLUME = 'astara-3d-postgres-data';
const FIXTURE_PROFILES = Object.freeze({
  western: Object.freeze({
    mode: 'western',
    userId: '3d000000-0000-4000-8000-000000000001',
    email: 'astara-3d-simulator@example.invalid',
    name: 'Astara 3D Test',
    displayName: 'Astara 3D Simulator Fixture',
    fixturePathEnv: 'ASTARA_3D_FIXTURE_PATH',
    fixtureFileName: 'astara-3d-test-session.json',
    hasPro: false,
  }),
  vedic: Object.freeze({
    mode: 'vedic',
    userId: '3d000000-0000-4000-8000-000000000002',
    email: 'astara-3d-simulator-vedic@example.invalid',
    name: 'Astara 3D Vedic Test',
    displayName: 'Astara 3D Vedic Simulator Fixture',
    fixturePathEnv: 'ASTARA_3D_VEDIC_FIXTURE_PATH',
    fixtureFileName: 'astara-3d-vedic-test-session.json',
    hasPro: true,
  }),
});
const VEDIC_ENTITLEMENT = Object.freeze({
  provider: 'apple',
  lineageKey: 'astara-3d-vedic-manual-lineage',
  subscriptionId: 'astara-3d-vedic-manual-subscription',
  productId: 'com.geniport.astara.annual',
});
const BIRTH = Object.freeze({
  date: '1994-08-12',
  time: '06:40:00',
  city: 'Da Nang',
  timezone: 'Asia/Ho_Chi_Minh',
  latitude: 16.0544,
  longitude: 108.2022,
});

function getFixtureProfile(mode) {
  const profile = FIXTURE_PROFILES[mode];
  if (!profile) throw new Error('Fixture mode must be western or vedic.');
  return {
    ...profile,
    fixturePath:
      process.env[profile.fixturePathEnv] ||
      path.join(os.tmpdir(), profile.fixtureFileName),
  };
}

function parseFixtureProfile() {
  const modeArgument = process.argv
    .slice(3)
    .find((value) => value.startsWith('--mode='));
  const mode = modeArgument?.slice('--mode='.length) || 'western';
  if (process.argv.slice(3).some((value) => value !== modeArgument)) {
    throw new Error('Only --mode=western or --mode=vedic is supported.');
  }
  return getFixtureProfile(mode);
}

function relationId(value) {
  return typeof value === 'string' ? value : value?.id;
}

function inspectTestDatabase() {
  const container = JSON.parse(
    execFileSync('docker', ['inspect', CONTAINER], { encoding: 'utf8' }),
  )[0];
  const containerEnv = Object.fromEntries(
    container.Config.Env.map((entry) => {
      const separator = entry.indexOf('=');
      return [entry.slice(0, separator), entry.slice(separator + 1)];
    }),
  );
  const bindings = container.HostConfig.PortBindings['5432/tcp'] ?? [];
  const dataVolume = container.Mounts.find(
    (mount) =>
      mount.Type === 'volume' &&
      mount.Destination === '/var/lib/postgresql/data',
  );
  if (
    ![CONTAINER, `/${CONTAINER}`].includes(container.Name) ||
    container.Config.Image !== POSTGRES_IMAGE ||
    container.HostConfig.NetworkMode !== 'bridge' ||
    container.State.Running !== true ||
    container.Config.Labels !== null ||
    bindings.length !== 1 ||
    bindings[0].HostIp !== '127.0.0.1' ||
    bindings[0].HostPort !== String(PORT) ||
    dataVolume?.Name !== POSTGRES_VOLUME ||
    containerEnv.POSTGRES_DB !== DATABASE ||
    !containerEnv.POSTGRES_USER ||
    !containerEnv.POSTGRES_PASSWORD
  ) {
    throw new Error(
      `The local test database must be ${POSTGRES_IMAGE} on 127.0.0.1:${PORT}, using ${DATABASE} and volume ${POSTGRES_VOLUME}.`,
    );
  }
  const databaseIdentity = execFileSync(
    'docker',
    [
      'exec',
      CONTAINER,
      'sh',
      '-lc',
      'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Atc "select current_database() || \'|\' || current_user"',
    ],
    { encoding: 'utf8' },
  ).trim();
  if (databaseIdentity !== `${DATABASE}|${containerEnv.POSTGRES_USER}`) {
    throw new Error(
      'The local PostgreSQL database identity did not match the fixture target.',
    );
  }
  return containerEnv;
}

function localDatabaseEnvironment() {
  const containerEnv = inspectTestDatabase();
  let localQuotaSecret;
  try {
    localQuotaSecret = fs.readFileSync(LOCAL_SECRET_PATH, 'utf8').trim();
  } catch {
    localQuotaSecret = randomBytes(32).toString('base64url');
    fs.writeFileSync(LOCAL_SECRET_PATH, `${localQuotaSecret}\n`, {
      encoding: 'utf8',
      mode: 0o600,
      flag: 'wx',
    });
  }
  fs.chmodSync(LOCAL_SECRET_PATH, 0o600);
  return {
    DATABASE_HOST: '127.0.0.1',
    DATABASE_PORT: String(PORT),
    DATABASE_USER: containerEnv.POSTGRES_USER || 'postgres',
    DATABASE_PASSWORD: containerEnv.POSTGRES_PASSWORD,
    DATABASE_NAME: DATABASE,
    DATABASE_SSL: 'false',
    QUOTA_ALIAS_HMAC_SECRET: localQuotaSecret,
    APP_HOST: '127.0.0.1',
    APP_PORT: String(API_PORT),
  };
}

async function ensureVedicLocalProEntitlement(em, userId, now) {
  const {
    Subscription,
  } = require('../src/modules/payment/entities/subscription.entity');
  const {
    SubscriptionLineage,
  } = require('../src/modules/payment/entities/subscription-lineage.entity');
  const {
    PaymentProvider,
    SubscriptionStatus,
  } = require('../src/modules/payment/enums');
  const provider = PaymentProvider.APPLE;
  const periodEnd = new Date(now);
  periodEnd.setUTCFullYear(periodEnd.getUTCFullYear() + 1);

  await em.transactional(async (tx) => {
    let lineage = await tx.findOne(SubscriptionLineage, {
      provider,
      providerLineageKey: VEDIC_ENTITLEMENT.lineageKey,
    });
    if (!lineage) {
      lineage = tx.create(
        SubscriptionLineage,
        {
          id: randomUUID(),
          provider,
          providerLineageKey: VEDIC_ENTITLEMENT.lineageKey,
          currentOwnerUserId: userId,
        },
        { partial: true },
      );
      tx.persist(lineage);
      await tx.flush();
    } else if (relationId(lineage.currentOwnerUserId) !== userId) {
      throw new Error(
        'The Vedic test subscription lineage belongs to another user.',
      );
    }

    let subscription = await tx.findOne(Subscription, {
      provider,
      providerSubscriptionId: VEDIC_ENTITLEMENT.subscriptionId,
    });
    if (subscription && relationId(subscription.lineageId) !== lineage.id) {
      throw new Error(
        'The Vedic test subscription is attached to another lineage.',
      );
    }
    if (!subscription) {
      subscription = tx.create(
        Subscription,
        {
          provider,
          providerSubscriptionId: VEDIC_ENTITLEMENT.subscriptionId,
          lineageId: lineage.id,
        },
        { partial: true },
      );
      tx.persist(subscription);
    }

    subscription.userId = userId;
    subscription.planId = 'local-test-pro';
    subscription.status = SubscriptionStatus.ACTIVE;
    subscription.currentPeriodStart = now;
    subscription.currentPeriodEnd = periodEnd;
    subscription.productRef = VEDIC_ENTITLEMENT.productId;
    subscription.currentProductId = VEDIC_ENTITLEMENT.productId;
    subscription.billingPeriod = 'yearly';
    subscription.autoRenewing = true;
    subscription.latestTransactionId = 'astara-3d-vedic-manual-transaction';
    subscription.storeSnapshotAt = now;
    subscription.storeSnapshotId = 'astara-3d-vedic-manual-snapshot';
    subscription.storeSnapshotHash = randomBytes(32).toString('hex');
    subscription.isEntitling = true;
    await tx.flush();
  });
}

async function removeVedicLocalProEntitlement(em, userId) {
  const {
    Subscription,
  } = require('../src/modules/payment/entities/subscription.entity');
  const {
    SubscriptionLineage,
  } = require('../src/modules/payment/entities/subscription-lineage.entity');
  const { User } = require('../src/modules/users/entities/user.entity');
  const { PaymentProvider } = require('../src/modules/payment/enums');

  await em.transactional(async (tx) => {
    const user = await tx.findOne(
      User,
      { id: userId },
      { fields: ['id', 'email'] },
    );
    if (user && user.email !== FIXTURE_PROFILES.vedic.email) {
      throw new Error(
        'The Vedic entitlement cleanup user did not match the fixture.',
      );
    }

    const lineage = await tx.findOne(SubscriptionLineage, {
      provider: PaymentProvider.APPLE,
      providerLineageKey: VEDIC_ENTITLEMENT.lineageKey,
    });
    const subscription = await tx.findOne(Subscription, {
      provider: PaymentProvider.APPLE,
      providerSubscriptionId: VEDIC_ENTITLEMENT.subscriptionId,
    });
    if (!lineage && !subscription) return;
    if (
      !user ||
      !lineage ||
      relationId(lineage.currentOwnerUserId) !== userId
    ) {
      throw new Error(
        'The Vedic entitlement cleanup target did not match its synthetic user.',
      );
    }
    if (
      subscription &&
      (relationId(subscription.lineageId) !== lineage.id ||
        subscription.currentProductId !== VEDIC_ENTITLEMENT.productId ||
        subscription.isEntitling !== true)
    ) {
      throw new Error(
        'The Vedic entitlement cleanup subscription did not match the fixture.',
      );
    }

    if (subscription) tx.remove(subscription);
    tx.remove(lineage);
    await tx.flush();
  });
}

async function createFixture(profile) {
  if (fs.existsSync(profile.fixturePath)) {
    await cleanupFixtureSession(profile);
  }
  Object.assign(process.env, localDatabaseEnvironment());
  require('ts-node/register/transpile-only');
  require('tsconfig-paths/register');

  const { NestFactory } = require('@nestjs/core');
  const { MikroORM, RequestContext } = require('@mikro-orm/core');
  const { AppModule } = require('../src/app.module');
  const { AuthService } = require('../src/modules/auth/services/auth.service');
  const { User } = require('../src/modules/users/entities/user.entity');
  const {
    UserOnboarding,
  } = require('../src/modules/onboarding/entities/user-onboarding.entity');
  const {
    Consent,
  } = require('../src/modules/onboarding/entities/consent.entity');
  const {
    BirthData,
  } = require('../src/modules/identity/entities/birth-data.entity');
  const {
    CustomerChartResolverService,
  } = require('../src/modules/identity/services/customer-chart-resolver.service');
  const { Language } = require('../src/common/enums');
  const {
    CanonicalEntitlementService,
  } = require('../src/modules/payment/services/canonical-entitlement.service');

  const app = await NestFactory.createApplicationContext(AppModule, {
    logger: ['error', 'warn'],
  });
  try {
    const orm = app.get(MikroORM);
    const em = orm.em.fork();
    const [databaseIdentity] = await em
      .getConnection()
      .execute(
        'select current_database() as database, current_user as username',
      );
    if (
      databaseIdentity?.database !== DATABASE ||
      databaseIdentity?.username !== process.env.DATABASE_USER
    ) {
      throw new Error(
        'The backend database connection did not match the isolated test database.',
      );
    }
    const now = new Date();

    let user = await em.findOne(User, { id: profile.userId });
    if (!user) {
      user = em.create(
        User,
        {
          id: profile.userId,
          email: profile.email,
          name: profile.name,
          language: 'vi',
          timezone: BIRTH.timezone,
          gender: 'female',
          conversationMode: profile.mode,
          accessMode: 'life_map',
          onboardingCompleted: true,
          deletionState: 'active',
        },
        { partial: true },
      );
      em.persist(user);
    } else {
      if (user.email !== profile.email) {
        throw new Error(
          'The synthetic simulator user ID is already assigned to another account.',
        );
      }
      user.name = profile.name;
      user.email = profile.email;
      user.language = 'vi';
      user.timezone = BIRTH.timezone;
      user.gender = 'female';
      user.conversationMode = profile.mode;
      user.accessMode = 'life_map';
      user.onboardingCompleted = true;
      user.deletionState = 'active';
      user.deletedAt = undefined;
    }

    let onboarding = await em.findOne(UserOnboarding, { userId: user.id });
    if (!onboarding) {
      onboarding = em.create(
        UserOnboarding,
        { userId: user.id },
        { partial: true },
      );
      em.persist(onboarding);
    }
    onboarding.entryMode = 'life_map';
    onboarding.birthTimeKnown = true;
    onboarding.profileSubmittedAt ??= now;
    onboarding.completedAt ??= now;

    for (const consentType of ['tos', 'finance_disclaimer']) {
      let consent = await em.findOne(Consent, { userId: user.id, consentType });
      if (!consent) {
        consent = em.create(
          Consent,
          { userId: user.id, consentType },
          { partial: true },
        );
        em.persist(consent);
      }
      consent.granted = true;
      consent.grantedAt ??= now;
    }

    let birthData = await em.findOne(BirthData, { ownerUserId: user.id });
    if (!birthData) {
      birthData = em.create(
        BirthData,
        { ownerUserId: user.id },
        { partial: true },
      );
      em.persist(birthData);
    }
    birthData.birthDate = BIRTH.date;
    birthData.birthTime = BIRTH.time;
    birthData.birthCity = BIRTH.city;
    birthData.timezone = BIRTH.timezone;
    birthData.latitude = BIRTH.latitude;
    birthData.longitude = BIRTH.longitude;
    birthData.timeVerified = true;
    await em.flush();

    if (
      !birthData.customerId ||
      !birthData.chartId ||
      !birthData.chartResult ||
      (profile.hasPro && birthData.chartResult.mode !== profile.mode)
    ) {
      const chart = await app
        .get(CustomerChartResolverService)
        .bootstrap(user.id, {
          name: profile.displayName,
          gender: 'female',
          mode: profile.mode,
          birthDate: BIRTH.date,
          birthTime: BIRTH.time,
          birthCity: BIRTH.city,
          timezone: BIRTH.timezone,
          latitude: BIRTH.latitude,
          longitude: BIRTH.longitude,
        });
      if (profile.hasPro && chart.chartResult?.mode !== profile.mode) {
        throw new Error(
          `Core Vedic returned a chart that was not ${profile.mode}.`,
        );
      }
      birthData.customerId = chart.customerId;
      birthData.chartId = chart.chartId;
      birthData.chartResult = chart.chartResult;
      birthData.chartResultLanguage = Language.VI;
      birthData.chartResultExpiresAt = new Date(0);
      await em.flush();
    }

    if (profile.hasPro) {
      await ensureVedicLocalProEntitlement(em, user.id, now);
      const tier = await RequestContext.create(orm.em, () =>
        app.get(CanonicalEntitlementService).getTier(user.id),
      );
      if (tier !== 'pro') {
        throw new Error(
          'The Vedic simulator user did not resolve to the canonical Pro tier.',
        );
      }
    }

    const envelope = await RequestContext.create(orm.em, () =>
      app.get(AuthService).issueSession(user.id),
    );
    fs.writeFileSync(profile.fixturePath, JSON.stringify(envelope, null, 2), {
      encoding: 'utf8',
      mode: 0o600,
    });
    fs.chmodSync(profile.fixturePath, 0o600);

    console.log(
      `Created the synthetic ${profile.mode} simulator session fixture: ${profile.fixturePath}`,
    );
    console.log(`Local API base URL: http://127.0.0.1:${API_PORT}/api/v1`);
    console.log(
      'The fixture contains live access and refresh tokens; file mode is 0600.',
    );
  } finally {
    await app.close();
  }
}

async function verifyLocalApi(profile) {
  inspectTestDatabase();
  const fixtureStat = fs.statSync(profile.fixturePath);
  if ((fixtureStat.mode & 0o077) !== 0) {
    throw new Error('The local simulator session fixture must have mode 0600.');
  }
  const envelope = JSON.parse(fs.readFileSync(profile.fixturePath, 'utf8'));
  if (
    envelope.user?.user_id !== profile.userId ||
    envelope.user?.email !== profile.email
  ) {
    throw new Error('The local simulator session fixture identity is invalid.');
  }
  const base = `http://127.0.0.1:${API_PORT}`;
  const health = await fetch(`${base}/health`);
  const headers = {
    authorization: `Bearer ${envelope.access_token}`,
    'content-type': 'application/json',
  };
  const [profileRequest, chart] = await Promise.all([
    fetch(`${base}/api/v1/user/me`, { headers }),
    fetch(`${base}/api/v1/home/lifemap/chart`, {
      method: 'POST',
      headers,
      body: JSON.stringify({ language: 'vi', mode: profile.mode }),
    }),
  ]);
  if (!health.ok || !profileRequest.ok || !chart.ok) {
    throw new Error(
      `HTTP smoke failed: health=${health.status}, profile=${profileRequest.status}, chart=${chart.status}`,
    );
  }
  const [profileResponse, chartResponse] = await Promise.all([
    profileRequest.json(),
    chart.json(),
  ]);
  const chartResult = chartResponse?.data?.chartResult;
  if (
    profileResponse?.data?.user_id !== envelope.user?.user_id ||
    profileResponse?.data?.mode !== profile.mode ||
    profileResponse?.data?.is_pro !== profile.hasPro ||
    chartResult?.mode !== profile.mode
  ) {
    throw new Error(
      'The authenticated profile or chart response did not match the fixture.',
    );
  }
  console.log(
    `HTTP smoke passed for ${profile.mode}: /health=${health.status}, /user/me=${profileRequest.status}, /home/lifemap/chart=${chart.status}, Pro=${profile.hasPro}.`,
  );
}

function sessionIdFromFixture(envelope, profile) {
  const accessToken = envelope?.access_token;
  const tokenParts =
    typeof accessToken === 'string' ? accessToken.split('.') : [];
  if (tokenParts.length !== 3) {
    throw new Error('The local simulator session fixture is invalid.');
  }
  const claims = JSON.parse(
    Buffer.from(tokenParts[1], 'base64url').toString('utf8'),
  );
  if (
    claims.sub !== profile.userId ||
    typeof claims.sid !== 'string' ||
    claims.sid.length === 0
  ) {
    throw new Error(
      'The local simulator session does not belong to the synthetic test user.',
    );
  }
  return claims.sid;
}

async function cleanupFixtureSession(profile) {
  let cleanupError;
  let cleanupSucceeded = false;
  try {
    const fixtureExists = fs.existsSync(profile.fixturePath);
    if (!fixtureExists && !profile.hasPro) return;
    const envelope = fixtureExists
      ? JSON.parse(fs.readFileSync(profile.fixturePath, 'utf8'))
      : undefined;
    const sessionId = envelope
      ? sessionIdFromFixture(envelope, profile)
      : undefined;
    Object.assign(process.env, localDatabaseEnvironment());
    require('ts-node/register/transpile-only');
    require('tsconfig-paths/register');

    const { NestFactory } = require('@nestjs/core');
    const { MikroORM, RequestContext } = require('@mikro-orm/core');
    const {
      AuthSession,
    } = require('../src/modules/auth/entities/auth-session.entity');
    const { AppModule } = require('../src/app.module');
    const {
      AuthService,
    } = require('../src/modules/auth/services/auth.service');
    const {
      SessionService,
    } = require('../src/modules/auth/services/session.service');
    const app = await NestFactory.createApplicationContext(AppModule, {
      logger: ['error', 'warn'],
    });
    try {
      const orm = app.get(MikroORM);
      if (sessionId) {
        const session = await orm.em
          .fork()
          .findOne(AuthSession, { id: sessionId });
        if (session && session.userId !== profile.userId) {
          throw new Error(
            'The local simulator session cleanup target did not match the fixture user.',
          );
        }
        if (session) {
          await app
            .get(SessionService)
            .revokeFamily(session.familyId, 'logout');
        }
        const auth = app.get(AuthService);
        let refreshRejected = false;
        let refreshStatus;
        try {
          await RequestContext.create(orm.em, () =>
            auth.refresh(envelope.refresh_token),
          );
        } catch (error) {
          refreshStatus = error?.getStatus?.();
          refreshRejected = refreshStatus === 401;
        }
        if (!refreshRejected) {
          throw new Error(
            `The revoked local simulator refresh did not return 401 (status: ${refreshStatus ?? 'unavailable'}).`,
          );
        }
        if (session) {
          const remainingSessions = await orm.em.fork().count(AuthSession, {
            familyId: session.familyId,
            revokedAt: null,
          });
          if (remainingSessions !== 0) {
            throw new Error(
              'The local simulator session family remains active after cleanup.',
            );
          }
        }
        console.log(
          `Revoked the local ${profile.mode} simulator session family.`,
        );
      }
      if (profile.hasPro) {
        await removeVedicLocalProEntitlement(orm.em.fork(), profile.userId);
        console.log(
          'Removed the Vedic simulator Pro entitlement from the local test database.',
        );
      }
    } finally {
      await app.close();
    }
    cleanupSucceeded = true;
  } catch (error) {
    cleanupError = error;
  } finally {
    if (cleanupSucceeded && profile.fixturePath) {
      fs.rmSync(profile.fixturePath, { force: true });
    }
  }
  if (cleanupError) throw cleanupError;
}

function startLocalApi() {
  const env = {
    ...process.env,
    ...localDatabaseEnvironment(),
    APP_HOST: '127.0.0.1',
    APP_PORT: String(API_PORT),
  };
  const child = spawn('npm', ['run', 'start:dev'], {
    cwd: path.resolve(__dirname, '..'),
    env,
    stdio: 'inherit',
  });
  for (const signal of ['SIGINT', 'SIGTERM']) {
    process.on(signal, () => child.kill(signal));
  }
  child.on('exit', (code, signal) => {
    if (signal) process.kill(process.pid, signal);
    process.exit(code ?? 1);
  });
}

const command = process.argv[2];
let fixtureProfile;
if (['fixture', 'verify', 'cleanup'].includes(command)) {
  try {
    fixtureProfile = parseFixtureProfile();
  } catch (error) {
    console.error(error.message);
    process.exitCode = 2;
  }
}
if (command === 'fixture') {
  if (!fixtureProfile) process.exit(2);
  createFixture(fixtureProfile).catch((error) => {
    console.error(
      `Could not create the local simulator fixture: ${error.message}`,
    );
    process.exitCode = 1;
  });
} else if (command === 'verify') {
  if (!fixtureProfile) process.exit(2);
  verifyLocalApi(fixtureProfile).catch((error) => {
    console.error(`Could not verify the local simulator API: ${error.message}`);
    process.exitCode = 1;
  });
} else if (command === 'cleanup') {
  if (!fixtureProfile) process.exit(2);
  cleanupFixtureSession(fixtureProfile).catch((error) => {
    console.error(
      `Could not revoke the local simulator session: ${error.message}`,
    );
    process.exitCode = 1;
  });
} else if (command === 'server') {
  startLocalApi();
} else {
  console.error(
    'Usage: node scripts/local-astara-3d.cjs <server|fixture|verify|cleanup> [--mode=western|vedic]',
  );
  process.exitCode = 2;
}
