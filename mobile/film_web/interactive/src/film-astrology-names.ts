import { SIGN_EN, signIndex } from "../../src/lib/astro.ts";
import type { FilmLocale } from "./film-locales";

const planets = [
  "Sun", "Moon", "Mercury", "Venus", "Mars", "Jupiter", "Saturn", "Uranus", "Neptune", "Pluto", "Rahu", "Ketu", "North Node", "South Node",
] as const;
type Labels<T extends readonly string[]> = { readonly [Index in keyof T]: string };

// These labels follow the app's astrologyPlanet*, transitDetailWestern*Node and zodiacSign* strings.
const planetNames: Record<FilmLocale, Labels<typeof planets>> = {
  en: planets,
  es: ["Sol", "Luna", "Mercurio", "Venus", "Marte", "Júpiter", "Saturno", "Urano", "Neptuno", "Plutón", "Rahu", "Ketu", "Nodo norte", "Nodo sur"],
  fr: ["Soleil", "Lune", "Mercure", "Vénus", "Mars", "Jupiter", "Saturne", "Uranus", "Neptune", "Pluton", "Rahu", "Ketu", "Nœud nord", "Nœud sud"],
  ja: ["太陽", "月", "水星", "金星", "火星", "木星", "土星", "天王星", "海王星", "冥王星", "ラーフ", "ケートゥ", "ノースノード", "サウスノード"],
  ko: ["태양", "달", "수성", "금성", "화성", "목성", "토성", "천왕성", "해왕성", "명왕성", "라후", "케투", "북쪽 노드", "남쪽 노드"],
  vi: ["Mặt Trời", "Mặt Trăng", "Sao Thủy", "Sao Kim", "Sao Hỏa", "Sao Mộc", "Sao Thổ", "Sao Thiên Vương", "Sao Hải Vương", "Sao Diêm Vương", "Rahu", "Ketu", "Nút Bắc", "Nút Nam"],
  zh: ["太阳", "月亮", "水星", "金星", "火星", "木星", "土星", "天王星", "海王星", "冥王星", "罗睺", "计都", "北交点", "南交点"],
};

const signNames: Record<FilmLocale, readonly string[]> = {
  en: SIGN_EN,
  es: ["Aries", "Tauro", "Géminis", "Cáncer", "Leo", "Virgo", "Libra", "Escorpio", "Sagitario", "Capricornio", "Acuario", "Piscis"],
  fr: ["Bélier", "Taureau", "Gémeaux", "Cancer", "Lion", "Vierge", "Balance", "Scorpion", "Sagittaire", "Capricorne", "Verseau", "Poissons"],
  ja: ["牡羊座", "牡牛座", "双子座", "蟹座", "獅子座", "乙女座", "天秤座", "蠍座", "射手座", "山羊座", "水瓶座", "魚座"],
  ko: ["양자리", "황소자리", "쌍둥이자리", "게자리", "사자자리", "처녀자리", "천칭자리", "전갈자리", "사수자리", "염소자리", "물병자리", "물고기자리"],
  vi: ["Bạch Dương", "Kim Ngưu", "Song Tử", "Cự Giải", "Sư Tử", "Xử Nữ", "Thiên Bình", "Bọ Cạp", "Nhân Mã", "Ma Kết", "Bảo Bình", "Song Ngư"],
  zh: ["白羊座", "金牛座", "双子座", "巨蟹座", "狮子座", "处女座", "天秤座", "天蝎座", "射手座", "摩羯座", "水瓶座", "双鱼座"],
};

export function filmPlanetName(planet: string, locale: FilmLocale) {
  const canonical = planet.trim().toLowerCase();
  const index = planets.findIndex((name) => name.toLowerCase() === canonical);
  return index < 0 ? planet : planetNames[locale][index];
}

export function filmSignName(sign: string, locale: FilmLocale) {
  const index = signIndex(sign);
  return index === null ? sign : signNames[locale][index];
}
