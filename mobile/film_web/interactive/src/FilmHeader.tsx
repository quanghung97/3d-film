import { useMemo } from "react";
import type { FilmChartPayload } from "./chart";
import { FilmIcon } from "./FilmControls";
import { filmLabels, filmLocale, supportedFilmLocale } from "./film-locales";
import { sky, toggleSky, transitView } from "./film-sky";
import { upcoming } from "./film-upcoming";
import { skyLabels } from "./sky-locales";
import { C, bump } from "./store";
import { upcomingLabels } from "./upcoming-locales";

export function FilmHeader({ chart, focused, skyEnabled, onToggleFocus, onReturnToSky, onUpcoming, onOpenCredits }: {
  focused: boolean; onToggleFocus: () => void;
  chart: FilmChartPayload; skyEnabled: boolean; onReturnToSky: () => void; onOpenCredits: () => void;
  onUpcoming?: () => void;
}) {
  const labels = filmLabels(chart.locale);
  const views = skyLabels(chart.locale);
  const date = useMemo(() => new Intl.DateTimeFormat(filmLocale(chart.locale), {
    day: "2-digit", month: "2-digit", year: "numeric", timeZone: "UTC",
  }).format(new Date(chart.referenceDate)), [chart.locale, chart.referenceDate]);
  const showTools = !C.playing && !C.playbackPaused && C.mode === "explore";
  const showVoice = Boolean(supportedFilmLocale(chart.locale) && window.AstaraFilmChannel);
  const showingSky = transitView();
  const focusLabel = focused ? labels.filmControls : labels.focusView;

  return <header className="film-header" lang={chart.locale}>
    <div className="film-brand">
      <div className="film-wordmark"><FilmIcon name="star" />Astara Film</div>
      <div className="film-reference">
        {showingSky ? "Sidereal · Lahiri" : <>
          <span>{labels.chartMode[chart.mode]}</span>
          <time dateTime={chart.referenceDate}>{date}</time>
        </>}
      </div>
    </div>
    <div className="film-header-actions">
      <button type="button" className="btn film-icon-button film-credit-toggle"
        onClick={onOpenCredits} aria-label={labels.credits} title={labels.credits}><FilmIcon name="info" /></button>
      <button type="button" className="btn film-icon-button film-focus-toggle" data-film-focus-toggle
        aria-pressed={focused} aria-label={focusLabel} title={focusLabel} disabled={!C.appActive} onClick={onToggleFocus}>
        <FilmIcon name={focused ? "exitFocus" : "focus"} />
      </button>
    </div>
    {showTools && (skyEnabled || showVoice) && <div className="film-view-segmented-control" role="group" aria-label={labels.controls}>
      {skyEnabled && <button type="button" className="btn film-view-option film-sky-toggle"
        data-film-view="sky" data-film-panel={upcoming.active ? "sky" : undefined}
        aria-pressed={showingSky && !upcoming.active} disabled={!C.appActive}
        onClick={() => {
          if (upcoming.active) onReturnToSky();
          else if (!showingSky) toggleSky();
        }}>
        <FilmIcon name="sky" />{views.sky}
      </button>}
      {showVoice && <button type="button" className="btn film-voice-toggle"
        aria-label={labels.voice}
        onClick={() => { sky.pause(false); upcoming.stopPlayback(); bump(); window.AstaraFilmChannel?.postMessage("voiceSettings"); }}>
        <FilmIcon name="voice" />{labels.voice}
      </button>}
      {skyEnabled && <button type="button" className="btn film-view-option film-chart-toggle"
        data-film-view="chart" aria-pressed={!showingSky} disabled={!C.appActive}
        onClick={() => { if (showingSky) toggleSky(); }}>
        <FilmIcon name="chart" />{views.chart}
      </button>}
      {showingSky && onUpcoming && <button type="button" className="btn" data-film-panel="upcoming"
        aria-pressed={upcoming.active} disabled={!C.appActive}
        onClick={() => { if (!upcoming.active) onUpcoming(); }}>
        <FilmIcon name="calendar" />{upcomingLabels(chart.locale).upcoming}
      </button>}
    </div>}
  </header>;
}
