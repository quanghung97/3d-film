import { filmChapterTitles } from "./film-manifest";
// Shared, chart-driven port of the Remotion S01–S03 opening sequence.
import { memo, useEffect, useLayoutEffect, useMemo, useRef, useState } from "react";
import { useFrame, useThree } from "@react-three/fiber";
import { type Group, PerspectiveCamera, Quaternion, Texture, Vector3 } from "three";
import { Easing, interpolate, staticFile } from "remotion";
import { ascendantLongitude, bodyLongitude, signIndex } from "../../src/lib/astro";
import { Earth, localDir } from "../../src/opening/Earth";
import { SkySphere, localSkyMatrix, spaceDirOf, spaceSkyMatrix } from "../../src/opening/SkySphere";
import { NightSky, skyMarks } from "../../src/opening/NightSky";
import { Planet3D, SolarSystem, toScene } from "../../src/opening/SolarSystem";
import { ayanamsa, helio, jdFromIso } from "../../src/opening/astro";
import { glowTexture } from "../../src/lib/textures";
import { groupsForChart } from "./content";
import type { FilmChartPayload } from "./chart";
import { setCamera, type FilmCam } from "./cam";
import { H, W } from "./layout";
import { C } from "./store";
import { filmLabels, filmLocale, type FilmLocale } from "./film-locales";
import { normal, serif } from "../../src/lib/fonts";
import {
  OPENING_FPS as FPS, OPENING_FRAMES as TOTAL_FRAMES, OPENING_CHAPTER_FRAME, METEOR_SWEEP_FRAME, METEOR_HOLD_FRAME,
  drawOpeningMeteors, meteorPhaseAt, meteorViewport,
} from "./opening_meteors";

const sec = (value: number) => Math.round(value * FPS);
export const OPENING_DURATION = TOTAL_FRAMES / FPS;
export const CLOSING_DURATION = 209 / FPS;
const R = Math.PI / 180;
const clamp = { extrapolateLeft: "clamp", extrapolateRight: "clamp" } as const;
const lerp = (a: number, b: number, k: number) => a + (b - a) * k;

const OT = {
  skySweep: [sec(0.6), sec(2.4)] as const,
  ellipseMatch: [sec(1.2), sec(2.3)] as const,
  rewind: [sec(0.5), sec(3.6)] as const,
  brake: sec(3.6),
  hudIn: sec(0.3),
  diveStart: sec(4),
  moonPass: [sec(4.3), sec(5.3)] as const,
  s2: 132,
  earthFill: 132 + sec(1.2),
  flash: [132 + sec(3.2), 132 + sec(4.2)] as const,
  ground: 132 + sec(3.7),
  tiltUp: [132 + sec(4.6), 300 + sec(1.2)] as const,
  s3: 300,
  eclipticDraw: [357 - sec(0.4), 357 + sec(1.6)] as const,
  title: 357 + sec(1.8),
  data: 357 + sec(2.3),
  pan: [300, TOTAL_FRAMES] as const,
  earthVideo: [sec(3.85), 132 + sec(3.7)] as const,
  fadeOut: TOTAL_FRAMES - sec(0.8),
};
const EARTH_VIDEO_FADE = 12;
// Shared by the HTML video and the Canvas. The 3D shot remains the fallback until the video is actually playing.
let earthDiveHasFrame = false;

export type FilmOpeningAssets = { tex: Record<string, unknown>; sky: Texture };
type OpeningContext = NonNullable<FilmChartPayload["opening"]>;
type OpeningData = {
  jdBirth: number;
  jdToday: number;
  hasCoordinates: boolean;
  lat: number;
  lon: number;
  ay: number;
  earth: Vector3;
  sunDir: Vector3;
  tanan: Vector3;
  earthSpin: number;
  tananWorld: Vector3;
  gcDir: Vector3;
  spaceSky: ReturnType<typeof spaceSkyMatrix>;
  localSky: ReturnType<typeof localSkyMatrix>;
  marks: ReturnType<typeof skyMarks> | null;
};

const normalizePlanet = (value: string) => value.toLowerCase().replace(/[^a-z]/g, "");
const aliasSet = (key: string) => {
  const normalized = normalizePlanet(key);
  if (["southnode", "ketu", "descendingnode"].includes(normalized)) return new Set(["southnode", "ketu", "descendingnode"]);
  if (["northnode", "rahu", "ascendingnode"].includes(normalized)) return new Set(["northnode", "rahu", "ascendingnode"]);
  return new Set([normalized]);
};

const signLongitude = (sign: string | undefined) => {
  const index = signIndex(sign);
  return index === null ? null : index * 30 + 15;
};

