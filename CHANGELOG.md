# Changelog

All notable changes to **Playlist** are documented in this file.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

---

## [1.1.0] — 2026-12-24

### Added
- **App Logo & Platform Icons:** Bundled transparent 3D clay logo (`assets/icons/app_logo.png`) and generated white-background app icons for Android (legacy `mdpi`–`xxxhdpi` + adaptive `mipmap-anydpi-v26`) and iOS (`AppIcon.appiconset`).
- **Matte Claymorphism Design System:** Built `ClayPalette` (`ThemeExtension`) and tactile matte clay primitives (`ClaySurface`, `ClayButton`, `ClayIconButton`, `ClayPill`, `ClayInputBox`, `ClayTap`) supporting both **Soft Light** and **Velvet Dark** modes without glow halos.
- **New Theme Palettes:** Added **Monochrome (Black & White)** and **Kahel (Pastel Orange)** alongside Lavender, Rose, and Sage.
- **Animated Launch Intro & Personal Greeting:** Added `SplashIntroOverlay` featuring a spring-animated logo reveal and time-of-day greeting (`Good Morning` / `Good Afternoon` / `Good Evening` / `Good Night`) with customizable user display name and replay support.
- **Floating-Notch Bottom Navigation:** Replaced the docked Material navigation bar with a suspended floating clay notch dock paired with a bottom-anchored floating `MiniPlayer`.
- **Playlist View Switcher (`List`, `Vinyl`, `Grid`):** Added persistent view mode switching across Library, Collections, Collection Detail, and Customize — including a tactile Vinyl sleeve view with a spinning peeking disc.
- **Enhanced Live Song Queuing:** Added **Play Next**, **Add to Queue** (single track and full collection), live drag-to-reorder without audio interruption, item removal, **Clear Up Next**, **Save Queue as Collection**, and an interactive **Playing Queue** bottom sheet.
- **Persistent Listening History:** Added `HistoryEntry` persistence (backward-compatible with existing `version: 1` libraries), automatic play recording, Today / Yesterday / Earlier grouping, play statistics, Home "Recently Played" strip, and clear/remove controls.
- **Repository Organization & Installer Tooling:** Added `installer/` automation scripts (`install_android.ps1`, `install_android.sh`, `installer/README.md`), hardened `.gitignore`, and formal documentation (`AGENTS.md`, `CLAUDE.md`, `SECURITY.md`, `CONTRIBUTING.md`, `docs/ARCHITECTURE.md`, `docs/FEATURES.md`).

### Fixed
- Fixed `MiniPlayer` centering vertically inside `Scaffold.bottomNavigationBar` on Collection Detail and Settings by enforcing `heightFactor: 1.0`.
- Removed outer glow shadows, inner white glow strokes, and ambient radial glow blobs across clay components and backgrounds.
- Fixed narrow-display (`320×640 @ 1.5×` text scale) layout spacing on Customize preview, Library header, `ClayButton`, and Vinyl track cards.
- Updated `ReorderableListView` callbacks to Flutter 3.44's `onReorderItem`.

---

## [1.0.0] — 2026-09-07

### Added
- Initial local-first Flutter music player MVP for Android with iOS foundation.
- Home, searchable Library, Collections (CRUD + drag reorder + custom covers), Now Playing (vinyl showcase + queue), Customize (Lavender/Rose/Sage palettes + custom background blur/dimming + reduce motion), and Settings.
- Native Android/iOS audio metadata and artwork extraction, `just_audio` + `audio_service` foreground playback service, lock-screen controls, and Android `RemoteViews` home-screen widget.
- Atomic JSON persistence with `library.backup.json` corruption recovery.
