// Remotion font requests use the matching app-bundled font served by the Film WebView.
const FAMILY = "Lora";
export const loadFont = (_style?: string, _opts?: unknown) => ({
  fontFamily: FAMILY,
  waitUntilDone: () => Promise.all([document.fonts.load(`500 32px "${FAMILY}"`), document.fonts.load(`700 32px "${FAMILY}"`)]).then(() => undefined),
});