const buildData = (chart: FilmChartPayload): OpeningData => {
  const opening: OpeningContext | undefined = chart.opening;
  const hasCoordinates = Number.isFinite(opening?.latitude) && Number.isFinite(opening?.longitude);
  const jdBirth = opening?.julianDay ?? 2451545;
  const today = new Date().toISOString().slice(0, 10);
  const jdToday = jdFromIso(`${today}T12:00:00Z`);
  const lat = hasCoordinates ? opening!.latitude! : 0;
  const lon = hasCoordinates ? opening!.longitude! : 0;
  const ay = chart.mode === "vedic" ? ayanamsa(jdBirth) : 0;
  const asc = ascendantLongitude(chart) ?? signLongitude(chart.ascendant?.sign) ?? 0;
  const longitude = (key: string) => {
    if (key === "ASC") return asc;
    const aliases = aliasSet(key);
    const body = chart.bodies.find((candidate) => aliases.has(normalizePlanet(candidate.id)) || aliases.has(normalizePlanet(candidate.planet)));
    if (body) return bodyLongitude(body) ?? signLongitude(body.sign) ?? 0;
    return normalizePlanet(key) === "southnode" || normalizePlanet(key) === "ketu" ? 180 : 0;
  };
  const nodeName = chart.bodies.find((body) => aliasSet("South Node").has(normalizePlanet(body.planet)))?.planet
    ?? chart.bodies.find((body) => aliasSet("North Node").has(normalizePlanet(body.planet)))?.planet
    ?? (chart.mode === "vedic" ? "Ketu" : "South Node");
  const earth = toScene(helio("earth", jdBirth));
  const sunDir = earth.clone().negate().normalize();
  const tanan = localDir(lat, lon);
  const viewDir = sunDir.clone().multiplyScalar(-1).applyAxisAngle(new Vector3(0, 1, 0), 1.45).setY(0.18).normalize();
  const earthSpin = Math.atan2(tanan.x, tanan.z) - Math.atan2(viewDir.x, viewDir.z);
  const tananWorld = tanan.clone().applyQuaternion(new Quaternion().setFromAxisAngle(new Vector3(0, 1, 0), -earthSpin)).normalize();
  const mars = helio("mars", jdBirth), earthHelio = helio("earth", jdBirth);
  const marsX = mars[0] - earthHelio[0], marsY = mars[1] - earthHelio[1], marsZ = mars[2] - earthHelio[2];
  const marsTrop: [number, number] = [((Math.atan2(marsY, marsX) / R) + 360) % 360, Math.atan2(marsZ, Math.hypot(marsX, marsY)) / R];
  const spaceSky = spaceSkyMatrix();
  return {
    jdBirth, jdToday, hasCoordinates, lat, lon, ay, earth, sunDir, tanan, earthSpin, tananWorld,
    gcDir: spaceDirOf(266.4, -28.94), spaceSky, localSky: hasCoordinates ? localSkyMatrix(jdBirth, lat, lon) : spaceSky,
    marks: hasCoordinates ? skyMarks(jdBirth, lat, lon, ay, longitude, marsTrop, nodeName) : null,
  };
};

const dataCache = new WeakMap<FilmChartPayload, OpeningData>();
const openingDataFor = (chart: FilmChartPayload) => {
  const cached = dataCache.get(chart);
  if (cached) return cached;
  const data = buildData(chart);
  dataCache.set(chart, data);
  return data;
};

const jdAt = (data: OpeningData, frame: number) => {
  const [a, b] = OT.rewind;
  const k = interpolate(frame, [a, b], [0, 1], clamp);
  const e = 1 - Math.pow(1 - Math.pow(k, 1.6), 2.4);
  const settle = frame > b ? (Math.exp(-(frame - b) / 3) * Math.sin((frame - b) * 1.1) * 2) / 1440 : 0;
  return lerp(data.jdToday, data.jdBirth, e) + settle;
};

const mixCam = (a: FilmCam, b: FilmCam, k: number): FilmCam => ({
  pos: a.pos.clone().lerp(b.pos, k),
  look: a.look.clone().lerp(b.look, k),
  fov: lerp(a.fov, b.fov, k),
});

