import assert from "node:assert/strict";
import { test } from "node:test";
import { audio } from "../interactive/src/audio.ts";

test("Film media keeps the Astara title when playback is suspended", (t) => {
  const mediaSession = { metadata: null };
  const audioSession = { type: "auto" };
  t.mock.getter(globalThis, "navigator", () => ({ mediaSession, audioSession }));
  globalThis.MediaMetadata = class {
    constructor(metadata) { Object.assign(this, metadata); }
  };
  globalThis.window = {
    AudioContext: class {
      state = "running";
      destination = {};
      createGain() { return { gain: {}, connect() {} }; }
      async suspend() { this.state = "suspended"; }
    },
  };
  t.after(() => {
    delete globalThis.MediaMetadata;
    delete globalThis.window;
  });

  audio.ensure();
  assert.equal(audioSession.type, "playback");
  assert.equal(mediaSession.metadata?.title, "Astara");

  audio.setActive(false);
  assert.equal(audio.ctx.state, "suspended");
  assert.equal(mediaSession.metadata?.title, "Astara");
});
