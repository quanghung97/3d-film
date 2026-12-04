type SpellNumber = (value: string) => string;

export function spellNumbers(text: string, spell: SpellNumber, decimal: "." | ",") {
  const pattern = decimal === "," ? /-?\d+(?:,\d+)?/g : /-?\d+(?:\.\d+)?/g;
  return text.replace(pattern, value => {
    const number = value.replace(decimal, ".");
    const [integer, fraction] = number.split(".");
    const digits = integer.replace("-", "");
    if (digits.length <= 12) return spell(number);
    // Keep long identifiers readable without exceeding the converter's range.
    return [
      ...Array.from(digits, (digit, index) => spell(index === 0 && integer.startsWith("-") ? "-" + digit : digit)),
      ...(fraction === undefined ? [] : [spell(`0.${fraction}`)]),
    ].join(" ");
  });
}

const sentence = /(?:\d\.\d|[^.!?。！？…])+[.!?。！？…]*|[.!?。！？…]+/gu;

export function* speechChunks(text: string, limit: number, locale: string): Generator<string> {
  for (const match of text.matchAll(sentence)) {
    const phrase = match[0].trim();
    if (!/[\p{L}\p{N}]/u.test(phrase)) continue;
    if (phrase.length <= limit) {
      yield phrase;
      continue;
    }
    // Word segmentation keeps Chinese and Japanese text together where possible.
    const pieces = typeof Intl.Segmenter === "function"
      ? Array.from(new Intl.Segmenter(locale, { granularity: "word" }).segment(phrase), part => part.segment)
      : phrase.match(/[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}]|[^\s\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}]+|\s+/gu) ?? [];
    let chunk = "";
    for (const piece of pieces) {
      if (chunk.length + piece.length > limit && chunk.trim()) {
        yield chunk.trim();
        chunk = "";
      }
      if (piece.length > limit) {
        const characters = Array.from(piece);
        for (let i = 0; i < characters.length; i += limit) {
          yield characters.slice(i, i + limit).join("");
        }
      } else {
        chunk += piece;
      }
    }
    if (/[\p{L}\p{N}]/u.test(chunk)) yield chunk.trim();
  }
}

const cjkNames = {
  zh: { rahu: "罗睺", ketu: "计都", nakshatra: "纳克沙特拉", dasha: "达沙", astara: "阿斯塔拉" },
  ja: { rahu: "ラーフ", ketu: "ケートゥ", nakshatra: "ナクシャトラ", dasha: "ダシャー", astara: "アスターラ" },
  ko: { rahu: "라후", ketu: "케투", nakshatra: "낙샤트라", dasha: "다샤", astara: "아스타라" },
};

export function normalizeCjkText(text: string, locale: keyof typeof cjkNames) {
  const names = cjkNames[locale];
  return text.normalize("NFKC").replace(/\b(rahu|ketu|nakshatra|dasha|astara)\b/gi, name => names[name.toLowerCase() as keyof typeof names]);
}
