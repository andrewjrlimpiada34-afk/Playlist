# Playlist — Setup & Installer Guide

This directory contains the automated setup and Android installer scripts for **Playlist**.

> **Prebuilt Android APK Releases:** Download signed/compiled APK installers directly from
> [GitHub Releases](https://github.com/andrewjrlimpiada34-afk/Playlist/releases).
> Compiled `.apk` binaries are intentionally excluded from Git history (`.gitignore`) to keep the repository lightweight and auditable.

---

## Quick Index

| Platform / Goal | Installer / Script | Command |
| :--- | :--- | :--- |
| **Windows (Build Android APK)** | [`install_android.ps1`](./install_android.ps1) | `.\installer\install_android.ps1` |
| **Windows (Build & Install to USB Phone)** | [`install_android.ps1`](./install_android.ps1) | `.\installer\install_android.ps1 -Install` |
| **Windows (Release APK)** | [`install_android.ps1`](./install_android.ps1) | `.\installer\install_android.ps1 -Mode release` |
| **macOS / Linux (Build Android APK)** | [`install_android.sh`](./install_android.sh) | `bash installer/install_android.sh` |
| **macOS / Linux (Build & Install to USB Phone)** | [`install_android.sh`](./install_android.sh) | `bash installer/install_android.sh --install` |
| **Prebuilt Android APK** | GitHub Releases | Download `playlist-v*-android.apk` from Releases |

---

## Option 1: Install a Prebuilt APK on Android (End Users)

1. Download the latest `playlist-v*.apk` from the repository's **Releases** page.
2. *(Optional, recommended)* Verify the SHA-256 checksum against the release notes:
   - **Windows PowerShell:** `Get-FileHash .\playlist-v1.0.0-android.apk -Algorithm SHA256`
   - **macOS / Linux:** `shasum -a 256 playlist-v1.0.0-android.apk`
3. Transfer the APK to your Android device and tap it to install (enable **Install unknown apps** for your file manager or browser when prompted).
4. Open **Playlist**, enter or edit your name for the animated greeting, and import local audio files (`MP3`, `M4A`, `AAC`, `WAV`, `FLAC`, `OGG`, `Opus`).

---

## Option 2: Automated Local Setup & Installer Build (Developers)

### Prerequisites

- **Flutter SDK** `3.44.6+` (Dart SDK `^3.12.2`)
- **Android SDK** (API 36 recommended) and Java 17
- *(Optional for USB install)* An Android device with **USB Debugging** enabled or an Android Emulator running

### Run the Installer Script

#### Windows (PowerShell)

```powershell
# Verify dependencies, run analysis + tests, and build the debug APK
.\installer\install_android.ps1

# Build a release APK and print its SHA-256 checksum
.\installer\install_android.ps1 -Mode release

# Build and install directly onto a connected Android device
.\installer\install_android.ps1 -Mode release -Install

# Skip tests for faster iterative local builds
.\installer\install_android.ps1 -SkipChecks
```

#### macOS / Linux (Bash)

```bash
# Verify dependencies, run analysis + tests, and build the debug APK
bash installer/install_android.sh

# Build a release APK and print its SHA-256 checksum
bash installer/install_android.sh --mode release

# Build and install directly onto a connected Android device
bash installer/install_android.sh --mode release --install
```

### Build Output Location

After running either script, the installer APK is placed in:

- **Default Flutter output:** `build/app/outputs/flutter-apk/app-debug.apk` (or `app-release.apk`)
- **Convenience copy (gitignored):** `installer/output/playlist-<mode>.apk`

---

## Option 3: iOS Setup (macOS + Xcode)

1. Ensure Xcode and CocoaPods are installed on macOS.
2. Run:
   ```bash
   flutter pub get
   open ios/Runner.xcworkspace
   ```
3. Configure your Apple Development Signing Team and unique Bundle Identifier in Xcode, then run `flutter run -d <ios-device-id>`.

---

## Production Release Signing Notice

`android/app/build.gradle.kts` currently uses debug signing for local development convenience. Before publishing publicly to Google Play or distributing production builds:

1. Generate a private upload keystore outside the repository.
2. Configure `android/key.properties` locally (already excluded by `.gitignore`).
3. Update `applicationId` and `signingConfigs` in `android/app/build.gradle.kts`.
4. **Never commit** `.jks`, `.keystore`, or `key.properties` files. See [`../SECURITY.md`](../SECURITY.md) for full signing hygiene rules.
