import assert from "node:assert/strict";
import { test } from "node:test";
import { UpcomingEvents, aspectLongitudes, sceneMilestones } from "../interactive/src/upcoming-events.ts";

const anchor = Date.parse("2018-05-20T12:34:56.123Z");
const exactAtUtc = "2018-05-22T02:15:00.000Z";
const exact = Date.parse(exactAtUtc);
const scene = {
  bodyIds: ["Rahu", "Mars"], entryAtUtc: "2018-05-20T18:00:00.000Z", exactAtUtc,
  aspect: { actorBodyId: "Rahu", targetBodyId: "Mars", aspectHouse: 9, aspectType: "9th House (Reverse)", targetAngleDeg: -240 },
};
const bodies = ["Rahu", "Mars"].map((planet, i) => ({ planet, longitudeDeg: 15 + i * 120 }));
const sky = (utcMs) => ({ utcMs, bodies });
const card = {
  id: "rahu-mars", masterTitle: "Rahu chiếu góc thứ 9 đến Sao Hỏa", sortAtUtc: exactAtUtc, scene,
  topics: ["career", "relationships"].map((topicId) => ({ topicId, label: topicId, title: topicId, narrative: "**Một câu chuyện.**" })),
};
const value = (at) => ({ cards: [card], sky: sky(at) });
function setup() {
  const requests = [];
  const events = new UpcomingEvents((message) => requests.push(message), () => {});
  events.open("sky", anchor, "vi");
  return { events, requests };
}
test("switches back to the same article, topic and scroll without fetching again", () => {
  const { events, requests } = setup();
  events.receiveDeck(requests[0].requestId, value(anchor));
  events.openCard(card.id);
  events.selectTopic("relationships");
  events.scrollTop = 510;
  events.suspend();
  events.open("sky", anchor, "vi");
  assert.equal(events.topic.topicId, "relationships");
  assert.equal(events.scrollTop, 510);
  assert.equal(requests.filter(({type}) => type === "upcoming.request").length, 1);
  assert.equal(events.back(), "article");
  assert.equal(events.back(), "sky");
});

test("opens the specific event selected on Flutter Home at its requested anchor", () => {
  const requests = [];
  const events = new UpcomingEvents((message) => requests.push(message), () => {});
  const second = { ...card, id: "second" };
  events.open("readings", anchor, "vi", second.id);
  events.receiveDeck(requests[0].requestId, { sky: sky(anchor), cards: [card, second] });
  assert.equal(requests[0].atUtcMs, anchor);
  assert.equal(events.card?.id, second.id);
  assert.equal(events.topic?.topicId, "career");

  events.open("readings", anchor, "vi", "missing");
  assert.equal(events.failed, true);
  assert.equal(events.card, undefined);
});

test("keeps the last deck on failure and drops an out-of-order deck", () => {
  const { events, requests } = setup();
  events.receiveDeck(requests[0].requestId, value(anchor));
  events.open("sky", anchor + 1000, "vi");
  const stale = requests.at(-1).requestId;
  events.open("sky", anchor + 2000, "vi");
  const current = requests.at(-1).requestId;
  events.receiveDeck(stale, value(anchor + 1000));
  assert.equal(events.deck.sky.utcMs, anchor);
  events.receiveDeck(current, null);
  assert.equal(events.deck.sky.utcMs, anchor);
  assert.ok(events.failed);
});

test("keeps Core's lifecycle order with overlapping dates and targets the first future event", () => {
  const { events, requests } = setup();
  const at = (hours) => new Date(anchor + hours * 3600_000).toISOString();
  events.receiveDeck(requests[0].requestId, {
    sky: sky(anchor),
    cards: [
      { ...card, id: "recent", sortAtUtc: at(-12), timing: "just_happened" },
      { ...card, id: "past", sortAtUtc: at(-24), timing: "just_happened" },
      { ...card, id: "ongoing", sortAtUtc: at(-48), timing: "ongoing" },
      { ...card, id: "other-ongoing", sortAtUtc: at(-6), timing: "ongoing" },
      { ...card, id: "nearest", sortAtUtc: at(2), timing: "future" },
      { ...card, id: "later", sortAtUtc: at(48), timing: "future" },
    ],
  });
  assert.deepEqual(events.deck.cards.map(({ id }) => id), [
    "recent", "past", "ongoing", "other-ongoing", "nearest", "later",
  ]);
  assert.equal(events.firstFutureCardId, "nearest");
  assert.equal(events.card, undefined);

  events.listScrollTop = 245;
  events.openCard("ongoing");
  assert.equal(events.back(), "article");
  assert.equal(events.listScrollTop, 245);
  assert.equal(events.back(), "sky");
  events.open("sky", anchor, "vi");
  assert.equal(events.listScrollTop, null);
  assert.equal(requests.length, 1);
});

