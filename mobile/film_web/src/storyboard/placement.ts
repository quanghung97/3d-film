// Quy tắc lắp thiên thể vào chòm sao nakshatra — bám theo demo_3d (sky-model.js, scene.js):
// - 27 nakshatra chia đều 360°, mỗi chòm 13°20′, mỗi pada 3°20′.
// - Chỉ số chòm = floor(kinh độ sidereal / 13°20′); phân số trong chòm = phần dư / 13°20′.
// - Hình chòm sao (constellation-patterns.js) là hình minh họa truy vết từ ảnh, KHÔNG phải tọa độ sao đo đạc.
//   Trục x của hình = kinh độ: trải từ x nhỏ nhất (đầu chòm) tới x lớn nhất (cuối chòm), giống pointOnNakshatraPath.
// - Điểm neo: x = minX + phân số × (maxX − minX); y = nội suy giữa hai sao kề nhau theo x (đúng cách demo làm).
//   Hành tinh hiển thị lệch lên trên điểm neo, nối bằng chân sáng (anchor line) như demo.
// - KHÁC demo: demo tính y theo x của hình chòm sao, nhưng lại đặt x của hành tinh và thước pada theo TOÀN bề rộng
//   khung (13.7), trong khi các sao chỉ chiếm [minX, maxX]·13.7/1.8. Với chòm hẹp (Dhanishta, Revati, Ardra,
//   Mrigashira…) hành tinh trôi ra ngoài hình sao. Ở đây cả hành tinh lẫn thước pada đều trải theo [minX, maxX].
import { NAKSHATRA_PATTERNS } from "./patterns.js";

export const NAK_SPAN = 360 / 27;
export const PADA_SPAN = NAK_SPAN / 4;


type Pattern = { index: number; name: string; imageNumber: number; p: [number, number][]; e: [number, number][] };
export const PATTERNS = NAKSHATRA_PATTERNS as unknown as Pattern[];

export type Placement = {
  idx: number; name: string; frac: number; pada: number; degInNak: number;
  minX: number; maxX: number; minY: number; maxY: number; tx: number; ty: number; onEdge: boolean; edge: [number, number] | null; pattern: Pattern;
  startLon: number; endLon: number; signs: number[];
};

const fmt = (deg: number) => {
  const t = Math.floor(deg * 60 + 1e-7);
  return `${Math.floor(t / 60)}°${String(t % 60).padStart(2, "0")}′`;
};
export const degStr = fmt;

export function place(lon: number): Placement {
  const L = ((lon % 360) + 360) % 360;
  const idx = Math.min(26, Math.floor(L / NAK_SPAN));
  const degInNak = L - idx * NAK_SPAN;
  const frac = degInNak / NAK_SPAN;
  const pada = Math.min(4, Math.floor(degInNak / PADA_SPAN) + 1);
  const pattern = PATTERNS[idx];
  const xs = pattern.p.map((q) => q[0]);
  const minX = Math.min(...xs);
  const maxX = Math.max(...xs);
  const ys = pattern.p.map((q) => q[1]);
  const minY = Math.min(...ys);
  const maxY = Math.max(...ys);
  const tx = minX + frac * (maxX - minX);
  const sorted = [...pattern.p].sort((a, b) => a[0] - b[0]);
  let r = sorted.findIndex((q) => q[0] >= tx);
  if (r < 0) r = sorted.length - 1;
  else if (r === 0) r = 1;
  const a = sorted[r - 1];
  const b = sorted[r];
  const ny = a[1] + (b[1] - a[1]) * ((tx - a[0]) / Math.max(1e-6, b[0] - a[0]));
  let best: { y: number; d: number; edge: [number, number] } | null = null;
  for (const [i, j] of pattern.e) {
    const A = pattern.p[i];
    const B = pattern.p[j];
    const lo = Math.min(A[0], B[0]);
    const hi = Math.max(A[0], B[0]);
    if (hi - lo < 1e-6 || tx < lo || tx > hi) continue;
    const y = A[1] + (B[1] - A[1]) * ((tx - A[0]) / (B[0] - A[0]));
    const d = Math.abs(y - ny);
    if (!best || d < best.d) best = { y, d, edge: [i, j] };
  }
  const startLon = idx * NAK_SPAN;
  const endLon = startLon + NAK_SPAN;
  const signs = [...new Set([Math.floor(startLon / 30), Math.floor((endLon - 1e-6) / 30)])];
  return {
    idx, name: pattern.name, frac, pada, degInNak, minX, maxX, minY, maxY, tx, ty: ny, onEdge: !!best,
    edge: best ? best.edge : null, pattern, startLon, endLon, signs,
  };
}
