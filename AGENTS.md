# AGENTS.md — AI Coding Agent Specification

This document defines the authoritative architecture, engineering invariants, UI rules, security boundaries, and verification gates for autonomous and interactive AI coding agents operating on the **Playlist** repository.

---

## 1. Project Identity & Scope

- **Application:** Playlist — a local-first Flutter music player targeting Android (primary) with an iOS foundation.
- **Toolchain:** Flutter `3.44.6+`, Dart `^3.12.2`, Android SDK 36, Java 17.
- **Core Philosophy:** Offline-first, zero-account, zero-backend, matte claymorphism, honest UI states (never fake streaming integrations, never bundle copyrighted audio tracks).

---

## 2. Repository Ownership Map

| Directory / File | Responsibility |
| :--- | :--- |
| `lib/main.dart` | Bootstraps `LibraryStore`, `AudioService`/`PlaylistAudioHandler`, and root `PlaylistApp` with graceful startup error fallback. |
| `lib/app/app_controller.dart` | Centralized `ChangeNotifier` state: tracks, collections, preferences, listening history, import flows, and queue orchestration. |
| `lib/app/playlist_app.dart` | Root `MaterialApp`, snackbar/native bridge listeners, main scaffold, floating-notch dock integration, and launch intro overlay. |
| `lib/app/theme/playlist_theme.dart` | `ClayPalette` (`ThemeExtension`) and `PlaylistTheme.build` across 5 palettes (`Lavender`, `Rose`, `Sage`, `Monochrome`, `Kahel`) × 2 brightness modes (`Soft Light`, `Velvet Dark`). |
| `lib/app/widgets/` | `SplashIntroOverlay` (animated clay logo + time-of-day greeting) and `FloatingNotchNavBar`. |
| `lib/core/widgets/clay_widgets.dart` | Matte clay primitives (`ClaySurface`, `ClayTap`, `ClayButton`, `ClayIconButton`, `ClayPill`, `ClayInputBox`). |
| `lib/core/widgets/music_widgets.dart` | `AppLogoMark`, `AppBackground`, `CoverArt`, `Vinyl`, `ViewModeSelector`, `EmptyCard`, `PageHeading`, time/greeting formatters. |
| `lib/core/widgets/playlist_views.dart` | Reusable `TrackCollectionView` implementing **List**, **Vinyl**, and **Grid** views plus `TrackTile`. |
| `lib/features/*` | Feature screens & domain models (`home`, `library`, `collections`, `history`, `player`, `customize`, `settings`). |
| `lib/services/audio/` | `PlaylistAudioHandler` (`just_audio` + `audio_service`) and pure testable `QueuePlan`. |
| `lib/services/storage/library_store.dart` | Serialized, flushed staging writes with `library.backup.json` automatic corruption recovery. |
| `lib/services/music_providers/` | Provider abstraction; local provider resolves app-owned files; Spotify & Apple Music remain explicitly unconfigured. |
| `lib/services/platform_widgets/platform_bridge.dart` | MethodChannel bridge for native metadata extraction, Android widget updates, and deep-link launch. |
| `installer/` | Setup scripts (`install_android.ps1`, `install_android.sh`) and installation documentation (`installer/README.md`). |
| `test/` | Unit tests (`library_store_test.dart`, `queue_plan_test.dart`) and widget/layout tests (`widget_test.dart`). |

---

## 3. Non-Negotiable Engineering Invariants

### 3.1 Persistence & Schema Compatibility
- **Never break existing user libraries:** `LibraryData` uses `'version': 1`. Any newly added field in `Preferences`, `Track`, `MusicCollection`, or `LibraryData` MUST have a safe fallback default in `fromJson` when absent from legacy JSON.
- **Relative paths only:** All stored audio, artwork, cover, and background paths MUST remain relative to `LibraryStore.directory` so app-container relocations never orphan media.
- **Atomic writes:** Never bypass `LibraryStore.write` (which serializes writes through staging -> backup -> atomic rename). Never silently overwrite an unreadable `library.json`.

