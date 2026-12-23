# Contributing to Playlist

Thank you for contributing to **Playlist**. Please review these guidelines and [`AGENTS.md`](AGENTS.md) before opening a pull request.

---

## Development Setup

1. Install **Flutter `3.44.6+`** (Dart `^3.12.2`) and Android SDK 36 (Java 17).
2. Clone the repository and fetch dependencies:
   ```bash
   git clone https://github.com/andrewjrlimpiada34-afk/Playlist.git
   cd Playlist
   flutter pub get
   ```
3. Verify your local baseline:
   ```bash
   flutter analyze
   flutter test
   ```

---

## Coding Standards & Architecture

- **Formatting:** Always run `dart format lib test` before committing.
- **Static analysis:** Maintain zero warnings/infos under `flutter analyze` (`flutter_lints`).
- **State & storage:** Keep UI widgets decoupled from platform/audio internals. Persist all state changes through `AppController` and `LibraryStore`, preserving backward compatibility with `version: 1` library snapshots.
- **Design consistency:** Use the matte clay primitives in `lib/core/widgets/clay_widgets.dart` and tokens from `context.clay` (`PlaylistTheme`). Avoid hardcoded colors and avoid glow/neon shadow effects.
- **Accessibility:** Respect `preferences.reduceMotion` and `MediaQuery.disableAnimationsOf(context)`, and ensure layouts do not overflow at narrow widths (`320×640`) with `1.5×` text scaling.

---

## Commit Conventions

Use concise, imperative commit messages (Conventional Commits recommended):

- `feat: add Kahel pastel orange clay palette`
- `fix: anchor mini player to bottom bar on collection detail`
- `docs: add setup installer guide and agent specification`
- `test: add regression test for narrow-screen vinyl view`

---

## Pull Request Checklist

Before submitting a PR, verify every item below:

- [ ] `dart format lib test` produces no remaining formatting changes.
- [ ] `flutter analyze` reports **No issues found**.
- [ ] `flutter test` passes all existing and newly added tests.
- [ ] `flutter build apk --debug` succeeds cleanly (for Android/asset changes).
- [ ] No secrets, `.env` files, keystores, `local.properties`, or `.apk` binaries are staged (`git status`).
- [ ] Relevant documentation (`README.md`, `CHANGELOG.md`, `docs/`) is updated if behavior or user-facing features changed.
- [ ] For playback, lock-screen, or widget changes, run through [`docs/DEVICE_TESTING.md`](docs/DEVICE_TESTING.md) on a physical device or emulator.
