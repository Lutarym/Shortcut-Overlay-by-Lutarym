# Hochladen auf GitHub und Release v1.2 anlegen

Repo: <https://github.com/Lutarym/Shortcut-Overlay-by-Lutarym>

## 1. Dateien ins Repo hochladen

Die Installationsdateien (`.dmg`, `.zip`) gehören **nicht** ins Repo, sondern als Anhänge ins Release (Schritt 2). `.gitignore` schließt sie bereits aus.

### Variante A: GitHub Desktop

1. GitHub Desktop öffnen, mit dem GitHub-Konto anmelden.
2. *File › Add Local Repository…* → den Ordner `Shortcut-Overlay-by-Lutarym` wählen.
   Meldet GitHub Desktop, dass es noch kein Git-Repository ist: *create a repository* wählen (Name unverändert lassen, keine README/Lizenz hinzufügen – sind schon da).
3. Unten links eine Commit-Nachricht eingeben, z. B. `Version 1.2`, und **Commit to main** klicken.
4. **Publish repository** bzw. *Repository › Repository Settings › Remote* auf
   `https://github.com/Lutarym/Shortcut-Overlay-by-Lutarym.git` setzen, dann **Push origin**.

### Variante B: Terminal

```bash
cd ~/Documents/Shortcut-Overlay-by-Lutarym
git init -b main            # nur falls noch kein .git-Ordner existiert
git add .
git commit -m "Version 1.2"
git remote add origin https://github.com/Lutarym/Shortcut-Overlay-by-Lutarym.git
git push -u origin main
```

Beim Push fragt Git nach Benutzername und Passwort: als Passwort ein *Personal Access Token* verwenden (GitHub › Settings › Developer settings › Personal access tokens) oder vorher `gh auth login` mit der GitHub CLI ausführen.

## 2. Release v1.2 anlegen

1. Auf GitHub im Repo rechts auf **Releases** › **Draft a new release** (oder **Create a new release**).
2. **Choose a tag** → `v1.2` eintippen → *Create new tag: v1.2 on publish*.
3. **Release title:** `Shortcut Overlay 1.2`
4. **Beschreibung**, z. B.:

   ```
   Neu in 1.2: Autostart beim Anmelden (im ⌘-Menü, Frage beim ersten Start).
   Seit 1.1: Position wählbar, 6 Designs, fn-Taste, Über-Fenster, Intel-Version.

   Welche Datei?
   - Apple Silicon (M1, M2, M3 …): ShortcutOverlay-AppleSilicon.dmg
   - Intel: ShortcutOverlay-Intel.dmg (macOS 12.3+ empfohlen)
   - Windows 10/11: ShortcutOverlay-Setup-1.0.0.exe (SmartScreen: „Weitere Informationen › Trotzdem ausführen“)

   Die App ist nicht notarisiert: beim ersten Start unter
   Systemeinstellungen › Datenschutz & Sicherheit auf „Dennoch öffnen“ klicken.
   Danach unter … › Bedienungshilfen „ShortcutOverlay“ einschalten.

   Ohne Gewähr – keine Garantie auf Richtigkeit oder Vollständigkeit der Kürzel.
   ```

5. Unten bei **Attach binaries** diese vier Dateien hineinziehen
   (aus `~/Documents/ShortcutOverlay/dist/` oder nach `macos/make-dmg.sh` aus `macos/dist/`):
   - `ShortcutOverlay-AppleSilicon.dmg`
   - `ShortcutOverlay-AppleSilicon-app.zip`
   - `ShortcutOverlay-Intel.dmg`
   - `ShortcutOverlay-Intel-app.zip`
   - `ShortcutOverlay-Setup-1.0.0.exe` (Windows-Installer)

   Den Windows-Installer baut außerdem der GitHub-Workflow `.github/workflows/windows.yml` automatisch (dann mit der Tag-Version im Namen, z. B. `ShortcutOverlay-Setup-1.2.exe`) und hängt ihn an, sobald der Tag `v1.2` gepusht bzw. das Release veröffentlicht wird. Hast du ihn schon manuell angehängt, ist das kein Problem.
6. Optional die `INSTALLATION.txt` mit anhängen.
7. **Publish release**.

Für spätere Versionen: Version in `macos/Info.plist` erhöhen (`CFBundleShortVersionString`, `CFBundleVersion`), `CHANGELOG.md` ergänzen, `macos/make-dmg.sh` ausführen, committen/pushen und ein neues Release mit neuem Tag anlegen.
