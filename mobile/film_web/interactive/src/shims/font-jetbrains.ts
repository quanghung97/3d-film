import { normalFamily as FAMILY } from "../../../src/lib/fonts";
export const loadFont = (_style?: string, _opts?: unknown) => ({
  fontFamily: FAMILY,
  waitUntilDone: () => Promise.all([document.fonts.load(`400 32px "${FAMILY}"`), document.fonts.load(`500 32px "${FAMILY}"`)]).then(() => undefined),
});
