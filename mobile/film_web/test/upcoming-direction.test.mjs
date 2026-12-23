import assert from "node:assert/strict";
import { test } from "node:test";
import { PerspectiveCamera } from "three";
import { filmParagraphStarts } from "../interactive/src/film-manifest.ts";
import { cameraForUpcoming, fitUpcomingTimeline, upcomingCameraAt, upcomingCombustOrb, upcomingIngressEdge, upcomingMotionProgress, upcomingMotionSample, upcomingStage, upcomingStillShot, upcomingTimeline, UpcomingTimelineClock } from "../interactive/src/upcoming-direction.ts";
import { upcomingFamily } from "../interactive/src/upcoming-events.ts";
import { bodyPos, skyBodyPositions } from "../src/lib/astro.ts";

const chart = { bodies: Object.entries({ Sun: 15, Moon: 195, Mercury: 0, Rahu: 15, Mars: 135 })
  .map(([id, longitudeDeg]) => ({ id, planet: id, longitudeDeg })) };
const stage = (eventType, bodyIds, extra = {}, phase = "event") => upcomingStage(
  chart, { id: eventType, eventType, scene: { bodyIds, ...extra } }, "work", phase,
);
const portraitCamera = (shot) => {
  const tan = Math.tan(shot.fov * Math.PI / 360) * 2.15;
  const camera = new PerspectiveCamera(2 * Math.atan(tan) * 180 / Math.PI, 9 / 16, 0.05, 20000);
  camera.position.copy(shot.pos);
  camera.lookAt(shot.look);
  camera.rotateX(-Math.atan(0.42 * tan));
  camera.updateMatrixWorld();
  return camera;
};

test("Upcoming places bodies on the same radial and vertical tracks as Sky and birth charts", () => {
  const sky = skyBodyPositions(chart);
  for (const body of chart.bodies) {
    const birthBody = { id: body.id, planet: body.planet, sign: "Aries", degree: "15" };
    const event = stage("Station Retrograde", [body.id]);
    for (const mode of ["vedic", "western"]) {
      const birth = bodyPos(birthBody, { ...chart, mode, bodies: [birthBody] });
      assert.ok(Math.abs(Math.hypot(event.primary.point.x, event.primary.point.z) - Math.hypot(birth.x, birth.z)) < 1e-9, body.id + " radius in " + mode);
      assert.equal(event.primary.point.y, birth.y, body.id + " height in " + mode);
    }
    assert.deepEqual(event.primary.point.toArray(), sky.get(body.id).toArray(), body.id + " position in Sky");
  }
});

test("uses the written Story paragraphs and gives each event a distinct main progression", () => {
  const paragraphs = filmParagraphStarts("**One** two.\n\nThree four five.\n\nSix seven eight nine ten.", "en");
  assert.deepEqual(paragraphs, [0, 0.2, 0.5]);
  const types = ["Ingress", "Station Retrograde", "Station Direct", "Combust_Entry", "Combust_Exit", "New_Moon", "Full_Moon", "Solar_Eclipse", "Lunar_Eclipse"];
  const timelines = types.map((eventType) => upcomingTimeline(upcomingFamily({ eventType }), 24, [0, 0.56]));
  assert.equal(new Set(timelines.map((timeline) => timeline.map(({ shot }) => shot).join("/"))).size, types.length);
  assert.ok(timelines.every((timeline) => timeline.length >= 3));
  assert.equal(upcomingTimeline("aspect", 6, [0, .26, .56]).length, 2);
});

test("the same event family can have distinct shot compositions and rhythms on later plays", () => {
  for (const family of ["ingress", "station-retrograde", "station-direct", "combust-entry", "combust-exit", "new-moon", "full-moon", "solar-eclipse", "lunar-eclipse", "aspect", "body"]) {
    const history = [];
    const openings = new Set(), sequences = new Set(), rhythms = new Set();
    for (let seed = 0; seed < 15; seed++) {
      const cues = upcomingTimeline(family, 30, [0, 0.26, 0.56, 0.78], seed, history.slice(-5));
      assert.ok(cues.every(cue => cue.composition && cue.until > cue.at + 1.5));
      assert.equal(cues.filter(cue => cue.peak).length, 1);
      const sequence = cues.map(cue => cue.composition);
      history.push(sequence);
      openings.add(sequence[0]);
      sequences.add(sequence.join("/"));
      rhythms.add(cues.map(cue => cue.at.toFixed(2)).join("/"));
      const exact = cues.find(cue => cue.peak);
      assert.equal(upcomingMotionProgress(cues, exact.at + (exact.until - exact.at) * .45), .5);
    }
    assert.ok(openings.size >= 2, family);
    assert.ok(sequences.size >= 3, family);
    assert.ok(rhythms.size >= 3, family);
  }
});

