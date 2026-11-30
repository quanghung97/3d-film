#!/usr/bin/env node
'use strict';

// Runs the live simulator journey without placing session credentials in
// Dart defines, process arguments, or build output. The fixture is served once
// over a random loopback-only endpoint and the temporary defines contain URLs.

const fs = require('node:fs');
const http = require('node:http');
const os = require('node:os');
const path = require('node:path');
const { randomBytes } = require('node:crypto');
const { execFile, spawn } = require('node:child_process');
const { promisify } = require('node:util');

const API_BASE_URL = 'http://127.0.0.1:3005/api/v1/';
const FIXTURE_PROFILES = Object.freeze({
  western: Object.freeze({
    userId: '3d000000-0000-4000-8000-000000000001',
    fixturePathEnv: 'ASTARA_3D_FIXTURE_PATH',
    fixtureFileName: 'astara-3d-test-session.json',
  }),
  vedic: Object.freeze({
    userId: '3d000000-0000-4000-8000-000000000002',
    fixturePathEnv: 'ASTARA_3D_VEDIC_FIXTURE_PATH',
    fixtureFileName: 'astara-3d-vedic-test-session.json',
  }),
});
const WESTERN_SIGN_IDS = Object.freeze([
  'aries',
  'taurus',
  'gemini',
  'cancer',
  'leo',
  'virgo',
  'libra',
  'scorpio',
  'sagittarius',
  'capricorn',
  'aquarius',
  'pisces',
]);
const MOBILE_ROOT = path.resolve(__dirname, '..');
const WORKSPACE_ROOT = path.resolve(MOBILE_ROOT, '..');
const BACKEND_ROOT = path.join(WORKSPACE_ROOT, 'backend');
const BACKEND_FIXTURE_SCRIPT = path.join(
  BACKEND_ROOT,
  'scripts',
  'local-astara-3d.cjs',
);
const SCREENSHOT_DIRECTORY = path.join(
  WORKSPACE_ROOT,
  '.ui-workspace',
  'astara-3d',
  'app_screenshots',
);
const REPORT_DIRECTORY = path.join(
  WORKSPACE_ROOT,
  '.ui-workspace',
  'astara-3d',
  'reports',
);
const OUTPUT_LIMIT = 240_000;
const execFileAsync = promisify(execFile);

function appendTail(current, chunk) {
  const next = current + chunk.toString('utf8');
  return next.length > OUTPUT_LIMIT ? next.slice(-OUTPUT_LIMIT) : next;
}

function parseOptions() {
  const args = process.argv.slice(3);
  const options = {
    mode: 'western',
    glyphSource: 'procedural',
    glyphDiagnostics: false,
    fillLightEnabled: true,
    fillLightSpecified: false,
    captureAllSigns: false,
    fullyLive: false,
  };
  const seen = new Set();
  for (const argument of args) {
    const separator = argument.indexOf('=');
    const name = separator < 0 ? argument : argument.slice(0, separator);
    const value = separator < 0 ? '' : argument.slice(separator + 1);
    if (seen.has(name)) throw new Error(`Duplicate option: ${name}.`);
    seen.add(name);
    if (name === '--glyph-diagnostics' && separator < 0) {
      options.glyphDiagnostics = true;
    } else if (name === '--fill-light') {
      if (!['on', 'off'].includes(value)) {
        throw new Error('Fill light must be on or off.');
      }
      options.fillLightEnabled = value === 'on';
      options.fillLightSpecified = true;
    } else if (name === '--capture-all-signs' && separator < 0) {
      options.captureAllSigns = true;
    } else if (name === '--fully-live' && separator < 0) {
      options.fullyLive = true;
    } else if (name === '--mode') {
      if (!Object.hasOwn(FIXTURE_PROFILES, value)) {
        throw new Error('Mode must be western or vedic.');
      }
      options.mode = value;
    } else if (name === '--glyph-source') {
      if (!['procedural', 'glb-experiment'].includes(value)) {
        throw new Error(
          'Glyph source must be procedural or glb-experiment.',
        );
      }
      options.glyphSource = value;
    } else {
      throw new Error(`Unknown option: ${name}.`);
    }
  }
  if (
    (options.glyphDiagnostics || options.fillLightSpecified) &&
    options.glyphSource !== 'glb-experiment'
  ) {
    throw new Error(
      'Glyph diagnostics and fill-light comparison require --glyph-source=glb-experiment.',
    );
  }
  if (options.fillLightSpecified && !options.glyphDiagnostics) {
    throw new Error(
      'Fill-light comparison requires --glyph-diagnostics.',
    );
  }
  return options;
}

