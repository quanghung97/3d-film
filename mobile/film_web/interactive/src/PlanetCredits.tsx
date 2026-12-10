import { useEffect, useRef, useState } from "react";

type PlanetCredit = {
  planet: string;
  title: string;
  creator: string;
  sourceUrl: string;
  license: "CC BY 4.0" | "CC BY-SA 4.0";
  licenseUrl: string;
  note?: string;
};

export const CREDITS: PlanetCredit[] = [
  {
    planet: "Sun",
    title: "Sun",
    creator: "SebastianSosnowski",
    sourceUrl: "https://sketchfab.com/3d-models/sun-9ef1c68fbb944147bcfcc891d3912645",
    license: "CC BY 4.0",
    licenseUrl: "https://creativecommons.org/licenses/by/4.0/",
  },
  {
    planet: "Moon",
    title: "The Moon sharp",
    creator: "kongle",
    sourceUrl: "https://sketchfab.com/3d-models/the-moon-sharp-1bc61d056d934523a3de63d713ce3377",
    license: "CC BY-SA 4.0",
    licenseUrl: "https://creativecommons.org/licenses/by-sa/4.0/",
    note: "Unchanged GLB; centered, scaled and rotated at runtime.",
  },
  {
    planet: "Mercury",
    title: "Mercury",
    creator: "Mieke Roth",
    sourceUrl: "https://sketchfab.com/3d-models/mercury-0930a4f0405243f6a9f93a4da79c66b6",
    license: "CC BY 4.0",
    licenseUrl: "https://creativecommons.org/licenses/by/4.0/",
    note: "Rendering material adapted for GLTFLoader compatibility.",
  },
  {
    planet: "Venus",
    title: "Venus",
    creator: "kongle",
    sourceUrl: "https://sketchfab.com/3d-models/venus-b306aaadbf2b4fcea1afa2db5ed75b4f",
    license: "CC BY-SA 4.0",
    licenseUrl: "https://creativecommons.org/licenses/by-sa/4.0/",
    note: "Unchanged GLB; centered, scaled and rotated at runtime.",
  },
  {
    planet: "Mars",
    title: "Mars",
    creator: "Akshat",
    sourceUrl: "https://sketchfab.com/3d-models/mars-9c7bbc64d8c74acfa9ec344c0fc10e1a",
    license: "CC BY 4.0",
    licenseUrl: "https://creativecommons.org/licenses/by/4.0/",
    note: "Rendering material adapted for GLTFLoader compatibility.",
  },
  {
    planet: "Jupiter",
    title: "Jupiter",
    creator: "Mieke Roth",
    sourceUrl: "https://sketchfab.com/3d-models/jupiter-c5275eb96af245e4a8453837ac728a62",
    license: "CC BY 4.0",
    licenseUrl: "https://creativecommons.org/licenses/by/4.0/",
    note: "Rendering material adapted for GLTFLoader compatibility.",
  },
  {
    planet: "Saturn",
    title: "Saturno V1.1",
    creator: "uperesito",
    sourceUrl: "https://sketchfab.com/3d-models/saturno-v11-5d546029721640a9ac332fb68b959e49",
    license: "CC BY 4.0",
    licenseUrl: "https://creativecommons.org/licenses/by/4.0/",
  },
];

const copyText = async (value: string) => {
  if (navigator.clipboard?.writeText) {
    try {
      await navigator.clipboard.writeText(value);
      return true;
    } catch {
      // The WebView may deny Clipboard API access; try its selection fallback.
    }
  }

  const field = document.createElement("textarea");
  field.value = value;
  field.setAttribute("readonly", "");
  field.style.position = "fixed";
  field.style.left = "-9999px";
  document.body.appendChild(field);
  field.select();
  const copied = document.execCommand("copy");
  field.remove();
  return copied;
};

const CopyUrlButton: React.FC<{ value: string }> = ({ value }) => {
  const [copied, setCopied] = useState(false);
  const timer = useRef<number | null>(null);

  useEffect(() => () => { if (timer.current !== null) window.clearTimeout(timer.current); }, []);

  const copy = async () => {
    const didCopy = await copyText(value);
    setCopied(didCopy);
    if (timer.current !== null) window.clearTimeout(timer.current);
    if (didCopy) timer.current = window.setTimeout(() => setCopied(false), 1500);
  };

  return <button className="film-credit-copy" onClick={() => void copy()} aria-label={`Copy ${value}`}>
    {copied ? "COPIED" : "COPY"}
  </button>;
};

export const PlanetCredits: React.FC<{ onClose: () => void }> = ({ onClose }) => {
  const dialogRef = useRef<HTMLElement>(null);

  useEffect(() => { dialogRef.current?.focus(); }, []);

  return <div className="film-credits-overlay hit" onPointerDown={onClose}>
    <section
      className="film-credits-dialog"
      role="dialog"
      aria-modal="true"
      aria-labelledby="film-credits-title"
      tabIndex={-1}
      ref={dialogRef}
      onPointerDown={(event) => event.stopPropagation()}
    >
      <div className="film-credits-heading">
        <div>
          <div className="film-credits-eyebrow">ASTARA FILM</div>
          <h2 id="film-credits-title">Planet model credits</h2>
        </div>
        <button className="btn hit film-credits-close" onClick={onClose} aria-label="Close model credits">✕</button>
      </div>
      <p className="film-credits-intro">Third-party planet models used in this film. Source and license URLs are shown as text; use Copy to place a URL on your clipboard.</p>
      <div className="film-credits-list">
        {CREDITS.map((credit) => <article className="film-credit-item" key={credit.planet}>
          <div className="film-credit-title-row">
            <h3>{credit.planet}</h3>
            <span className="film-credit-license">{credit.license}</span>
          </div>
          <p className="film-credit-attribution">“{credit.title}” by {credit.creator}</p>
          {credit.note && <p className="film-credit-note">{credit.note}</p>}
          <div className="film-credit-url-row">
            <span className="film-credit-url-label">SOURCE</span>
            <span className="film-credit-url" dir="ltr">{credit.sourceUrl}</span>
            <CopyUrlButton value={credit.sourceUrl} />
          </div>
          <div className="film-credit-url-row">
            <span className="film-credit-url-label">LICENSE</span>
            <span className="film-credit-url" dir="ltr">{credit.licenseUrl}</span>
            <CopyUrlButton value={credit.licenseUrl} />
          </div>
        </article>)}
      </div>
    </section>
  </div>;
};
