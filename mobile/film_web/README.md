# Astara Film Web

This is the recovered interactive chartfilm frontend, vendored with the Remotion source modules it imports. It renders reusable 3D scenes and sound effects from the chart payload supplied by the native app. It does not include the old sample-chart film clips or voice recordings.

## Build

From this directory:

```sh
npm ci
npm run build
```

Vite writes the chart renderer's `index.html`, the lightweight `voice.html` document, and JavaScript/CSS into `../assets/film_web/`. Each production build clears only `../assets/film_web/assets/` before emitting the new hashed JS/CSS files. Static media at the bundle root is preserved and is served directly by the development server; the build does not make a second media copy. Keep `emptyOutDir` and `copyPublicDir` disabled.

Run the web app locally at `http://127.0.0.1:5175/?layout=portrait` with `npm run dev`. The page waits for a chart payload from the native app before displaying the scene.

The mobile app launches `voice.html` with an ephemeral loopback inference capability. The existing phonemizers run in that document's worker and send typed ONNX tensors to the native CPU runtime. Standalone web voice development continues to use the WASM engine.

## Upcoming Events

The retained Film WebView requests the deck through `FilmUpcomingBridge`.
The deck includes one exact Lahiri sample for the selected UTC time. The
Sky timeline loads its aligned six-hour window when movement or scrubbing
is requested. Sky shows playback and the scrubber at the bottom of the scene.
Tap the timestamp to reveal the date and body controls. Confirm a time or
press Back to return to the compact view.

Upcoming uses the Film reading layout with the topic rail and a scrollable Story
over the scene. Switching back to Sky restores the playhead and selected body.

**Play film** uses a verified scene's source milestone and the selected
Story's native audio clock. If voice synthesis fails, the same scene plays with
the text clock. `node --test test/*.test.mjs` covers interval interpolation,
panel state, stale replies, and the signed direction of scenes.

## Asset credits

The original UI credits the sky imagery to NASA/Goddard Space Flight Center Scientific Visualization Studio, Gaia DR2 to ESA/Gaia/DPAC, and planet textures to Samer_Arab_S5 under CC BY 4.0. This bundle retains reusable textures and sound effects; the old chart-specific videos and narration have been removed.

See [UPSTREAM-README.md](UPSTREAM-README.md) for the original frontend behavior and editing notes.