const spaceCamera = (data: OpeningData, frame: number): FilmCam => {
  const wide: FilmCam = { pos: new Vector3(0, 30, 52).applyAxisAngle(new Vector3(0, 1, 0), -0.4), look: new Vector3(0, -1, 0), fov: 40 };
  const far: FilmCam = { pos: new Vector3(0, 68, 128).applyAxisAngle(new Vector3(0, 1, 0), -0.4), look: new Vector3(0, -6, 0), fov: 44 };
  if (frame < OT.diveStart) {
    const k = interpolate(frame, [0, OT.diveStart], [0, 1], { ...clamp, easing: Easing.out(Easing.cubic) });
    const cam = mixCam(far, wide, k);
    cam.pos.applyAxisAngle(new Vector3(0, 1, 0), -0.25 * k);
    const toSystem = cam.look.clone().sub(cam.pos).normalize();
    const sweep = interpolate(frame, OT.skySweep, [0, 1], { ...clamp, easing: Easing.inOut(Easing.cubic) });
    const direction = data.gcDir.clone().lerp(toSystem, sweep).normalize();
    cam.look = cam.pos.clone().addScaledVector(direction, 60);
    cam.fov = lerp(52, cam.fov, sweep);
    return cam;
  }

  const wideEnd = spaceCamera(data, OT.diveStart - 1);
  const earth = data.earth.clone();
  const near: FilmCam = {
    pos: earth.clone().addScaledVector(data.sunDir.clone().multiplyScalar(-1).applyAxisAngle(new Vector3(0, 1, 0), 1.45).setY(0.18).normalize(), 5 * 4.2).add(new Vector3(0, 3, 0)),
    look: earth.clone(), fov: 40,
  };
  const skim: FilmCam = {
    pos: earth.clone().addScaledVector(data.tananWorld, 5 * 1.55).add(new Vector3(0, 4.5, 0)),
    look: earth.clone().addScaledVector(data.tananWorld, 5 * 0.55).add(new Vector3(0, -1.5, 0)),
    fov: 42,
  };
  if (frame < OT.earthFill) {
    const k = interpolate(frame, [OT.diveStart, OT.earthFill], [0, 1], { ...clamp, easing: Easing.bezier(0.6, 0, 0.3, 1) });
    return mixCam(wideEnd, near, k);
  }
  const k = interpolate(frame, [OT.earthFill, OT.flash[1]], [0, 1], { ...clamp, easing: Easing.inOut(Easing.cubic) });
  return mixCam(near, skim, k);
};

const groundCamera = (frame: number): FilmCam => {
  const tilt = interpolate(frame, OT.tiltUp, [2, 26], { ...clamp, easing: Easing.inOut(Easing.sin) });
  const pan = interpolate(frame, OT.pan, [0, 34], { ...clamp, easing: Easing.inOut(Easing.sin) });
  const drift = interpolate(frame, [OT.ground, OT.tiltUp[0]], [0.4, 0], clamp);
  const az = (105 + pan) * R, alt = tilt * R;
  const look = new Vector3(Math.cos(alt) * Math.sin(az), Math.sin(alt), -Math.cos(alt) * Math.cos(az)).multiplyScalar(100);
  return { pos: new Vector3(0, drift, 0), look, fov: interpolate(frame, [OT.ground, OT.tiltUp[1]], [48, 62], clamp) };
};

const cameraAt = (data: OpeningData, elapsed: number) => {
  const frame = Math.max(0, Math.min(TOTAL_FRAMES, elapsed * FPS));
  return frame < OT.ground ? spaceCamera(data, frame) : groundCamera(Math.min(frame, METEOR_HOLD_FRAME));
};

/** The original 24 fps opening camera path, available to the host scene if it needs projection. */
export const openingCamera = (chart: FilmChartPayload, elapsed: number) => cameraAt(openingDataFor(chart), elapsed);

const MoonPass: React.FC<{ data: OpeningData; frame: number; tex: Record<string, unknown> }> = ({ data, frame, tex }) => {
  const progress = interpolate(frame, OT.moonPass, [0, 1], clamp);
  const cam = spaceCamera(data, frame);
  const forward = data.earth.clone().sub(cam.pos).normalize();
  const right = new Vector3().crossVectors(forward, new Vector3(0, 1, 0)).normalize();
  const position = cam.pos.clone().addScaledVector(forward, 7).addScaledVector(right, lerp(5.5, -6.5, progress)).add(new Vector3(0, lerp(-1.4, -0.6, progress), 0));
  return <Planet3D name="moon" pos={position} spin={(frame / FPS) * 0.2} scale={2.4} tex={tex} />;
};

