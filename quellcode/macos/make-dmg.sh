#!/bin/bash
# Baut Apple-Silicon- und Intel-Version und erzeugt in dist/:
#   ShortcutOverlay-AppleSilicon.dmg, ShortcutOverlay-AppleSilicon-app.zip
#   ShortcutOverlay-Intel.dmg,        ShortcutOverlay-Intel-app.zip
set -euo pipefail
cd "$(dirname "$0")"

STAGE="$(mktemp -d "${TMPDIR:-/tmp}/ShortcutOverlay-dmg.XXXXXX")"
trap 'rm -rf "$STAGE"' EXIT
mkdir -p dist

for ARCH in arm64 x86_64; do
  if [ "$ARCH" = arm64 ]; then NAME=AppleSilicon; VOL="Shortcut Overlay"
  else NAME=Intel; VOL="Shortcut Overlay (Intel)"; fi

  ./build.sh "$ARCH"
  SRC="$STAGE/$NAME"
  mkdir -p "$SRC"
  ditto --noextattr "build/$ARCH/ShortcutOverlay.app" "$SRC/ShortcutOverlay.app"
  ln -s /Applications "$SRC/Applications"

  rm -f "dist/ShortcutOverlay-$NAME.dmg" "dist/ShortcutOverlay-$NAME-app.zip"
  hdiutil create -volname "$VOL" -srcfolder "$SRC" -ov -format UDZO \
    "$STAGE/ShortcutOverlay-$NAME.dmg" >/dev/null
  hdiutil verify "$STAGE/ShortcutOverlay-$NAME.dmg" >/dev/null
  (cd "$SRC" && ditto -c -k --keepParent ShortcutOverlay.app "$STAGE/ShortcutOverlay-$NAME-app.zip")
  cp "$STAGE/ShortcutOverlay-$NAME.dmg" "$STAGE/ShortcutOverlay-$NAME-app.zip" dist/
done

ls -l dist