### 3.2 Audio & Queue Consistency
- **Pure logic in `QueuePlan`:** Queue boundary logic, play-next index calculation, reorder indexing, and upcoming slice computation MUST stay pure and unit-tested in `lib/services/audio/queue_plan.dart`.
- **Non-interrupting live queue mutations:** `playNext`, `enqueueTracks`, `moveQueueItem`, `removeQueueItemAt`, and `clearUpcoming` must mutate the active `just_audio` playlist and `queue` stream in lockstep without interrupting the currently playing track.
- **Flutter 3.44+ `ReorderableListView`:** Always use `onReorderItem` (not the deprecated `onReorder`). Note that `onReorderItem` passes the post-removal destination index directly — do not subtract `1` again.
- **History deduplication:** `PlaylistAudioHandler.played` emits once per track load/transition (keyed by load generation + queue index + track ID) so pause/resume does not create duplicate history entries.

### 3.3 UI, Claymorphism & Layout Rules
- **Matte Claymorphism only — NO glow effects:** Do NOT add colored outer glow shadows (`clay.accent.withValues(...)` in `BoxShadow`), outer light halos, blurred white inner glow rims, or radial gradient background glow orbs. Keep depth grounded with matte gradients and neutral `clay.shadowDark` drop shadows.
- **Neutral button shading across all palettes:** Never hardcode hue-specific colors (such as purple) inside shared clay widgets (`ClaySurface`, `ClayButton`); always derive from `context.clay` or neutral black/white so `Monochrome` and `Kahel` remain color-accurate.
- **Bottom bar anchoring:** Any widget placed directly in `Scaffold.bottomNavigationBar` (such as `MiniPlayer` or `FloatingNotchNavBar`) MUST shrink-wrap vertically (`Align(heightFactor: 1.0)` or `Center(heightFactor: 1.0)`). Never wrap a standalone `bottomNavigationBar` child in an unconstrained `Center`.
- **Bounded intro animation & accessibility:** `SplashIntroOverlay` MUST use a single bounded `AnimationController` (no infinite timers) so `tester.pumpAndSettle()` terminates cleanly, and MUST shorten/simplify when `reduceMotion` or system `disableAnimations` is active.
- **Small-screen & large-text resilience:** Every screen and all three playlist view modes (`List`, `Vinyl`, `Grid`) MUST render with zero `RenderFlex` overflows at `320×640` with `1.5×` text scaling.

### 3.4 Android Build Compatibility
- Keep `android.builtInKotlin=false` and `android.newDsl=false` in `android/gradle.properties` unless intentionally performing a full Flutter/AGP upgrade.
- Do not modify native widget/service declarations in `android/app/src/main/AndroidManifest.xml` without verifying a clean `flutter build apk --debug`.

---

## 4. Security Boundaries for Agents

1. **Never commit secrets or signing material:** Refuse to store API keys, OAuth client secrets, Apple private signing keys, `.jks`/`.keystore` files, `key.properties`, `local.properties`, or `.env` files in the repository.
2. **Never commit compiled installers:** Keep `.apk`, `.aab`, and `.ipa` binaries out of Git history (`.gitignore` enforces this); direct binary distribution to GitHub Releases.
3. **Never fabricate third-party integrations:** Do not mock or fake Spotify/Apple Music login success. Follow [`docs/PROVIDERS.md`](docs/PROVIDERS.md).
4. **No unsolicited broad permissions:** Use the system `file_picker` stream import flow; do not add broad Android storage permissions (`READ_EXTERNAL_STORAGE` / `MANAGE_EXTERNAL_STORAGE`).

---

## 5. Mandatory Verification Gate

Before reporting a code change complete, agents MUST run and confirm all applicable checks pass with zero warnings or errors:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug
```

When adding new features or fixing layout/state bugs, add corresponding unit tests in `test/library_store_test.dart` / `test/queue_plan_test.dart` or widget tests in `test/widget_test.dart`.
