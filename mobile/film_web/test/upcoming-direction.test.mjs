import assert from "node:assert/strict";
import { test } from "node:test";
import { PerspectiveCamera } from "three";
import { filmParagraphStarts } from "../interactive/src/film-manifest.ts";
import { cameraForUpcoming, upcomingCombustOrb, upcomingIngressEdge, upcomingMotionSample, upcomingStage, upcomingStillShot, upcomingTimeline } from "../interactive/src/upcoming-direction.ts";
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
