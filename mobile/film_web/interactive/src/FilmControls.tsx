import type { ReactNode } from "react";
import type { FilmChartPayload } from "./chart";
import { togglePlayback } from "./engine";
import { filmLabels } from "./film-locales";
import { C } from "./store";

const icons = {
  star: <path d="M12 1.5c.8 7.4 2.1 8.7 9.5 10.5-7.4.8-8.7 2.1-9.5 10.5C10.2 14.1 8.9 12.8 1.5 12 8.9 10.2 10.2 8.9 12 1.5Z" fill="currentColor" stroke="none" />,
  sky: <><circle cx="12" cy="12" r="5.7" /><ellipse cx="12" cy="12" rx="10.4" ry="3.65" transform="rotate(-32 12 12)" /></>,
  chart: <path d="m2.5 8 9.5-5 9.5 5-9.5 5-9.5-5Zm0 4.5 9.5 5 9.5-5m-19 4.5 9.5 5 9.5-5" />,
  voice: <path d="M2 12h3l2-4 3 9 3-13 3 12 2-4h4" />,
  info: <><circle cx="12" cy="12" r="9" /><path d="M12 11v5" /><circle cx="12" cy="7.7" r="1" fill="currentColor" stroke="none" /></>,
  list: <path d="M8 5h12M8 12h12M8 19h12M4 5h.1M4 12h.1M4 19h.1" />,
  chat: <path d="M20.5 11.5a7.5 7.5 0 0 1-7.5 7.5H8l-4.5 2v-5a7.5 7.5 0 0 1 6-12h3.5a7.5 7.5 0 0 1 7.5 7.5ZM8 10h8m-8 3.5h5" />,
  calendar: <path d="M4 6h16v14H4V6Zm0 5h16M8 3.5v5m8-5v5M12 13v5m-2.5-2.5h5" />,
  aspect: <><path d="m5 17 7-12 7 12H5Z" /><circle cx="5" cy="17" r="1.5" fill="currentColor" /><circle cx="19" cy="17" r="1.5" fill="currentColor" /><circle cx="12" cy="5" r="1.5" fill="currentColor" /></>,
  sound: <path d="M11 5 6.5 9H3v6h3.5l4.5 4V5Zm4 4a4 4 0 0 1 0 6m2.7-9a8 8 0 0 1 0 12" />,
  mute: <path d="M11 5 6.5 9H3v6h3.5l4.5 4V5Zm5 4 5 6m0-6-5 6" />,
  play: <path d="M7 4.5v15a.5.5 0 0 0 .8.4l12-7.5a.5.5 0 0 0 0-.8l-12-7.5a.5.5 0 0 0-.8.4Z" fill="currentColor" stroke="none" />,
  pause: <path d="M9 5v14m6-14v14" strokeWidth="3" />,
  replay: <path d="M3.5 10.5A8.5 8.5 0 1 1 6 18m-2.5-7.5V5m0 5.5H9" />,
  previous: <path d="M5 5v14m13-13-9 6 9 6V6Z" />,
  next: <path d="M19 5v14M6 6l9 6-9 6V6Z" />,
  expand: <path d="M14 4h6v6m0-6-6 6M4 14v6h6m-6 0 6-6" />,
  compact: <path d="m20 4-6 6m0-6v6h6M4 20l6-6m-6 0h6v6" />,
  focus: <path d="M9 4H4v5m11-5h5v5M4 15v5h5m11-5v5h-5" />,
  exitFocus: <path d="M5 9h4V5m6 0v4h4M9 19v-4H5m14 0h-4v4" />,
  up: <path d="m6 15 6-6 6 6" />,
  down: <path d="m6 9 6 6 6-6" />,
} satisfies Record<string, ReactNode>;

export function FilmIcon({ name }: { name: keyof typeof icons }) {
  return <svg className="film-icon" viewBox="0 0 24 24" aria-hidden="true" focusable="false"
    fill="none" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round">{icons[name]}</svg>;
}

export function FilmCaptionToggle({ locale, visible, controls, onToggle }: {
  locale: string; visible: boolean; controls: string; onToggle: () => void;
}) {
  const labels = filmLabels(locale);
  const label = visible ? labels.hideCaption : labels.showCaption;
  return <button type="button" className="btn film-caption-handle" data-film-caption-toggle
    aria-label={label} title={label} aria-controls={controls} aria-expanded={visible} onClick={onToggle}>
    <FilmIcon name={visible ? "down" : "up"} />
  </button>;
}

type FilmAskRequest =
  | { type: "film.ask.reading"; question: string; mode: FilmChartPayload["mode"] }
  | { type: "film.ask.upcoming"; atUtcMs: number; eventId: string; topicId: string };

export function FilmAskButton({ locale, request }: { locale: string; request: () => FilmAskRequest }) {
  if (!window.AstaraFilmChannel) return null;
  return <button type="button" className="btn film-ask" data-film-ask lang={locale} disabled={!C.appActive}
    onClick={() => window.AstaraFilmChannel?.postMessage(JSON.stringify(request()))}>
    <FilmIcon name="chat" /> {filmLabels(locale).ask}
  </button>;
}

export const narrationPreparing = (chart: FilmChartPayload) => Boolean(
  window.AstaraFilmChannel && chart.film && !C.narrationReady && !C.narrationError,
);

export function FilmPlayButton({ chart, compact = false }: { chart: FilmChartPayload; compact?: boolean }) {
  const labels = filmLabels(chart.locale);
  if (!chart.film) {
    if (!chart.birthTimeVerified || C.filmRequest === "unavailable")
      return compact ? null : <span className="film-availability" role="status">{labels.unavailable}</span>;
    if (compact) return null;
    const failed = C.filmRequest === "failed";
    return <button type="button" className="btn" disabled={!failed}
      onClick={() => window.AstaraFilmChannel?.postMessage("retryManifest")}>{failed ? labels.retry : labels.pending}</button>;
  }
  const preparing = narrationPreparing(chart);
  const label = preparing ? labels.preparing : C.playing ? labels.pause : C.narrationError ? labels.withoutVoice : labels.play;
  const short = compact && !preparing && !C.narrationError;
  return <button type="button" className={`btn on${short ? " film-transport-play" : ""}`} disabled={preparing}
    data-film-focus-control onClick={() => togglePlayback(chart)} aria-label={label} title={label}>
    {!preparing && <FilmIcon name={C.playing ? "pause" : "play"} />}
    <span>{label}</span>
  </button>;
}
