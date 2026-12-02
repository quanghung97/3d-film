---
type: architecture-flow
name: film-tab-narration
feature: Film narration
status: implemented
subrepos: [mobile]
related:
  - ../../lib/presentation/film/film_screen.dart
  - ../../lib/presentation/film/film_asset_server.dart
  - ../../lib/presentation/film/film_narration_controller.dart
  - ../../lib/core/storage/film_opening_state.dart
  - ../../lib/core/bloc/auth/auth_bloc.dart
  - ../../lib/presentation/film/model/film_chart_payload.dart
  - ../../film_web/interactive/src/main.tsx
  - ../../film_web/interactive/src/engine.ts
  - ../../film_web/interactive/src/UI.tsx
  - ../../film_web/interactive/src/Scene.tsx
  - ../../film_web/interactive/src/content.ts
  - ../../film_web/interactive/src/project.ts
  - ../../film_web/interactive/src/NakshatraRelicRing.tsx
  - ../../film_web/src/fullfilm/ZodiacRing.tsx
  - ../../film_web/src/fullfilm/SelectionBoundaryVfx.tsx
  - ../../film_web/src/lib/astro.ts
  - ../../pubspec.yaml
last-updated: 2026-12-02
---

# Film narration

## Summary

Film serves a chart-driven React/Three.js scene in a local WebView. Flutter synthesizes the reading with the operating-system TTS engine and uses the resulting audio position to synchronize Streamdown text, camera moves, aspects, and scene animation. The first Film entry automatically plays Chart Overview with its opening and closing; the played state persists across app relaunches and is cleared on logout. Explicit **Play Film** and Chart Overview playback include the opening and closing, while other **ALL READINGS** play their middle segment.

Film currently has no video export flow or export control. Playback, TTS narration, in-app scene videos, and Firebase push notifications are independent and remain available.

## Entry points and key files

