# Changelog

## 1.3 – 2027-01-01
- Neu: App und Installer auf Deutsch, Englisch, Französisch und Japanisch, unter Windows und macOS
- Kürzellisten für Word, Excel und PowerPoint passend zur Sprache
- Installationsanleitung und README in allen vier Sprachen

## Lizenz – 2027-01-01
- Ab Release 1.2 steht die App unter der GPL-3.0 statt der MIT-Lizenz, auch im Über-Fenster

## Windows 1.0.0 – 2026-12-06
- Erste Windows-Version (Windows 10/11, x64): Overlay beim Halten von Strg, Alt oder Win mit den Kürzeln genau dieser Kombination
- Kürzel aus Menüs und Bedienelementen der aktiven App, eingebaute Listen für gängige Programme, systemweite Kürzel, AltGr-Sonderzeichen
- Installer (`ShortcutOverlay-Setup-1.0.0.exe`), Autostart, Über-Fenster mit MIT-Lizenz, GitHub-Link und Haftungsausschluss
- GitHub-Workflow baut den Installer bei Tags `v*`

## 1.2 – 2026-12-06
- Autostart: „Beim Anmelden starten“ im ⌘-Menü (macOS 13+ über Anmeldeobjekte, macOS 12 über einen LaunchAgent)
- Beim ersten Start einmalige Frage, ob die App beim Anmelden automatisch starten soll
- Über-Fenster um einen Hinweis zum Autostart ergänzt

## 1.1 – 2026-12-06
- Position des Fensters wählbar (Mitte, Ecken, oben/unten Mitte, am Mauszeiger, eigene Position)
- 6 Designs: Glas, Dunkel, Hell, Kompakt, Farbig, Terminal
- fn-/Globus-Taste als Auslöser
- Fenster „Über Shortcut Overlay …“ mit Version, Lizenz (MIT), GitHub-Link, Haftungsausschluss und Datenschutzhinweis
- Intel-Version (x86_64) zusätzlich zur Apple-Silicon-Version
- Build-Skripte für beide Architekturen und DMG/ZIP (`macos/make-dmg.sh`)

## 1.0
- Erste Version: Beim Halten von ⌘, ⌥ oder ⌃ erscheinen alle Kürzel genau dieser Kombination
- Kürzel aus der Menüleiste der aktiven App, systemweite Kürzel, ⌥-Sonderzeichen des Tastaturlayouts
- Einstellbare Verzögerung, Menüleisten-Symbol
