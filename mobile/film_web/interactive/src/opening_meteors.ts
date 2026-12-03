export const OPENING_FPS = 24;
export const OPENING_FRAMES = 596;
export const OPENING_CHAPTER_FRAME = 466;
export const METEOR_SWEEP_FRAME = OPENING_FRAMES - 52;
export const METEOR_HOLD_FRAME = OPENING_FRAMES - 21;
export const METEOR_ZOOM_FRAME = OPENING_FRAMES - 13;

type Meteor = { x: number; y: number; speed: number; tail: number; size: number; light: number; tint: string };
const LEAD: Meteor = { x: 0.26, y: 0.47, speed: 1.04, tail: 0.31, size: 0.0075, light: 1, tint: "255,193,125" };
const tints = ["160,204,255", "218,224,255", "255,204,152"];
export const METEORS: readonly Meteor[] = [
  ...Array.from({ length: 7 }, (_, index): Meteor => ({
    x: -0.66 + index * 0.092, y: 0.54 + index * 0.046,
    speed: 1.26 + (index % 3) * 0.22, tail: 0.22 + (index % 4) * 0.052,
    size: 0.003 + (index % 4) * 0.0011, light: 0.34 + (index % 4) * 0.13,
    tint: tints[index % tints.length],
  })),
  ...Array.from({ length: 21 }, (_, index): Meteor => {
    const depth = (index * 7 % 19) / 18;
    const lane = (index * 11 % 23) / 22;
    return {
      x: 0.24 + index * 0.034, y: 0.25 + lane * 0.24 + (1 - index / 20) * 0.18,
      speed: 0.69 + depth * 0.53, tail: 0.084 + depth * 0.178,
      size: 0.0018 + depth * 0.0034, light: 0.3 + depth * 0.57, tint: tints[index % tints.length],
    };
  }), LEAD,
];

const unit = (value: number) => Math.min(1, Math.max(0, value));
const slope = 0.32;

export const meteorPhaseAt = (frame: number) => frame < METEOR_SWEEP_FRAME ? null
  : frame < METEOR_HOLD_FRAME ? "sweep" : frame < METEOR_ZOOM_FRAME ? "hold" : "zoom";

export const meteorHeadAt = (meteor: Meteor, frame: number) => {
  const travel = Math.max(0, METEOR_HOLD_FRAME - frame) * meteor.speed / OPENING_FPS;
  return { x: meteor.x + travel, y: meteor.y - travel * slope };
};

export const meteorZoomAt = (frame: number) => unit((frame - METEOR_ZOOM_FRAME) / (OPENING_FRAMES - METEOR_ZOOM_FRAME)) ** 2.15;

export const meteorViewport = (frame: number) => {
  const zoom = meteorZoomAt(frame);
  const scale = 1 + 15 * zoom;
  return { x: LEAD.x + (0.5 - LEAD.x) * (1 - zoom) / scale, y: LEAD.y + (0.5 - LEAD.y) * (1 - zoom) / scale, scale };
};

const color = (tint: string, alpha: number) => `rgba(${tint},${alpha})`;

export function drawOpeningMeteors(ctx: CanvasRenderingContext2D, width: number, height: number, frame: number) {
  ctx.clearRect(0, 0, width, height);
  const zoom = meteorZoomAt(frame);
  const view = meteorViewport(frame);
  const fadeIn = unit((frame - METEOR_SWEEP_FRAME) / 5);
  const fadeOut = unit((zoom - 0.56) / 0.44);
  ctx.save();
  ctx.translate(width / 2, height / 2);
  ctx.scale(view.scale, view.scale);
  ctx.translate(-view.x * width, -view.y * height);
  ctx.globalCompositeOperation = "lighter";
  for (const meteor of METEORS) {
    const head = meteorHeadAt(meteor, frame);
    if (head.x > 1.04 || head.x + meteor.tail < -0.04) continue;
    const x = head.x * width, y = head.y * height;
    const dx = meteor.tail * width, dy = -meteor.tail * slope * height;
    const length = Math.hypot(dx, dy);
    const radius = meteor.size * width;
    const light = meteor.light * fadeIn;
    ctx.save();
    ctx.translate(x, y);
    ctx.rotate(Math.atan2(dy, dx));
    const tail = ctx.createLinearGradient(0, 0, length, 0);
    tail.addColorStop(0, color(meteor.tint, light));
    tail.addColorStop(0.11, color(meteor.tint, light * 0.62));
    tail.addColorStop(0.54, color(meteor.tint, light * 0.18));
    tail.addColorStop(1, color(meteor.tint, 0));
    ctx.fillStyle = tail;
    ctx.beginPath();
    ctx.moveTo(-radius, 0);
    ctx.quadraticCurveTo(0, -radius * 1.4, length, 0);
    ctx.quadraticCurveTo(0, radius * 1.4, -radius, 0);
    ctx.fill();
    ctx.scale(1.45, 0.72);
    const glow = ctx.createRadialGradient(0, 0, 0, 0, 0, radius * 5);
    glow.addColorStop(0, color("255,248,228", light));
    glow.addColorStop(0.18, color(meteor.tint, light * 0.78));
    glow.addColorStop(0.56, color(meteor.tint, light * 0.14));
    glow.addColorStop(1, color(meteor.tint, 0));
    ctx.fillStyle = glow;
    ctx.fillRect(-radius * 5, -radius * 5, radius * 10, radius * 10);
    ctx.restore();
  }
  ctx.restore();
  ctx.fillStyle = color("5,6,18", fadeOut);
  ctx.fillRect(0, 0, width, height);
}
