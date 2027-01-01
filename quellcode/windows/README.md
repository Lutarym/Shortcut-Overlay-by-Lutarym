# Shortcut Overlay for Windows

**English** · [Deutsch](README.de.md) · [Français](README.fr.md) · [日本語](README.ja.md)

Small tray app for Windows 10/11 (x64). Hold **Ctrl**, **Alt** or **Win** briefly and a window appears with all shortcuts for **exactly this** combination:

- **Ctrl** alone only shows Ctrl shortcuts (Ctrl+C Copy, Ctrl+V Paste …), no Ctrl+Shift or Ctrl+Alt shortcuts.
- If you also press **Alt**, the display switches to the Ctrl+Alt shortcuts immediately. The same applies to Win+Ctrl, Alt+Shift and so on.
- **Shift** counts as part of the combination but does not open the window on its own.
- If you type a shortcut normally (e.g. Ctrl+C), nothing appears: the window only comes after a short delay (0.6 s by default) and disappears with any other key or a mouse click.
- If the window was shown, releasing Win or Alt does not open the Start menu or the menu bar.

Windows counterpart of the macOS version in the same repository. Open source by **Lutarym** under the GPL-3.0.

The app is available in German, English, French and Japanese. The display language of Windows applies; all other languages get English.

## Installation

Download `ShortcutOverlay-Setup-<version>.exe` from the releases and start it. No administrator rights needed, .NET is included. It installs to `%LOCALAPPDATA%\Programs\ShortcutOverlay`, with a Start menu entry and (optional) start with Windows. Uninstall via *Settings › Apps*.

The installer is not signed. Windows SmartScreen therefore shows “Windows protected your PC” on first start: click **More info › Run anyway**.

## Where do the shortcuts come from?

1. **Menus of the active app**: classic Win32 menu bars are read directly, grouped by menu (File, Edit …). Disabled entries appear faded.
2. **Controls of the active app** through UI Automation (shortcuts that apps state on buttons and menu items, e.g. “Bold (Ctrl+B)”).
3. **Built-in lists** for File Explorer, browsers (Chrome, Edge, Firefox, Brave, Opera, Vivaldi), Word, Excel, PowerPoint, Outlook, VS Code, Notepad and Teams: `src/BuiltInLists.cs`.
4. **System-wide Windows shortcuts** and general text shortcuts: also in `src/BuiltInLists.cs`, easy to extend (format `modifier|key|description`, translations in `src/Lang.cs`).
5. **Special characters with Ctrl+Alt (AltGr)** from the current keyboard layout (on a German layout, for example, Q = @, E = €, 7 = {).

## Icon in the notification area

Right-click the icon (on Windows 11 possibly hidden behind the ^):

- **Delay**: immediately, 0.3 s, 0.6 s, 1.0 s, 1.5 s
- **Position**: centre, top, bottom, left, right, four corners, at the mouse pointer, custom position (set by dragging)
- **Design**: Glass, Dark, Light, Compact, Colourful, Terminal
- **Trigger with**: Ctrl, Alt, Win each on/off
- **Show**: read app shortcuts, Windows shortcuts, text shortcuts, special characters
- Start with Windows, preview, about, quit

Double-clicking the icon shows a preview. Settings are stored in `%APPDATA%\ShortcutOverlay\settings.json`.

## Building it yourself

Requirements: [.NET 8 SDK](https://dotnet.microsoft.com/download) and [NSIS](https://nsis.sourceforge.io/) (`makensis`).

On Windows:

```powershell
dotnet publish src/ShortcutOverlay.csproj -c Release -r win-x64 --self-contained true -o publish
cd installer
makensis -DVERSION=1.0.0 -DSRCDIR=..\publish -DOUTFILE=..\dist\ShortcutOverlay-Setup-1.0.0.exe installer.nsi
```

On Linux/macOS use `./build.sh` (cross build; the .NET SDK must contain the package `Microsoft.NET.Sdk.WindowsDesktop`, as the official SDKs from Microsoft do).

With GitHub Actions: the workflow `.github/workflows/build.yml` builds the installer on every push and attaches it to a release for a tag `v*`.

## Files

| File | Contents |
|---|---|
| `src/App.cs` | Start, keyboard/mouse hooks, delay, control |
| `src/AppReader.cs` | Reads menus (Win32) and controls (UI Automation) of the active app, AltGr characters |
| `src/BuiltInLists.cs` | Windows, text and app shortcuts (extendable) |
| `src/Lang.cs` | Texts in four languages |
| `src/Collector.cs` | Filters by the held combination, removes duplicates |
| `src/OverlayWindow.cs` | Overlay window, layout, positions |
| `src/Themes.cs` | The six designs |
| `src/Tray.cs` | Icon and menu in the notification area |
| `src/AboutWindow.cs` | “About” window with licence and disclaimer |
| `installer/installer.nsi` | NSIS installer |

## Limits

- Many modern apps (Office ribbon, browsers, Electron apps) have no readable menu bar. For well-known apps there are therefore built-in lists, for others only what the app exposes through UI Automation.
- In windows running with administrator rights, the app may not detect the keys (Windows security boundary).
- Shortcuts that you changed in Windows or an app still appear with their default value in the lists.
- Word, Excel and PowerPoint have different shortcuts depending on the language. The list follows the language of Windows and does not match if Office runs in another language.

## Disclaimer

The software is provided without any warranty (see [LICENSE](LICENSE)). No guarantee is given that the shortcuts shown are correct or complete.
