---
type: architecture-flow
name: film-tab-narration-export
feature: Film narration and video export
status: implemented
subrepos: [mobile]
related:
  - ../../lib/presentation/film/film_screen.dart
  - ../../lib/presentation/film/film_asset_server.dart
  - ../../lib/presentation/film/film_narration_export.dart
  - ../../film_web/interactive/src/main.tsx
  - ../../film_web/interactive/src/engine.ts
  - ../../film_web/interactive/src/UI.tsx
  - ../../film_web/interactive/src/Scene.tsx
last-updated: 2026-12-01
---

# Film narration and video export

## Summary

Film uses the operating system voice to read chart content while the WebView advances the matching text, camera cues, aspects, and 3D scene. From a selected item in **ALL READINGS**, the viewer can export that reading as a standalone portrait video. Flutter synthesizes only its text, captures its deterministic scene, joins the speech with a short trailing pause, saves the MP4 to Photos/Gallery, and posts a completion notification when allowed.

## Entry points and key files

| Entry point | Symbol | Responsibility |
|---|---|---|
| [home_page_view.dart:705](../../lib/presentation/home_page_view.dart#L705) | `PageView` | Keeps Home destinations in one page view; an active export survives navigation to another destination. |
| [film_screen.dart:95](../../lib/presentation/film/film_screen.dart#L95) | `_openFilm` | Starts the bundled Film server and creates the narration/export coordinator. |
| [film_screen.dart:178](../../lib/presentation/film/film_screen.dart#L178) | `_onBridgeMessage` | Routes WebView channel messages to the native coordinator. |
| [film_narration_export.dart:71](../../lib/presentation/film/film_narration_export.dart#L71) | `handleWebMessage` | Dispatches preparation, playback, lifecycle, and export messages. |
| [film_narration_export.dart:154](../../lib/presentation/film/film_narration_export.dart#L154) | `_prepare` | Builds the playback audio/timing plan and catalogs all exportable readings. |
| [film_narration_export.dart:293](../../lib/presentation/film/film_narration_export.dart#L293) | `_startExport` | Synthesizes the selected reading and starts the native MP4 writer. |
| [film_asset_server.dart:127](../../lib/presentation/film/film_asset_server.dart#L127) | `beginExport` | Opens the token-scoped loopback route for frame uploads. |
| [main.tsx:120](../../film_web/interactive/src/main.tsx#L120) | `capture` | Renders each reading timestamp, captures the WebView viewport, and uploads JPEG frames. |
| [engine.ts:789](../../film_web/interactive/src/engine.ts#L789) | `setFilmReadingTimeForExport` | Sets the selected reading and deterministic scene state for each frame. |
| [UI.tsx:171](../../film_web/interactive/src/UI.tsx#L171) | `ExportButton` | Starts export from the currently selected reading panel. |
| [UI.tsx:177](../../film_web/interactive/src/UI.tsx#L177) | `ExportStatus` | Shows render progress and the cancel action. |
| [Scene.tsx](../../film_web/interactive/src/Scene.tsx) | `Scene3D` | Renders the chart and planet models used by reading scenes. |

## Runtime flow

```mermaid
sequenceDiagram
    actor Viewer
    participant UI as Film Web UI
    participant Native as Flutter coordinator
    participant TTS as System speech engine
    participant Player as Native audio player
    participant Server as Loopback frame server
    participant Writer as Native MP4 writer
    participant Gallery as Photos/Gallery
    participant Notice as Local notification

    Native->>UI: Send chart and locale
    UI-->>Native: narration.prepare with playback readings and export catalog
    loop Each playback reading
        Native->>TTS: Synthesize text for Film playback
        TTS-->>Native: Speech audio
    end
    Native->>Native: Build playback audio and reading timing plan
    Native->>Player: Load narration audio
    Native->>UI: Install timings and start Film playback
    Player-->>Native: Audio position updates
    Native->>UI: Update reading, Streamdown text, camera, and scene

    Viewer->>UI: Choose Export Video in a selected ALL READINGS item
    UI->>Native: export.request with readingId
    Native->>Player: Pause and remember current position
    Native->>Gallery: Request save permission
    Native->>Notice: Request notification permission
    Native->>TTS: Synthesize selected reading text
    TTS-->>Native: Selected reading audio
    Native->>Writer: Create 1080x1920, 30 fps MP4 writer with speech audio
    Native->>Server: Enable token-scoped frame upload
    UI->>UI: Lock WebView and show progress plus Cancel
    loop Each reading timestamp
        UI->>UI: Seek the reading scene and render WebGL plus Streamdown DOM
        UI->>UI: Capture at viewport size and scale the complete frame to 1080x1920
        UI->>Server: POST ordered JPEG frame
        Server->>Writer: Decode and append frame at its timestamp
        Server-->>UI: Frame accepted
    end
    UI-->>Native: export.complete
    Native->>Writer: Finish H.264/AAC MP4
    Native->>Gallery: Save video
    opt Notification permission granted
        Native->>Notice: Post reading title and Photos/Gallery destination
    end
    Native->>UI: Clear export state
    Native->>Native: Restore playback state

    opt Cancel or capture/encoding error
        Viewer->>UI: Cancel export
        UI->>Native: export.cancel or export.failed
        Native->>Server: Close frame upload route
        Native->>Writer: Cancel and delete partial video
        Native->>Native: Restore playback state
    end
```

## Decisions and state

The native audio player is the clock for on-screen narration. Its segment timings reveal the corresponding text and drive camera, aspect, and scene cues. Export is scoped to one selected **ALL READINGS** item: Flutter synthesizes that item's text at export time and appends a 1.25 second pause. Opening, closing, and other readings are not included in that clip.

During export, the WebView seeks the selected reading at `frameIndex / fps`. The WebGL canvas renders at output pixel density. `html2canvas` captures the stage at its actual WebView CSS size and scales that whole viewport into the 1080×1920 frame; resizing only the cloned stage would leave the WebGL canvas at its original CSS width. The loopback endpoint accepts frames only for the active random token and in order. The native writer encodes H.264 video and AAC audio.

The WebView status overlay covers the stage and blocks its controls, pointer, keyboard, and gestures while export runs; Cancel remains interactive. Home navigation is outside the WebView. The Home `PageView` retains Film while another tab is active, so an export continues in Astara. Tab changes pause normal narration. When Film is inactive outside export, its WebGL canvas is unmounted to release resources; during export it stays mounted for frame rendering.

```mermaid
stateDiagram-v2
    [*] --> PreparingNarration
    PreparingNarration --> Ready: system voice produced audio
    PreparingNarration --> VoiceError: synthesis failed
    Ready --> Playing
    Playing --> Paused: user pause or Film inactive
    Paused --> Playing: resume
    Playing --> ExportPreparing: export selected reading
    Paused --> ExportPreparing: export selected reading
    ExportPreparing --> Capturing: permissions, TTS, writer, and route ready
    Capturing --> Saving: every ordered frame received
    Saving --> Restoring: video saved and notification attempted
    ExportPreparing --> Restoring: cancel or error
    Capturing --> Restoring: cancel or error
    Restoring --> Playing: playback was active
    Restoring --> Paused: playback was paused
```

The narration WAV and in-progress MP4 live in app temporary storage. After save, the MP4 is copied to Photos/Gallery and the temporary file is deleted. A chart or locale change cancels an active export and replaces the narration plan. Leaving Film pauses live narration and returning resumes it when it was playing.
