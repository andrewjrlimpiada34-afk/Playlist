# CLAUDE.md

This repository follows the formal AI coding-agent specification in **[`AGENTS.md`](AGENTS.md)**. Read `AGENTS.md` in full before making architectural, UI, audio, persistence, or build changes.

## Quick Operational Rules

- **Design aesthetic:** Matte claymorphism across 5 palettes (`Lavender`, `Rose`, `Sage`, `Monochrome`, `Kahel`) in Soft Light and Velvet Dark modes. **No glow effects** (no colored outer shadows, light halos, or radial glow orbs).
- **Layout safety:** Keep `MiniPlayer` and `FloatingNotchNavBar` vertically shrink-wrapped (`heightFactor: 1.0`) and ensure zero layout overflows at `320×640` with `1.5×` text scale across all tabs and List/Vinyl/Grid views.
- **Persistence:** Preserve `version: 1` backward compatibility in `LibraryStore` and keep all media paths relative.
- **Security:** Never commit `.env`, `.jks`/`.keystore`, `key.properties`, `local.properties`, provider secrets, or `.apk`/`.aab` binaries.
- **Installer location:** Setup and build scripts live in `installer/` (`installer/install_android.ps1`, `installer/install_android.sh`, `installer/README.md`).

## Verification Gate

```bash
dart format lib test
flutter analyze
flutter test
flutter build apk --debug
```
