// Font tải bằng <link> Google Fonts trong index.html; ở đây chỉ chờ font sẵn sàng (nhãn 3D vẽ bằng canvas 2D).
const FAMILY = "Be Vietnam Pro";
export const loadFont = (_style?: string, _opts?: unknown) => ({
  fontFamily: FAMILY,
  waitUntilDone: () => Promise.all([document.fonts.load(`500 32px "${FAMILY}"`), document.fonts.load(`700 32px "${FAMILY}"`)]).then(() => undefined),
});
