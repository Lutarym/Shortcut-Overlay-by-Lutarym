using System;
using System.Collections.Generic;

namespace ShortcutOverlay
{
    /// Feste Listen: systemweite Windows-Kürzel, Textbearbeitung und bekannte Apps.
    /// Format je Zeile: Modifier|Taste|Beschreibung[|Sprachen]
    /// Die Beschreibungen übersetzt Lang.cs. Word, Excel und PowerPoint haben je nach Sprache andere
    /// Kürzel; solche Zeilen nennen am Ende die Sprachen, für die sie gelten (z. B. "|de" oder "|en,ja").
    public static class BuiltInLists
    {
        public const string System = @"
Win|D|Desktop anzeigen / ausblenden
Win|E|Datei-Explorer öffnen
Win|I|Einstellungen öffnen
Win|L|PC sperren
Win|R|Ausführen
Win|S|Suche
Win|A|Schnelleinstellungen
Win|N|Benachrichtigungen & Kalender
Win|V|Zwischenablage-Verlauf
Win|X|Schnellzugriffsmenü (Rechtsklick auf Start)
Win|Tab|Aktive Ansicht / virtuelle Desktops
Win|M|Alle Fenster minimieren
Win|Up|Fenster maximieren
Win|Down|Fenster wiederherstellen / minimieren
Win|Left|Fenster links andocken
Win|Right|Fenster rechts andocken
Win|Z|Andocklayouts
Win|.|Emoji & Symbole
Win|H|Diktieren
Win|K|Verbinden / Übertragen (Cast)
Win|P|Projizieren (Bildschirmmodus)
Win|G|Xbox Game Bar
Win|U|Barrierefreiheit
Win|W|Widgets
Win|C|Copilot
Win|,|Kurz auf den Desktop schauen
Win|Home|Alle außer aktivem Fenster minimieren
Win|1…9|App an Position 1–9 der Taskleiste starten
Win|T|Durch Taskleisten-Apps blättern
Win|B|Infobereich fokussieren
Win|PrtSc|Bildschirmfoto speichern (Bilder › Screenshots)
Win|Pause|Systeminfo
Win|Plus|Bildschirmlupe vergrößern
Win|Minus|Bildschirmlupe verkleinern
Win|Esc|Bildschirmlupe beenden
Win|Space|Eingabesprache wechseln
Win+Shift|S|Bildschirmausschnitt (Snipping Tool)
Win+Shift|R|Bildschirmaufnahme (Snipping Tool)
Win+Shift|M|Minimierte Fenster wiederherstellen
Win+Shift|Left|Fenster auf linken Monitor verschieben
Win+Shift|Right|Fenster auf rechten Monitor verschieben
Win+Shift|Up|Fenster vertikal maximieren
Win+Shift|1…9|Neue Instanz der Taskleisten-App
Win+Shift|C|Textauswahl im Bild (Snipping Tool, je nach Version)
Win+Ctrl|D|Neuen virtuellen Desktop anlegen
Win+Ctrl|F4|Aktuellen virtuellen Desktop schließen
Win+Ctrl|Left|Zum linken Desktop wechseln
Win+Ctrl|Right|Zum rechten Desktop wechseln
Win+Ctrl|Enter|Sprachausgabe ein/aus
Win+Ctrl|C|Farbfilter ein/aus
Win+Ctrl|O|Bildschirmtastatur
Win+Ctrl|Q|Remotehilfe / Schnellhilfe
Win+Ctrl+Shift|B|Grafiktreiber neu starten
Win+Alt|R|Aufnahme starten/stoppen (Game Bar)
Win+Alt|G|Letzte Sekunden aufnehmen (Game Bar)
Win+Alt|PrtSc|Screenshot des Spiels (Game Bar)
Win+Alt|B|HDR ein/aus
Win+Alt|K|Mikrofon stumm (in Anrufen)
Win+Alt|D|Datum & Uhrzeit in der Taskleiste
Ctrl|Esc|Startmenü öffnen
Ctrl+Shift|Esc|Task-Manager
Ctrl+Alt|Del|Sicherheitsbildschirm (Sperren, Abmelden, Task-Manager)
Alt|Tab|Zwischen Fenstern wechseln
Alt|F4|Fenster schließen (auf dem Desktop: Herunterfahren)
Alt|Esc|Fenster der Reihe nach durchlaufen
Alt|Space|Fenstermenü (Verschieben, Größe, Schließen)
Alt|PrtSc|Bildschirmfoto des aktiven Fensters
Alt|Enter|Eigenschaften des ausgewählten Elements
Alt+Shift|Tab|Rückwärts zwischen Fenstern wechseln
Alt+Shift|(allein)|Eingabesprache wechseln
Ctrl+Alt|Tab|Fensterwechsel offen halten
";