function signFocusCaptureStage(signId) {
  return signId === 'aries' ? 'sign-focus' : `sign-focus-${signId}`;
}

function fixturePathForMode(mode) {
  const profile = FIXTURE_PROFILES[mode];
  return (
    process.env[profile.fixturePathEnv] ||
    path.join(os.tmpdir(), profile.fixtureFileName)
  );
}

async function assertLocalApiReady(mode) {
  try {
    const { stdout } = await execFileAsync(
      'node',
      [BACKEND_FIXTURE_SCRIPT, 'verify', `--mode=${mode}`],
      { cwd: BACKEND_ROOT, env: process.env },
    );
    if (!stdout.includes(`HTTP smoke passed for ${mode}:`)) throw new Error();
  } catch {
    throw new Error(
      'The local Astara API, synthetic session, or isolated database did not pass preflight.',
    );
  }
}

async function revokeSessionFallback(session) {
  if (!session?.access_token) return false;
  try {
    const logout = (accessToken) =>
      fetch(`${API_BASE_URL}auth/logout`, {
        method: 'POST',
        headers: { authorization: `Bearer ${accessToken}` },
        signal: AbortSignal.timeout(5000),
      });
    const firstLogout = await logout(session.access_token);
    if (firstLogout.ok) return true;
    const refreshResponse = await fetch(`${API_BASE_URL}auth/refresh`, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ refresh_token: session.refresh_token }),
      signal: AbortSignal.timeout(5000),
    });
    if (refreshResponse.status === 401) return true;
    if (!refreshResponse.ok) return false;
    const refreshed = await refreshResponse.json();
    const accessToken = refreshed?.access_token ?? refreshed?.data?.access_token;
    if (typeof accessToken !== 'string' || !accessToken) return false;
    const finalLogout = await logout(accessToken);
    return finalLogout.ok;
  } catch {
    return false;
  }
}

function readFixture(fixturePath, mode) {
  const stat = fs.statSync(fixturePath);
  if ((stat.mode & 0o077) !== 0) {
    throw new Error('The session fixture must have mode 0600.');
  }
  const envelope = JSON.parse(fs.readFileSync(fixturePath, 'utf8'));
  if (
    envelope.user?.user_id !== FIXTURE_PROFILES[mode].userId ||
    !envelope.user?.email?.endsWith('.invalid') ||
    typeof envelope.access_token !== 'string' ||
    typeof envelope.refresh_token !== 'string' ||
    !envelope.access_token ||
    !envelope.refresh_token
  ) {
    throw new Error('The local Astara 3D synthetic session fixture is invalid.');
  }
  return {
    access_token: envelope.access_token,
    refresh_token: envelope.refresh_token,
    user: envelope.user,
  };
}

function serveFixtureOnce(session) {
  const nonce = randomBytes(24).toString('base64url');
  const route = `/session/${nonce}`;
  let served = false;
  const server = http.createServer((request, response) => {
    if (
      request.method !== 'GET' ||
      request.url !== route ||
      !['127.0.0.1', '::ffff:127.0.0.1', '::1'].includes(
        request.socket.remoteAddress,
      ) ||
      served
    ) {
      response.writeHead(404).end();
      return;
    }
    served = true;
    response.writeHead(200, {
      'content-type': 'application/json; charset=utf-8',
      'cache-control': 'no-store',
      connection: 'close',
    });
    response.end(JSON.stringify(session));
  });

  return new Promise((resolve, reject) => {
    server.once('error', reject);
    server.listen(0, '127.0.0.1', () => {
      const address = server.address();
      resolve({
        server,
        get served() {
          return served;
        },
        url: `http://127.0.0.1:${address.port}${route}`,
      });
    });
  });
}

