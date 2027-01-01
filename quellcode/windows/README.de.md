# Shortcut Overlay für Windows

[English](README.md) · **Deutsch** · [Français](README.fr.md) · [日本語](README.ja.md)

Kleine Tray-App für Windows 10/11 (x64). Hältst du **Strg**, **Alt** oder **Win** kurz gedrückt, erscheint ein Fenster mit allen Tastenkürzeln **genau dieser** Kombination:

- **Strg** allein zeigt nur Strg-Kürzel (Strg+C Kopieren, Strg+V Einfügen …), keine Strg+Umschalt- oder Strg+Alt-Kürzel.
- Drückst du zusätzlich **Alt**, wechselt die Anzeige sofort auf die Strg+Alt-Kürzel. Dasselbe gilt für Win+Strg, Alt+Umschalt usw.
- **Umschalt** zählt als Teil der Kombination, löst das Fenster allein aber nicht aus.
- Tippst du ein Kürzel normal (z. B. Strg+C), erscheint nichts: Das Fenster kommt erst nach einer kurzen Verzögerung (Standard 0,6 s) und verschwindet bei jeder anderen Taste oder einem Mausklick.
- Wurde das Fenster angezeigt, öffnet das Loslassen von Win bzw. Alt nicht das Startmenü bzw. die Menüleiste.

Windows-Pendant zur macOS-Version im selben Repository. Open Source von **Lutarym** unter der GPL-3.0.

Die App gibt es auf Deutsch, Englisch, Französisch und Japanisch. Es gilt die Anzeigesprache von Windows, bei anderen Sprachen Englisch.

## Installation

`ShortcutOverlay-Setup-<Version>.exe` aus den Releases herunterladen und starten. Keine Administratorrechte nötig, .NET ist enthalten. Installiert nach `%LOCALAPPDATA%\Programs\ShortcutOverlay`, mit Startmenü-Eintrag und (abwählbar) Autostart. Deinstallation über *Einstellungen › Apps*.

Der Installer ist nicht signiert. Windows SmartScreen zeigt daher beim ersten Start „Der Computer wurde durch Windows geschützt“: auf **Weitere Informationen › Trotzdem ausführen** klicken.

## Woher kommen die Kürzel?

1. **Menüs der aktiven App**: klassische Win32-Menüleisten werden direkt gelesen, gegliedert nach Menü (Datei, Bearbeiten …). Deaktivierte Einträge erscheinen blass.
2. **Bedienelemente der aktiven App** per UI Automation (Tastenkürzel, die Apps an Schaltflächen und Menüeinträgen angeben, z. B. „Fett (Strg+Umschalt+F)“).
3. **Eingebaute Listen** für Datei-Explorer, Browser (Chrome, Edge, Firefox, Brave, Opera, Vivaldi), Word, Excel, PowerPoint, Outlook, VS Code, Editor und Teams: `src/BuiltInLists.cs`.
4. **Systemweite Windows-Kürzel** und allgemeine Text-Kürzel: ebenfalls `src/BuiltInLists.cs`, leicht erweiterbar (Format `Modifier|Taste|Beschreibung`, Übersetzung in `src/Lang.cs`).
5. **Sonderzeichen bei Strg+Alt (AltGr)** aus dem aktuellen Tastaturlayout (deutsch z. B. Q = @, E = €, 7 = {).

## Symbol im Infobereich

Rechtsklick auf das Symbol (unter Windows 11 ggf. hinter dem ^ versteckt):

- **Verzögerung**: Sofort, 0,3 s, 0,6 s, 1,0 s, 1,5 s
- **Position**: Mitte, Oben, Unten, Links, Rechts, vier Ecken, am Mauszeiger, eigene Position (per Ziehen festlegen)
- **Design**: Glas, Dunkel, Hell, Kompakt, Farbig, Terminal
- **Auslösen mit**: Strg, Alt, Win einzeln an/aus
- **Anzeigen**: App-Kürzel lesen, Windows-Kürzel, Text-Kürzel, Sonderzeichen
- Mit Windows starten, Vorschau, Über, Beenden

Doppelklick auf das Symbol zeigt eine Vorschau. Einstellungen liegen in `%APPDATA%\ShortcutOverlay\settings.json`.

## Selbst bauen

Voraussetzungen: [.NET 8 SDK](https://dotnet.microsoft.com/download) und [NSIS](https://nsis.sourceforge.io/) (`makensis`).

Unter Windows:

```powershell
dotnet publish src/ShortcutOverlay.csproj -c Release -r win-x64 --self-contained true -o publish
cd installer
makensis -DVERSION=1.0.0 -DSRCDIR=..\publish -DOUTFILE=..\dist\ShortcutOverlay-Setup-1.0.0.exe installer.nsi
```

Unter Linux/macOS geht es mit `./build.sh` (Cross-Build; das .NET SDK muss das Paket `Microsoft.NET.Sdk.WindowsDesktop` enthalten, wie die offiziellen SDKs von Microsoft).

Per GitHub Actions: Der Workflow `.github/workflows/build.yml` baut den Installer bei jedem Push und hängt ihn bei einem Tag `v*` an ein Release.

## Dateien

| Datei | Inhalt |
|---|---|
| `src/App.cs` | Start, Tastatur-/Maus-Hooks, Verzögerung, Steuerung |
| `src/AppReader.cs` | Liest Menüs (Win32) und Bedienelemente (UI Automation) der aktiven App, AltGr-Zeichen |
| `src/BuiltInLists.cs` | Windows-, Text- und App-Kürzel (erweiterbar) |
| `src/Lang.cs` | Texte in vier Sprachen |
| `src/Collector.cs` | Filtert auf die gehaltene Kombination, entfernt Doppelte |
| `src/OverlayWindow.cs` | Overlay-Fenster, Layout, Positionen |
| `src/Themes.cs` | Die sechs Designs |
| `src/Tray.cs` | Symbol und Menü im Infobereich |
| `src/AboutWindow.cs` | „Über“-Fenster mit Lizenz und Haftungsausschluss |
| `installer/installer.nsi` | NSIS-Installer |

## Grenzen

- Viele moderne Apps (Office-Menüband, Browser, Electron-Apps) haben keine auslesbare Menüleiste. Für bekannte Apps gibt es deshalb eingebaute Listen, für andere nur das, was die App per UI Automation preisgibt.
- In Fenstern, die mit Administratorrechten laufen, erkennt die App die Tasten unter Umständen nicht (Windows-Sicherheitsgrenze).
- Kürzel, die du in Windows oder einer App geändert hast, stehen in den Listen weiterhin mit Standardwert.
- Word, Excel und PowerPoint haben je nach Sprache andere Kürzel. Die Liste richtet sich nach der Sprache von Windows und passt nicht, wenn Office in einer anderen Sprache läuft.

## Haftungsausschluss

Die Software wird ohne jede Gewähr bereitgestellt (siehe [LICENSE](LICENSE)). Für Richtigkeit und Vollständigkeit der angezeigten Kürzel wird keine Garantie übernommen.
