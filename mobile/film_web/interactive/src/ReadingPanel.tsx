import { useLayoutEffect, useRef, useState } from "react";
import type { FilmChartPayload } from "./chart";
import type { FilmReading } from "./content";
import { backToSky, cycleReadingRate, goNext, goPrev, holdChartReading, isFilmPlaying, replayReading } from "./engine";
import { FilmCopy } from "./FilmCopy";
import { FilmAskButton, FilmCaptionToggle, FilmIcon, FilmPlayButton } from "./FilmControls";
import { filmLabels } from "./film-locales";
import { filmReadingQuestion } from "./film-questions";
import { skyLabels } from "./sky-locales";
import { C } from "./store";

export function ReadingPanel({ reading, chart, visible, expanded, onToggle, onExpand }: {
  reading: FilmReading; chart: FilmChartPayload; visible: boolean; expanded: boolean;
  onToggle: () => void; onExpand: () => void;
}) {
  const labels = filmLabels(chart.locale);
  const locale = reading.locale ?? "en";
  const sky = skyLabels(chart.locale).sky;
  const disabled = isFilmPlaying();
  const disclosure = expanded ? labels.compactCaption : labels.expandCaption;
  const scroller = useRef<HTMLDivElement>(null);
  const [hasMore, setHasMore] = useState(false);
  const spoken = C.narrationMode && (C.playing || C.playbackPaused) ? C.speechDuration : 0;
  const captionTime = Math.floor(C.readingElapsed * 5);

  useLayoutEffect(() => {
    const copy = scroller.current;
    const content = copy?.firstElementChild;
    if (!copy || !content || !visible) return;
    const measure = () => {
      const previewHeight = 2 * parseFloat(getComputedStyle(copy).lineHeight);
      setHasMore(content.scrollHeight > previewHeight + 1);
    };
    measure();
    const observer = new ResizeObserver(measure);
    observer.observe(content);
    return () => observer.disconnect();
  }, [reading.id, visible]);

  useLayoutEffect(() => {
    if (!visible || expanded || spoken <= 0) return;
    const copy = scroller.current;
    const phrase = copy?.querySelector(".film-caption-phrase-current");
    if (!phrase || !copy || !copy.clientHeight) return;
    const line = phrase.getClientRects()[0];
    if (!line) return;
    const box = copy.getBoundingClientRect();
    if (line.top < box.top || line.bottom > box.bottom) {
      copy.scrollTop += (line.top - box.top) * (copy.offsetHeight / box.height);
    }
  }, [captionTime, expanded, reading.id, spoken, visible]);

  return <section className={`film-reading film-dock${reading.ruleScene ? " film-editorial-reading" : ""}`}
    data-caption-expanded={expanded} aria-labelledby={visible ? "film-reading-title" : undefined}
    aria-label={visible ? undefined : labels.controls} lang={chart.locale}>
    <FilmCaptionToggle locale={chart.locale} visible={visible} controls="film-reading-content" onToggle={onToggle} />
    <div className="film-glass film-reading-glass hit">
      <div id="film-reading-content" className="film-reading-content" hidden={!visible} lang={locale}>
        <div className="film-reading-heading">
          <h1 id="film-reading-title" className="film-caption-title">{reading.label}</h1>
          {(expanded || hasMore || reading.data) && <button type="button" className="btn film-icon-button film-caption-expand" data-film-caption-expand
            lang={chart.locale} aria-label={disclosure} title={disclosure} aria-expanded={expanded} aria-controls="film-reading-copy"
            onClick={() => { if (!expanded) holdChartReading(); onExpand(); }}>
            <FilmIcon name={expanded ? "compact" : "expand"} />
          </button>}
        </div>
        {expanded && reading.data && <div className="film-caption-data">{reading.data}</div>}
        <div key={reading.id} id="film-reading-copy" className="film-reading-copy" ref={scroller} tabIndex={expanded ? 0 : undefined}>
          <FilmCopy readingId={reading.id} text={reading.text} speechDuration={spoken} elapsed={C.readingElapsed} locale={locale} />
        </div>
      </div>
      <div className="film-transport" role="group" aria-label={labels.controls}>
        <button type="button" className="btn film-icon-button" data-film-reading-action="sky" disabled={disabled}
          aria-label={sky} title={sky} onClick={backToSky}><FilmIcon name="sky" /></button>
        <button type="button" className="btn film-icon-button" data-film-reading-action="replay" disabled={disabled}
          aria-label={labels.replay} title={labels.replay} onClick={() => replayReading(reading, chart)}><FilmIcon name="replay" /></button>
        <button type="button" className="btn film-icon-button" disabled={disabled}
          aria-label={labels.previous} title={labels.previous} onClick={() => goPrev(chart)}><FilmIcon name="previous" /></button>
        <FilmPlayButton chart={chart} compact />
        <button type="button" className="btn film-icon-button" disabled={disabled}
          aria-label={labels.next} title={labels.next} onClick={() => goNext(chart)}><FilmIcon name="next" /></button>
        {reading.ruleScene && <button type="button" className="btn film-speed" onClick={() => cycleReadingRate(chart)}
          aria-label={`${labels.speed} · ${C.readingRate}×`} title={labels.speed}>{C.readingRate}×</button>}
        <FilmAskButton locale={chart.locale} request={() => ({
          type: "film.ask.reading", question: filmReadingQuestion(reading, chart), mode: chart.mode,
        })} />
      </div>
    </div>
  </section>;
}
