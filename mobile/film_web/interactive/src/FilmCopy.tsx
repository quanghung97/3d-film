import { createContext, useContext, useMemo, type ReactNode } from "react";
import { Streamdown } from "streamdown";
import "streamdown/styles.css";

type MarkdownNode = { type: string; value?: string; tagName?: string; properties?: Record<string, unknown>; children?: MarkdownNode[] };
type PhraseRange = { start: number; end: number; wordStart: number; wordEnd: number };

const BLOCK_TAGS = new Set(["blockquote", "h1", "h2", "h3", "h4", "h5", "h6", "li", "p", "pre", "td", "th"]);
const FilmHighlightContext = createContext(-1);
const spokenWordsIn = (text: string, locale: string) =>
  Array.from(new Intl.Segmenter(locale, { granularity: "word" }).segment(text)).filter(({ isWordLike }) => isWordLike).length;

const readingPlainText = (markdown: string) => markdown
  .replace(/```[\s\S]*?```/g, " ")
  .replace(/!\[([^\]]*)\]\([^)]+\)/g, "$1")
  .replace(/\[([^\]]+)\]\([^)]+\)/g, "$1")
  .replace(/(^|\s)[#>*_~`]+/g, "$1 ")
  .replace(/[*_~`]+/g, "")
  .replace(/(^|\n)\s*(?:[-+*]|\d+[.)])\s+/g, "$1")
  .replace(/\s+/g, " ")
  .trim();

const markdownPhraseHighlight = (locale = "en") => (root: MarkdownNode) => {
  const offsets = new WeakMap<MarkdownNode, number>();
  let plainText = "";
  const separateBlock = () => {
    if (plainText.length > 0 && !/\n\s*\n$/.test(plainText)) plainText += "\n\n";
  };
  const collectText = (node: MarkdownNode, inCodeBlock = false) => {
    if (inCodeBlock || (node.type === "element" && node.tagName === "pre")) return;
    if (node.type === "text" && typeof node.value === "string") {
      offsets.set(node, plainText.length);
      plainText += node.value;
      return;
    }
    const block = node.type === "element" && BLOCK_TAGS.has(node.tagName ?? "");
    if (block) separateBlock();
    for (const child of node.children ?? []) collectText(child);
    if (block) separateBlock();
  };
  collectText(root);

  const ranges: PhraseRange[] = [];
  let textOffset = 0;
  let wordOffset = 0;
  for (const paragraph of plainText.split(/(\n[ \t]*\n+)/g)) {
    if (/^\n/.test(paragraph) || !paragraph.trim()) {
      textOffset += paragraph.length;
      continue;
    }
    for (const { segment: phrase, index } of new Intl.Segmenter(locale, { granularity: "sentence" }).segment(paragraph)) {
      const words = spokenWordsIn(phrase, locale);
      if (words > 0) {
        const start = textOffset + index;
        ranges.push({ start, end: start + phrase.length, wordStart: wordOffset, wordEnd: wordOffset + words });
        wordOffset += words;
      }
    }
    textOffset += paragraph.length;
  }

  const wrapTextNode = (node: MarkdownNode): MarkdownNode[] => {
    if (node.type !== "text" || typeof node.value !== "string") return [node];
    const offset = offsets.get(node);
    if (offset === undefined) return [node];
    const value = node.value;
    const pieces: MarkdownNode[] = [];
    let cursor = 0;
    for (const range of ranges) {
      const start = Math.max(offset, range.start);
      const end = Math.min(offset + value.length, range.end);
      if (start >= end) continue;
      const localStart = start - offset;
      const localEnd = end - offset;
      if (localStart > cursor) pieces.push({ type: "text", value: value.slice(cursor, localStart) });
      pieces.push({
        type: "element",
        tagName: "film-phrase",
        properties: { "data-start": range.wordStart, "data-end": range.wordEnd },
        children: [{ type: "text", value: value.slice(localStart, localEnd) }],
      });
      cursor = localEnd;
    }
    if (cursor < value.length) pieces.push({ type: "text", value: value.slice(cursor) });
    return pieces.length ? pieces : [node];
  };
  const transform = (node: MarkdownNode): MarkdownNode[] => {
    if (node.type === "element" && node.tagName === "pre") return [node];
    if (node.type === "text") return wrapTextNode(node);
    if (node.children) node.children = node.children.flatMap(transform);
    return [node];
  };
  root.children = (root.children ?? []).flatMap(transform);
};

const FilmPhrase: React.FC<{ children?: ReactNode; "data-start"?: unknown; "data-end"?: unknown; dataStart?: unknown; dataEnd?: unknown }> = (props) => {
  const spokenWords = useContext(FilmHighlightContext);
  const start = Number(props["data-start"] ?? props.dataStart ?? 0);
  const end = Number(props["data-end"] ?? props.dataEnd ?? start);
  const state = spokenWords < 0 ? "upcoming" : spokenWords >= end ? "read" : spokenWords >= start ? "current" : "upcoming";
  return <span className={`film-caption-phrase film-caption-phrase-${state}`}>{props.children}</span>;
};

const PHRASE_COMPONENTS = {
  "film-phrase": FilmPhrase,
  strong: ({ children }: { children?: ReactNode }) => <strong>{children}</strong>,
  em: ({ children }: { children?: ReactNode }) => <em>{children}</em>,
};
const PHRASE_TAGS = { "film-phrase": ["data-start", "data-end"] };
export const FilmCopy: React.FC<{ readingId: string; text: string; elapsed: number; speechDuration: number; locale: string }> = ({ readingId, text, elapsed, speechDuration, locale }) => {
  const totalWords = useMemo(() => spokenWordsIn(readingPlainText(text), locale), [text, locale]);
  const phrasePlugins = useMemo(() => [() => markdownPhraseHighlight(locale)], [locale]);
  const narrating = speechDuration > 0 && totalWords > 0;
  const spokenWords = narrating
    ? Math.min(totalWords, Math.max(0, elapsed / speechDuration) * totalWords)
    : -1;
  return <FilmHighlightContext.Provider value={spokenWords}>
    <div className="film-caption-copy" lang={locale} aria-label={text}>
      <Streamdown
        key={readingId}
        className="film-caption-markdown"
        mode="streaming"
        rehypePlugins={phrasePlugins}
        allowedTags={PHRASE_TAGS}
        components={PHRASE_COMPONENTS}
        animated={false}
        isAnimating={false}
      >
        {text}
      </Streamdown>
    </div>
  </FilmHighlightContext.Provider>;
};
