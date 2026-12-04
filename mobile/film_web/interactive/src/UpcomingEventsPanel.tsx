import { useLayoutEffect, useMemo, useRef } from "react";
import { FilmCopy } from "./FilmCopy";
import { filmLabels } from "./film-locales";
import { spokenFilmText, filmReadingSeconds } from "./film-manifest";
import { sky, type SkyNames } from "./film-sky";
import { upcoming } from "./film-upcoming";
import { upcomingLabels } from "./upcoming-locales";
import { sceneMilestones } from "./upcoming-events";
import { skyLabels } from "./sky-locales";
import { C } from "./store";

export function UpcomingEventsPanel({ locale, names, onBack }: {
  locale: string;
  names: SkyNames | null;
  onBack: () => void;
}) {
  const labels = upcomingLabels(locale);
  const film = filmLabels(locale);
  const deck = upcoming.deck;
  const card = upcoming.card;
  const topic = upcoming.topic;
  const storyLocale = upcoming.storyLanguage;
  const scene = card?.scene;
  const milestones = sceneMilestones(scene);
  const clip = upcoming.playback;
  const scroller = useRef<HTMLDivElement>(null);
  const heading = useRef<HTMLHeadingElement>(null);
  const format = useMemo(() => new Intl.DateTimeFormat(locale, {
    month: "short", day: "numeric", year: "numeric", hour: "numeric", minute: "2-digit", timeZoneName: "short",
  }), [locale]);
  const playing = clip?.state === "playing";

  useLayoutEffect(() => {
    if (scroller.current) scroller.current.scrollTop = topic ? upcoming.scrollTop : upcoming.listScrollTop;
  }, [card?.id, topic?.topicId]);
  useLayoutEffect(() => {
    heading.current?.focus({ preventScroll: true });
  }, [card?.id]);

  // Follow the spoken sentence while a film plays. Manual reading resumes at
  // the exact scroll position saved by the panel.
  const activePhrase = clip?.speechDuration
    ? Math.floor(clip.elapsed / clip.speechDuration * 100)
    : 0;
  useLayoutEffect(() => {
    if (!playing) return;
    const parent = scroller.current;
    const phrase = parent?.querySelector(".film-caption-phrase-current");
    if (!parent || !phrase) return;
    const bounds = parent.getBoundingClientRect();
    const line = phrase.getBoundingClientRect();
    if (line.top < bounds.top || line.bottom > bounds.bottom) {
      const scale = bounds.height / parent.offsetHeight;
      parent.scrollTop += (line.top - bounds.top) / scale - parent.clientHeight * 0.2;
    }
  }, [playing, activePhrase]);

  const exact = (at: number) => sky.exactSample(at);
  const playLabel = playing ? film.pause : film.play;
  return <section className="film-upcoming-panel hit" aria-label={labels.upcoming} lang={locale}>
    <header className="film-upcoming-header">
      <button type="button" className="btn" data-upcoming-back onClick={onBack}><span aria-hidden="true">←</span> {labels.back}</button>
      {deck && !card && <time dateTime={new Date(deck.sky.utcMs).toISOString()}>{format.format(deck.sky.utcMs)}</time>}
      {scene?.aspect && upcoming.sceneSample && <span className="film-upcoming-aspect" data-upcoming-angle={scene.aspect.targetAngleDeg} data-upcoming-progress={clip?.duration ? clip.elapsed / clip.duration : 0}>
        {names?.planets[scene.aspect.actorBodyId] ?? scene.aspect.actorBodyId} → {names?.planets[scene.aspect.targetBodyId] ?? scene.aspect.targetBodyId} · {scene.aspect.targetAngleDeg}°
      </span>}
    </header>
    <h1 ref={heading} tabIndex={-1} className={card ? undefined : "sr-only"} lang={card ? storyLocale : locale}>{card?.masterTitle ?? labels.upcoming}</h1>
    {upcoming.loading && <p className="film-upcoming-status" role="status">{labels.loading}</p>}
    {upcoming.failed && <p className="film-upcoming-status" role="status">
      {labels.failed} <button type="button" className="btn" onClick={() => upcoming.load()}>{skyLabels(locale).retry}</button>
    </p>}
    {card && topic
      ? <>
        <nav className="film-upcoming-topics" aria-label={labels.topics} lang={storyLocale}>
          {card.topics.map(({ topicId, label }) => <button type="button" className="btn" key={topicId}
            aria-pressed={topicId === topic.topicId} data-upcoming-topic={topicId} onClick={() => upcoming.selectTopic(topicId)}>{label}</button>)}
        </nav>
        <div ref={scroller} className="film-upcoming-scroll film-upcoming-story" lang={storyLocale} tabIndex={0}
          role="region" aria-labelledby="film-upcoming-story-title"
          onScroll={(event) => { upcoming.scrollTop = event.currentTarget.scrollTop; }}>
          <h2 id="film-upcoming-story-title">{topic.title}</h2>
          <FilmCopy readingId={`${card.id}:${topic.topicId}`} locale={storyLocale} text={topic.narrative}
            elapsed={clip?.elapsed ?? 0} speechDuration={clip?.state === "preparing" ? 0 : clip?.speechDuration ?? 0} />
        </div>
        <footer className="film-upcoming-footer">
          {milestones.length > 0
            ? <>
              <button type="button" className="btn on" data-upcoming-play aria-pressed={playing}
                disabled={!C.appActive || upcoming.sceneLoading || clip?.state === "preparing"}
                onClick={() => {
                  if (playing || clip?.state === "paused") upcoming.pauseOrResume();
                  else {
                    const text = spokenFilmText(topic.narrative);
                    upcoming.play(text, filmReadingSeconds(text, storyLocale), exact);
                  }
                }}>{clip?.state === "preparing" ? film.preparing : upcoming.sceneLoading ? skyLabels(locale).loading : <><span aria-hidden="true">{playing ? "Ⅱ" : "▶"}</span> {playLabel}</>}</button>
              {milestones.filter(({ id }) => id !== "event").map(({ id, at }) =>
                <button type="button" className="btn" key={id} data-upcoming-milestone={id} title={format.format(at)}
                  aria-label={`${labels[id]} · ${format.format(at)}`}
                  aria-pressed={upcoming.sceneSample?.utcMs === at}
                  disabled={!C.appActive}
                  onClick={() => upcoming.showScene(at, exact)}>{labels[id]}</button>)}
            </>
            : <span>{labels.missingScene}</span>}
          {upcoming.sceneFailed && <span role="status">{skyLabels(locale).failed}</span>}
          {upcoming.sceneSample && <time dateTime={new Date(upcoming.sceneSample.utcMs).toISOString()}>{format.format(upcoming.sceneSample.utcMs)}</time>}
          {storyLocale === "en" && !locale.toLowerCase().startsWith("en") && <small>{labels.englishStory}</small>}
        </footer>
      </>
      : <div ref={scroller} className="film-upcoming-scroll film-upcoming-deck"
          onScroll={(event) => { upcoming.listScrollTop = event.currentTarget.scrollTop; }}>
        {deck?.cards.map((event) => <button type="button" className="chip" key={event.id} data-upcoming-card={event.id}
          onClick={() => upcoming.openCard(event.id)}>
          <small><time dateTime={event.sortAtUtc}>{format.format(new Date(event.sortAtUtc))}</time></small>
          <span lang={storyLocale}>{event.masterTitle}</span>
        </button>)}
        {deck?.cards.length === 0 && <p>{labels.empty}</p>}
      </div>}
  </section>;
}
