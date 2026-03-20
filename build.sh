#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# build.sh — Locally compile flutter_mvc for the CURRENT platform
#
# Usage:
#   chmod +x build.sh
#   ./build.sh
#
# Output goes to the `dist/` folder.
# ─────────────────────────────────────────────────────────────────────────────

set -e

echo "→ Getting dependencies..."
dart pub get

mkdir -p dist

# Detect platform and set output name
case "$(uname -s)" in
  Darwin)
    OUT="dist/flutter_mvc-macos"
    ;;
  Linux)
    OUT="dist/flutter_mvc-linux"
    ;;
  MINGW*|CYGWIN*|MSYS*)
    OUT="dist/flutter_mvc.exe"
    ;;
  *)
    OUT="dist/flutter_mvc"
    ;;
esac

echo "→ Compiling for $(uname -s)..."
dart compile exe bin/flutter_mvc.dart -o "$OUT"

echo ""
echo "✓ Done! Binary at: $OUT"
echo ""
echo "To use globally:"
echo "  sudo mv $OUT /usr/local/bin/flutter_mvc   # macOS / Linux"
echo "  flutter_mvc create my_app"
