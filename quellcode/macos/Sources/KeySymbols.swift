import Foundation

/// Übersetzt Tasten aus Menüeinträgen in lesbare Symbole.
enum KeySymbols {

    /// Werte von "AXMenuItemCmdGlyph" (Carbon kMenu…Glyph-Konstanten).
    static let glyphs: [Int: String] = {
        var g: [Int: String] = [
            0x02: "⇥", 0x03: "⇤", 0x04: "⌤", 0x05: "⇧", 0x06: "⌃", 0x07: "⌥",
            0x09: T("Leertaste"), 0x0A: "⌦", 0x0B: "↩", 0x0C: "↩", 0x0D: "↩",
            0x11: "⌘", 0x17: "⌫", 0x1B: "⎋", 0x1C: "⌧",
            0x62: "⇞", 0x63: "⇪", 0x64: "←", 0x65: "→", 0x66: "↖", 0x67: T("Hilfe"),
            0x68: "↑", 0x69: "↘", 0x6A: "↓", 0x6B: "⇟", 0x6E: "⌽",
            0x87: "F13", 0x88: "F14", 0x89: "F15", 0x8C: "⏏",
            0x8F: "F16", 0x90: "F17", 0x91: "F18", 0x92: "F19",
        ]
        for i in 0..<12 { g[0x6F + i] = "F\(i + 1)" }   // F1 … F12
        return g
    }()

    /// Wandelt das Zeichen aus "AXMenuItemCmdChar" in ein Anzeige-Symbol um.
    static func symbol(forMenuChar s: String) -> String {
        guard let scalar = s.unicodeScalars.first else { return s }
        switch scalar.value {
        case 0x08, 0x7F: return "⌫"
        case 0x09: return "⇥"
        case 0x03: return "⌤"
        case 0x0D: return "↩"
        case 0x1B: return "⎋"
        case 0x20: return T("Leertaste")
        case 0xF700: return "↑"
        case 0xF701: return "↓"
        case 0xF702: return "←"
        case 0xF703: return "→"
        case 0xF704...0xF726: return "F\(scalar.value - 0xF703)"
        case 0xF728: return "⌦"
        case 0xF729: return "↖"
        case 0xF72B: return "↘"
        case 0xF72C: return "⇞"
        case 0xF72D: return "⇟"
        default:
            let upper = s.uppercased()
            return upper.count == s.count ? upper : s   // "ß" nicht zu "SS" machen
        }
    }
}
