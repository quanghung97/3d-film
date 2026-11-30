const FAMILY = "JetBrains Mono";
export const loadFont = (_style?: string, _opts?: unknown) => ({
  fontFamily: FAMILY,
  waitUntilDone: () => Promise.all([document.fonts.load(`400 32px "${FAMILY}"`), document.fonts.load(`500 32px "${FAMILY}"`)]).then(() => undefined),
});
