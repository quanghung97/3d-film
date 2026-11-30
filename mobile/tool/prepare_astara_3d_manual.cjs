#!/usr/bin/env node
"use strict";

const fs = require("node:fs");
const http = require("node:http");
const os = require("node:os");
const path = require("node:path");
const { randomBytes } = require("node:crypto");
const { spawn, spawnSync } = require("node:child_process");

const MOBILE_ROOT = path.resolve(__dirname, "..");
const WORKSPACE_ROOT = path.resolve(MOBILE_ROOT, "..");
const BACKEND_ROOT = path.join(WORKSPACE_ROOT, "backend");
const BACKEND_FIXTURE_SCRIPT = path.join(
  BACKEND_ROOT,
  "scripts/local-astara-3d.cjs",
);
const API_BASE_URL = "http://127.0.0.1:3005/api/v1/";

const FIXTURE_PROFILES = Object.freeze({
  western: Object.freeze({
    mode: "western",
    userId: "3d000000-0000-4000-8000-000000000001",
    sessionPathEnv: "ASTARA_3D_FIXTURE_PATH",
    sessionFileName: "astara-3d-test-session.json",
    isPro: false,
  }),
  vedic: Object.freeze({
    mode: "vedic",
    userId: "3d000000-0000-4000-8000-000000000002",
    sessionPathEnv: "ASTARA_3D_VEDIC_FIXTURE_PATH",
    sessionFileName: "astara-3d-vedic-test-session.json",
    isPro: true,
  }),
});

function parseOptions(args) {
  const deviceId = args.find((value) => !value.startsWith("--"));
  const modeArgument = args.find((value) => value.startsWith("--mode="));
  const mode = modeArgument?.slice("--mode=".length) || "western";
  const profile = FIXTURE_PROFILES[mode];
  if (!profile) throw new Error("Mode must be western or vedic.");
  if (
    !deviceId ||
    args.some((value) => value !== deviceId && value !== modeArgument)
  ) {
    throw new Error(
      "Usage: node tool/prepare_astara_3d_manual.cjs <simulator-id> [--mode=western|vedic]",
    );
  }
  return {
    deviceId,
    profile: {
      ...profile,
      fixturePath:
        process.env[profile.sessionPathEnv] ||
        path.join(os.tmpdir(), profile.sessionFileName),
    },
  };
}

function runNode(script, command, session, profile) {
  const childEnvironment = {
    ...process.env,
    [profile.sessionPathEnv]: profile.fixturePath,
  };
  const result = spawnSync(
    "node",
    [script, command, `--mode=${profile.mode}`],
    {
      cwd: BACKEND_ROOT,
      env: childEnvironment,
      encoding: "utf8",
    },
  );
  const output = `${result.stdout ?? ""}${result.stderr ?? ""}`;
  const safeOutput = session
    ? output
        .replaceAll(session.access_token, "[REDACTED_SESSION_TOKEN]")
        .replaceAll(session.refresh_token, "[REDACTED_SESSION_TOKEN]")
    : output;
  if (safeOutput.trim()) process.stdout.write(`${safeOutput.trim()}\n`);
  if (result.error) throw result.error;
  if (result.status !== 0) {
    throw new Error(`Backend ${command} step failed (exit ${result.status}).`);
  }
}

function readFixture(profile) {
  const stat = fs.statSync(profile.fixturePath);
  if ((stat.mode & 0o077) !== 0) {
    throw new Error("The local simulator session fixture must have mode 0600.");
  }
  const fixture = JSON.parse(fs.readFileSync(profile.fixturePath, "utf8"));
  if (
    fixture.user?.user_id !== profile.userId ||
    fixture.user?.mode !== profile.mode ||
    fixture.user?.is_pro !== profile.isPro ||
    !fixture.user?.email?.endsWith(".invalid") ||
    typeof fixture.access_token !== "string" ||
    typeof fixture.refresh_token !== "string"
  ) {
    throw new Error("The local simulator session fixture is invalid.");
  }
  return fixture;
}

function serveFixtureOnce(fixture) {
  const nonce = randomBytes(24).toString("base64url");
  const route = `/session/${nonce}`;
  let served = false;
  const server = http.createServer((request, response) => {
    if (
      request.method !== "GET" ||
      request.url !== route ||
      !["127.0.0.1", "::ffff:127.0.0.1", "::1"].includes(
        request.socket.remoteAddress,
      ) ||
      served
    ) {
      response.writeHead(404).end();
      return;
    }
    served = true;
    response.writeHead(200, {
      "content-type": "application/json; charset=utf-8",
      "cache-control": "no-store",
      connection: "close",
    });
    response.end(JSON.stringify(fixture), () => server.close());
  });
  return new Promise((resolve, reject) => {
    server.once("error", reject);
    server.listen(0, "127.0.0.1", () => {
      server.removeListener("error", reject);
      resolve({
        server,
        url: `http://127.0.0.1:${server.address().port}${route}`,
      });
    });
  });
}

async function main() {
  const { deviceId, profile } = parseOptions(process.argv.slice(2));

  runNode(BACKEND_FIXTURE_SCRIPT, "fixture", undefined, profile);
  const fixture = readFixture(profile);
  runNode(BACKEND_FIXTURE_SCRIPT, "verify", fixture, profile);
  const bootstrap = await serveFixtureOnce(fixture);
  const temporaryDirectory = fs.mkdtempSync(
    path.join(os.tmpdir(), "astara-3d-manual-"),
  );
  fs.chmodSync(temporaryDirectory, 0o700);
  const definesPath = path.join(temporaryDirectory, "defines.json");
  fs.writeFileSync(
    definesPath,
    JSON.stringify({
      BASE_URL: API_BASE_URL,
      ASTARA_3D_SESSION_BOOTSTRAP_URL: bootstrap.url,
      ASTARA_3D_FIXTURE_USER_ID: profile.userId,
      ASTARA_3D_FIXTURE_MODE: profile.mode,
    }),
    { encoding: "utf8", mode: 0o600, flag: "wx" },
  );

  console.log("Starting the real Astara app on the iOS simulator.");
  console.log(
    `A synthetic local ${profile.mode} session is active for manual UI verification.`,
  );
  console.log(
    "Keep this Flutter process running until manual verification is complete.",
  );
  const child = spawn(
    "fvm",
    [
      "flutter",
      "run",
      "--debug",
      "-d",
      deviceId,
      "-t",
      "tool/manual_astara_3d_bootstrap.dart",
      `--dart-define-from-file=${definesPath}`,
    ],
    { cwd: MOBILE_ROOT, env: process.env, stdio: "inherit" },
  );
  const cleanup = () => {
    if (bootstrap.server.listening) bootstrap.server.close();
    fs.rmSync(temporaryDirectory, { recursive: true, force: true });
  };
  process.once("SIGINT", () => child.kill("SIGINT"));
  process.once("SIGTERM", () => child.kill("SIGTERM"));
  child.once("error", (error) => {
    cleanup();
    throw error;
  });
  child.once("exit", (code, signal) => {
    cleanup();
    if (signal) process.kill(process.pid, signal);
    process.exitCode = code ?? 1;
  });
}

main().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
