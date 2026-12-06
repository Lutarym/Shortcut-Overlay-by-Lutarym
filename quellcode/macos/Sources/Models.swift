import AppKit

/// Eine Kombination aus Modifier-Tasten (⌃ ⌥ ⇧ ⌘).
struct ModifierCombo: Hashable {
    var command: Bool
    var option: Bool
    var control: Bool
    var shift: Bool
    /// fn-/Globus-Taste
    var function: Bool

    init(command: Bool = false, option: Bool = false, control: Bool = false, shift: Bool = false,
         function: Bool = false) {
        self.command = command
        self.option = option
        self.control = control
        self.shift = shift
        self.function = function
    }

    /// Aus den Flags eines NSEvent. Das .function-Flag wird NICHT übernommen, weil macOS es auch
    /// bei Pfeil- und F-Tasten ohne gedrückte fn-Taste setzt; `function` wird separat ermittelt.
    init(flags: NSEvent.ModifierFlags, function: Bool = false) {
        self.init(command: flags.contains(.command),
                  option: flags.contains(.option),
                  control: flags.contains(.control),
                  shift: flags.contains(.shift),
                  function: function)
    }

    /// Aus dem Accessibility-Attribut "AXMenuItemCmdModifiers".
    /// Bit 0 = Shift, Bit 1 = Option, Bit 2 = Control, Bit 3 = KEIN Command.
    init(axModifiers m: Int) {
        self.init(command: (m & 8) == 0,
                  option: (m & 2) != 0,
                  control: (m & 4) != 0,
                  shift: (m & 1) != 0)
    }

    /// Aus einer Symbolzeichenkette wie "⌃⇧⌘" oder "fn⌃".
    init(symbols: String) {
        self.init(command: symbols.contains("⌘"),
                  option: symbols.contains("⌥"),
                  control: symbols.contains("⌃"),
                  shift: symbols.contains("⇧"),
                  function: symbols.contains("fn") || symbols.contains("🌐"))
    }

    /// Mindestens eine der Auslösetasten (⌘, ⌥, ⌃, fn) ist gedrückt.
    var isTrigger: Bool { command || option || control || function }

    /// Symbole in der von macOS üblichen Reihenfolge.
    var symbols: String {
        var s = ""
        if function { s += "fn " }
        if control { s += "⌃" }
        if option { s += "⌥" }
        if shift { s += "⇧" }
        if command { s += "⌘" }
        return s
    }

    var names: String {
        var n: [String] = []
        if function { n.append("fn") }
        if control { n.append("Control") }
        if option { n.append("Option") }
        if shift { n.append("Shift") }
        if command { n.append("Command") }
        return n.joined(separator: " + ")
    }
}

struct ShortcutItem: Identifiable {
    let id = UUID()
    /// Anzuzeigende Taste ohne Modifier, z. B. "C" oder "←".
    let key: String
    let title: String
    let modifiers: ModifierCombo
    var enabled: Bool = true
}

struct ShortcutSection: Identifiable {
    let id = UUID()
    let title: String
    var items: [ShortcutItem]
}