test("does not jump to an event whose timing is missing", () => {
  const { events, requests } = setup();
  const ongoing = { ...card, id: "ongoing", sortAtUtc: new Date(anchor - 86400_000).toISOString(), timing: "ongoing" };
  const unclassified = { ...card, id: "unclassified", sortAtUtc: new Date(anchor + 3600_000).toISOString() };
  const future = { ...card, id: "future", sortAtUtc: exactAtUtc, timing: "future" };
  events.receiveDeck(requests[0].requestId, { sky: sky(anchor), cards: [ongoing, unclassified, future] });
  assert.equal(events.firstFutureCardId, "future");

  events.listScrollTop = 480;
  events.open("sky", anchor + 1, "vi");
  events.receiveDeck(requests.at(-1).requestId, { sky: sky(anchor + 1), cards: [ongoing, unclassified] });
  assert.equal(events.firstFutureCardId, undefined);
  assert.equal(events.listScrollTop, null);
});

test("plays the topic from a measured exact milestone and ignores the previous clip", () => {
  const { events, requests } = setup();
  events.receiveDeck(requests[0].requestId, value(anchor));
  events.openCard(card.id);
  events.play("Một câu chuyện.", 8, () => null);
  const request = requests.at(-1);
  assert.equal(request.atUtcMs, exact);
  assert.equal(request.includeTimeline, false);
  const clip = requests.findLast(({ type }) => type === "narration.playUpcoming");
  assert.equal(clip.type, "narration.playUpcoming");
  events.receiveScene(request.requestId, [sky(exact)]);
  assert.equal(clip.locale, "vi");
  events.selectTopic("relationships");
  events.receiveVoice(clip.clipId, { duration: 10, speechDuration: 9 });
  assert.equal(events.playback, null);
  assert.equal(events.sceneSample.utcMs, exact);
});

test("uses the signed arc with the measured target and exposes only recorded milestones", () => {
  assert.deepEqual(sceneMilestones(scene).map(({ id }) => id), ["entry", "exact"]);
  assert.equal(aspectLongitudes(15, 137, -240).at(-1), -223);
  assert.ok(aspectLongitudes(15, 137, -240)[1] < 15);
});

test("runs the scene from native time and keeps it paused across tabs", () => {
  const { events, requests } = setup();
  events.receiveDeck(requests[0].requestId, value(anchor));
  events.openCard(card.id);
  events.play("Một câu chuyện.", 8, () => sky(exact));
  const id = events.playback.clipId;
  events.receiveVoice(id, { duration: 10, speechDuration: 9 });
  assert.equal(events.playback.state, "preparing");
  events.voiceClock(id, 2, true);
  events.advance(0.1);
  assert.equal(events.playback.elapsed, 2.1);
  events.suspend();
  events.open("sky", anchor, "vi");
  assert.equal(events.playback.state, "paused");
  assert.equal(requests.at(-1).type, "narration.pauseUpcoming");
  events.pauseOrResume();
  assert.equal(events.playback.state, "preparing");
  events.voiceClock(id, 2, false);
  assert.equal(events.playback.state, "preparing");
  const pausedAt = events.playback.elapsed;
  events.voiceClock(id, 2.05, true);
  assert.equal(events.playback.state, "playing");
  assert.equal(events.playback.elapsed, pausedAt);
});

