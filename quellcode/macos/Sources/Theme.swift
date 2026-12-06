import AppKit
import SwiftUI

// MARK: - Designs

enum OverlayBackground {
    case glass
    case solid(NSColor)
    case gradient(NSColor, NSColor)
}

enum KeyCapStyle {
    case capsule    // Taste in abgerundeter Kappe
    case brackets   // Taste als „[ C ]“
}

struct OverlayTheme {
    let id: String
    let name: String
    let background: OverlayBackground
    /// nil = folgt Hell/Dunkel des Systems
    let appearance: NSAppearance.Name?
    let cornerRadius: CGFloat
    let borderColor: NSColor?
    let primaryText: Color?
    let secondaryText: Color?
    let keyBackground: Color
    let keyText: Color?
    let keyStyle: KeyCapStyle
    let monospaced: Bool
    let fontSize: CGFloat
    let smallFontSize: CGFloat
    let titleFontSize: CGFloat
    let rowSpacing: CGFloat
    let columnWidth: CGFloat
    let columnSpacing: CGFloat
    let padding: CGFloat
    let showsAppIcon: Bool

    var primary: Color { primaryText ?? .primary }
    var secondary: Color { secondaryText ?? .secondary }

    /// Geschätzte Höhe einer Zeile (für die Spaltenaufteilung).
    var rowHeight: CGFloat { fontSize + 6 + rowSpacing }
    /// Höhe von Kopfbereich und Rändern (für die Spaltenaufteilung).
    var chromeHeight: CGFloat { titleFontSize * 2 + 40 + padding * 2 }

    func font(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: monospaced ? .monospaced : .default)
    }

    var keyFont: Font {
        .system(size: fontSize, weight: .semibold, design: monospaced ? .monospaced : .rounded)
    }

    // MARK: Die sechs Designs

    static let glass = OverlayTheme(
        id: "glass", name: "Glas",
        background: .glass, appearance: nil,
        cornerRadius: 14, borderColor: nil,
        primaryText: nil, secondaryText: nil,
        keyBackground: Color.primary.opacity(0.12), keyText: nil, keyStyle: .capsule,
        monospaced: false, fontSize: 12, smallFontSize: 10, titleFontSize: 22,
        rowSpacing: 3, columnWidth: 270, columnSpacing: 22, padding: 16, showsAppIcon: true)

    static let dark = OverlayTheme(
        id: "dark", name: "Dunkel",
        background: .solid(NSColor(calibratedWhite: 0.07, alpha: 1)), appearance: .darkAqua,
        cornerRadius: 14, borderColor: NSColor(calibratedWhite: 1, alpha: 0.10),
        primaryText: .white, secondaryText: Color(white: 0.62),
        keyBackground: Color(white: 0.27), keyText: .white, keyStyle: .capsule,
        monospaced: false, fontSize: 12, smallFontSize: 10, titleFontSize: 22,
        rowSpacing: 3, columnWidth: 270, columnSpacing: 22, padding: 16, showsAppIcon: true)

    static let light = OverlayTheme(
        id: "light", name: "Hell",
        background: .solid(.white), appearance: .aqua,
        cornerRadius: 14, borderColor: NSColor(calibratedWhite: 0, alpha: 0.12),
        primaryText: Color(white: 0.1), secondaryText: Color(white: 0.45),
        keyBackground: Color(white: 0.92), keyText: Color(white: 0.1), keyStyle: .capsule,
        monospaced: false, fontSize: 12, smallFontSize: 10, titleFontSize: 22,
        rowSpacing: 3, columnWidth: 270, columnSpacing: 22, padding: 16, showsAppIcon: true)

    static let compact = OverlayTheme(
        id: "compact", name: "Kompakt",
        background: .glass, appearance: nil,
        cornerRadius: 10, borderColor: nil,
        primaryText: nil, secondaryText: nil,
        keyBackground: Color.primary.opacity(0.12), keyText: nil, keyStyle: .capsule,
        monospaced: false, fontSize: 11, smallFontSize: 10, titleFontSize: 15,
        rowSpacing: 1, columnWidth: 220, columnSpacing: 14, padding: 10, showsAppIcon: false)

    static let colorful = OverlayTheme(
        id: "colorful", name: "Farbig",
        background: .gradient(NSColor(calibratedRed: 0.07, green: 0.11, blue: 0.38, alpha: 1),
                              NSColor(calibratedRed: 0.43, green: 0.15, blue: 0.58, alpha: 1)),
        appearance: .darkAqua,
        cornerRadius: 16, borderColor: NSColor(calibratedWhite: 1, alpha: 0.12),
        primaryText: .white, secondaryText: Color.white.opacity(0.7),
        keyBackground: Color(nsColor: .controlAccentColor), keyText: .white, keyStyle: .capsule,
        monospaced: false, fontSize: 12, smallFontSize: 10, titleFontSize: 22,
        rowSpacing: 3, columnWidth: 270, columnSpacing: 22, padding: 16, showsAppIcon: true)

    static let terminal = OverlayTheme(
        id: "terminal", name: "Terminal",
        background: .solid(.black), appearance: .darkAqua,
        cornerRadius: 0, borderColor: NSColor(calibratedRed: 0.2, green: 1, blue: 0.35, alpha: 0.35),
        primaryText: Color(red: 0.25, green: 1, blue: 0.4),
        secondaryText: Color(red: 0.15, green: 0.68, blue: 0.27),
        keyBackground: .clear, keyText: Color(red: 0.25, green: 1, blue: 0.4), keyStyle: .brackets,
        monospaced: true, fontSize: 12, smallFontSize: 10, titleFontSize: 20,
        rowSpacing: 2, columnWidth: 300, columnSpacing: 22, padding: 14, showsAppIcon: false)

    static let all: [OverlayTheme] = [glass, dark, light, compact, colorful, terminal]

    static func named(_ id: String) -> OverlayTheme {
        all.first { $0.id == id } ?? glass
    }
}

// MARK: - Fensterposition

enum OverlayPosition: String, CaseIterable {
    case center, topCenter, bottomCenter, topLeft, topRight, bottomLeft, bottomRight, mouse, custom

    var title: String {
        switch self {
        case .center: return "Mitte"
        case .topCenter: return "Oben Mitte"
        case .bottomCenter: return "Unten Mitte"
        case .topLeft: return "Oben links"
        case .topRight: return "Oben rechts"
        case .bottomLeft: return "Unten links"
        case .bottomRight: return "Unten rechts"
        case .mouse: return "Am Mauszeiger"
        case .custom: return "Eigene Position"
        }
    }
}
