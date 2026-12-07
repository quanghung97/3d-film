import { useLayoutEffect, useMemo, useRef, useState } from "react";
import { FilmCopy } from "./FilmCopy";
import { FilmCaptionToggle, FilmIcon } from "./FilmControls";
import { filmLabels } from "./film-locales";
import { spokenFilmText, filmReadingSeconds } from "./film-manifest";
import { sky, type SkyNames } from "./film-sky";
import { upcoming } from "./film-upcoming";
import { upcomingLabels } from "./upcoming-locales";
import { sceneMilestones } from "./upcoming-events";
import { signedSeparation, upcomingCombustOrb } from "./upcoming-direction";
import { skyLabels } from "./sky-locales";
import { C } from "./store";

export function UpcomingEventsPanel({ locale, names, focused, onBack }: {
  locale: string;
  names: SkyNames | null;
  focused: boolean;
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
  const view = C.upcomingScene?.stage.sample === upcoming.sceneSample ? C.upcomingScene : null;
  const scroller = useRef<HTMLDivElement>(null);
  const heading = useRef<HTMLHeadingElement>(null);
  const [captionVisible, setCaptionVisible] = useState(true);
  const hideStory = Boolean(card && topic && (focused || !captionVisible));
  const format = useMemo(() => new Intl.DateTimeFormat(locale, {
    month: "short", day: "numeric", year: "numeric", hour: "numeric", minute: "2-digit", timeZoneName: "short",
  }), [locale]);
  const number = useMemo(() => new Intl.NumberFormat(locale, { maximumFractionDigits: 2 }), [locale]);
  const playing = clip?.state === "playing";

  useLayoutEffect(() => {
    if (scroller.current && !focused && !hideStory) {
      scroller.current.scrollTop = topic ? upcoming.scrollTop : upcoming.listScrollTop;
    }
  }, [card?.id, topic?.topicId, focused, hideStory]);
  useLayoutEffect(() => {
    heading.current?.focus({ preventScroll: true });
  }, [card?.id]);

  // Follow the spoken sentence while a film plays. Manual reading resumes at
  // the exact scroll position saved by the panel.
  const activePhrase = clip?.speechDuration
    ? Math.floor(clip.elapsed / clip.speechDuration * 100)
    : 0;
  useLayoutEffect(() => {
    if (!playing || hideStory) return;
    const parent = scroller.current;
    const phrase = parent?.querySelector(".film-caption-phrase-current");
    if (!parent || !phrase) return;
    const bounds = parent.getBoundingClientRect();
    const line = phrase.getBoundingClientRect();
    if (line.top < bounds.top || line.bottom > bounds.bottom) {
      const scale = bounds.height / parent.offsetHeight;
      parent.scrollTop += (line.top - bounds.top) / scale - parent.clientHeight * 0.2;
    }
  }, [playing, activePhrase, hideStory]);

  const exact = (at: number) => sky.exactSample(at);
  const playLabel = playing ? film.pause : film.play;
  const displayedAt = view?.sample.utcMs ?? upcoming.sceneSample?.utcMs;
  const axis = view?.stage;
  const sun = view?.sample.bodies.find(({ planet }) => planet === "Sun");
  const primary = view?.sample.bodies.find(({ planet }) => planet === axis?.primary.id);
  const signLabel = (index: number) => names?.signs[index] ?? scene?.[index === axis?.edge?.from ? "fromSign" : "toSign"];
  const station = axis?.family === "station-retrograde" || axis?.family === "station-direct";
  const combustion = axis?.family === "combust-entry" || axis?.family === "combust-exit";
  const orb = combustion && card ? upcomingCombustOrb(card, primary?.longitudeSpeedDegPerDay) : undefined;
  const separation = sun && primary ? Math.abs(signedSeparation(sun.longitudeDeg, primary.longitudeDeg)) : undefined;
  const fact = axis?.eclipseSubtype
    ? <span>{view?.direction.eclipseMaximum && `${labels.illustration} · `}{labels.eclipse[axis.eclipseSubtype]}</span>
    : axis?.edge
      ? <span>{signLabel(axis.edge.from)} → {signLabel(axis.edge.to)}</span>
      : station && primary && view?.motion
        ? <span>{number.format(primary.longitudeSpeedDegPerDay)}{labels.speedUnit}
          {view.direction.orbitPath && ` · ${labels.magnifiedTrace}`}</span>
        : combustion && separation !== undefined
          ? <span>{number.format(separation)}°{orb !== undefined && ` / ${number.format(orb)}°`}</span>
          : null;
  return <section className="film-upcoming-panel film-dock film-glass hit" aria-label={labels.upcoming} lang={locale}
    data-upcoming-shot={view?.direction.shot} data-upcoming-shot-progress={view?.shotProgress}>
    {card && topic && <FilmCaptionToggle locale={locale} visible={!hideStory} controls="film-upcoming-content"
      onToggle={() => setCaptionVisible((visible) => !visible)} />}
    <header className="film-upcoming-header">
      <button type="button" className="btn" data-upcoming-back onClick={onBack}><span aria-hidden="true">←</span> {labels.back}</button>
      {deck && !card && <time dateTime={new Date(deck.sky.utcMs).toISOString()}>{format.format(deck.sky.utcMs)}</time>}
      {scene?.aspect && upcoming.sceneSample && <span className="film-upcoming-aspect" data-upcoming-angle={scene.aspect.targetAngleDeg} data-upcoming-progress={clip?.duration ? clip.elapsed / clip.duration : 0}>
        {names?.planets[scene.aspect.actorBodyId] ?? scene.aspect.actorBodyId} → {names?.planets[scene.aspect.targetBodyId] ?? scene.aspect.targetBodyId} · {scene.aspect.targetAngleDeg}°
        {axis?.orb !== undefined && view?.direction.linkProgress === 1 && ` · Δ${number.format(axis.orb)}°`}
      </span>}
      {fact && <span className="film-upcoming-aspect">{fact}</span>}
    </header>
    {(!card || !topic || hideStory) && <h1 ref={heading} tabIndex={-1} className="sr-only"
      lang={card ? storyLocale : locale}>{card?.masterTitle ?? labels.upcoming}</h1>}
    {upcoming.loading && <p className="film-upcoming-status" role="status">{labels.loading}</p>}
    {upcoming.failed && <p className="film-upcoming-status" role="status">
      {labels.failed} <button type="button" className="btn" onClick={() => upcoming.load()}>{skyLabels(locale).retry}</button>
    </p>}
    {card && topic
      ? <>
        <div ref={scroller} className="film-upcoming-scroll film-upcoming-story" id="film-upcoming-content"
          hidden={hideStory} lang={storyLocale} tabIndex={0} role="region" aria-labelledby="film-upcoming-story-title"
          onScroll={(event) => { if (!hideStory) upcoming.scrollTop = event.currentTarget.scrollTop; }}>
          {!hideStory && <h1 ref={heading} tabIndex={-1}>{card.masterTitle}</h1>}
          <nav className="film-upcoming-topics" aria-label={labels.topics} lang={storyLocale}>
            {card.topics.map(({ topicId, label }) => <button type="button" className="btn" key={topicId}
              aria-pressed={topicId === topic.topicId} data-upcoming-topic={topicId} onClick={() => upcoming.selectTopic(topicId)}>{label}</button>)}
          </nav>
          <h2 id="film-upcoming-story-title">{topic.title}</h2>
          <FilmCopy readingId={`${card.id}:${topic.topicId}`} locale={storyLocale} text={topic.narrative}
            elapsed={clip?.elapsed ?? 0} speechDuration={clip?.state === "preparing" ? 0 : clip?.speechDuration ?? 0} />
        </div>
        <footer className="film-upcoming-footer">
          {milestones.length > 0
            ? <>
              <button type="button" className="btn on" data-upcoming-play data-film-focus-control aria-pressed={playing}
                title={playLabel}
                disabled={!C.appActive || upcoming.sceneLoading || clip?.state === "preparing"}
                onClick={() => {
                  if (playing || clip?.state === "paused") upcoming.pauseOrResume();
                  else {
                    const text = spokenFilmText(topic.narrative);
                    upcoming.play(text, filmReadingSeconds(text, storyLocale), exact, !C.reduced);
                  }
                }}>{clip?.state === "preparing" ? film.preparing : upcoming.sceneLoading ? skyLabels(locale).loading : <><FilmIcon name={playing ? "pause" : "play"} /> {playLabel}</>}</button>
              {milestones.filter(({ id }) => id !== "event").map(({ id, at }) =>
                <button type="button" className="btn" key={id} data-upcoming-milestone={id} title={format.format(at)}
                  aria-label={`${labels[id]} · ${format.format(at)}`}
                  aria-pressed={upcoming.sceneSample?.utcMs === at}
                  disabled={!C.appActive}
                  onClick={() => upcoming.showScene(at, exact)}>{labels[id]}</button>)}
            </>
            : <span>{labels.missingScene}</span>}
          {upcoming.sceneFailed && <span role="status">{skyLabels(locale).failed}</span>}
          {displayedAt !== undefined && <time dateTime={new Date(displayedAt).toISOString()}>
            {format.format(displayedAt)}{view?.interpolated && ` · ${skyLabels(locale).interpolated}`}
          </time>}
          {storyLocale === "en" && !locale.toLowerCase().startsWith("en") && <small>{labels.englishStory}</small>}
        </footer>
      </>
      : <div ref={scroller} className="film-upcoming-scroll film-upcoming-deck"
          onScroll={(event) => { if (!focused) upcoming.listScrollTop = event.currentTarget.scrollTop; }}>
        {deck?.cards.map((event) => <button type="button" className="chip" key={event.id} data-upcoming-card={event.id}
          onClick={() => upcoming.openCard(event.id)}>
          <small><time dateTime={event.sortAtUtc}>{format.format(new Date(event.sortAtUtc))}</time></small>
          <span lang={storyLocale}>{event.masterTitle}</span>
        </button>)}
        {deck?.cards.length === 0 && <p>{labels.empty}</p>}
      </div>}
  </section>;
}