const SpaceScene = memo(function SpaceScene({ data, frame, assets }: { data: OpeningData; frame: number; assets: FilmOpeningAssets }) {
  const time = frame / FPS;
  const jd = jdAt(data, frame);
  const djd = jdAt(data, frame + 1) - jd;
  const skyExposure = interpolate(frame, [0, OT.skySweep[1], OT.diveStart, OT.earthFill], [1.25, 0.55, 0.55, 0.4], clamp);
  const appear = interpolate(frame, OT.ellipseMatch, [0, 1], { ...clamp, easing: Easing.out(Easing.back(1.4)) });
  const orbitOpacity = interpolate(frame, [OT.ellipseMatch[0], OT.ellipseMatch[1], OT.diveStart, OT.earthFill], [0, 0.4, 0.4, 0], clamp);
  const earthPosition = toScene(helio("earth", jd));
  const earthRadius = frame < OT.diveStart
    ? Math.max(0.001, 0.6 * appear)
    : interpolate(frame, [OT.diveStart, OT.earthFill - 4], [0.6, 5], { ...clamp, easing: Easing.in(Easing.quad) });
  const otherPlanets = interpolate(frame, [OT.diveStart, OT.diveStart + 14], [1, 0], { ...clamp, easing: Easing.in(Easing.quad) });
  const atmosphere = interpolate(frame, OT.flash, [1, 4], clamp);
  return <>
    <SkySphere tex={assets.sky} matrix={data.spaceSky} exposure={skyExposure} />
    <SolarSystem jd={jd} djd={djd} orbitEpoch={data.jdBirth} orbitOpacity={orbitOpacity} spinT={time} tex={assets.tex} appear={appear} skipEarth others={otherPlanets} />
    <Earth pos={earthPosition} r={earthRadius} spinY={-data.earthSpin + (frame - OT.earthFill) * 0.0004} tex={assets.tex.earth} t={time} atmoBoost={atmosphere} sun={new Vector3()} />
    {frame >= OT.moonPass[0] - 2 && frame <= OT.moonPass[1] + 2 && <MoonPass data={data} frame={frame} tex={assets.tex} />}
  </>;
});

const SkyScene: React.FC<{ data: OpeningData; frame: number; assets: FilmOpeningAssets }> = ({ data, frame, assets }) => {
  const time = frame / FPS;
  const draw = interpolate(frame, OT.eclipticDraw, [0, 1], { ...clamp, easing: Easing.inOut(Easing.cubic) });
  const marsGlow = interpolate(frame, [OT.eclipticDraw[0] + 20, OT.eclipticDraw[0] + 34], [0, 1], clamp);
  const ketuGlow = interpolate(frame, [OT.eclipticDraw[1] - 6, OT.eclipticDraw[1] + 10], [0, 1], clamp);
  const opacity = interpolate(frame, [OT.ground, OT.ground + 10, OT.fadeOut, TOTAL_FRAMES], [0, 1, 1, 0], clamp);
  if (!data.hasCoordinates || !data.marks) return <SkySphere tex={assets.sky} matrix={data.spaceSky} exposure={1.05} opacity={opacity} />;
  return <>
    <SkySphere tex={assets.sky} matrix={data.localSky} horizon exposure={1.05} opacity={opacity} />
    <NightSky jd={data.jdBirth} lat={data.lat} lon={data.lon} t={time} marks={data.marks} draw={draw} marsGlow={marsGlow} ketuGlow={ketuGlow} op={opacity} marksOnly />
  </>;
};

/** Three.js layer; mounted last in the Canvas for the opening beat so this shot path owns the camera. */
export const FilmOpeningScene: React.FC<{ chart: FilmChartPayload; elapsed: number; assets: FilmOpeningAssets; active: boolean }> = ({ chart, elapsed, assets, active }) => {
  const data = useMemo(() => openingDataFor(chart), [chart]);
  const frame = Math.max(0, Math.min(TOTAL_FRAMES, elapsed * FPS));
  const camera = useThree((state) => state.camera) as PerspectiveCamera;
  const gl = useThree((state) => state.gl);
  const group = useRef<Group>(null);
  const spacePhase = frame < OT.ground;
  useEffect(() => {
    if (spacePhase) return () => (assets.tex.earth as Texture).dispose();
  }, [spacePhase, assets]);
  useEffect(() => {
    if (!group.current || active) return;
    gl.initTexture(assets.tex.earth as Texture);
    // Upload the opening's surface and start linking shaders while Your Sky is still displayed.
    void gl.compileAsync(group.current, camera).catch(() => {});
  }, [camera, gl, assets, active]);
  useLayoutEffect(() => {
    if (active) return () => camera.clearViewOffset();
  }, [camera, active]);
  useFrame(({ size }) => {
    if (!active) return;
    setCamera(camera, cameraAt(data, elapsed));
    const view = meteorViewport(frame);
    if (view.scale > 1) {
      const width = size.width / view.scale, height = size.height / view.scale;
      camera.setViewOffset(size.width, size.height, view.x * size.width - width / 2, view.y * size.height - height / 2, width, height);
    } else if (camera.view?.enabled) camera.clearViewOffset();
  });
  const covered = earthDiveHasFrame && frame >= OT.earthVideo[0] + EARTH_VIDEO_FADE && frame < OT.earthVideo[1];
  return <group ref={group} visible={active && !covered}>
    {spacePhase
      ? <SpaceScene data={data} frame={covered ? OT.earthVideo[0] + EARTH_VIDEO_FADE : frame} assets={assets} />
      : <SkyScene data={data} frame={frame} assets={assets} />}
  </group>;
};