        public const string TextEditing = @"
Ctrl|C|Kopieren
Ctrl|X|Ausschneiden
Ctrl|V|Einfügen
Ctrl|Z|Rückgängig
Ctrl|Y|Wiederholen
Ctrl|A|Alles markieren
Ctrl|S|Speichern
Ctrl|O|Öffnen
Ctrl|N|Neu
Ctrl|P|Drucken
Ctrl|F|Suchen
Ctrl|H|Ersetzen
Ctrl|W|Fenster / Tab schließen
Ctrl|Left|Wortweise nach links
Ctrl|Right|Wortweise nach rechts
Ctrl|Backspace|Wort links löschen
Ctrl|Del|Wort rechts löschen
Ctrl|Home|Zum Anfang des Dokuments
Ctrl|End|Zum Ende des Dokuments
Ctrl|Tab|Nächster Tab
Ctrl|Plus|Vergrößern
Ctrl|Minus|Verkleinern
Ctrl|0|Zoom zurücksetzen
Ctrl+Shift|Left|Wortweise links markieren
Ctrl+Shift|Right|Wortweise rechts markieren
Ctrl+Shift|Home|Bis Dokumentanfang markieren
Ctrl+Shift|End|Bis Dokumentende markieren
Ctrl+Shift|Tab|Vorheriger Tab
Ctrl+Shift|V|Ohne Formatierung einfügen (in vielen Apps)
Ctrl+Shift|Z|Wiederholen (in vielen Apps)
";

