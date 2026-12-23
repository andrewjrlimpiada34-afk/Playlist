#!/usr/bin/env bash
# Automated setup, verification, and Android APK installer builder for Playlist.
# Usage:
#   bash installer/install_android.sh
#   bash installer/install_android.sh --mode release --install

set -euo pipefail

MODE="debug"
INSTALL=0
SKIP_CHECKS=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --mode)
      MODE="${2:-}"
      shift 2
      ;;
    --install)
      INSTALL=1
      shift
      ;;
    --skip-checks)
      SKIP_CHECKS=1
      shift
      ;;
    -h|--help)
      echo "Usage: $0 [--mode debug|release] [--install] [--skip-checks]"
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

if [[ "$MODE" != "debug" && "$MODE" != "release" ]]; then
  echo "Invalid mode '$MODE'. Choose 'debug' or 'release'." >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_ROOT"

echo "=== Playlist Android Setup & Installer ==="

if ! command -v flutter >/dev/null 2>&1; then
  echo "Error: Flutter SDK was not found on PATH. Install Flutter 3.44+ and try again." >&2
  exit 1
fi

echo "[1/5] Fetching Flutter dependencies..."
flutter pub get

if [[ "$SKIP_CHECKS" -eq 0 ]]; then
  echo "[2/5] Running static analysis..."
  flutter analyze

  echo "[3/5] Running unit and widget tests..."
  flutter test
else
  echo "[2-3/5] Skipping static analysis and tests (--skip-checks)."
fi

echo "[4/5] Building Android APK ($MODE)..."
flutter build apk "--$MODE"

SOURCE_APK="$REPO_ROOT/build/app/outputs/flutter-apk/app-$MODE.apk"
if [[ ! -f "$SOURCE_APK" ]]; then
  echo "Error: Expected APK not found at $SOURCE_APK" >&2
  exit 1
fi

OUTPUT_DIR="$SCRIPT_DIR/output"
mkdir -p "$OUTPUT_DIR"
DEST_APK="$OUTPUT_DIR/playlist-$MODE.apk"
cp -f "$SOURCE_APK" "$DEST_APK"

if command -v sha256sum >/dev/null 2>&1; then
  HASH="$(sha256sum "$DEST_APK" | awk '{print $1}')"
elif command -v shasum >/dev/null 2>&1; then
  HASH="$(shasum -a 256 "$DEST_APK" | awk '{print $1}')"
else
  HASH="(checksum utility unavailable)"
fi

echo ""
echo "APK built successfully!"
echo "  Installer path : $DEST_APK"
echo "  SHA-256        : $HASH"

if [[ "$INSTALL" -eq 1 ]]; then
  echo ""
  echo "[5/5] Installing APK onto connected Android device..."
  flutter install "--$MODE"
  echo "Installed on device successfully!"
else
  echo ""
  echo "[5/5] Next step: copy the APK above to your Android phone, or re-run with --install."
fi