/** Shot 32 ClosingSky camera drift and verified local Gaia sky, with a shared all-sky fallback. */
export const FilmClosingScene: React.FC<{ chart: FilmChartPayload; elapsed: number; assets: FilmOpeningAssets }> = ({ chart, elapsed, assets }) => {
  const data = useMemo(() => openingDataFor(chart), [chart]);
  const progress = C.reduced ? 1 : interpolate(elapsed * FPS, [0, CLOSING_DURATION * FPS], [0, 1], clamp);
  const azimuth = (137 + progress * 10) * R;
  const altitude = (27 + progress * 12) * R;
  const cam: FilmCam = {
    pos: new Vector3(),
    look: new Vector3(Math.sin(azimuth) * Math.cos(altitude), Math.sin(altitude), -Math.cos(azimuth) * Math.cos(altitude)).multiplyScalar(100),
    fov: 62 - progress * 7,
  };
  useFrame((state) => setCamera(state.camera as PerspectiveCamera, cam));
  return <SkySphere tex={assets.sky} matrix={data.hasCoordinates ? data.localSky : data.spaceSky} exposure={0.65} horizon={data.hasCoordinates} />;
};

const openingClock = (timezone: string) => {
  try {
    return new Intl.DateTimeFormat("en-GB", {
      timeZone: timezone, day: "2-digit", month: "2-digit", year: "numeric", hour: "2-digit", minute: "2-digit", hourCycle: "h23", timeZoneName: "short",
    });
  } catch {
    return null;
  }
};

const birthClock = (data: OpeningData, frame: number, format: Intl.DateTimeFormat | null) => {
  if (!format) return null;
  const parts = format.formatToParts(new Date((jdAt(data, frame) - 2440587.5) * 86400000));
  const part = (name: Intl.DateTimeFormatPartTypes) => parts.find((item) => item.type === name)?.value ?? "";
  return { date: `${part("day")}.${part("month")}.${part("year")}`, time: `${part("hour")}:${part("minute")}`, zone: part("timeZoneName") };
};

const coordinate = (value: number, positive: string, negative: string) => `${Math.abs(value).toFixed(2)}° ${value < 0 ? negative : positive}`;

const openingCopy: Record<FilmLocale, readonly [string, string, string, string, string, string, string, string]> = {
  en: ["A sky of your own", "A chart of the sky", "Planetary placements", "In this film", "Birth coordinates", "Birth time verified · location unknown", "Generic solar system · birth time unverified", "Birth moment"],
  es: ["Un cielo propio", "Un mapa del cielo", "Posiciones planetarias", "En esta película", "Coordenadas de nacimiento", "Hora de nacimiento verificada · lugar desconocido", "Sistema solar genérico · hora no verificada", "Momento del nacimiento"],
  fr: ["Votre propre ciel", "Une carte du ciel", "Positions planétaires", "Dans ce film", "Coordonnées de naissance", "Heure de naissance vérifiée · lieu inconnu", "Système solaire générique · heure non vérifiée", "Moment de la naissance"],
  ja: ["あなただけの空", "空の地図", "惑星の配置", "このフィルムの内容", "出生地の座標", "出生時刻確認済み・場所不明", "一般的な太陽系・出生時刻未確認", "出生の瞬間"],
  ko: ["당신만의 하늘", "하늘의 지도", "행성 배치", "이 영상에서는", "출생지 좌표", "출생 시간 확인됨 · 출생지 미상", "일반 태양계 · 출생 시간 미확인", "태어난 순간"],
  vi: ["Bầu trời của riêng bạn", "Bản đồ bầu trời", "Vị trí hành tinh", "Trong phim", "Tọa độ nơi sinh", "Đã xác minh giờ sinh · chưa rõ nơi sinh", "Hệ Mặt Trời tham chiếu · chưa xác minh giờ sinh", "Khoảnh khắc chào đời"],
  zh: ["属于你的天空", "一幅星空图", "行星位置", "本片内容", "出生地点坐标", "出生时间已验证 · 地点未知", "通用太阳系 · 出生时间未验证", "出生时刻"],
};