| Entry point | Symbol | Responsibility |
|---|---|---|
| [home_page_view.dart:705](../../lib/presentation/home_page_view.dart#L705) | Home `PageView` | Keeps Film as a retained Home destination and passes selected-tab activity to the screen. |
| [film_screen.dart:110](../../lib/presentation/film/film_screen.dart#L110) | `_openFilm` | Starts the bundled asset server, creates the WebView bridge, and installs the narration controller. |
| [film_screen.dart:193](../../lib/presentation/film/film_screen.dart#L193) | `_onBridgeMessage` | Routes narration and WebView lifecycle messages. |
| [film_screen.dart:343](../../lib/presentation/film/film_screen.dart#L343) | `_syncActivity` | Pauses scene rendering when Film or the app is inactive. |
| [film_asset_server.dart:26](../../lib/presentation/film/film_asset_server.dart#L26) | `start` | Serves allowlisted bundled Film assets over loopback using GET/HEAD requests. |
| [film_narration_controller.dart:56](../../lib/presentation/film/film_narration_controller.dart#L56) | `handleWebMessage` | Handles TTS preparation, playback, pause/resume, and the one-time overview state. |
| [film_narration_controller.dart:139](../../lib/presentation/film/film_narration_controller.dart#L139) | `_prepare` | Synthesizes the chart-specific narration and builds the synchronized audio timeline. |
| [film_narration_controller.dart:272](../../lib/presentation/film/film_narration_controller.dart#L272) | `_startSingleReadingPlayback` | Plays one selected reading with its existing scene timing. |
| [film_narration_controller.dart:345](../../lib/presentation/film/film_narration_controller.dart#L345) | `_sendClock` | Sends coalesced native audio position updates to the WebView. |
| [film_opening_state.dart](../../lib/core/storage/film_opening_state.dart) | `FilmOpeningState` | Persists whether the initial overview has played; auth teardown clears it on logout. |
| [UI.tsx:391](../../film_web/interactive/src/UI.tsx#L391) | `UI` | Sends the chart's reading inventory and narration text to Flutter. |
| [engine.ts:763](../../film_web/interactive/src/engine.ts#L763) | `narrationConfigForChart` | Supplies reading text and opening/closing durations to the native voice plan. |
| [engine.ts:898](../../film_web/interactive/src/engine.ts#L898) | `setNarrationClock` | Maps audio time to the active reading, progressive text, camera, and scene state. |
| [main.tsx:54](../../film_web/interactive/src/main.tsx#L54) | `AstaraFilm` bridge | Installs narration plans and receives the audio clock from Flutter. |
| [content.ts:192](../../film_web/interactive/src/content.ts#L192) | `readingsForChart` | Builds overview, ASC, planet, major Life Chapter, house, aspect, and deeper readings. |
| [Scene.tsx](../../film_web/interactive/src/Scene.tsx) | `Scene3D` | Renders the chart, planets, aspects, and selectable targets in the WebGL scene. |
| [NakshatraRelicRing.tsx](../../film_web/interactive/src/NakshatraRelicRing.tsx) | `NakshatraRelicRing` | Renders the shared 27 Nakshatra relic GLBs and focus effects. |

## Narration flow

```mermaid
sequenceDiagram
    participant Screen as FilmScreen
    participant Server as FilmAssetServer
    participant Web as Local WebView
    participant UI as Film UI
    participant Controller as FilmNarrationController
    participant TTS as System TTS
    participant Player as AudioPlayer
    participant Engine as Film reading and scene engine

    Screen->>Server: Start bundled asset server
    Server-->>Screen: Return ephemeral portrait URL
    Screen->>Web: Load page and install JavaScript bridge
    Web-->>Screen: Send ready and chartRendered
    Screen->>Web: Send chart payload
    Web->>UI: Publish chart and reading content
    UI->>Controller: narration.prepare with chart-specific text
    Controller->>TTS: Synthesize reading text
    TTS-->>Controller: Audio files
    Controller->>Controller: Decode speech and build timing plan
    Controller->>Player: Load narration audio
    Controller->>Web: Install reading timings and audio clock
    Web->>Engine: Synchronize reading, Streamdown, camera, and scene
    Engine->>Engine: Auto-play first overview only when opening is unseen

    Player-->>Controller: Audio position updates
    Controller->>Web: Update scene clock
    Web->>Engine: Advance text reveal and animation

    Screen->>Controller: Film tab or app becomes inactive
    Controller->>Player: Pause narration
    Screen->>Web: Stop inactive scene rendering
    Screen->>Controller: Film becomes active again
    Controller->>Web: Show resume state without auto-resuming
```

## Reading and activity state

```mermaid
flowchart TD
    A[Film chart becomes ready] --> B[Build chart reading inventory]
    B --> C[Flutter TTS creates narration audio]
    C --> D{Opening already played?}
    D -->|No| E[Auto-play Chart Overview with opening and closing]
    D -->|Yes| F[Show overview without auto-play]
    E --> G[Persist opening as played]
    G --> H[Audio clock drives reading, text, camera, and scene]
    F --> H
    H --> I{User chooses a reading?}
    I -->|Overview or Play Film| J[Play with opening and closing]
    I -->|Other ALL READINGS item| K[Play middle segment]
    J --> L{Film tab or app inactive?}
    K --> L
    L -->|Yes| M[Pause and stop inactive WebGL rendering]
    L -->|No| H
    M -->|Film active| N[Wait for explicit resume]
    N --> H
```

The browser and native layer exchange narration data only for playback: `narration.prepare` carries chart readings and their text; Flutter returns a timing plan and sends clock updates through `AstaraFilm`. `FilmAssetServer` only serves bundled assets with GET/HEAD; it has no frame-upload route. The native controller still uses `video_frames` to decode synthesized speech for the audio track. Its video-related package name does not provide a Film video-export feature.

Film rendering is gated by the selected Home tab and app foreground state. On tab change or backgrounding, Flutter pauses the audio clock and the WebView unmounts the WebGL canvas; returning to Film shows playback controls without restarting narration. Chart changes replace the current narration plan.

The same runtime flow serves Vedic and Western charts. `readingsForChart` uses the supplied chart data, including English major-period meanings, and Streamdown renders the Markdown while the current TTS word group is highlighted. ASC is a separate reading target with planet-like camera and playback beats. Selecting a zodiac glyph or Roman house number resolves to the same house reading. Planet focus uses bundled GLBs and highlights the associated Nakshatra relic connection points.

## Verification

The Film web bundle built successfully with `npm run build`. The iPhone 18 Pro Max iOS simulator build succeeded after running `node tool/prepare_astara_3d_manual.cjs 18453F04-0ECF-40AA-B6D4-CF720CA08C47 --mode=western`. Manual inspection confirmed that a selected reading retains SKY, REPLAY, PLAY, previous, and NEXT controls and no longer shows **Export Video**: [Film reading with export hidden](../../../.ui-workspace/film-export-disabled/app_screenshots/film-reading--export-hidden--iphone-18-pro-max--western--20261202.png).

Unit and integration tests were not run, per the user's instruction. This simulator check verifies the Film reading screen on iOS; it does not verify Android or physical-device behavior.
