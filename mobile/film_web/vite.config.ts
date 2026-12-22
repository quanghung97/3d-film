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

const filmDictionary = {
  name: "film-dictionary",
  enforce: "pre" as const,
  resolveId(source: string, importer?: string) {
    if (source === "../../data/cmudict_data.json" && importer?.endsWith("/@piper-plus/g2p/src/en/cmudict.js")) {
      return "\0film-cmudict";
    }
  },
  load(id: string) {
    // The local Film asset server provides the compact English dictionary.
    // Exclude the phonemizer's optional second copy from the worker bundle.
    if (id === "\0film-cmudict") return 'throw new Error("Load the Film voice dictionary first");';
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
  worker: { format: "es", plugins: () => [filmDictionary] },
  build: {
    outDir: fromRoot("../assets/film_web"),
    emptyOutDir: false,
    copyPublicDir: false,
    assetsInlineLimit: 0,
    chunkSizeWarningLimit: 4000,
    rollupOptions: {
      input: { index: fromRoot("./interactive/index.html"), voice: fromRoot("./interactive/voice.html") },
    },
  },
});