const Flash: React.FC<{ frame: number }> = ({ frame }) => {
  const [start, end] = OT.flash;
  const middle = (start + end) / 2;
  const strength = interpolate(frame, [start, middle, end], [0, 1, 0], clamp);
  if (strength <= 0) return null;
  const rings = [0.18, 0.32, 0.5, 0.74];
  return <div style={{ position: "absolute", inset: 0, pointerEvents: "none", zIndex: 3 }}>
    <div className="film-opening-flash-glow" style={{ position: "absolute", inset: 0, background: `radial-gradient(circle at 58% 62%, rgba(190,225,255,.95) 0%, rgba(90,150,255,.55) 28%, rgba(20,40,110,.25) 60%, rgba(0,0,0,0) 85%)`, opacity: strength, willChange: "opacity" }} />
    {rings.map((radius, index) => <div key={radius} style={{ position: "absolute", left: `${58 - radius * 50}%`, top: `${62 - radius * 50 * 1.78}%`, width: `${radius * 100}%`, height: `${radius * 100 * 1.78}%`, borderRadius: "50%", border: `${2 + index}px solid rgba(160,205,255,${0.35 * (1 - index * 0.18)})`, filter: "blur(1px)", opacity: strength, willChange: "opacity" }} />)}
    <div style={{ position: "absolute", left: 0, right: 0, top: "61%", height: 6, background: `linear-gradient(90deg, rgba(120,180,255,0) 0%, rgba(200,230,255,.8) 50%, rgba(120,180,255,0) 100%)`, filter: "blur(2px)", opacity: strength, willChange: "opacity" }} />
    <div style={{ position: "absolute", inset: 0, background: "rgb(235,245,255)", opacity: Math.pow(strength, 3) * 0.9, willChange: "opacity" }} />
  </div>;
};

const EarthDive: React.FC<{ elapsed: number; active: boolean }> = ({ elapsed, active }) => {
  const video = useRef<HTMLVideoElement>(null);
  const [hasFrame, setHasFrame] = useState(false);
  const frame = elapsed * FPS;
  const inShot = active && frame >= OT.earthVideo[0] && frame < OT.earthVideo[1];
  const playing = inShot && C.appActive && !C.playbackPaused;
  const beforeCut = frame < OT.earthVideo[1];
  useEffect(() => {
    const element = video.current;
    if (!element) return;
    element.src = staticFile("video/earth-dive.mp4");
    element.playbackRate = 0.98;
    return () => {
      earthDiveHasFrame = false;
      element.pause();
      element.removeAttribute("src");
      element.load();
    };
  }, [beforeCut]);
  useEffect(() => {
    const element = video.current;
    if (!element || !inShot) return;
    const offset = elapsed - OT.earthVideo[0] / FPS;
    // The ordinary cut starts at the decoded first frame, without a seek.
    if (offset > 0.15) element.currentTime = offset * element.playbackRate;
  }, [inShot]);
  useEffect(() => {
    const element = video.current;
    if (!element) return;
    if (playing) void element.play().catch(() => {});
    else element.pause();
  }, [playing]);
  if (!beforeCut) return null;
  const progress = Math.max(0, (frame - OT.earthVideo[0]) / (OT.earthVideo[1] - OT.earthVideo[0]));
  const opacity = hasFrame ? interpolate(frame, [OT.earthVideo[0], OT.earthVideo[0] + EARTH_VIDEO_FADE], [0, 1], clamp) : 0;
  return <video ref={video} muted playsInline preload="auto" aria-hidden="true"
    onPlaying={() => { earthDiveHasFrame = true; setHasFrame(true); }}
    onError={() => { earthDiveHasFrame = false; setHasFrame(false); }}
    style={{ position: "absolute", inset: 0, zIndex: 1, width: "100%", height: "100%", objectFit: "cover", opacity, transform: `scale(${1 + 0.12 * progress * progress})` }} />;
};

type OpeningClock = ReturnType<typeof birthClock>;
const Hud: React.FC<{ chart: FilmChartPayload; clock: OpeningClock; frame: number }> = ({ chart, clock, frame }) => {
  const opacity = interpolate(frame, [OT.hudIn, OT.hudIn + 10], [0, 1], clamp);
  const shake = frame > OT.brake && frame < OT.brake + 8 ? Math.sin((frame - OT.brake) * 2.4) * (8 - (frame - OT.brake)) * 0.6 : 0;
  const [, , , , coordinates, verified, unverified, birthMoment] = openingCopy[filmLocale(chart.locale)];
  const place = chart.opening?.latitude !== undefined && chart.opening.longitude !== undefined
    ? `${coordinates} · ${coordinate(chart.opening.latitude, "N", "S")} ${coordinate(chart.opening.longitude, "E", "W")}`
    : chart.opening ? verified : unverified;
  const dateLine = clock ? `${frame >= OT.brake ? `${birthMoment} · ` : ""}${clock.date}   ${clock.time}   ${clock.zone}${frame < OT.brake && frame > OT.rewind[0] ? "   ⟲" : ""}` : filmLabels(chart.locale).chartMode[chart.mode];
  return <div style={{ position: "absolute", left: "6%", top: "4%", zIndex: 4, fontFamily: normal.fontFamily, fontSize: "clamp(11px, 2.5vw, 24px)", letterSpacing: "0.1em", lineHeight: 1.65, color: "rgba(214,224,255,0.72)", opacity, transform: `translateX(${shake}px)` }}>
    <div>{place}</div>
    <div>{dateLine}</div>
  </div>;
};