test("single-planet Stories always establish a close planet view before their event context", () => {
  const events = [
    stage("Ingress", ["Mercury"], { fromSign: "Pisces", toSign: "Aries" }),
    stage("Station Retrograde", ["Mercury"]),
    stage("Station Direct", ["Mercury"]),
    stage("Other", ["Mercury"]),
  ];
  for (const event of events) {
    assert.equal(upcomingStillShot(event), "planet", event.family);
    for (const speech of [3, 6, 24, 42]) for (let seed = 0; seed < 12; seed++) {
      const timeline = upcomingTimeline(event.family, speech, [0, .27, .57], seed);
      const first = timeline[0];
      assert.equal(first.shot, "planet", event.family);
      assert.ok(["portrait", "planet-orbit"].includes(first.composition));
      const pose = cameraForUpcoming(event, first.shot, .5, true, undefined, false, first.composition, first.seed).cam;
      assert.ok(pose.look.distanceTo(event.primary.point) < event.primary.radius * 2);
      assert.ok(pose.pos.distanceTo(event.primary.point) < Math.max(8, event.primary.radius * 12));
    }
  }
});

test("the measured speech length preserves the current camera and retimes the remaining Story", () => {
  const event = stage("Station Direct", ["Mercury"]);
  const timeline = fitUpcomingTimeline(upcomingTimeline(event.family, 42, [0, .23, .51, .7], 6), event, true);
  const clock = new UpcomingTimelineClock(42);
  const at = 8.5;
  const before = upcomingCameraAt(event, timeline, clock.read(at), true).cam;
  clock.retime(at, 30);
  const after = upcomingCameraAt(event, timeline, clock.read(at), true).cam;
  assert.ok(before.pos.distanceTo(after.pos) < 1e-9);
  assert.ok(before.look.distanceTo(after.look) < 1e-9);
  assert.ok(Math.abs(clock.read(at + 1 / 60) - at - 1 / 60) < 1e-4);
  let previous = clock.read(at);
  for (let seconds = at + 1 / 60; seconds < 30; seconds += 1 / 60) {
    const current = clock.read(seconds);
    assert.ok(current >= previous && current - previous < .05);
    previous = current;
  }
  assert.equal(clock.read(30), 42);
  const late = new UpcomingTimelineClock(42);
  late.retime(20, 19.9);
  assert.equal(late.read(20), 20);
  assert.ok(late.read(20 + 1 / 60) - 20 < .03);
});

test("an event camera transition keeps its timing when a moving composition crosses a sector boundary", () => {
  const chartAt = (offset) => ({ bodies: Object.entries({ Sun: 15, Moon: 15, Mercury: 30 + offset,
    Rahu: 15, Mars: 135, Jupiter: 30, Venus: 20, Saturn: 315 }).map(([id, longitudeDeg]) => ({ id, planet: id, longitudeDeg })) });
  const event = upcomingStage(chartAt(0), { id: "combust", eventType: "Combust_Entry", scene: {
    bodyIds: ["Mercury", "Sun"], combustDirectOrbDeg: 14,
  } }, "work", "exact");
  const timeline = fitUpcomingTimeline(upcomingTimeline(event.family, 42, [0, .23, .51, .7], 6), event, true,
    Array.from({ length: 9 }, (_, index) => chartAt(-2 + index * .5)));
  let previous;
  for (let frame = 29 * 60; frame <= 33 * 60; frame++) {
    const seconds = frame / 60;
    const pose = upcomingCameraAt(event, timeline, seconds, true, chartAt((seconds / 42 - .5) * 4)).cam;
    if (previous) assert.ok(previous.pos.distanceTo(pose.pos) < 2, `camera jerk at ${seconds}`);
    previous = pose;
  }
});

test("reverse ingress keeps both signs and the zero-degree boundary", () => {
  assert.deepEqual(upcomingIngressEdge("Aries", "Pisces"), { from: 0, to: 11, longitude: 0 });
  assert.deepEqual(upcomingIngressEdge("Pisces", "Aries"), { from: 11, to: 0, longitude: 0 });
  const ingress = stage("Ingress", ["Mercury"], { fromSign: "Aries", toSign: "Pisces" });
  const shot = cameraForUpcoming(ingress, "ingress-crossing", .5, true);
  assert.equal(shot.focusLongitude, 0);
});

