# Shortcut Overlay by Lutarym

Kleine App für **macOS** und **Windows**. Auf dem Mac: Hältst du **⌘ Command**, **⌥ Option**, **⌃ Control** oder **fn** kurz gedrückt, erscheint ein Fenster mit allen Tastenkürzeln **genau dieser** Tastenkombination – passend zur App, die gerade vorne ist. Unter Windows funktioniert es genauso mit **Strg**, **Alt** und **Win** (siehe [Windows](#windows)).

*English summary below.*

![Über-Fenster](docs/ueber-fenster.png)

<!-- Weitere Screenshots: Bilder in docs/ ablegen und hier einbinden, z. B. ![Overlay](docs/overlay.png) -->

## Funktionen

- **Genaue Kombination:** ⌘ allein zeigt nur ⌘-Kürzel (⌘C, ⌘V …), keine ⌥⌘- oder ⇧⌘-Kürzel. Drückst du zusätzlich ⌥, wechselt die Anzeige sofort zu den ⌥⌘-Kürzeln. Dasselbe gilt für ⌃⌘, ⌃⌥, fn usw.
- **⇧ Shift zählt mit** (⇧⌘ zeigt z. B. die Bildschirmfoto-Kürzel), löst das Fenster allein aber nicht aus.
- **Drei Quellen für Kürzel:**
  1. Menüleiste der aktiven App, live über die Bedienungshilfen-Schnittstelle gelesen, gegliedert nach Menü (Ablage, Bearbeiten …)
  2. Liste systemweiter Kürzel (Spotlight, Bildschirmfotos, Mission Control, Textnavigation …), erweiterbar in `macos/Sources/SystemShortcuts.swift`
  3. ⌥-Sonderzeichen aus deinem aktuellen Tastaturlayout (deutsch z. B. ⌥L = @, ⌥E = €)
- **Position:** Mitte, oben/unten Mitte, die vier Ecken, am Mauszeiger oder eine eigene Position
- **6 Designs:** Glas, Dunkel, Hell, Kompakt, Farbig, Terminal
- **Autostart:** „Beim Anmelden starten“ im ⌘-Menü; beim ersten Start fragt die App einmal danach.
- **Einstellbare Verzögerung** (Sofort bis 1,5 s). Das Fenster verschwindet, sobald du eine andere Taste oder die Maus benutzt – beim normalen Tippen von ⌘C blitzt also nichts auf.

## Download

Fertige Installationsdateien gibt es unter **[Releases](https://github.com/Lutarym/Shortcut-Overlay-by-Lutarym/releases)**:

| Dein Mac | Datei |
|---|---|
| Apple Silicon ( › Über diesen Mac: „Chip Apple M…“) | `ShortcutOverlay-AppleSilicon.dmg` (oder `…-app.zip`) |
| Intel ( › Über diesen Mac: „Prozessor … Intel“) | `ShortcutOverlay-Intel.dmg` (oder `…-app.zip`) |

| Windows 10/11 (x64) | `ShortcutOverlay-Setup-1.0.0.exe` |

Mac: DMG öffnen und **ShortcutOverlay.app** in den Ordner **Programme** ziehen.

**Die App ist nicht von Apple notarisiert.** Beim ersten Öffnen meldet macOS, dass die App nicht überprüft werden kann. Dann: Meldung schließen, *Systemeinstellungen › Datenschutz & Sicherheit* öffnen, nach unten scrollen und bei „ShortcutOverlay“ auf **Dennoch öffnen** klicken (bis macOS 14 geht auch: Rechtsklick auf die App › Öffnen).

## Bedienungshilfen-Freigabe (einmalig)

Damit die App Tasten erkennen und Menüs lesen kann: *Systemeinstellungen › Datenschutz & Sicherheit › Bedienungshilfen* → Schalter bei **ShortcutOverlay** einschalten (fehlt der Eintrag: App aus *Programme* in die Liste ziehen). Im Menüleisten-Menü (⌘-Symbol) steht dann „✓ Bedienungshilfen-Zugriff erteilt“.

Nach einem Update bzw. Neu-Bauen ist die App neu signiert, und macOS erkennt die alte Freigabe nicht mehr: Eintrag mit „–“ entfernen und neu hinzufügen.

## Autostart

Im ⌘-Menü **Beim Anmelden starten** an- oder abhaken. Beim allerersten Start fragt die App einmal danach.

- **macOS 13 und neuer:** Die App wird als Anmeldeobjekt eingetragen und erscheint unter *Systemeinstellungen › Allgemein › Anmeldeobjekte*. Verlangt macOS dort eine Freigabe, zeigt das Menü „Freigabe nötig …“ und öffnet die Einstellungen.
- **macOS 12:** Die App legt `~/Library/LaunchAgents/local.shortcutoverlay.plist` an (bzw. entfernt sie wieder), die die App beim Anmelden startet.

Den Autostart am besten erst einschalten, wenn die App im Ordner *Programme* liegt – er merkt sich den Ort der App.

## Selbst bauen

Benötigt Xcode oder die Command Line Tools (`xcode-select --install`). Kein Xcode-Projekt nötig.

```bash
cd macos
./build.sh            # für die Architektur dieses Macs → build/<arch>/ShortcutOverlay.app
./build.sh arm64      # Apple Silicon
./build-intel.sh      # Intel (x86_64), auch auf Apple Silicon
./make-dmg.sh         # beide Versionen + DMG/ZIP in macos/dist/
```

Hinweis Intel-Build: Die aktuellen Command Line Tools enthalten `libswiftCompatibility56` nur für arm64. `build.sh` baut x86_64 deshalb mit `-runtime-compatibility-version none`; für Intel-Macs wird daher macOS 12.3 oder neuer empfohlen.

| Datei | Inhalt |
|---|---|
| `macos/Sources/main.swift` | Startpunkt |
| `macos/Sources/AppController.swift` | Tastenüberwachung, Verzögerung, Menüleisten-Menü, Cache |
| `macos/Sources/MenuShortcutReader.swift` | Liest Menükürzel der aktiven App |
| `macos/Sources/SystemShortcuts.swift` | Liste systemweiter Kürzel |
| `macos/Sources/KeyboardLayoutChars.swift` | ⌥-Sonderzeichen des Tastaturlayouts |
| `macos/Sources/Overlay.swift`, `Theme.swift` | Fenster, Positionen, Designs |
| `macos/Sources/AboutWindow.swift` | Über-Fenster (Version, Lizenz, Links) |
| `macos/Sources/Models.swift`, `KeySymbols.swift` | Datenmodelle, Tastensymbole |

## Systemvoraussetzungen

- macOS 12 (Monterey) oder neuer
- Apple Silicon oder Intel (Intel: macOS 12.3 oder neuer empfohlen)

## Datenschutz

Die Bedienungshilfen-Freigabe wird **nur lokal** genutzt: zum Lesen der Menüs der aktiven App und zum Erkennen der Modifier-Tasten. Die App sendet **keine Daten** und baut **keine Netzwerkverbindung** auf.

## Grenzen

- Kürzel, die eine App nicht in ihrer Menüleiste anbietet (z. B. reine Editor-Kürzel oder Kürzel in Spielen), kann die App nicht sehen.
- Systemkürzel, die du in den Systemeinstellungen geändert hast, erscheinen mit ihrem Standardwert.
- Manche Apps (Electron, Java) liefern über die Bedienungshilfen unvollständige Menüs.

## Windows

Die Windows-Version (Windows 10/11, x64) liegt in [`windows/`](windows/): Tray-App, die beim Halten von **Strg**, **Alt** oder **Win** die Kürzel genau dieser Kombination zeigt (Umschalt zählt mit). Installation über `ShortcutOverlay-Setup-<Version>.exe` aus den Releases; Details, Bauanleitung und Grenzen in [`windows/README.md`](windows/README.md).

Der GitHub-Workflow [`.github/workflows/build.yml`](../.github/workflows/build.yml) baut den Windows-Installer und die Mac-Dateien automatisch und hängt sie an das Release, sobald ein Tag `v*` gepusht wird.

## Haftungsausschluss

Diese Software wird **ohne Gewähr** bereitgestellt. Für die Richtigkeit und Vollständigkeit der angezeigten Tastenkürzel wird keine Garantie übernommen. Nutzung auf eigene Gefahr.

## Lizenz & Autor

Open Source unter der [GPL-3.0](LICENSE). © 2026 **Lutarym**.
Fehler und Wünsche bitte als [Issue](https://github.com/Lutarym/Shortcut-Overlay-by-Lutarym/issues) melden.

---

## English

**Shortcut Overlay** is a small macOS menu bar app by Lutarym. Hold **⌘**, **⌥**, **⌃** or **fn** and a window lists every keyboard shortcut for exactly that modifier combination (⇧ counts too): shortcuts from the frontmost app's menu bar, a list of system-wide shortcuts, and ⌥ special characters of your keyboard layout. Position and one of 6 designs can be chosen from the menu bar icon.

- **Download:** see [Releases](https://github.com/Lutarym/Shortcut-Overlay-by-Lutarym/releases) – `ShortcutOverlay-AppleSilicon.dmg` for Apple silicon Macs, `ShortcutOverlay-Intel.dmg` for Intel Macs. The app is not notarized: on first launch use *System Settings › Privacy & Security › Open Anyway*.
- **Launch at login:** toggle „Beim Anmelden starten“ in the menu bar menu (asked once on first launch).
- **Permission:** enable ShortcutOverlay under *System Settings › Privacy & Security › Accessibility*.
- **Build:** `cd macos && ./build.sh` (or `./make-dmg.sh` for both architectures).
- **Requirements:** macOS 12 or later (Intel: 12.3+ recommended).
- **Privacy:** Accessibility access is used locally only; no data is sent, no network connections.
- **Disclaimer:** Provided "as is", without warranty. No guarantee is given that the displayed shortcuts are correct or complete.
- **License:** GPL-3.0, © 2026 Lutarym.