const BigClock: React.FC<{ clock: OpeningClock; frame: number }> = ({ clock, frame }) => {
  if (!clock) return null;
  const opacity = interpolate(frame, [OT.rewind[0], OT.rewind[0] + 8, OT.diveStart, OT.diveStart + 14], [0, 1, 1, 0], clamp);
  if (opacity <= 0) return null;
  const stopped = frame >= OT.brake;
  const pulse = stopped ? 1 + 0.06 * Math.exp(-(frame - OT.brake) / 4) : 1;
  return <div style={{ position: "absolute", left: 0, right: 0, bottom: "12%", zIndex: 4, textAlign: "center", opacity, transform: `scale(${pulse})`, fontFamily: normal.fontFamily, fontSize: "clamp(22px, 7vw, 66px)", letterSpacing: "0.1em", color: stopped ? "#ffe2c4" : "rgba(220,230,255,0.88)", textShadow: "0 0 24px rgba(120,160,255,0.5)" }}>
    {clock.date}&nbsp;&nbsp;{clock.time}
  </div>;
};

const Caption: React.FC<{ chart: FilmChartPayload; frame: number }> = ({ chart, frame }) => {
  if (frame >= OPENING_CHAPTER_FRAME) return null;
  const data = openingDataFor(chart);
  const titleOpacity = interpolate(frame, [OT.title, OT.title + 14], [0, 1], { ...clamp, easing: Easing.out(Easing.cubic) });
  const dataOpacity = interpolate(frame, [OT.data, OT.data + 12], [0, 1], clamp);
  const out = interpolate(frame, [OPENING_CHAPTER_FRAME - 10, OPENING_CHAPTER_FRAME], [1, 0], clamp);
  const [ownSky, skyChart, placements] = openingCopy[filmLocale(chart.locale)];
  const title = data.hasCoordinates ? ownSky : skyChart;
  const subtitle = `${chart.bodies.length} · ${placements} · ${filmLabels(chart.locale).chartMode[chart.mode]}`;
  return <div style={{ position: "absolute", inset: 0, zIndex: 4, pointerEvents: "none", opacity: out }}>
    <div style={{ position: "absolute", left: "6%", right: "6%", top: "35%", textAlign: "center", opacity: titleOpacity, transform: `translateY(${(1 - titleOpacity) * 16}px)`, filter: `blur(${(1 - titleOpacity) * 5}px)` }}>
      <div style={{ fontFamily: serif.fontFamily, fontWeight: 700, fontSize: "clamp(32px, 8vw, 72px)", color: "rgba(255,255,255,0.96)", textShadow: "0 2px 22px rgba(3,5,14,0.9)" }}>{title}</div>
      <div style={{ marginTop: "2.5%", fontFamily: normal.fontFamily, fontSize: "clamp(13px, 3vw, 26px)", letterSpacing: "0.08em", color: "rgba(200,215,255,0.76)", opacity: dataOpacity }}>{subtitle}</div>
    </div>
  </div>;
};

