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

test("plays the topic from a measured exact milestone and ignores the previous clip", () => {
  const { events, requests } = setup();
  events.receiveDeck(requests[0].requestId, value(anchor));
  events.openCard(card.id);
  events.play("Một câu chuyện.", 8, () => null);
  const request = requests.at(-1);
  assert.equal(request.atUtcMs, exact);
  assert.equal(request.includeTimeline, false);
  events.receiveScene(request.requestId, [sky(exact)]);
  const clip = requests.at(-1);
  assert.equal(clip.type, "narration.playUpcoming");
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
  events.voiceClock(id, 2.2, true);
  assert.equal(events.playback.state, "playing");
});
