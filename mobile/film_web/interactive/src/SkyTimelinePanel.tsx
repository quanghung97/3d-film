import { useEffect, useMemo, useRef, useState } from "react";
import { sky, skySignIndex, type SkyNames } from "./film-sky";
import { skyLabels } from "./sky-locales";
import { parseSkyLocalDateTime, skyLocalDateTime, type SkyBody } from "./sky-timeline";
import { SIGN_EN } from "../../src/lib/astro";

const ONE_HOUR_MS = 3_600_000;

export function SkyTimelinePanel({ locale, names }: { locale: string; names: SkyNames }) {
  const labels = skyLabels(locale);
  const [draft, setDraft] = useState<string | null>(null);
  const [invalidDate, setInvalidDate] = useState(false);
  const rangeInput = useRef<HTMLInputElement>(null);
  const playing = sky.playing;
  useEffect(() => {
    if (!playing) return;
    let previous = performance.now();
    let animation: number;
    const tick = (now: number) => {
      if (!sky.playing) return;
      sky.advance(Math.max(0, now - previous) / 1000);
      previous = now;
      if (sky.playing) animation = requestAnimationFrame(tick);
    };
    animation = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(animation);
  }, [playing]);
  const range = sky.range;
  const frame = sky.frame();
  const time = frame?.utcMs ?? sky.pending?.atUtcMs ?? sky.failure?.atUtcMs;
  const selected = frame?.bodies.find((body) => body.planet === sky.selectedPlanet);
  const timeFormat = useMemo(() => new Intl.DateTimeFormat(locale, {
    year: "numeric", month: "short", day: "numeric", hour: "numeric", minute: "2-digit", timeZoneName: "short",
  }), [locale]);
  const commitScrub = () => {
    if (rangeInput.current) sky.seek(Number(rangeInput.current.value), true);
  };

  return <section className="film-sky-panel hit" lang={locale} aria-label={labels.timeline}>
    {selected && <SkyDetail body={selected} names={names} locale={locale} />}
    <div className="film-sky-instant">
      {time !== undefined && <time dateTime={new Date(time).toISOString()}>{timeFormat.format(time)}</time>}
      {frame && <span data-sky-quality={frame.interpolated ? "interpolated" : "exact"}>
        {frame.interpolated ? labels.interpolated : labels.exact}
      </span>}
    </div>
    <input
      ref={rangeInput}
      type="range"
      data-sky-control="timeline"
      aria-label={labels.timeline}
      aria-valuetext={time === undefined ? undefined : timeFormat.format(time)}
      disabled={!range || range.start === range.end}
      min={range?.start ?? 0}
      max={range?.end ?? 0}
      step={1}
      value={range ? sky.utcMs : 0}
      onInput={(event) => sky.seek(Number(event.currentTarget.value))}
      onPointerUp={commitScrub}
      onKeyDown={(event) => {
        if (event.key !== "ArrowLeft" && event.key !== "ArrowRight" && event.key !== "ArrowUp" && event.key !== "ArrowDown") return;
        event.preventDefault();
        const forward = event.key === "ArrowRight" || event.key === "ArrowUp";
        sky.seek(sky.utcMs + (forward ? ONE_HOUR_MS : -ONE_HOUR_MS));
      }}
      onKeyUp={(event) => {
        if (["ArrowLeft", "ArrowRight", "ArrowUp", "ArrowDown", "Home", "End"].includes(event.key)) commitScrub();
      }}
    />
    <div className="film-sky-actions">
      <button type="button" className="btn" data-sky-control="play" disabled={!range || range.start === range.end}
        aria-pressed={playing} onClick={() => playing ? sky.pause() : sky.play()}>
        {playing ? labels.pause : labels.play}
      </button>
      <span>{labels.speed}</span>
      <button type="button" className="btn" onClick={() => { setDraft(null); setInvalidDate(false); sky.choose(Date.now()); }}>{labels.now}</button>
    </div>
    <form className="film-sky-date" onSubmit={(event) => {
      event.preventDefault();
      if (draft === null) {
        if (time !== undefined) sky.choose(time);
        return;
      }
      const instant = parseSkyLocalDateTime(draft);
      setInvalidDate(instant === null);
      if (instant !== null) {
        setDraft(null);
        sky.choose(instant);
      }
    }}>
      <input type="datetime-local" data-sky-control="date" aria-label={labels.dateTime}
        aria-invalid={invalidDate}
        value={draft ?? (time === undefined ? "" : skyLocalDateTime(time))}
        onChange={(event) => { setDraft(event.currentTarget.value); setInvalidDate(false); }} />
      <button type="submit" className="btn">{labels.chooseTime}</button>
    </form>
    {frame && <select data-sky-control="planet" aria-label={labels.planet} value={sky.selectedPlanet ?? ""}
      onChange={(event) => sky.select(event.currentTarget.value || null)}>
      <option value="">{labels.planet}</option>
      {frame.bodies.map(({ planet }) => <option key={planet} value={planet}>{names.planets[planet] ?? planet}</option>)}
    </select>}
    {invalidDate && <div className="film-sky-status" role="alert">{labels.invalidTime}</div>}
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
    <strong>{names.planets[body.planet] ?? body.planet}</strong>
    <div>{names.signs[sign] ?? SIGN_EN[sign]} {number.format(degree)}° · {retrograde ? labels.retrograde : labels.direct}</div>
    <div>{labels.latitude} {number.format(body.latitudeDeg)}° · {labels.distance} {number.format(body.distanceAu)} AU</div>
  </div>;
}
