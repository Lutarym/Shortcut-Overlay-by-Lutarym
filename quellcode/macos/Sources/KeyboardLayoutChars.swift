import Carbon

/// Ermittelt, welche Sonderzeichen ⌥ (bzw. ⌥⇧) auf dem aktuellen Tastaturlayout erzeugt,
/// z. B. auf dem deutschen Layout ⌥L = @, ⌥E = €, ⌥5 = [.
enum KeyboardLayoutChars {

    static func section(shift: Bool) -> ShortcutSection? {
        guard let source = TISCopyCurrentKeyboardLayoutInputSource()?.takeRetainedValue(),
              let ptr = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData) else { return nil }
        let data = Unmanaged<CFData>.fromOpaque(ptr).takeUnretainedValue() as Data
        let keyboardType = UInt32(LMGetKbdType())
        let combo = ModifierCombo(option: true, shift: shift)
        // Carbon-Modifier (optionKey = 0x0800, shiftKey = 0x0200) >> 8
        let modState = UInt32(((optionKey | (shift ? shiftKey : 0)) >> 8) & 0xFF)

        var items: [ShortcutItem] = []
        data.withUnsafeBytes { raw in
            guard let layout = raw.baseAddress?.assumingMemoryBound(to: UCKeyboardLayout.self) else { return }
            // Virtuelle Tastencodes 0…50 sind die Zeichentasten (ohne Return, Tab, Leertaste)
            for keyCode in 0...50 where ![36, 48, 49].contains(keyCode) {
                guard let base = translate(layout, keyCode, 0, keyboardType),
                      let out = translate(layout, keyCode, modState, keyboardType),
                      isPrintable(base.text), isPrintable(out.text),
                      out.text != base.text else { continue }
                let key = base.text.uppercased().count == base.text.count ? base.text.uppercased() : base.text
                let title = out.isDeadKey ? T("{0}  (Akzent-Taste)", out.text) : out.text
                items.append(ShortcutItem(key: key, title: title, modifiers: combo))
            }
        }
        return items.isEmpty ? nil : ShortcutSection(title: T("Sonderzeichen (Tastaturlayout)"), items: items)
    }

    private static func translate(_ layout: UnsafePointer<UCKeyboardLayout>, _ keyCode: Int,
                                  _ modifiers: UInt32, _ keyboardType: UInt32) -> (text: String, isDeadKey: Bool)? {
        var deadKeyState: UInt32 = 0
        var chars = [UniChar](repeating: 0, count: 8)
        var length = 0
        var status = UCKeyTranslate(layout, UInt16(keyCode), UInt16(kUCKeyActionDown), modifiers,
                                    keyboardType, 0, &deadKeyState, chars.count, &length, &chars)
        guard status == 0 else { return nil }
        var isDead = false
        if deadKeyState != 0 {
            // Tottaste: das Akzentzeichen selbst ermitteln
            isDead = true
            deadKeyState = 0
            status = UCKeyTranslate(layout, UInt16(keyCode), UInt16(kUCKeyActionDown), modifiers,
                                    keyboardType, OptionBits(kUCKeyTranslateNoDeadKeysMask),
                                    &deadKeyState, chars.count, &length, &chars)
            guard status == 0 else { return nil }
        }
        guard length > 0 else { return nil }
        return (String(utf16CodeUnits: chars, count: length), isDead)
    }

    private static func isPrintable(_ s: String) -> Bool {
        !s.isEmpty && !s.unicodeScalars.contains { $0.value < 0x20 || $0.value == 0x7F || (0xF700...0xF8FF).contains($0.value) }
    }
}