const TableOfContents: React.FC<{ chart: FilmChartPayload; frame: number }> = ({ chart, frame }) => {
  const items = useMemo(() => chart.film ? filmChapterTitles(chart.film) : groupsForChart(chart).map((group) => group.title), [chart]);
  if (frame < OPENING_CHAPTER_FRAME || frame >= METEOR_SWEEP_FRAME + 8) return null;
  if (!items.length) return null;
  const opacity = interpolate(frame, [METEOR_SWEEP_FRAME - 8, METEOR_SWEEP_FRAME + 8], [1, 0], clamp);
  const head = interpolate(frame, [OPENING_CHAPTER_FRAME, OPENING_CHAPTER_FRAME + 10], [0, 1], { ...clamp, easing: Easing.out(Easing.cubic) });
  const font = serif.fontFamily;
  return <div style={{ position: "absolute", inset: 0, zIndex: 5, opacity, pointerEvents: "none" }}>
    <div style={{ position: "absolute", inset: 0, background: "radial-gradient(ellipse 70% 55% at 50% 52%, rgba(2,3,10,.72) 0%, rgba(2,3,10,.45) 55%, rgba(2,3,10,0) 100%)", opacity: head, willChange: "opacity" }} />
    <div style={{ position: "absolute", left: "7%", right: "7%", top: "20%", display: "flex", flexDirection: "column", alignItems: "center" }}>
      <div style={{ fontFamily: normal.fontFamily, fontSize: "clamp(14px, 3vw, 30px)", letterSpacing: "0.25em", color: "rgba(255,226,190,0.96)", opacity: head, marginBottom: "4%", transform: `translateY(${(1 - head) * 12}px)` }}>{openingCopy[filmLocale(chart.locale)][3].toLocaleUpperCase(chart.locale)}</div>
      <div style={{ width: "100%" }}>
        {items.map((item, index) => {
          const start = OPENING_CHAPTER_FRAME + 8 + index * 9;
          const reveal = interpolate(frame, [start, start + 12], [0, 1], { ...clamp, easing: Easing.out(Easing.cubic) });
          const sweep = interpolate(frame, [start, start + 18], [0, 1], clamp);
          return <div key={`${item}-${index}`} style={{ position: "relative", display: "flex", alignItems: "center", gap: "4%", height: "clamp(58px, 8.2vh, 116px)", opacity: reveal, transform: `translateX(${(1 - reveal) * -60}px)` }}>
            <span style={{ flex: "0 0 18%", fontFamily: font, fontWeight: 700, fontSize: "clamp(34px, 7.8vw, 84px)", color: "#ffd9a8", textShadow: "0 0 34px rgba(255,180,110,0.75)" }}>{String(index + 1).padStart(2, "0")}</span>
            <span style={{ fontFamily: font, fontWeight: 700, fontSize: "clamp(22px, 6vw, 64px)", color: "#ffffff", textShadow: "0 2px 26px rgba(3,5,14,1), 0 0 2px rgba(3,5,14,1)" }}>{item}</span>
            <div style={{ position: "absolute", left: 0, right: 0, bottom: 6, height: 2, overflow: "hidden", background: "rgba(255,210,160,.18)" }}>
              <div style={{ height: "100%", background: "linear-gradient(90deg, transparent 48%, rgb(255,236,210) 50%, transparent 53%)", transform: `translateX(${sweep * 100 - 50}%)` }} />
            </div>
          </div>;
        })}
      </div>
    </div>
  </div>;
};

const OpeningMeteors: React.FC<{ frame: number }> = ({ frame }) => {
  const canvas = useRef<HTMLCanvasElement>(null);
  const phase = meteorPhaseAt(frame);
  useLayoutEffect(() => {
    const element = canvas.current;
    const context = element?.getContext("2d");
    if (element && context) drawOpeningMeteors(context, element.width, element.height, frame);
  }, [frame]);
  if (!phase) return null;
  return <canvas ref={canvas} width={W / 2} height={H / 2} aria-hidden="true" data-opening-meteors={phase}
    style={{ position: "absolute", inset: 0, width: "100%", height: "100%", zIndex: 6, pointerEvents: "none" }} />;
};

/** DOM layer for the shared opening: reused birth metadata and reading sections for every chart. */
export const FilmOpeningOverlay: React.FC<{ chart: FilmChartPayload; elapsed: number; active: boolean }> = ({ chart, elapsed, active }) => {
  const data = useMemo(() => openingDataFor(chart), [chart]);
  const format = useMemo(() => chart.opening ? openingClock(chart.opening.timezone) : null, [chart.opening]);
  const frame = Math.max(0, Math.min(TOTAL_FRAMES, elapsed * FPS));
  const clockFrame = Math.min(frame, OT.brake);
  const clock = useMemo(() => birthClock(data, clockFrame, format), [data, clockFrame, format]);
  const vignette = interpolate(frame, [OT.ground, OT.ground + 20], [0.55, 0.35], clamp);
  return <div style={{ position: "absolute", inset: 0, overflow: "hidden", pointerEvents: "none" }}>
    <EarthDive elapsed={elapsed} active={active} />
    {active && <>
      <div style={{ position: "absolute", inset: 0, zIndex: 2, background: "radial-gradient(ellipse at center, rgba(2,3,10,0) 52%, rgb(2,3,10) 100%)", opacity: vignette, willChange: "opacity" }} />
      <Flash frame={frame} />
      <Hud chart={chart} clock={clock} frame={frame} />
      <BigClock clock={clock} frame={frame} />
      <Caption chart={chart} frame={frame} />
      <TableOfContents chart={chart} frame={frame} />
      {!C.reduced && <OpeningMeteors frame={frame} />}
    </>}
  </div>;
};