        static readonly Dictionary<string, (string name, string table)> Apps = new Dictionary<string, (string, string)>(StringComparer.OrdinalIgnoreCase)
        {
            ["explorer"] = ("Datei-Explorer", @"
Ctrl|E|Suchfeld
Ctrl|F|Suchfeld
Ctrl|L|Adressleiste
Ctrl|N|Neues Fenster
Ctrl|T|Neuer Tab
Ctrl|W|Tab / Fenster schließen
Ctrl|D|In den Papierkorb
Ctrl|Mausrad|Symbolgröße ändern
Ctrl+Shift|N|Neuer Ordner
Ctrl+Shift|E|Alle übergeordneten Ordner anzeigen
Ctrl+Shift|C|Als Pfad kopieren
Ctrl+Shift|1…8|Ansicht wechseln (Symbole, Liste, Details …)
Alt|Up|Übergeordneter Ordner
Alt|Left|Zurück
Alt|Right|Vor
Alt|Enter|Eigenschaften
Alt|D|Adressleiste
Alt|P|Vorschaufenster ein/aus
Alt+Shift|P|Detailbereich ein/aus
"),
            ["browser"] = ("Browser", @"
Ctrl|T|Neuer Tab
Ctrl|N|Neues Fenster
Ctrl|W|Tab schließen
Ctrl|L|Adressleiste
Ctrl|D|Lesezeichen setzen
Ctrl|F|Auf Seite suchen
Ctrl|H|Verlauf
Ctrl|J|Downloads
Ctrl|R|Neu laden
Ctrl|P|Drucken
Ctrl|U|Seitenquelltext
Ctrl|Tab|Nächster Tab
Ctrl|1…8|Zu Tab 1–8
Ctrl|9|Zum letzten Tab
Ctrl|Plus|Vergrößern
Ctrl|Minus|Verkleinern
Ctrl|0|Zoom zurücksetzen
Ctrl|Enter|www. … .com ergänzen
Ctrl+Shift|T|Geschlossenen Tab wieder öffnen
Ctrl+Shift|N|Inkognito / InPrivate-Fenster
Ctrl+Shift|P|Privates Fenster (Firefox)
Ctrl+Shift|B|Lesezeichenleiste ein/aus
Ctrl+Shift|O|Lesezeichen verwalten
Ctrl+Shift|Del|Browserdaten löschen
Ctrl+Shift|Tab|Vorheriger Tab
Ctrl+Shift|I|Entwicklertools
Ctrl+Shift|R|Neu laden ohne Cache
Ctrl+Shift|W|Fenster schließen
Alt|Left|Zurück
Alt|Right|Vor
Alt|Home|Startseite
Alt|D|Adressleiste
Alt|F|Browser-Menü
"),
            ["winword"] = ("Word", @"
Ctrl|E|Zentrieren
Ctrl|L|Linksbündig|de,en,ja
Ctrl|R|Rechtsbündig|de,en,ja
Ctrl|B|Blocksatz|de
Ctrl|J|Blocksatz|en,fr,ja
Ctrl|B|Fett|en,ja
Ctrl|G|Fett|fr
Ctrl|I|Kursiv|en,fr,ja
Ctrl|U|Unterstrichen|en,fr,ja
Ctrl|K|Link einfügen
Ctrl|Enter|Seitenumbruch
Ctrl|1|Einfacher Zeilenabstand
Ctrl|2|Doppelter Zeilenabstand
Ctrl|5|1,5-facher Zeilenabstand
Ctrl+Shift|F|Fett|de
Ctrl+Shift|K|Kursiv|de
Ctrl+Shift|U|Unterstrichen|de
Ctrl+Shift|C|Format übertragen (kopieren)
Ctrl+Shift|V|Format übertragen (einfügen)
Ctrl+Shift|L|Aufzählung
Ctrl+Shift|N|Standard-Formatvorlage
Ctrl+Shift|>|Schrift vergrößern
Ctrl+Shift|<|Schrift verkleinern
Ctrl+Alt|1…3|Überschrift 1–3
Ctrl+Alt|M|Kommentar einfügen
Alt|F8|Makros
Alt+Shift|Up|Absatz nach oben verschieben
Alt+Shift|Down|Absatz nach unten verschieben
"),
            ["excel"] = ("Excel", @"
Ctrl|1|Zellen formatieren
Ctrl|Space|Ganze Spalte markieren
Ctrl|Left|Zum Rand des Datenbereichs
Ctrl|Home|Zu Zelle A1
Ctrl|End|Zur letzten benutzten Zelle
Ctrl|Bild ↑|Vorheriges Blatt
Ctrl|Bild ↓|Nächstes Blatt
Ctrl|D|Nach unten ausfüllen|de,en,ja
Ctrl|R|Nach rechts ausfüllen|de,en,ja
Ctrl|T|Als Tabelle formatieren
Ctrl|K|Link einfügen
Ctrl|;|Aktuelles Datum
Ctrl|Enter|Eingabe in alle markierten Zellen
Ctrl|-|Zellen löschen
Ctrl|+|Zellen einfügen
Ctrl+Shift|;|Aktuelle Uhrzeit
Ctrl+Shift|L|Filter ein/aus
Ctrl+Shift|Enter|Matrixformel
Ctrl+Shift|$|Währungsformat
Ctrl+Shift|%|Prozentformat
Ctrl+Shift|Space|Alles markieren
Alt|Enter|Zeilenumbruch in der Zelle
Alt|=|AutoSumme
Alt|Down|Auswahlliste öffnen
Alt|F1|Diagramm einfügen
Alt|F11|VBA-Editor
"),
            ["powerpnt"] = ("PowerPoint", @"
Ctrl|M|Neue Folie
Ctrl|D|Duplizieren
Ctrl|G|Gruppieren|de,en,ja
Ctrl|K|Link einfügen
Ctrl|E|Zentrieren
Ctrl|L|Linksbündig|de,en,ja
Ctrl|R|Rechtsbündig|de,en,ja
Ctrl+Shift|G|Gruppierung aufheben|de,en,ja
Ctrl+Shift|C|Format kopieren
Ctrl+Shift|V|Format einfügen
Ctrl+Shift|>|Schrift vergrößern
Ctrl+Shift|<|Schrift verkleinern
Alt|F5|Referentenansicht
"),
            ["outlook"] = ("Outlook", @"
Ctrl|N|Neue E-Mail
Ctrl|R|Antworten
Ctrl|F|Weiterleiten
Ctrl|Enter|Senden
Ctrl|1|E-Mail
Ctrl|2|Kalender
Ctrl|3|Kontakte
Ctrl|4|Aufgaben
Ctrl|Q|Als gelesen markieren
Ctrl|U|Als ungelesen markieren
Ctrl|E|Suchen
Ctrl|K|Namen überprüfen
Ctrl+Shift|R|Allen antworten
Ctrl+Shift|M|Neue Nachricht
Ctrl+Shift|A|Neuer Termin
Ctrl+Shift|Q|Neue Besprechung
Ctrl+Shift|K|Neue Aufgabe
Ctrl+Shift|C|Neuer Kontakt
Ctrl+Shift|V|In Ordner verschieben
Alt|S|Senden
"),
            ["code"] = ("Visual Studio Code", @"
Ctrl|P|Datei schnell öffnen
Ctrl|B|Seitenleiste ein/aus
Ctrl|J|Panel ein/aus
Ctrl|D|Nächstes Vorkommen markieren
Ctrl|L|Zeile markieren
Ctrl|G|Gehe zu Zeile
Ctrl|/|Zeile auskommentieren
Ctrl|K|Akkord-Präfix (z. B. Strg+K Strg+S)
Ctrl|W|Editor schließen
Ctrl|\|Editor teilen
Ctrl|,|Einstellungen
Ctrl|`|Terminal
Ctrl|Space|Vorschläge
Ctrl|Enter|Zeile darunter einfügen
Ctrl+Shift|P|Befehlspalette
Ctrl+Shift|E|Explorer
Ctrl+Shift|F|In Dateien suchen
Ctrl+Shift|H|In Dateien ersetzen
Ctrl+Shift|G|Quellcodeverwaltung
Ctrl+Shift|X|Erweiterungen
Ctrl+Shift|D|Ausführen & Debuggen
Ctrl+Shift|K|Zeile löschen
Ctrl+Shift|L|Alle Vorkommen markieren
Ctrl+Shift|O|Gehe zu Symbol
Ctrl+Shift|N|Neues Fenster
Ctrl+Shift|T|Geschlossenen Editor öffnen
Ctrl+Shift|`|Neues Terminal
Ctrl+Shift|Enter|Zeile darüber einfügen
Alt|Up|Zeile nach oben verschieben
Alt|Down|Zeile nach unten verschieben
Alt|Left|Zurück
Alt|Right|Vor
Alt|Z|Zeilenumbruch ein/aus
Alt+Shift|Up|Zeile nach oben kopieren
Alt+Shift|Down|Zeile nach unten kopieren
Alt+Shift|F|Dokument formatieren
Ctrl+Alt|Up|Cursor darüber hinzufügen
Ctrl+Alt|Down|Cursor darunter hinzufügen
"),
            ["notepad"] = ("Editor", @"
Ctrl|N|Neuer Tab
Ctrl|O|Öffnen
Ctrl|S|Speichern
Ctrl|W|Tab schließen
Ctrl|F|Suchen
Ctrl|H|Ersetzen
Ctrl|G|Gehe zu
Ctrl|P|Drucken
Ctrl|Plus|Vergrößern
Ctrl|Minus|Verkleinern
Ctrl|0|Zoom zurücksetzen
Ctrl+Shift|N|Neues Fenster
Ctrl+Shift|S|Speichern unter
Ctrl+Alt|S|Alle speichern
"),
            ["teams"] = ("Teams", @"
Ctrl|E|Suchen
Ctrl|N|Neuer Chat
Ctrl|1…6|Bereiche wechseln
Ctrl|.|Kurzbefehle anzeigen
Ctrl+Shift|M|Mikrofon stumm/an
Ctrl+Shift|O|Kamera an/aus
Ctrl+Shift|K|Hand heben/senken
Ctrl+Shift|E|Bildschirm freigeben
Ctrl+Shift|A|Anruf annehmen (Audio)
Ctrl+Shift|H|Auflegen
Ctrl+Shift|X|Textfeld erweitern
"),
        };

        static readonly Dictionary<string, string> Aliases = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase)
        {
            ["chrome"] = "browser", ["msedge"] = "browser", ["firefox"] = "browser", ["brave"] = "browser",
            ["opera"] = "browser", ["vivaldi"] = "browser", ["arc"] = "browser", ["librewolf"] = "browser", ["waterfox"] = "browser",
            ["ms-teams"] = "teams", ["msteams"] = "teams",
            ["code - insiders"] = "code", ["cursor"] = "code", ["vscodium"] = "code",
        };

        static readonly Dictionary<string, List<Shortcut>> Cache = new Dictionary<string, List<Shortcut>>();

        static List<Shortcut> Parsed(string id, string table)
        {
            lock (Cache)
            {
                if (!Cache.TryGetValue(id, out var l)) { l = Keys.ParseTable(table); Cache[id] = l; }
                return l;
            }
        }

        public static List<Shortcut> SystemList => Parsed("@system", System);
        public static List<Shortcut> TextList => Parsed("@text", TextEditing);

        public static (string name, List<Shortcut> list)? ForProcess(string processName)
        {
            if (string.IsNullOrEmpty(processName)) return null;
            var id = processName;
            if (Aliases.TryGetValue(id, out var a)) id = a;
            if (!Apps.TryGetValue(id, out var entry)) return null;
            return (Lang.T(entry.name), Parsed(id, entry.table));
        }
    }
}