test("aspect framing follows the ordered actors and fits the measured long arc in portrait", () => {
  const aspect = stage("aspect", ["Rahu", "Mars"], { aspect: {
    actorBodyId: "Rahu", targetBodyId: "Mars", targetAngleDeg: -240, aspectHouse: 9,
  } }, "exact");
  assert.ok(aspect.arc[0].distanceTo(aspect.source.point) < 1e-9);
  assert.ok(aspect.arc.at(-1).distanceTo(aspect.receiver.point) < 1e-9);
  assert.ok(aspect.arc[1].z > aspect.arc[0].z);
  assert.deepEqual(cameraForUpcoming(aspect, "aspect-receiver", .3, true).focus, ["Mars"]);
  assert.deepEqual(cameraForUpcoming(aspect, "aspect-source", .3, true).focus, ["Rahu"]);
  const shot = cameraForUpcoming(aspect, "aspect-arc", .65, true);
  assert.ok(shot.linkProgress > .7);
  const camera = portraitCamera(shot.cam);
  assert.ok(aspect.arc.every((point) => {
    const projected = point.clone().project(camera);
    return Math.abs(projected.x) < 1 && projected.y > -.25 && projected.y < 1;
  }));
  const still = upcomingStillShot(aspect);
  assert.deepEqual(cameraForUpcoming(aspect, still, 0, true, undefined, true), cameraForUpcoming(aspect, still, 1, true, undefined, true));
});

test("an aspect can travel toward its actual receiving planet after establishing the complete link", () => {
  const event = stage("aspect", ["Rahu", "Mars"], { aspect: {
    actorBodyId: "Rahu", targetBodyId: "Mars", targetAngleDeg: -240,
  } }, "exact");
  const from = cameraForUpcoming(event, "aspect-arrival", 0, true, undefined, false, "aspect-track", 2);
  const to = cameraForUpcoming(event, "aspect-arrival", 1, true, undefined, false, "aspect-track", 2);
  assert.equal(from.composition, "aspect-track");
  assert.equal(to.linkProgress, 1);
  assert.ok(to.cam.look.distanceTo(event.receiver.point) < from.cam.look.distanceTo(event.receiver.point) / 3);
});

test("close event views stay elevated and follow the live event position", () => {
  const combust = stage("Combust_Exit", ["Mercury", "Sun"]);
  const moved = { ...chart, bodies: chart.bodies.map(body => body.id === "Mercury" ? { ...body, longitudeDeg: 14 } : body) };
  const cam = cameraForUpcoming(combust, "combust-release", 0, true, moved, false, "portrait", 3).cam;
  const offset = cam.pos.clone().sub(cam.look);
  assert.ok(Math.asin(offset.y / offset.length()) >= 20 * Math.PI / 180);
  assert.ok(cam.look.distanceTo(bodyPos(moved.bodies.find(body => body.id === "Mercury"), moved)) < 2);
  const moon = stage("Full_Moon", ["Moon", "Sun"]);
  const close = cameraForUpcoming(moon, "moon-lit", 1, true).cam;
  const lunarOffset = close.pos.clone().sub(close.look);
  assert.ok(Math.asin(lunarOffset.y / lunarOffset.length()) >= 20 * Math.PI / 180);
});

test("a foreground composition without a usable neighbor is resolved before playback", () => {
  const event = upcomingStage({ bodies: [{ id: "Mercury", planet: "Mercury", longitudeDeg: 0 }] },
    { id: "alone", eventType: "Other", scene: { bodyIds: ["Mercury"] } }, "work", "event");
  const cue = { shot: "planet", composition: "foreground", seed: 0, at: 0, until: 6, peak: false };
  const [resolved] = fitUpcomingTimeline([cue], event, true);
  assert.equal(resolved.composition, "planet-orbit");
  for (const k of [0, .3, .6, 1]) {
    assert.equal(cameraForUpcoming(event, resolved.shot, k, true, undefined, false, resolved.composition, resolved.seed).composition, "planet-orbit");
  }
});

