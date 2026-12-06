#!/bin/bash
# Baut ShortcutOverlay.app.
#   ./build.sh            → für die Architektur dieses Macs
#   ./build.sh arm64      → Apple Silicon
#   ./build.sh x86_64     → Intel
# Ergebnis: build/<arch>/ShortcutOverlay.app
# Voraussetzung: Xcode oder die Command Line Tools (xcode-select --install).
set -euo pipefail
cd "$(dirname "$0")"

ARCH="${1:-$(uname -m)}"
case "$ARCH" in
  arm64)  EXTRA=() ;;
  x86_64) # Die aktuellen Command Line Tools enthalten libswiftCompatibility56 nur für arm64.
          # Diese Bibliothek bessert nur Swift-Laufzeiten von macOS 12.0–12.2 nach;
          # ohne sie läuft die App auf macOS 12.3+ (empfohlen für Intel).
          EXTRA=(-runtime-compatibility-version none) ;;
  *) echo "Unbekannte Architektur: $ARCH (arm64 oder x86_64)" >&2; exit 1 ;;
esac

# Bundle außerhalb von iCloud/File-Provider-Ordnern zusammenbauen und signieren:
# Dort hängt macOS sonst FinderInfo-Attribute an, und codesign bricht ab.
STAGE="$(mktemp -d "${TMPDIR:-/tmp}/ShortcutOverlay.XXXXXX")"
trap 'rm -rf "$STAGE"' EXIT
SAPP="$STAGE/ShortcutOverlay.app"
APP="build/$ARCH/ShortcutOverlay.app"

mkdir -p "$SAPP/Contents/MacOS" "$SAPP/Contents/Resources"
cp Info.plist "$SAPP/Contents/Info.plist"

swiftc -O -swift-version 5 \
  -target "${ARCH}-apple-macos12.0" ${EXTRA[@]+"${EXTRA[@]}"} \
  -framework AppKit -framework SwiftUI -framework Carbon -framework ApplicationServices -framework ServiceManagement \
  Sources/*.swift \
  -o "$SAPP/Contents/MacOS/ShortcutOverlay"

# Ad-hoc signieren (nötig, damit macOS die Bedienungshilfen-Freigabe der App zuordnet).
# Mit eigener Identität: SIGN_ID="Apple Development: …" ./build.sh
xattr -cr "$SAPP"
codesign --force --sign "${SIGN_ID:--}" "$SAPP"

rm -rf "$APP"
mkdir -p "build/$ARCH"
ditto --noextattr "$SAPP" "$APP"

echo "Fertig: macos/$APP ($(lipo -archs "$APP/Contents/MacOS/ShortcutOverlay"))"