test("the Upcoming clock moves smoothly through delayed native sentence ticks", () => {
  const { events, requests } = setup();
  events.receiveDeck(requests[0].requestId, value(anchor));
  events.openCard(card.id);
  events.play("A longer spoken story.", 30, () => sky(exact));
  const id = events.playback.clipId;
  events.receiveVoice(id, { duration: 31.25, speechDuration: 30 });
  events.voiceClock(id, 0, true);
  let previous = 0;
  for (let frame = 1; frame <= 240; frame++) {
    if (frame % 7 === 0 && (frame < 60 || frame > 75)) {
      const jitter = frame % 14 === 0 ? .035 : -.025;
      events.voiceClock(id, (frame - 1) / 60 + jitter, true);
    }
    events.advance(1 / 60);
    const elapsed = events.playback.elapsed;
    const step = elapsed - previous;
    assert.ok(step >= .013 && step <= .020, `frame ${frame} moved by ${step}`);
    previous = elapsed;
  }
  assert.ok(Math.abs(previous - 4) < .08);
});

test("reuses the measured Sky neighbors and keeps the exact ingress instant available", () => {
  const { events, requests } = setup();
  const ingress = { ...card, eventType: "Ingress", scene: { bodyIds: ["Mars"], eventAtUtc: exactAtUtc } };
  events.receiveDeck(requests[0].requestId, { cards: [ingress], sky: sky(anchor) });
  events.openCard(ingress.id);
  const lookedUp = [];
  events.play("The planet crosses the sign.", 16, (at) => { lookedUp.push(at); return sky(at); });
  assert.equal(lookedUp.length, 3);
  assert.equal(lookedUp[0], exact);
  assert.ok(lookedUp[1] < exact && exact < lookedUp[2]);
  assert.ok(lookedUp.slice(1).every((at) => at % (6 * 3600_000) === 0));
  assert.equal(events.motionSamples?.[1].utcMs, exact);
  assert.equal(requests.filter(({ type }) => type === "upcoming.scene.request").length, 0);
});

test("bounds supplemental reads and allows a stationary scene after a missing sample", () => {
  const { events, requests } = setup();
  const station = { ...card, eventType: "Station Retrograde", scene: { bodyIds: ["Mars"], eventAtUtc: exactAtUtc } };
  events.receiveDeck(requests[0].requestId, { cards: [station], sky: sky(anchor) });
  events.openCard(station.id);
  events.play("A station.", 12, (at) => at === exact ? sky(exact) : null);
  const reads = () => requests.filter(({ type }) => type === "upcoming.scene.request");
  assert.equal(reads().length, 1);
  assert.equal(reads()[0].includeTimeline, false);
  events.receiveScene(reads()[0].requestId, null);
  assert.equal(events.sceneFailed, false);
  assert.equal(events.motionSamples, null);
  assert.equal(events.sceneSample.utcMs, exact);
  assert.ok(events.playback);
  assert.ok(reads().length <= 2);
});

test("fetches at most two exact neighbors and cancels superseded preparation", () => {
  const { events, requests } = setup();
  const station = { ...card, eventType: "Station Direct", scene: { bodyIds: ["Mars"], eventAtUtc: exactAtUtc } };
  events.receiveDeck(requests[0].requestId, { cards: [station], sky: sky(anchor) });
  events.openCard(station.id);
  const play = () => events.play("A station.", 12, (at) => at === exact ? sky(exact) : null);
  play();
  const before = requests.at(-1);
  assert.equal(events.sceneLoading, true);
  assert.equal(events.playback.state, "preparing");
  events.receiveScene(before.requestId, [sky(before.atUtcMs)]);
  const after = requests.at(-1);
  assert.ok(before.atUtcMs < exact && after.atUtcMs > exact);
  assert.equal(after.includeTimeline, false);
  events.selectTopic("relationships");
  assert.equal(requests.at(-1).type, "narration.stopUpcoming");
  assert.equal(requests.at(-2).type, "upcoming.scene.cancel");
  events.receiveScene(after.requestId, [sky(after.atUtcMs)]);
  assert.equal(events.playback, null);
  assert.equal(events.motionSamples, null);

  play();
  const retry = requests.at(-1);
  assert.equal(retry.atUtcMs, after.atUtcMs);
  events.receiveScene(retry.requestId, [sky(retry.atUtcMs)]);
  assert.equal(events.motionSamples[1].utcMs, exact);
  assert.equal(events.sceneLoading, false);
  assert.equal(requests.at(-2).type, "narration.playUpcoming");
});
