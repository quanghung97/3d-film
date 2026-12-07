import { useLayoutEffect, useMemo, useRef, useState } from "react";
import { sky, skySignIndex, type SkyNames } from "./film-sky";
import { skyLabels } from "./sky-locales";
import { parseSkyLocalDateTime, skyLocalDateTime, type SkyBody } from "./sky-timeline";
import { SIGN_EN } from "../../src/lib/astro";
import { FilmIcon } from "./FilmControls";

const ONE_HOUR_MS = 3_600_000;

export function SkyTimelinePanel({ locale, names, optionsOpen, focused, onOptionsOpen }: {
  locale: string;
  names: SkyNames;
  optionsOpen: boolean;
  focused: boolean;
  onOptionsOpen: (open: boolean) => void;
}) {
  const labels = skyLabels(locale);
  const [draft, setDraft] = useState<string | null>(null);
  const [invalidDate, setInvalidDate] = useState(false);
  const rangeInput = useRef<HTMLInputElement>(null);
  const optionsButton = useRef<HTMLButtonElement>(null);
  const previousOptions = useRef(optionsOpen);
  const playing = sky.playing;
  const range = sky.range;
  const frame = sky.frame();
  const time = frame?.utcMs ?? sky.pending?.atUtcMs ?? sky.failure?.atUtcMs;
  const selected = frame?.bodies.find((body) => body.planet === sky.selectedPlanet);
  const timeFormat = useMemo(() => new Intl.DateTimeFormat(locale, {
    year: "numeric", month: "short", day: "numeric", hour: "numeric", minute: "2-digit", timeZoneName: "short",
  }), [locale]);
  const timeLabel = time === undefined ? undefined : timeFormat.format(time);

  useLayoutEffect(() => {
    if (previousOptions.current && !optionsOpen) optionsButton.current?.focus({ preventScroll: true });
    previousOptions.current = optionsOpen;
  }, [optionsOpen]);

  const commitScrub = () => {
    if (rangeInput.current) sky.seek(Number(rangeInput.current.value), true);
  };
  const choose = (utcMs: number) => {
    setDraft(null);
    setInvalidDate(false);
    onOptionsOpen(false);
    sky.choose(utcMs);
  };

  return <section className="film-sky-panel film-dock film-glass hit" lang={locale} aria-label={labels.timeline}>
    {selected && <SkyDetail body={selected} names={names} locale={locale} />}
    <div className="film-sky-meta">
      <button ref={optionsButton} type="button" className="btn film-sky-instant" data-sky-control="options"
        aria-expanded={optionsOpen} aria-controls="film-sky-options"
        aria-label={timeLabel ? `${labels.options} · ${timeLabel}` : labels.options}
        onClick={() => onOptionsOpen(!optionsOpen)}>
        {time === undefined ? labels.options : <time dateTime={new Date(time).toISOString()}>{timeLabel}</time>}
        <FilmIcon name={optionsOpen ? "up" : "down"} />
      </button>
      {frame && <span data-sky-quality={frame.interpolated ? "interpolated" : "exact"}>
        {frame.interpolated ? labels.interpolated : labels.exact}
      </span>}
    </div>
    {frame && <div className="film-sky-transport">
      <button type="button" className="btn on" data-sky-control="play" data-film-focus-control disabled={sky.pending?.includeTimeline === true}
        title={playing ? labels.pause : labels.play}
        aria-describedby="film-sky-speed" aria-pressed={playing} onClick={() => playing ? sky.pause() : sky.play()}>
        <FilmIcon name={playing ? "pause" : "play"} /> {playing ? labels.pause : labels.play}
      </button>
      <span className="sr-only" id="film-sky-speed">{labels.speed}</span>
      {range ? <input
        ref={rangeInput}
        type="range"
        data-sky-control="timeline"
        aria-label={labels.timeline}
        aria-valuetext={timeLabel}
        disabled={range.start === range.end}
        min={range.start}
        max={range.end}
        step={1}
        value={sky.utcMs}
        onInput={(event) => sky.seek(Number(event.currentTarget.value))}
        onPointerUp={commitScrub}
        onKeyDown={(event) => {
          if (!["ArrowLeft", "ArrowRight", "ArrowUp", "ArrowDown"].includes(event.key)) return;
          event.preventDefault();
          const forward = event.key === "ArrowRight" || event.key === "ArrowUp";
          sky.seek(sky.utcMs + (forward ? ONE_HOUR_MS : -ONE_HOUR_MS));
        }}
        onKeyUp={(event) => {
          if (["ArrowLeft", "ArrowRight", "ArrowUp", "ArrowDown", "Home", "End"].includes(event.key)) commitScrub();
        }}
      /> : <button type="button" className="btn" data-sky-control="load-timeline"
        disabled={sky.pending !== null} onClick={() => sky.loadTimeline()}>{labels.timeline}</button>}
    </div>}
    {optionsOpen && <div className="film-sky-options" id="film-sky-options" hidden={focused}>
      <form className="film-sky-date" onSubmit={(event) => {
        event.preventDefault();
        const instant = draft === null ? time : parseSkyLocalDateTime(draft);
        if (instant == null) setInvalidDate(true);
        else choose(instant);
      }}>
        <input type="datetime-local" data-sky-control="date" aria-label={labels.dateTime}
          aria-invalid={invalidDate}
          value={draft ?? (time === undefined ? "" : skyLocalDateTime(time))}
          onChange={(event) => { setDraft(event.currentTarget.value); setInvalidDate(false); }} />
        <button type="submit" className="btn">{labels.chooseTime}</button>
      </form>
      {invalidDate && <div className="film-sky-status" role="alert">{labels.invalidTime}</div>}
      <div className="film-sky-date">
        {frame && <select data-sky-control="planet" aria-label={labels.planet} value={sky.selectedPlanet ?? ""}
          onChange={(event) => sky.select(event.currentTarget.value || null)}>
          <option value="">{labels.planet}</option>
          {frame.bodies.map(({ planet }) => <option key={planet} value={planet}>{names.planets[planet] ?? planet}</option>)}
        </select>}
        <button type="button" className="btn" onClick={() => choose(Date.now())}>{labels.now}</button>
      </div>
    </div>}
    {sky.pending && <div className="film-sky-status" role="status">{labels.loading}</div>}
    {sky.failure && <div className="film-sky-status" role="status">
      {frame ? labels.retained : labels.failed}
      <button type="button" className="btn" onClick={() => sky.retry()}>{labels.retry}</button>
    </div>}
  </section>;
}

function SkyDetail({ body, names, locale }: { body: SkyBody; names: SkyNames; locale: string }) {
  const labels = skyLabels(locale);
  const sign = skySignIndex(body.longitudeDeg);
  const number = useMemo(() => new Intl.NumberFormat(locale, { maximumFractionDigits: 4 }), [locale]);
  const degree = Math.floor((body.longitudeDeg - sign * 30) * 10000) / 10000;
  const retrograde = body.longitudeSpeedDegPerDay < 0;
  return <div className="film-sky-detail" data-sky-planet={body.planet}>
    <div><strong>{names.planets[body.planet] ?? body.planet}</strong><span>{names.signs[sign] ?? SIGN_EN[sign]} {number.format(degree)}° · {retrograde ? labels.retrograde : labels.direct}</span></div>
    <div>{labels.latitude} {number.format(body.latitudeDeg)}° · {labels.distance} {number.format(body.distanceAu)} AU</div>
  </div>;
}