function serveCaptures(deviceId, screenshotPaths) {
  const nonce = randomBytes(24).toString('base64url');
  const route = `/capture/${nonce}`;
  const capturedStages = new Set();
  const captureInProgress = new Set();
  const server = http.createServer(async (request, response) => {
    const requestUrl = new URL(request.url || '/', 'http://127.0.0.1');
    const stage = requestUrl.searchParams.get('stage');
    if (
      request.method !== 'POST' ||
      requestUrl.pathname !== route ||
      !['127.0.0.1', '::ffff:127.0.0.1', '::1'].includes(
        request.socket.remoteAddress,
      ) ||
      !Object.hasOwn(screenshotPaths, stage) ||
      capturedStages.has(stage) ||
      captureInProgress.has(stage)
    ) {
      response.writeHead(404).end();
      return;
    }
    captureInProgress.add(stage);
    try {
      console.log(
        `[astara-3d-capture] ${new Date().toISOString()} stage=${stage}`,
      );
      await execFileAsync('xcrun', [
        'simctl',
        'io',
        deviceId,
        'screenshot',
        screenshotPaths[stage],
      ]);
      fs.chmodSync(screenshotPaths[stage], 0o600);
      capturedStages.add(stage);
      response.writeHead(200, {
        'cache-control': 'no-store',
        connection: 'close',
      }).end('captured');
    } catch (error) {
      const message = error.stderr?.toString('utf8').trim();
      response.writeHead(500, {
        'cache-control': 'no-store',
        connection: 'close',
      }).end('capture failed');
      console.error(
        `Simulator screenshot capture failed${message ? `: ${message}` : '.'}`,
      );
    } finally {
      captureInProgress.delete(stage);
    }
  });

  return new Promise((resolve, reject) => {
    server.once('error', reject);
    server.listen(0, '127.0.0.1', () => {
      const address = server.address();
      resolve({
        server,
        get capturedStages() {
          return new Set(capturedStages);
        },
        url: `http://127.0.0.1:${address.port}${route}`,
      });
    });
  });
}

async function getSimulatorName(deviceId) {
  const { stdout } = await execFileAsync('xcrun', [
    'simctl',
    'list',
    'devices',
    '--json',
  ]);
  const devices = JSON.parse(stdout).devices;
  for (const runtimeDevices of Object.values(devices)) {
    const device = runtimeDevices.find((candidate) => candidate.udid === deviceId);
    if (device) return device.name;
  }
  throw new Error(`Simulator ${deviceId} was not found by simctl.`);
}

function timestampForFilename(date) {
  const pad = (value) => String(value).padStart(2, '0');
  return `${date.getFullYear()}${pad(date.getMonth() + 1)}${pad(date.getDate())}-${pad(date.getHours())}${pad(date.getMinutes())}${pad(date.getSeconds())}`;
}

function safeSlug(value) {
  return value
    .toLowerCase()
    .replaceAll(/[^a-z0-9]+/g, '-')
    .replaceAll(/^-|-$/g, '');
}

function runFlutter(deviceId, defineFile, session) {
  const args = [
    'flutter',
    'test',
    'integration_test/astara_3d_live_journey_test.dart',
    '-d',
    deviceId,
    `--dart-define-from-file=${defineFile}`,
  ];
  let stdout = '';
  let stderr = '';
  return new Promise((resolve, reject) => {
    const child = spawn('fvm', args, {
      cwd: MOBILE_ROOT,
      env: process.env,
      stdio: ['ignore', 'pipe', 'pipe'],
    });
    child.stdout.on('data', (chunk) => {
      stdout = appendTail(stdout, chunk);
    });
    child.stderr.on('data', (chunk) => {
      stderr = appendTail(stderr, chunk);
    });
    child.once('error', reject);
    child.once('close', (code, signal) => {
      const output = `${stdout}\n${stderr}`
        .replaceAll(session.access_token, '[REDACTED_SESSION_TOKEN]')
        .replaceAll(session.refresh_token, '[REDACTED_SESSION_TOKEN]')
        .trim();
      if (output) process.stdout.write(`${output}\n`);
      resolve({ code: code ?? (signal ? 1 : 0) });
    });
  });
}

