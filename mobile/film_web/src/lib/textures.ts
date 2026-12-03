import { CanvasTexture, DataTexture, LinearFilter, LinearMipmapLinearFilter, SRGBColorSpace, type Texture } from "three";

const cache = new Map<string, Texture>();

const make = (key: string, w: number, h: number, draw: (c: CanvasRenderingContext2D) => void) => {
  const hit = cache.get(key);
  if (hit) return hit;
  const canvas = document.createElement("canvas");
  canvas.width = w;
  canvas.height = h;
  const ctx = canvas.getContext("2d")!;
  draw(ctx);
  const tex = new CanvasTexture(canvas);
  tex.colorSpace = SRGBColorSpace;
  cache.set(key, tex);
  return tex;
};

// Upload the alpha mask directly. Enlarged Canvas2D textures can show colored speckles in WKWebView.
const radialMask = (key: string, size: number, stops: readonly (readonly [number, number])[]) => {
  const hit = cache.get(key);
  if (hit) return hit;

  const pixels = new Uint8Array(size * size * 4).fill(255);
  const half = size / 2;
  for (let y = 0; y < size; y++) {
    for (let x = 0; x < size; x++) {
      const radius = Math.min(1, Math.hypot(x + 0.5 - half, y + 0.5 - half) / half);
      const end = Math.max(1, stops.findIndex(([offset]) => offset >= radius));
      const [from, startAlpha] = stops[end - 1];
      const [to, endAlpha] = stops[end];
      const progress = (radius - from) / (to - from);
      pixels[(y * size + x) * 4 + 3] = Math.round((startAlpha + (endAlpha - startAlpha) * progress) * 255);
    }
  }

  const texture = new DataTexture(pixels, size, size);
  texture.colorSpace = SRGBColorSpace;
  texture.magFilter = LinearFilter;
  texture.minFilter = LinearMipmapLinearFilter;
  texture.generateMipmaps = true;
  texture.needsUpdate = true;
  cache.set(key, texture);
  return texture;
};

/** Quầng sáng tròn mềm, dùng cho glow cộng sáng. */
export const glowTexture = () => radialMask("glow", 256, [[0, 1], [0.12, 0.6], [0.35, 0.16], [0.65, 0.04], [1, 0]]);

/** Planet glow with a clear center and a soft rim. */
export const planetHaloTexture = () => radialMask("planet-halo", 64, [
  [0, 0], [0.42, 0], [0.45, 0.2], [0.48, 0.9], [0.5, 1], [0.53, 0.7], [0.62, 0.48], [0.76, 0.24], [0.9, 0.1], [1, 0],
]);

/** Vòng sáng mảnh (sóng lan khi hành tinh vượng). */
export const ringTexture = () =>
  make("ring", 256, 256, (c) => {
    const g = c.createRadialGradient(128, 128, 0, 128, 128, 128);
    g.addColorStop(0, "rgba(255,255,255,0)");
    g.addColorStop(0.78, "rgba(255,255,255,0)");
    g.addColorStop(0.86, "rgba(255,255,255,0.9)");
    g.addColorStop(0.94, "rgba(255,255,255,0)");
    c.fillStyle = g;
    c.fillRect(0, 0, 256, 256);
  });

/** Vệt lóa ngang kiểu anamorphic. */
export const streakTexture = () =>
  make("streak", 512, 64, (c) => {
    const lg = c.createLinearGradient(0, 0, 512, 0);
    lg.addColorStop(0, "rgba(255,255,255,0)");
    lg.addColorStop(0.5, "rgba(255,255,255,1)");
    lg.addColorStop(1, "rgba(255,255,255,0)");
    c.fillStyle = lg;
    c.fillRect(0, 0, 512, 64);
    c.globalCompositeOperation = "destination-in";
    const vg = c.createLinearGradient(0, 0, 0, 64);
    vg.addColorStop(0, "rgba(0,0,0,0)");
    vg.addColorStop(0.5, "rgba(0,0,0,1)");
    vg.addColorStop(1, "rgba(0,0,0,0)");
    c.fillStyle = vg;
    c.fillRect(0, 0, 512, 64);
  });

/** White line-art texture for the canonical zodiac glyph paths. */
export const glyphStrokeTexture = (index: number, strokes: readonly (readonly (readonly [number, number])[])[]) =>
  make(`glyph:stroke:${index}`, 128, 128, (c) => {
    c.strokeStyle = "white";
    c.lineWidth = 7;
    c.lineCap = "round";
    c.lineJoin = "round";
    for (const stroke of strokes) {
      c.beginPath();
      stroke.forEach(([pointX, pointY], pointIndex) => {
        const x = 64 + pointX * 105;
        const y = 64 - pointY * 105;
        if (pointIndex === 0) c.moveTo(x, y);
        else c.lineTo(x, y);
      });
      c.stroke();
    }
  });

/** Nhãn chữ mono. Gọi sau khi font đã nạp xong. */
export const labelTexture = (text: string, family: string) => {
  const tex = make(`label:${family}:${text}`, 1024, 128, (c) => {
    c.fillStyle = "white";
    c.font = `500 60px "${family}"`;
    (c as CanvasRenderingContext2D & { letterSpacing: string }).letterSpacing = "6px";
    c.textAlign = "left";
    c.textBaseline = "middle";
    c.fillText(text, 8, 66);
  });
  return tex;
};
