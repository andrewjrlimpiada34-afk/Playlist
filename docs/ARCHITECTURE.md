# Architecture Overview

**Playlist** is a local-first Flutter music player structured around lightweight observable state (`ChangeNotifier` + `audio_service` streams), durable atomic file storage, and a centralized matte claymorphism UI system.

---

## Layer Overview

```text
lib/
├── main.dart                     # App entry, storage bootstrap, AudioService init, startup error UI
├── app/
│   ├── app_controller.dart       # Single source of truth for library, collections, history, prefs & queue ops
│   ├── playlist_app.dart         # MaterialApp root, native MethodChannel bridge, shell, floating dock & intro
│   ├── theme/playlist_theme.dart # ClayPalette ThemeExtension (5 palettes × Light/Dark modes)
│   └── widgets/                  # SplashIntroOverlay & FloatingNotchNavBar
├── core/widgets/
│   ├── clay_widgets.dart         # Matte clay UI primitives (ClaySurface, ClayButton, ClayIconButton, etc.)
│   ├── music_widgets.dart        # AppLogoMark, AppBackground, CoverArt, Vinyl, ViewModeSelector, helpers
│   └── playlist_views.dart       # Shared TrackCollectionView (List / Vinyl / Grid) & TrackTile
├── features/
│   ├── home/                     # Personalized greeting, Now Playing hero, quick pods, recently played
│   ├── library/                  # Track model & searchable local song library
│   ├── collections/              # MusicCollection model, gallery & detail screen (drag reorder, covers)
│   ├── history/                  # HistoryEntry model & chronologically grouped Listening History screen
│   ├── player/                   # Full Now Playing screen, live Playing Queue bottom sheet & MiniPlayer
│   ├── customize/                # Preferences model & live theme/palette/view/background customization
│   └── settings/                 # Profile/intro controls, playback defaults, honest provider status, About
└── services/
    ├── audio/                    # PlaylistAudioHandler (just_audio + audio_service) & pure QueuePlan
    ├── storage/                  # LibraryStore (serialized atomic staging writes + backup recovery)
    ├── music_providers/          # MusicProvider interface, LocalMusicProvider & UnconfiguredProvider
    └── platform_widgets/         # PlatformBridge MethodChannel (metadata extraction & Android widget)
```

---

## State & Data Flow

1. **Bootstrap (`lib/main.dart`)**:
   - Opens app-private storage (`<ApplicationDocumentsDirectory>/playlist`) via `LibraryStore`.
   - Loads `LibraryData` (`tracks`, `collections`, `preferences`, `history`) with automatic backup recovery if `library.json` is damaged.
   - Initializes `AudioService` with `PlaylistAudioHandler` and restores persisted shuffle/repeat modes.
   - If audio initialization fails, the app still opens cleanly in library-browsing mode with a startup notice.

2. **Application Controller (`lib/app/app_controller.dart`)**:
   - Owns in-memory copies of `tracks`, `collections`, `preferences`, and `history`.
   - Subscribes to `PlaylistAudioHandler.played` to record every played song (including auto-advances and notification skips) into `history` (capped at 200 entries) and persists immediately.
   - Performs optimistic/rollback writes via `perform(...)` so storage failures never leave state corrupted and always surface an actionable snackbar message.

3. **Audio & Live Queue Pipeline (`lib/services/audio/`)**:
   - `QueuePlan` holds pure, deterministic functions for queue filtering, initial selection, shuffle/repeat neighbor resolution, play-next insertion index, post-removal reorder indexing, and upcoming range calculation.
   - `PlaylistAudioHandler` owns a single `just_audio` `AudioPlayer` and exposes live non-interrupting queue mutations:
     - `loadTracks` (replaces queue and starts playback)
     - `playNext` (inserts right after `player.currentIndex`)
     - `enqueueTracks` (appends to queue tail)
     - `moveQueueItem` (reorders active audio source without interrupting audio)
     - `removeQueueItemAt` (removes item or cleanly stops when queue becomes empty)
     - `clearUpcoming` (removes range after current track)
   - Broadcasts unified `MediaItem` and `PlaybackState` streams consumed by `MiniPlayer`, `PlayerScreen`, `HomeScreen`, `TrackCollectionView`, Android media notifications, lock screen, and the native Android widget.

4. **Durable Persistence (`lib/services/storage/library_store.dart`)**:
   - Writes are serialized through an internal future queue (`_writes`).
   - Each save writes and flushes `library.next.json`, copies the existing `library.json` to `library.backup.json`, then atomically renames `library.next.json` into `library.json`.
   - On read, if `library.json` is corrupt, the damaged file is preserved under `library.damaged.<timestamp>.json` and `library.backup.json` is restored automatically.
   - Schema `version: 1` maintains full backward compatibility: newly added fields (`history`, `userName`, `viewMode`, `darkMode`) gracefully fall back to safe defaults when loading older snapshots.

5. **Design System (`lib/app/theme/playlist_theme.dart` & `lib/core/widgets/clay_widgets.dart`)**:
   - `ClayPalette` is registered as a Flutter `ThemeExtension`, accessed via `context.clay`.
   - Supports 5 palettes (`Lavender`, `Rose`, `Sage`, `Monochrome`, `Kahel`) across `Soft Light` and `Velvet Dark` modes.
   - `ClaySurface` renders matte 3D clay depth using directional surface gradients, subtle neutral inner shading, hairline borders, and grounded `shadowDark` elevation without glow halos.
   - `MiniPlayer` and `FloatingNotchNavBar` enforce `heightFactor: 1.0` so bottom bars remain strictly anchored to the bottom of any `Scaffold`.