async function main() {
  const deviceId = process.argv[2];
  if (!deviceId) {
    throw new Error(
      'Pass the booted simulator id: node tool/run_astara_3d_live_journey.cjs <simulator-id> [--mode=western|vedic] [--glyph-source=procedural|glb-experiment]',
    );
  }
  const {
    mode,
    glyphSource,
    glyphDiagnostics,
    fillLightEnabled,
    captureAllSigns,
    fullyLive,
  } = parseOptions();
  const fixturePath = fixturePathForMode(mode);

  let session;
  let bootstrap;
  let captures;
  let tempDirectory;
  let result;
  let setupError;
  let cleanupFailed = false;
  let cleanupVerificationFailed = false;
  let simulatorName;
  let evidenceSlug;
  let screenshotPaths;
  let reportPath;
  try {
    session = readFixture(fixturePath, mode);
    await assertLocalApiReady(mode);
    simulatorName = await getSimulatorName(deviceId);
    const timestamp = timestampForFilename(new Date());
    const diagnosticSlug = glyphDiagnostics
      ? `--fill-${fillLightEnabled ? 'on' : 'off'}`
      : '';
    evidenceSlug = `${safeSlug(simulatorName)}--vi--${mode}--glyph-${glyphSource}${diagnosticSlug}--${timestamp}`;
    fs.mkdirSync(SCREENSHOT_DIRECTORY, { recursive: true, mode: 0o700 });
    fs.mkdirSync(REPORT_DIRECTORY, { recursive: true, mode: 0o700 });
    screenshotPaths = {
      'scene-ready': path.join(
        SCREENSHOT_DIRECTORY,
        `astara-3d--scene-ready--${evidenceSlug}.png`,
      ),
      'earth-cue': path.join(
        SCREENSHOT_DIRECTORY,
        `astara-3d--earth-cue--${evidenceSlug}.png`,
      ),
      explore: path.join(
        SCREENSHOT_DIRECTORY,
        `astara-3d--explore--${evidenceSlug}.png`,
      ),
      'selected-entity': path.join(
        SCREENSHOT_DIRECTORY,
        `astara-3d--selected-entity--${evidenceSlug}.png`,
      ),
      overview: path.join(
        SCREENSHOT_DIRECTORY,
        `astara-3d--full-zodiac-overview--${evidenceSlug}.png`,
      ),
      'dasha-on': path.join(
        SCREENSHOT_DIRECTORY,
        `astara-3d--dasha-on--${evidenceSlug}.png`,
      ),
      'dasha-off': path.join(
        SCREENSHOT_DIRECTORY,
        `astara-3d--dasha-off--${evidenceSlug}.png`,
      ),
      'transit-timeline': path.join(
        SCREENSHOT_DIRECTORY,
        `astara-3d--transit-timeline--${evidenceSlug}.png`,
      ),
      conjunction: path.join(
        SCREENSHOT_DIRECTORY,
        `astara-3d--conjunction--${evidenceSlug}.png`,
      ),
      'conjunction-hidden': path.join(
        SCREENSHOT_DIRECTORY,
        `astara-3d--conjunction-hidden--${evidenceSlug}.png`,
      ),
      'sign-focus': path.join(
        SCREENSHOT_DIRECTORY,
        `astara-3d--aries-sign-focus--${evidenceSlug}.png`,
      ),
      'nakshatra-focus': path.join(
        SCREENSHOT_DIRECTORY,
        `astara-3d--nakshatra-2-focus--${evidenceSlug}.png`,
      ),
      'nakshatra-focus-later': path.join(
        SCREENSHOT_DIRECTORY,
        `astara-3d--nakshatra-2-focus-later--${evidenceSlug}.png`,
      ),
      'nakshatra-focus-angled': path.join(
        SCREENSHOT_DIRECTORY,
        `astara-3d--nakshatra-2-focus-angled--${evidenceSlug}.png`,
      ),
      'direct-nakshatra': path.join(
        SCREENSHOT_DIRECTORY,
        `astara-3d--nakshatra-direct-pick--${evidenceSlug}.png`,
      ),
      'planet-foreground': path.join(
        SCREENSHOT_DIRECTORY,
        `astara-3d--sun-planet-foreground--${evidenceSlug}.png`,
      ),
      'moon-foreground': path.join(
        SCREENSHOT_DIRECTORY,
        `astara-3d--moon-planet-foreground--${evidenceSlug}.png`,
      ),
      'venus-foreground': path.join(
        SCREENSHOT_DIRECTORY,
        `astara-3d--venus-planet-foreground--${evidenceSlug}.png`,
      ),
      'small-planet-foreground': path.join(
        SCREENSHOT_DIRECTORY,
        `astara-3d--ketu-planet-foreground--${evidenceSlug}.png`,
      ),
    };
    if (captureAllSigns) {
      for (const signId of WESTERN_SIGN_IDS.slice(1)) {
        screenshotPaths[signFocusCaptureStage(signId)] = path.join(
          SCREENSHOT_DIRECTORY,
          `astara-3d--${signId}-sign-focus--${evidenceSlug}.png`,
        );
      }
    }
    reportPath = path.join(
      REPORT_DIRECTORY,
      `astara-3d--live-simulator-verification--${evidenceSlug}.md`,
    );
    bootstrap = await serveFixtureOnce(session);
    captures = await serveCaptures(deviceId, screenshotPaths);
    tempDirectory = fs.mkdtempSync(
      path.join(os.tmpdir(), 'astara-3d-defines-'),
    );
    fs.chmodSync(tempDirectory, 0o700);
    const defineFile = path.join(tempDirectory, 'defines.json');
    fs.writeFileSync(
      defineFile,
      JSON.stringify(
        {
          BASE_URL: API_BASE_URL,
          ASTARA_3D_TEST_MODE: mode,
          ASTARA_3D_CAPTURE_ALL_SIGNS: String(captureAllSigns),
          ASTARA_3D_FULLY_LIVE: String(fullyLive),
          ASTARA_3D_ZODIAC_GLYPH_SOURCE: glyphSource,
          ASTARA_3D_ZODIAC_GLYPH_DIAGNOSTICS: String(glyphDiagnostics),
          ASTARA_3D_ZODIAC_GLYPH_FILL_LIGHT_ENABLED: String(fillLightEnabled),
          ASTARA_3D_SESSION_BOOTSTRAP_URL: bootstrap.url,
          ASTARA_3D_CAPTURE_SIGNAL_URL: captures.url,
        },
        null,
        2,
      ),
      { encoding: 'utf8', mode: 0o600, flag: 'wx' },
    );

    console.log('Running the live 3D journey against the local Astara API.');
    result = await runFlutter(deviceId, defineFile, session);
  } catch (error) {
    setupError = error;
  } finally {
    if (bootstrap) {
      await new Promise((resolve) => bootstrap.server.close(resolve));
    }
    if (captures) {
      await new Promise((resolve) => captures.server.close(resolve));
    }
    if (tempDirectory) {
      fs.rmSync(tempDirectory, { recursive: true, force: true });
    }
    if (fs.existsSync(fixturePath)) {
      try {
        await execFileAsync(
          'node',
          [BACKEND_FIXTURE_SCRIPT, 'cleanup', `--mode=${mode}`],
          { cwd: BACKEND_ROOT, env: process.env },
        );
      } catch {
        cleanupVerificationFailed = true;
        cleanupFailed = !(await revokeSessionFallback(session));
      } finally {
        if (!cleanupFailed && !cleanupVerificationFailed) {
          fs.rmSync(fixturePath, { force: true });
        }
      }
    }
  }

  if (setupError) {
    throw new Error(
      cleanupFailed
        ? 'The simulator journey failed; its local session could not be revoked and the fixture was retained.'
        : cleanupVerificationFailed
          ? 'The simulator journey failed; fallback revocation completed, but cleanup verification failed and the fixture was retained for retry.'
          : setupError.message,
    );
  }
  if (!result || !simulatorName || !evidenceSlug || !screenshotPaths || !reportPath) {
    throw new Error('The simulator journey did not reach its verification phase.');
  }

  const signCaptureStages = captureAllSigns
    ? WESTERN_SIGN_IDS.map(signFocusCaptureStage)
    : ['sign-focus'];
  const signCapturesCheck = captureAllSigns
    ? 'all 12 sign-focus captures'
    : 'Aries sign-focus capture';
  const diagnosticCheck = glyphDiagnostics
    ? `; GLB native readback with fill channel ${fillLightEnabled ? 'on' : 'off'}`
    : '';
  const checks = result.code === 0
    ? `authenticated stored chart; scene-ready, Earth-cue, Explore, selected-entity, full zodiac overview, ${signCapturesCheck}, nakshatra focus, and planet foreground captures; playback subtitles; keyed sign, nakshatra, and planet selection; Film/Explore/Overview controls; pause/resume; tab unmount/remount; ${fullyLive ? 'fullyLive frame policy' : 'default frame policy'}${diagnosticCheck}.`
    : 'fixture/session bootstrap; app startup; fullscreen route and scene readiness; capture at the first render checkpoint.';
  fs.writeFileSync(
    reportPath,
    [
      '# Astara 3D live simulator verification',
      '',
      `- Simulator: ${simulatorName} (${deviceId})`,
      `- View: Astara startup/3D route checkpoint, Vietnamese app language, ${mode} test chart.`,
      `- Zodiac glyph source: ${glyphSource}.`,
      `- GLB diagnostics: ${glyphDiagnostics ? `enabled; fill channel ${fillLightEnabled ? 'on' : 'off'}` : 'disabled'}.`,
      `- Integration frame policy: ${fullyLive ? 'fullyLive' : 'default'}.`,
      `- Focus targets: ${captureAllSigns ? `all zodiac signs (${WESTERN_SIGN_IDS.join(', ')})` : 'zodiac sign Aries'}, Nakshatra index 2, and the source-reported Sun.`,
      `- Journey result: ${result.code === 0 ? 'passed' : `failed with exit code ${result.code}`}.`,
      `- Session bootstrap: ${bootstrap.served ? 'loaded' : 'not loaded'}.`,
      `- Scene-ready capture: ${captures.capturedStages.has('scene-ready') ? path.relative(WORKSPACE_ROOT, screenshotPaths['scene-ready']) : 'not captured'}.`,
      `- Earth-cue capture: ${captures.capturedStages.has('earth-cue') ? path.relative(WORKSPACE_ROOT, screenshotPaths['earth-cue']) : 'not captured'}.`,
      `- Explore capture: ${captures.capturedStages.has('explore') ? path.relative(WORKSPACE_ROOT, screenshotPaths.explore) : 'not captured'}.`,
      `- Selected-entity capture: ${captures.capturedStages.has('selected-entity') ? path.relative(WORKSPACE_ROOT, screenshotPaths['selected-entity']) : 'not captured'}.`,
      `- Full zodiac overview capture: ${captures.capturedStages.has('overview') ? path.relative(WORKSPACE_ROOT, screenshotPaths.overview) : 'not captured'}.`,
      `- Dasha on capture: ${captures.capturedStages.has('dasha-on') ? path.relative(WORKSPACE_ROOT, screenshotPaths['dasha-on']) : 'not captured'}.`,
      `- Dasha off capture: ${captures.capturedStages.has('dasha-off') ? path.relative(WORKSPACE_ROOT, screenshotPaths['dasha-off']) : 'not captured'}.`,
      `- Transit timeline capture: ${captures.capturedStages.has('transit-timeline') ? path.relative(WORKSPACE_ROOT, screenshotPaths['transit-timeline']) : 'not captured'}.`,
      `- Conjunction capture: ${captures.capturedStages.has('conjunction') ? path.relative(WORKSPACE_ROOT, screenshotPaths.conjunction) : 'not captured'}.`,
      `- Conjunction hidden capture: ${captures.capturedStages.has('conjunction-hidden') ? path.relative(WORKSPACE_ROOT, screenshotPaths['conjunction-hidden']) : 'not captured'}.`,
      `- Sign focus capture: ${captures.capturedStages.has('sign-focus') ? path.relative(WORKSPACE_ROOT, screenshotPaths['sign-focus']) : 'not captured'}.`,
      ...(captureAllSigns
        ? WESTERN_SIGN_IDS.map((signId) => {
            const stage = signFocusCaptureStage(signId);
            return `- ${signId[0].toUpperCase()}${signId.slice(1)} sign focus capture: ${captures.capturedStages.has(stage) ? path.relative(WORKSPACE_ROOT, screenshotPaths[stage]) : 'not captured'}.`;
          })
        : []),
      `- Nakshatra focus capture: ${captures.capturedStages.has('nakshatra-focus') ? path.relative(WORKSPACE_ROOT, screenshotPaths['nakshatra-focus']) : 'not captured'}.`,
      `- Nakshatra focus later capture: ${captures.capturedStages.has('nakshatra-focus-later') ? path.relative(WORKSPACE_ROOT, screenshotPaths['nakshatra-focus-later']) : 'not captured'}.`,
      `- Nakshatra focus after orbit gesture: ${captures.capturedStages.has('nakshatra-focus-angled') ? path.relative(WORKSPACE_ROOT, screenshotPaths['nakshatra-focus-angled']) : 'not captured'}.`,
      `- Direct Nakshatra pick: ${captures.capturedStages.has('direct-nakshatra') ? path.relative(WORKSPACE_ROOT, screenshotPaths['direct-nakshatra']) : 'not captured'}.`,
      `- Planet foreground capture: ${captures.capturedStages.has('planet-foreground') ? path.relative(WORKSPACE_ROOT, screenshotPaths['planet-foreground']) : 'not captured'}.`,
      `- Moon foreground capture: ${captures.capturedStages.has('moon-foreground') ? path.relative(WORKSPACE_ROOT, screenshotPaths['moon-foreground']) : 'not captured'}.`,
      `- Venus foreground capture: ${captures.capturedStages.has('venus-foreground') ? path.relative(WORKSPACE_ROOT, screenshotPaths['venus-foreground']) : 'not captured'}.`,
      `- Small planet foreground capture: ${captures.capturedStages.has('small-planet-foreground') ? path.relative(WORKSPACE_ROOT, screenshotPaths['small-planet-foreground']) : 'not captured (Ketu unavailable or non-Vedic chart)'}.`,
      `- Checks attempted: ${checks}`,
      `- Session cleanup: ${cleanupFailed ? 'failed; fixture retained' : cleanupVerificationFailed ? 'fallback revocation completed after cleanup verification failed; fixture retained for retry' : 'revoked, refresh rejection verified, and fixture removed'}.`,
      `- Command: \`TMPDIR=/Volumes/Transcend/tmp/astara-3d node tool/run_astara_3d_live_journey.cjs <simulator-id> --mode=${mode} --glyph-source=${glyphSource}${glyphDiagnostics ? ` --glyph-diagnostics --fill-light=${fillLightEnabled ? 'on' : 'off'}` : ''}${captureAllSigns ? ' --capture-all-signs' : ''}${fullyLive ? ' --fully-live' : ''}\` from \`mobile/\`.`,
      '- Visual inspection: pending manual inspection of the saved captures.',
      '',
    ].join('\n'),
    { encoding: 'utf8', mode: 0o600, flag: 'wx' },
  );
  if (result.code !== 0) {
    process.exitCode = result.code;
    return;
  }
  if (cleanupFailed) {
    throw new Error(
      'The live journey passed but its local session could not be revoked; the fixture was retained.',
    );
  }
  if (cleanupVerificationFailed) {
    throw new Error(
      'The live journey passed, but cleanup verification failed; fallback revocation completed and the fixture was retained for retry.',
    );
  }
  if (!bootstrap.served) {
    throw new Error('The integration journey did not load the live session.');
  }
  if (
    !captures.capturedStages.has('scene-ready') ||
    !captures.capturedStages.has('earth-cue') ||
    !captures.capturedStages.has('explore') ||
    !captures.capturedStages.has('selected-entity') ||
    !captures.capturedStages.has('overview') ||
    !captures.capturedStages.has('dasha-on') ||
    !captures.capturedStages.has('dasha-off') ||
    (mode === 'vedic' && !captures.capturedStages.has('transit-timeline')) ||
    (mode === 'vedic' && !captures.capturedStages.has('conjunction')) ||
    (mode === 'vedic' && !captures.capturedStages.has('conjunction-hidden')) ||
    !signCaptureStages.every((stage) => captures.capturedStages.has(stage)) ||
    !captures.capturedStages.has('nakshatra-focus') ||
    !captures.capturedStages.has('nakshatra-focus-angled') ||
    (mode === 'vedic' && !captures.capturedStages.has('direct-nakshatra')) ||
    !captures.capturedStages.has('planet-foreground') ||
    !captures.capturedStages.has('moon-foreground') ||
    !captures.capturedStages.has('venus-foreground')
  ) {
    throw new Error('The integration journey did not capture every requested scene state.');
  }
  console.log(
    `Live simulator journey completed; scene captures: ${Object.values(screenshotPaths).join(', ')}`,
  );
  console.log(`Verification note: ${reportPath}`);
}

main().catch((error) => {
  console.error(error.message);
  if (
    error.message === 'Mode must be western or vedic.' ||
    error.message === 'Glyph source must be procedural or glb-experiment.' ||
    error.message === 'Fill light must be on or off.' ||
    error.message.startsWith('Glyph diagnostics and fill-light comparison require') ||
    error.message.startsWith('Fill-light comparison requires') ||
    error.message.startsWith('Capturing all zodiac signs requires') ||
    error.message.startsWith('Unknown option:') ||
    error.message.startsWith('Duplicate option:')
  ) {
    console.error(
      'Usage: node tool/run_astara_3d_live_journey.cjs <simulator-id> [--mode=western|vedic] [--glyph-source=procedural|glb-experiment] [--glyph-diagnostics --fill-light=on|off] [--capture-all-signs] [--fully-live]',
    );
  }
  process.exitCode = 1;
});
