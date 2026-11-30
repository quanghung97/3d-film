// Thiên văn tối giản cho đoạn mở phim: vị trí hành tinh theo phần tử quỹ đạo J2000 (Standish/JPL, sai số < 1°
// trong 1800–2050), giờ sao địa phương, và hướng nhìn từ Tân An. Đủ chính xác cho hình ảnh, không dùng để tính lá số.
const R = Math.PI / 180;

type El = { a: number; e: number; I: number; L: number; w: number; O: number; da: number; de: number; dI: number; dL: number; dw: number; dO: number };
// a (AU), e, I, L, ϖ (long. perihelion), Ω (long. node) tại J2000 + tốc độ / thế kỷ.
const EL: Record<string, El> = {
  mercury: { a: 0.38709927, e: 0.20563593, I: 7.00497902, L: 252.2503235, w: 77.45779628, O: 48.33076593, da: 3.7e-7, de: 1.906e-5, dI: -0.00594749, dL: 149472.67411175, dw: 0.16047689, dO: -0.12534081 },
  venus: { a: 0.72333566, e: 0.00677672, I: 3.39467605, L: 181.9790995, w: 131.60246718, O: 76.67984255, da: 3.9e-6, de: -4.107e-5, dI: -0.0007889, dL: 58517.81538729, dw: 0.00268329, dO: -0.27769418 },
  earth: { a: 1.00000261, e: 0.01671123, I: -0.00001531, L: 100.46457166, w: 102.93768193, O: 0, da: 5.62e-6, de: -4.392e-5, dI: -0.01294668, dL: 35999.37244981, dw: 0.32327364, dO: 0 },
  mars: { a: 1.52371034, e: 0.0933941, I: 1.84969142, L: -4.55343205, w: -23.94362959, O: 49.55953891, da: 1.847e-5, de: 7.882e-5, dI: -0.00813131, dL: 19140.30268499, dw: 0.44441088, dO: -0.29257343 },
  jupiter: { a: 5.20288700, e: 0.04838624, I: 1.30439695, L: 34.39644051, w: 14.72847983, O: 100.47390909, da: -1.1607e-4, de: -1.3253e-4, dI: -0.00183714, dL: 3034.74612775, dw: 0.21252668, dO: 0.20469106 },
  saturn: { a: 9.53667594, e: 0.05386179, I: 2.48599187, L: 49.95424423, w: 92.59887831, O: 113.66242448, da: -1.2506e-3, de: -5.0991e-4, dI: 0.00193609, dL: 1222.49362201, dw: -0.41897216, dO: -0.28867794 },
  uranus: { a: 19.18916464, e: 0.04725744, I: 0.77263783, L: 313.23810451, w: 170.9542763, O: 74.01692503, da: -1.9618e-3, de: -4.397e-5, dI: -0.00242939, dL: 428.48202785, dw: 0.40805281, dO: 0.04240589 },
  neptune: { a: 30.06992276, e: 0.00859048, I: 1.77004347, L: -55.12002969, w: 44.96476227, O: 131.78422574, da: 2.6291e-4, de: 5.105e-5, dI: 0.00035372, dL: 218.45945325, dw: -0.32241464, dO: -0.00508664 },
};
export const PLANETS = ["mercury", "venus", "earth", "mars", "jupiter", "saturn", "uranus", "neptune"] as const;
export type PlanetName = (typeof PLANETS)[number];

/** Vị trí nhật tâm hoàng đạo (x, y, z) AU tại ngày Julian `jd`. */
export const helio = (p: PlanetName, jd: number): [number, number, number] => {
  const T = (jd - 2451545) / 36525;
  const k = EL[p];
  const a = k.a + k.da * T;
  const e = k.e + k.de * T;
  const I = (k.I + k.dI * T) * R;
  const L = k.L + k.dL * T;
  const w = k.w + k.dw * T;
  const O = (k.O + k.dO * T) * R;
  const om = w * R - O;
  let M = ((L - w) % 360) * R;
  let E = M + e * Math.sin(M);
  for (let i = 0; i < 6; i++) E -= (E - e * Math.sin(E) - M) / (1 - e * Math.cos(E));
  const xp = a * (Math.cos(E) - e);
  const yp = a * Math.sqrt(1 - e * e) * Math.sin(E);
  const co = Math.cos(om), so = Math.sin(om), cO = Math.cos(O), sO = Math.sin(O), cI = Math.cos(I), sI = Math.sin(I);
  return [
    (co * cO - so * sO * cI) * xp + (-so * cO - co * sO * cI) * yp,
    (co * sO + so * cO * cI) * xp + (-so * sO + co * cO * cI) * yp,
    so * sI * xp + co * sI * yp,
  ];
};

/** Chu kỳ quỹ đạo (ngày). */
export const period = (p: PlanetName) => 365.25 * Math.pow(EL[p].a, 1.5);
export const semiMajor = (p: PlanetName) => EL[p].a;

/** Giờ sao địa phương (độ). */
export const lst = (jd: number, lonDeg: number) => (((280.46061837 + 360.98564736629 * (jd - 2451545) + lonDeg) % 360) + 360) % 360;

const EPS = 23.4392911 * R;
/** Xích kinh/xích vĩ (độ) → độ cao/phương vị (độ, phương vị tính từ Bắc qua Đông). */
export const altAz = (raDeg: number, decDeg: number, jd: number, lat: number, lon: number): [number, number] => {
  const H = (lst(jd, lon) - raDeg) * R;
  const f = lat * R, d = decDeg * R;
  const alt = Math.asin(Math.sin(f) * Math.sin(d) + Math.cos(f) * Math.cos(d) * Math.cos(H));
  const az = Math.atan2(-Math.sin(H) * Math.cos(d), Math.sin(d) * Math.cos(f) - Math.cos(d) * Math.sin(f) * Math.cos(H));
  return [alt / R, ((az / R) + 360) % 360];
};
/** Kinh độ hoàng đạo NHIỆT ĐỚI (độ, vĩ độ 0) → xích kinh/xích vĩ. */
export const eclToEq = (lonDeg: number, latDeg = 0): [number, number] => {
  const l = lonDeg * R, b = latDeg * R;
  const ra = Math.atan2(Math.sin(l) * Math.cos(EPS) - Math.tan(b) * Math.sin(EPS), Math.cos(l));
  const dec = Math.asin(Math.sin(b) * Math.cos(EPS) + Math.cos(b) * Math.sin(EPS) * Math.sin(l));
  return [((ra / R) + 360) % 360, dec / R];
};
/** Ayanamsa Lahiri xấp xỉ (độ) để đổi kinh độ sidereal của lá số sang nhiệt đới. */
export const ayanamsa = (jd: number) => 23.853 + ((jd - 2451545) / 365.25) * (50.29 / 3600);

/** Hướng nhìn (độ cao, phương vị) → vector cảnh: +y lên trời, −z hướng Bắc, +x hướng Đông. */
export const skyDir = (alt: number, az: number): [number, number, number] => {
  const a = alt * R, z = az * R;
  return [Math.cos(a) * Math.sin(z), Math.sin(a), -Math.cos(a) * Math.cos(z)];
};

export const dateFromJd = (jd: number) => new Date((jd - 2440587.5) * 86400000);
export const jdFromIso = (iso: string) => Date.parse(iso) / 86400000 + 2440587.5;
