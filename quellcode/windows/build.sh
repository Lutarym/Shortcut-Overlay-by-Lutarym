#!/bin/bash
# Baut die Windows-App und den Installer.
# Voraussetzungen: .NET 8 SDK (unter Linux/macOS inkl. Microsoft.NET.Sdk.WindowsDesktop), NSIS (makensis).
set -euo pipefail
cd "$(dirname "$0")"
VERSION="${VERSION:-1.0.0}"
rm -rf publish dist
dotnet publish src/ShortcutOverlay.csproj -c Release -r win-x64 --self-contained true -p:Version="$VERSION" -o publish
mkdir -p dist
(cd installer && makensis -V2 -DVERSION="$VERSION" -DSRCDIR=../publish -DOUTFILE=../dist/ShortcutOverlay-Setup-$VERSION.exe installer.nsi)
echo "Fertig: dist/ShortcutOverlay-Setup-$VERSION.exe"
