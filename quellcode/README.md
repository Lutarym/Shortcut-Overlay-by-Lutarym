# Shortcut Overlay by Lutarym

**English** · [Deutsch](README.de.md) · [Français](README.fr.md) · [日本語](README.ja.md)

Small app for **macOS** and **Windows**. On the Mac: hold **⌘ Command**, **⌥ Option**, **⌃ Control** or **fn** briefly and a window appears with all shortcuts for **exactly this** key combination, matching the app that is currently in front. On Windows it works the same way with **Ctrl**, **Alt** and **Win** (see [Windows](#windows)).

![About window](docs/ueber-fenster.png)

## Features

- **Exact combination:** ⌘ alone only shows ⌘ shortcuts (⌘C, ⌘V …), no ⌥⌘ or ⇧⌘ shortcuts. If you also press ⌥, the display switches to the ⌥⌘ shortcuts immediately. The same applies to ⌃⌘, ⌃⌥, fn and so on.
- **⇧ Shift counts too** (⇧⌘ shows the screenshot shortcuts, for example) but does not open the window on its own.
- **Three sources of shortcuts:**
  1. Menu bar of the active app, read live through the Accessibility interface and grouped by menu (File, Edit …)
  2. List of system-wide shortcuts (Spotlight, screenshots, Mission Control, text navigation …), extendable in `macos/Sources/SystemShortcuts.swift`
  3. ⌥ special characters from your current keyboard layout (on a German layout, for example, ⌥L = @, ⌥E = €)
- **Position:** centre, top/bottom centre, the four corners, at the mouse pointer or a custom position
- **6 designs:** Glass, Dark, Light, Compact, Colourful, Terminal
- **Four languages:** German, English, French and Japanese. The system language applies; all other languages get English.
- **Open at login:** “Open at login” in the ⌘ menu; the app asks once on first start.
- **Adjustable delay** (immediately up to 1.5 s). The window disappears as soon as you use another key or the mouse, so nothing flashes up when you type ⌘C normally.

## Download

Ready-made installation files are available under **[Releases](https://github.com/Lutarym/Shortcut-Overlay-by-Lutarym/releases)**:

| Your computer | File |
|---|---|
| Apple silicon ( › About This Mac: “Chip Apple M…”) | `ShortcutOverlay-AppleSilicon.dmg` (or `…-app.zip`) |
| Intel ( › About This Mac: “Processor … Intel”) | `ShortcutOverlay-Intel.dmg` (or `…-app.zip`) |
| Windows 10/11 (x64) | `ShortcutOverlay-Setup-<version>.exe` |

Mac: open the DMG and drag **ShortcutOverlay.app** into the **Applications** folder.

**The app is not notarised by Apple.** When it is first opened, macOS reports that the app cannot be checked. In that case close the message, open *System Settings › Privacy & Security*, scroll down and click **Open Anyway** next to “ShortcutOverlay” (up to macOS 14 you can also right-click the app › Open).

## Accessibility permission (once)

So that the app can detect keys and read menus: *System Settings › Privacy & Security › Accessibility* → turn on the switch for **ShortcutOverlay** (if it is missing, drag the app from *Applications* into the list). The menu bar menu (⌘ icon) then says “✓ Accessibility access granted”.

After an update or a new build the app has a new signature and macOS no longer recognises the old permission: remove the entry with “–” and add it again.

## Open at login

Tick or untick **Open at login** in the ⌘ menu. The app asks once on the very first start.

- **macOS 13 and later:** The app is registered as a login item and appears under *System Settings › General › Login Items*. If macOS requires approval there, the menu shows “approval needed …” and opens the settings.
- **macOS 12:** The app creates (or removes) `~/Library/LaunchAgents/local.shortcutoverlay.plist`, which starts the app at login.

It is best to turn this on only once the app is in the *Applications* folder, because the location of the app is remembered.

## Building it yourself

Requires Xcode or the Command Line Tools (`xcode-select --install`). No Xcode project needed.

```bash
cd macos
./build.sh            # for the architecture of this Mac → build/<arch>/ShortcutOverlay.app
./build.sh arm64      # Apple silicon
./build-intel.sh      # Intel (x86_64), also on Apple silicon
./make-dmg.sh         # both versions + DMG/ZIP in macos/dist/
```

Note on the Intel build: the current Command Line Tools contain `libswiftCompatibility56` only for arm64. `build.sh` therefore builds x86_64 with `-runtime-compatibility-version none`; for Intel Macs macOS 12.3 or later is recommended.

| File | Contents |
|---|---|
| `macos/Sources/main.swift` | Entry point |
| `macos/Sources/AppController.swift` | Key monitoring, delay, menu bar menu, cache |
| `macos/Sources/MenuShortcutReader.swift` | Reads menu shortcuts of the active app |
| `macos/Sources/SystemShortcuts.swift` | List of system-wide shortcuts |
| `macos/Sources/KeyboardLayoutChars.swift` | ⌥ special characters of the keyboard layout |
| `macos/Sources/Overlay.swift`, `Theme.swift` | Window, positions, designs |
| `macos/Sources/AboutWindow.swift` | About window (version, licence, links) |
| `macos/Sources/Lang.swift` | Texts in four languages |
| `macos/Sources/Models.swift`, `KeySymbols.swift` | Data models, key symbols |

## System requirements

- macOS 12 (Monterey) or later
- Apple silicon or Intel (Intel: macOS 12.3 or later recommended)

## Privacy

The Accessibility permission is used **only locally**: to read the menus of the active app and to detect the modifier keys. The app sends **no data** and makes **no network connection**.

## Limits

- The app cannot see shortcuts that an app does not offer in its menu bar (for example pure editor shortcuts or shortcuts in games).
- System shortcuts that you changed in the system settings appear with their default value.
- Some apps (Electron, Java) provide incomplete menus through the Accessibility interface.

## Windows

The Windows version (Windows 10/11, x64) is in [`windows/`](windows/): a tray app that shows the shortcuts of exactly this combination while you hold **Ctrl**, **Alt** or **Win** (Shift counts too). Install it with `ShortcutOverlay-Setup-<version>.exe` from the releases; details, build instructions and limits are in [`windows/README.md`](windows/README.md).

The GitHub workflow [`.github/workflows/build.yml`](../.github/workflows/build.yml) builds the Windows installer and the Mac files automatically and attaches them to the release.

## Disclaimer

This software is provided **without warranty**. No guarantee is given that the shortcuts shown are correct or complete. Use at your own risk.

## License & author

Open source under the [GPL-3.0](LICENSE). © 2026 **Lutarym**.
Please report bugs and wishes as an [issue](https://github.com/Lutarym/Shortcut-Overlay-by-Lutarym/issues).
