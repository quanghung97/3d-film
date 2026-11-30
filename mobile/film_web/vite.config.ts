import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";
import { rmSync } from "node:fs";
import { fileURLToPath } from "node:url";

const fromRoot = (path: string) => fileURLToPath(new URL(path, import.meta.url));
const interactive = fromRoot("./interactive/");
const cleanFilmBuildAssets = {
  name: "clean-film-build-assets",
  apply: "build" as const,
  buildStart() {
    rmSync(fromRoot("../assets/film_web/assets"), { recursive: true, force: true });
  },
};

export default defineConfig({
  root: interactive,
  base: "./",
  publicDir: fromRoot("../assets/film_web"),
  plugins: [react(), cleanFilmBuildAssets],
  resolve: {
    alias: [
      { find: /^remotion$/, replacement: fromRoot("./interactive/src/shims/remotion.tsx") },
      { find: /^remotion-core$/, replacement: fromRoot("./node_modules/remotion/dist/esm/chunk-n0cmrtjq.mjs") },
      { find: /^@remotion\/google-fonts\/BeVietnamPro$/, replacement: fromRoot("./interactive/src/shims/font-bevietnam.ts") },
      { find: /^@remotion\/google-fonts\/JetBrainsMono$/, replacement: fromRoot("./interactive/src/shims/font-jetbrains.ts") },
    ],
    dedupe: ["react", "react-dom", "three", "@react-three/fiber"],
  },
  server: { fs: { allow: [fromRoot("./")] } },
  build: {
    outDir: fromRoot("../assets/film_web"),
    emptyOutDir: false,
    copyPublicDir: false,
    assetsInlineLimit: 0,
    chunkSizeWarningLimit: 4000,
  },
});
