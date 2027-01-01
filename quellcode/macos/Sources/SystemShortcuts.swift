import Foundation

/// Systemweite Kürzel, die in keinem App-Menü stehen (Fallback-Liste).
/// Eigene Einträge einfach unten ergänzen: (Modifier-Symbole, Taste, Beschreibung).
enum SystemShortcuts {

    private static let system: [(String, String, String)] = [
        // Command
        ("⌘", "Leertaste", "Spotlight-Suche"),
        ("⌘", "⇥", "Zwischen Apps wechseln"),
        ("⌘", ".", "Abbrechen (in Dialogen)"),
        // Shift + Command
        ("⇧⌘", "3", "Bildschirmfoto: ganzer Bildschirm"),
        ("⇧⌘", "4", "Bildschirmfoto: Auswahl"),
        ("⇧⌘", "5", "Bildschirmfoto & Bildschirmaufnahme"),
        ("⇧⌘", "⇥", "Apps rückwärts wechseln"),
        ("⇧⌘", "/", "Hilfe-Menü durchsuchen"),
        // Control + Shift + Command
        ("⌃⇧⌘", "3", "Bildschirmfoto in Zwischenablage"),
        ("⌃⇧⌘", "4", "Auswahl-Bildschirmfoto in Zwischenablage"),
        // Option + Command
        ("⌥⌘", "⎋", "Sofort beenden …"),
        ("⌥⌘", "D", "Dock ein-/ausblenden"),
        ("⌥⌘", "Leertaste", "Finder-Suchfenster"),
        // Control + Command
        ("⌃⌘", "Q", "Bildschirm sperren"),
        ("⌃⌘", "Leertaste", "Emoji & Symbole"),
        ("⌃⌘", "F", "Vollbild ein/aus"),
        ("⌃⌘", "D", "Wort im Lexikon nachschlagen"),
        // Control
        ("⌃", "↑", "Mission Control"),
        ("⌃", "↓", "App-Exposé (Fenster der App)"),
        ("⌃", "←", "Zum linken Space"),
        ("⌃", "→", "Zum rechten Space"),
        ("⌃", "Leertaste", "Eingabequelle wechseln"),
        ("⌃", "F2", "Menüleiste fokussieren"),
        ("⌃", "F3", "Dock fokussieren"),
        // fn / Globus
        ("fn", "E", "Emoji & Symbole"),
        ("fn", "F", "Vollbild ein/aus"),
        ("fn", "C", "Kontrollzentrum"),
        ("fn", "N", "Mitteilungszentrale"),
        ("fn", "A", "Dock anzeigen/fokussieren"),
        ("fn", "Q", "Schnellnotiz"),
        ("fn", "H", "Schreibtisch anzeigen"),
        ("fn", "F1–F12", "Als normale Funktionstasten"),
    ]

    /// Fenster anordnen mit fn + ⌃ (ab macOS 15).
    private static let windowTiling: [(String, String, String)] = [
        ("fn⌃", "←", "Fenster links anordnen"),
        ("fn⌃", "→", "Fenster rechts anordnen"),
        ("fn⌃", "↑", "Fenster oben anordnen"),
        ("fn⌃", "↓", "Fenster unten anordnen"),
        ("fn⌃", "F", "Fenster füllen"),
        ("fn⌃", "C", "Fenster zentrieren"),
        ("fn⌃", "R", "Vorherige Fenstergröße"),
    ]

    private static let textEditing: [(String, String, String)] = [
        // Command
        ("⌘", "←", "Zum Zeilenanfang"),
        ("⌘", "→", "Zum Zeilenende"),
        ("⌘", "↑", "Zum Dokumentanfang"),
        ("⌘", "↓", "Zum Dokumentende"),
        ("⌘", "⌫", "Bis Zeilenanfang löschen"),
        ("⇧⌘", "←", "Bis Zeilenanfang markieren"),
        ("⇧⌘", "→", "Bis Zeilenende markieren"),
        ("⇧⌘", "↑", "Bis Dokumentanfang markieren"),
        ("⇧⌘", "↓", "Bis Dokumentende markieren"),
        // Option
        ("⌥", "←", "Ein Wort zurück"),
        ("⌥", "→", "Ein Wort vor"),
        ("⌥", "↑", "Zum Absatzanfang"),
        ("⌥", "↓", "Zum Absatzende"),
        ("⌥", "⌫", "Wort links löschen"),
        ("⌥⇧", "←", "Wort links markieren"),
        ("⌥⇧", "→", "Wort rechts markieren"),
        // Control (Emacs-Kürzel, funktionieren in fast allen Textfeldern)
        ("⌃", "A", "Zum Zeilen-/Absatzanfang"),
        ("⌃", "E", "Zum Zeilen-/Absatzende"),
        ("⌃", "F", "Ein Zeichen vor"),
        ("⌃", "B", "Ein Zeichen zurück"),
        ("⌃", "N", "Nächste Zeile"),
        ("⌃", "P", "Vorherige Zeile"),
        ("⌃", "D", "Zeichen rechts löschen"),
        ("⌃", "H", "Zeichen links löschen"),
        ("⌃", "K", "Bis Zeilenende ausschneiden"),
        ("⌃", "Y", "Ausgeschnittenes einfügen"),
        ("⌃", "T", "Zeichen vertauschen"),
        ("⌃", "O", "Zeilenumbruch nach Cursor"),
        // fn / Globus
        ("fn", "⌫", "Zeichen rechts löschen"),
        ("fn", "←", "Pos1 (an den Anfang)"),
        ("fn", "→", "Ende (ans Ende)"),
        ("fn", "↑", "Bild auf"),
        ("fn", "↓", "Bild ab"),
    ]

    static func sections(for combo: ModifierCombo) -> [ShortcutSection] {
        func make(_ title: String, _ list: [(String, String, String)]) -> ShortcutSection? {
            let items = list
                .filter { ModifierCombo(symbols: $0.0) == combo }
                .map { ShortcutItem(key: T($0.1), title: T($0.2), modifiers: combo) }
            return items.isEmpty ? nil : ShortcutSection(title: T(title), items: items)
        }
        let hasTiling = ProcessInfo.processInfo.isOperatingSystemAtLeast(
            OperatingSystemVersion(majorVersion: 15, minorVersion: 0, patchVersion: 0))
        return [make("System", system),
                hasTiling ? make("Fenster", windowTiling) : nil,
                make("Textbearbeitung", textEditing)].compactMap { $0 }
    }
}
