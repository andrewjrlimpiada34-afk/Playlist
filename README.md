<p align="center">
  <img src="assets/icons/app_logo.png" alt="Playlist App Logo" width="96" />
</p>

<h1 align="center">Playlist</h1>

<p align="center">
  <strong>Local-first matte claymorphic music player for Android (with an iOS foundation).</strong><br/>
  No accounts. No tracking. No backend. Just your own music, your mood, and your space.
</p>

---

## Setup & Installer (Start Here)

Looking to install or build **Playlist** right away? Everything lives in **[`installer/`](installer/)**:

| What you need | Location | Command / Link |
| :--- | :--- | :--- |
| **Full Setup & Installation Guide** | [`installer/README.md`](installer/README.md) | Step-by-step Android APK, USB install, and iOS instructions |
| **Windows Setup & APK Installer** | [`installer/install_android.ps1`](installer/install_android.ps1) | `.\installer\install_android.ps1 -Mode release` |
| **Windows One-Step USB Device Install** | [`installer/install_android.ps1`](installer/install_android.ps1) | `.\installer\install_android.ps1 -Mode release -Install` |
| **macOS / Linux Setup & APK Installer** | [`installer/install_android.sh`](installer/install_android.sh) | `bash installer/install_android.sh --mode release` |
| **Prebuilt Android APK Downloads** | [GitHub Releases](https://github.com/andrewjrlimpiada34-afk/Playlist/releases) | Download the latest `playlist-v*-android.apk` |

> **Note on Security & Repo Size:** Compiled `.apk` binaries, signing keystores, and machine-local properties are intentionally excluded from Git via [`.gitignore`](.gitignore). Run the installer script above to generate a fresh APK in `installer/output/` with its SHA-256 checksum, or download prebuilt installers from **Releases**.

---

## Key Features

- **Matte Claymorphism Design System:** Tactile 3D matte clay surfaces with grounded soft shadows (zero neon glow effects) in both **Soft Light** and **Velvet Dark** modes.
- **Five Curated Theme Palettes:** **Lavender**, **Rose**, **Sage**, **Monochrome (Black & White)**, and **Kahel (Pastel Orange)** — plus custom blurred/dimmed photo backgrounds with contrast-safe scrims.
- **Animated Launch Intro & Personal Greeting:** Spring-animated 3D clay logo reveal followed by a time-aware greeting (`Good Morning`, `Good Afternoon`, `Good Evening`, or `Good Night`) addressed to your chosen display name, with full Reduce Motion support.
- **Floating-Notch Bottom Navigation:** Suspended claymorphic floating pill dock with an integrated floating mini-player anchored cleanly at the bottom across screens.
- **Three Playlist View Modes:** Switch seamlessly between **List**, **Vinyl** (sculpted album sleeve with a spinning peeking vinyl disc), and **Grid** views across your Library and Collections.
- **Live Song Queue Management:** Play Next, Add to Queue (single track or entire collection), live drag-to-reorder without interrupting playback, swipe/tap item removal, Clear Up Next, and Save Queue as Collection.
- **Persistent Listening History:** Automatically records every played song with Today / Yesterday / Earlier grouping, play statistics, relative timestamps, quick replay, and clear controls.
- **Offline-First Local Library:** Imports `MP3`, `M4A`, `AAC`, `WAV`, `FLAC`, `OGG`, and `Opus` into app-owned storage with native metadata & embedded artwork extraction, plus atomic JSON persistence with backup recovery.
- **Android Media & Home-Screen Integration:** Foreground audio playback service, lock-screen / notification transport controls, audio-focus interruption handling, and a native Android `RemoteViews` home-screen widget.

---

## Repository Structure

```text
Playlist/
├── installer/                   # Setup & APK installer scripts + installation guide
│   ├── README.md                # Complete installation instructions & SHA-256 verification
│   ├── install_android.ps1      # Windows automated setup, test, APK builder & USB installer
│   └── install_android.sh       # macOS/Linux automated setup, test, APK builder & USB installer
├── docs/                        # Technical & product documentation
│   ├── ARCHITECTURE.md          # System architecture, state flow, persistence & audio pipeline
│   ├── FEATURES.md              # Detailed feature & theme specification
│   ├── DEVICE_TESTING.md        # Physical Android/iOS acceptance testing checklist
│   └── PROVIDERS.md             # Future Spotify / Apple Music integration boundaries
├── lib/                         # Flutter application source code
│   ├── app/                     # App shell, AppController, clay theme, splash intro, floating nav
│   ├── core/widgets/            # Reusable matte clay primitives, Vinyl, and List/Vinyl/Grid views
│   ├── features/                # Home, Library, Collections, History, Player, Customize, Settings
│   └── services/                # Audio handler, queue planning, atomic storage, native bridge
├── assets/icons/                # Transparent in-app clay logo & white-background icon master
├── android/                     # Android native app, foreground service, widget & adaptive icons
├── ios/                         # iOS project foundation & white-background AppIcon set
├── test/                        # Automated unit and widget test suite
├── AGENTS.md                    # Formal engineering & safety specification for AI agents
├── CLAUDE.md                    # Companion agent quick-reference pointer
├── SECURITY.md                  # Security posture, secret hygiene & vulnerability reporting
├── CONTRIBUTING.md              # Contribution workflow, coding standards & PR checklist
└── CHANGELOG.md                 # Versioned release history
```

---

## Development Quick Start

### Prerequisites

- **Flutter SDK:** `3.44.6+` (Dart SDK `^3.12.2`)
- **Android SDK:** API 36 (Java 17)
- Keep [`pubspec.lock`](pubspec.lock) committed for reproducible builds.

### Standard Commands

```bash
# Install dependencies
flutter pub get

# Format, analyze, and run all automated tests
dart format lib test
flutter analyze
flutter test

# Run on a connected Android device or emulator
flutter devices
flutter run -d <device-id>

# Build Android APKs manually
flutter build apk --debug
flutter build apk --release
```

> **Android Gradle Compatibility:** Keep `android.builtInKotlin=false` and `android.newDsl=false` in `android/gradle.properties` until migrating the Flutter/AGP toolchain together.

---

## Verification Status

Verified against the current codebase:

- `dart format lib test` — clean across all 28 Dart source and test files.
- `flutter analyze` — **0 issues found**.
- `flutter test` — **all unit & widget tests passing** (collections CRUD & persistence, legacy v1 JSON migration, listening history persistence, live queue planning, animated intro morning/night greetings, List/Vinyl/Grid view switching, Monochrome/Kahel palette switching, bottom-anchored `MiniPlayer`, and narrow `320×640 @ 1.5×` text-scale overflow checks).
- `flutter build apk --debug` — compiles cleanly with Android legacy/adaptive launcher icons and bundled logo assets.

Hardware audio routing, lock-screen media controls, foreground service survival, and launcher widget behavior require physical device testing; follow [`docs/DEVICE_TESTING.md`](docs/DEVICE_TESTING.md).

---

## Security & Privacy

- **Zero backend / zero telemetry:** All imported songs, artwork, collections, listening history, and user preferences stay exclusively on-device inside app-private storage.
- **No secrets in source control:** `.env`, signing keystores (`.jks`, `.keystore`), `key.properties`, and `local.properties` are blocked by [`.gitignore`](.gitignore).
- **Honest provider states:** Spotify and Apple Music are explicitly marked **Not configured · coming later** with zero embedded API keys or fake connection prompts. See [`docs/PROVIDERS.md`](docs/PROVIDERS.md) and [`SECURITY.md`](SECURITY.md).

---

## Documentation Index

- **Setup & Installer:** [`installer/README.md`](installer/README.md)
- **Architecture:** [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md)
- **Feature Guide:** [`docs/FEATURES.md`](docs/FEATURES.md)
- **AI Agent Handbook:** [`AGENTS.md`](AGENTS.md)
- **Security Policy:** [`SECURITY.md`](SECURITY.md)
- **Contributing Guide:** [`CONTRIBUTING.md`](CONTRIBUTING.md)
- **Changelog:** [`CHANGELOG.md`](CHANGELOG.md)
