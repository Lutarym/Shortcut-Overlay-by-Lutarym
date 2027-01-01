import AppKit
import ApplicationServices

/// Liest per Accessibility-API alle Tastenkürzel aus der Menüleiste einer App.
/// Wird auf einem Hintergrund-Thread aufgerufen.
final class MenuShortcutReader {
    private let maxItems = 4000
    private let maxDepth = 8

    private static let attributes: [String] = [
        kAXTitleAttribute,
        "AXMenuItemCmdChar",
        "AXMenuItemCmdModifiers",
        "AXMenuItemCmdGlyph",
        kAXEnabledAttribute,
        kAXChildrenAttribute,
        kAXRoleAttribute,
    ]

    func readShortcuts(pid: pid_t) -> [ShortcutSection] {
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 1.0)

        var menuBarRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(app, kAXMenuBarAttribute as CFString, &menuBarRef) == .success,
              let menuBarObj = menuBarRef,
              CFGetTypeID(menuBarObj) == AXUIElementGetTypeID() else { return [] }
        let menuBar = menuBarObj as! AXUIElement

        var count = 0
        var sections: [ShortcutSection] = []
        var seenKeys = Set<String>()

        for (index, barItem) in children(of: menuBar).enumerated() {
            var title = stringAttribute(barItem, kAXTitleAttribute) ?? ""
            if index == 0 { title = T("Apple-Menü") }
            var items: [ShortcutItem] = []
            collect(barItem, path: [], depth: 0, into: &items, count: &count)
            // Doppelte Kürzel (z. B. alternative Menüeinträge) nur einmal zeigen
            items = items.filter { seenKeys.insert($0.modifiers.symbols + $0.key).inserted }
            if !items.isEmpty { sections.append(ShortcutSection(title: title, items: items)) }
            if count >= maxItems { break }
        }
        return sections
    }

    private func collect(_ element: AXUIElement, path: [String], depth: Int,
                         into items: inout [ShortcutItem], count: inout Int) {
        guard depth <= maxDepth, count < maxItems else { return }

        var valuesRef: CFArray?
        let err = AXUIElementCopyMultipleAttributeValues(
            element, Self.attributes as CFArray, AXCopyMultipleAttributeOptions(rawValue: 0), &valuesRef)
        guard err == .success, let values = valuesRef as? [AnyObject],
              values.count == Self.attributes.count else { return }

        let title = (values[0] as? String) ?? ""
        let cmdChar = (values[1] as? String) ?? ""
        let modifiers = (values[2] as? NSNumber)?.intValue ?? 0
        let glyph = (values[3] as? NSNumber)?.intValue ?? 0
        let enabled = (values[4] as? NSNumber)?.boolValue ?? true
        let kids: [AXUIElement] = ((values[5] as? [AnyObject]) ?? []).compactMap { obj in
            CFGetTypeID(obj) == AXUIElementGetTypeID() ? (obj as! AXUIElement) : nil
        }
        let role = (values[6] as? String) ?? ""
        let isMenuItem = role == (kAXMenuItemRole as String)

        if isMenuItem, !title.isEmpty {
            var key: String?
            if glyph != 0, let g = KeySymbols.glyphs[glyph] {
                key = g
            } else if !cmdChar.isEmpty {
                key = KeySymbols.symbol(forMenuChar: cmdChar)
            }
            if let key {
                let fullTitle = (path + [title]).joined(separator: " › ")
                items.append(ShortcutItem(key: key, title: fullTitle,
                                          modifiers: ModifierCombo(axModifiers: modifiers),
                                          enabled: enabled))
                count += 1
            }
        }

        let childPath = (isMenuItem && !title.isEmpty) ? path + [title] : path
        for child in kids {
            collect(child, path: childPath, depth: depth + 1, into: &items, count: &count)
        }
    }

    private func children(of element: AXUIElement) -> [AXUIElement] {
        var ref: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, kAXChildrenAttribute as CFString, &ref) == .success,
              let array = ref as? [AnyObject] else { return [] }
        return array.compactMap { obj in
            CFGetTypeID(obj) == AXUIElementGetTypeID() ? (obj as! AXUIElement) : nil
        }
    }

    private func stringAttribute(_ element: AXUIElement, _ name: String) -> String? {
        var ref: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, name as CFString, &ref) == .success else { return nil }
        return ref as? String
    }
}
