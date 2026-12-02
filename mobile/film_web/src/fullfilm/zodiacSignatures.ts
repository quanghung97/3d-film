import { SVGLoader } from "three/examples/jsm/loaders/SVGLoader.js";
import aquariusSvg from "./zodiac-vectors/aquarius.svg?raw";
import ariesSvg from "./zodiac-vectors/aries.svg?raw";
import cancerSvg from "./zodiac-vectors/cancer.svg?raw";
import capricornSvg from "./zodiac-vectors/capricorn.svg?raw";
import geminiSvg from "./zodiac-vectors/gemini.svg?raw";
import leoSvg from "./zodiac-vectors/leo.svg?raw";
import libraSvg from "./zodiac-vectors/libra.svg?raw";
import piscesSvg from "./zodiac-vectors/pisces.svg?raw";
import sagittariusSvg from "./zodiac-vectors/sagittarius.svg?raw";
import scorpioSvg from "./zodiac-vectors/scorpio.svg?raw";
import taurusSvg from "./zodiac-vectors/taurus.svg?raw";
import virgoSvg from "./zodiac-vectors/virgo.svg?raw";

type GlyphPoint = readonly [number, number];

export type ZodiacSignature = {
  index: number;
  name: string;
  element: string;
  accent: string;
  strokes: readonly (readonly GlyphPoint[])[];
  nodes: readonly GlyphPoint[];
};

const svgLoader = new SVGLoader();
const signatureGeometry = (svg: string) => {
  const paths = svgLoader.parse(svg).paths.flatMap(({ subPaths }) => subPaths);
  const toGlyphPoint = ({ x, y }: { x: number; y: number }): GlyphPoint => [(x - 64) / 128, (64 - y) / 128];
  const strokes = paths.map((path) => path.getPoints(48).map(toGlyphPoint));
  const nodes = paths.flatMap((path) => path.getSpacedPoints(Math.max(2, Math.round(path.getLength() / 24))).map(toGlyphPoint));
  return { strokes, nodes };
};

export const ZODIAC_SIGNATURES: readonly ZodiacSignature[] = [
  { index: 0, name: "Aries", element: "fire", accent: "#f2ad78", ...signatureGeometry(ariesSvg) },
  { index: 1, name: "Taurus", element: "earth", accent: "#d7c087", ...signatureGeometry(taurusSvg) },
  { index: 2, name: "Gemini", element: "air", accent: "#a9d7dd", ...signatureGeometry(geminiSvg) },
  { index: 3, name: "Cancer", element: "water", accent: "#a8d2e2", ...signatureGeometry(cancerSvg) },
  { index: 4, name: "Leo", element: "fire", accent: "#f2bf74", ...signatureGeometry(leoSvg) },
  { index: 5, name: "Virgo", element: "earth", accent: "#c3d0a3", ...signatureGeometry(virgoSvg) },
  { index: 6, name: "Libra", element: "air", accent: "#d6c7a0", ...signatureGeometry(libraSvg) },
  { index: 7, name: "Scorpio", element: "water", accent: "#d58e91", ...signatureGeometry(scorpioSvg) },
  { index: 8, name: "Sagittarius", element: "fire", accent: "#e5aa78", ...signatureGeometry(sagittariusSvg) },
  { index: 9, name: "Capricorn", element: "earth", accent: "#b5c4ce", ...signatureGeometry(capricornSvg) },
  { index: 10, name: "Aquarius", element: "air", accent: "#8fd3df", ...signatureGeometry(aquariusSvg) },
  { index: 11, name: "Pisces", element: "water", accent: "#b5b7e6", ...signatureGeometry(piscesSvg) },
];