test("the upcoming camera moves continuously between event compositions at sixty frames per second", () => {
  const events = [
    stage("Ingress", ["Mercury"], { fromSign: "Pisces", toSign: "Aries" }),
    stage("Station Retrograde", ["Mercury"]),
    stage("Combust_Entry", ["Mercury", "Sun"], { combustDirectOrbDeg: 14, combustRetrogradeOrbDeg: 12 }),
    stage("Full_Moon", ["Moon", "Sun"]),
    stage("aspect", ["Rahu", "Mars"], { aspect: { actorBodyId: "Rahu", targetBodyId: "Mars", targetAngleDeg: -240 } }),
  ];
  for (const event of events) for (const seed of [0, 1, 2, 3]) {
    const timeline = fitUpcomingTimeline(upcomingTimeline(event.family, 30, [0, .25, .57], seed), event, true);
    const origin = cameraForUpcoming(event, upcomingStillShot(event), 0, true, undefined, true).cam;
    let previous = origin;
    for (let frame = 0; frame <= 1800; frame++) {
      const pose = upcomingCameraAt(event, timeline, frame / 60, true, undefined, origin).cam;
      const angle = previous.look.clone().sub(previous.pos).angleTo(pose.look.clone().sub(pose.pos));
      assert.ok(angle < 3.5 * Math.PI / 180, `${event.family}: turn at ${(frame/60).toFixed(2)}s`);
      assert.ok(previous.pos.distanceTo(pose.pos) < 5, `${event.family}: jump at ${(frame/60).toFixed(2)}s`);
      previous = pose;
    }
  }
});

test("crossing a live sign boundary and a solar conjunction do not flip the camera mid-shot", () => {
  const withMercury = longitudeDeg => ({ ...chart, bodies: chart.bodies.map(body => body.id === "Mercury" ? { ...body, longitudeDeg } : body) });
  const ingress = upcomingStage(withMercury(0), { id: "entry", eventType: "Ingress",
    scene: { bodyIds: ["Mercury"], fromSign: "Pisces", toSign: "Aries" } }, "work", "event");
  const conjunction = upcomingStage(withMercury(15), { id: "combust", eventType: "Combust_Entry",
    scene: { bodyIds: ["Mercury", "Sun"], combustDirectOrbDeg: 14 } }, "work", "event");
  for (const [event, shot, composition, center] of [
    [ingress, "zodiac", "ring-glide", 0], [conjunction, "combust-threshold", "two-shot", 15],
  ]) {
    let previous;
    for (let i = 0; i <= 60; i++) {
      const longitude = (center + (i - 30) / 300 + 360) % 360;
      const pose = cameraForUpcoming(event, shot, .5, true, withMercury(longitude), false, composition, 3).cam;
      if (previous) {
        assert.ok(previous.pos.distanceTo(pose.pos) < .5, `${shot} jumps at ${longitude}`);
        assert.ok(previous.look.clone().sub(previous.pos).angleTo(pose.look.clone().sub(pose.pos)) < .02, `${shot} flips`);
      }
      previous = pose;
    }
  }
});

test("measured reversal keeps the source time and combustion uses the retrograde orb", () => {
  const sample = (utcMs, longitudeDeg, longitudeSpeedDegPerDay) => ({
    utcMs, bodies: [{ planet: "Mercury", longitudeDeg, longitudeSpeedDegPerDay, latitudeDeg: 0, distanceAu: 1 }],
  });
  const samples = [sample(0, 359.9, .6), sample(36e6, .05, 0), sample(72e6, 359.9, -.6)];
  assert.equal(upcomingMotionSample(samples, .5), samples[1]);
  assert.ok(upcomingMotionSample(samples, .23).bodies[0].longitudeSpeedDegPerDay > 0);
  assert.ok(upcomingMotionSample(samples, .77).bodies[0].longitudeSpeedDegPerDay < 0);
  const card = { scene: { combustDirectOrbDeg: 14, combustRetrogradeOrbDeg: 12 } };
  assert.equal(upcomingCombustOrb(card, -.03), 12);
  assert.equal(upcomingCombustOrb(card, .03), 14);
});

test("eclipse maximum switches to a schematic only when Core verified the subtype", () => {
  const annular = stage("Solar_Eclipse", ["Sun", "Moon"], { eclipseSubtype: "Annular" });
  const unknown = stage("Lunar_Eclipse", ["Moon", "Sun"]);
  const bad = stage("Solar_Eclipse", ["Sun", "Moon"], { eclipseSubtype: "unknown" });
  assert.equal(cameraForUpcoming(annular, "eclipse-maximum", .5, true).eclipseMaximum, true);
  assert.equal(cameraForUpcoming(unknown, "eclipse-maximum", .5, true).eclipseMaximum, false);
  assert.equal(cameraForUpcoming(bad, "eclipse-maximum", .5, true).eclipseMaximum, false);
});
