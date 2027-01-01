import AppKit
import SwiftUI

struct OverlayContent {
    var combo: ModifierCombo
    var appName: String
    var appIcon: NSImage?
    var sections: [ShortcutSection]
    var loading: Bool
    var accessibilityMissing: Bool
}

enum OverlayRow {
    case header(String)
    case item(ShortcutItem)
    case note(String)

    var isItem: Bool { if case .item = self { return true } else { return false } }
    var isHeader: Bool { if case .header = self { return true } else { return false } }
}

// MARK: - Spalten-Layout

enum OverlayLayout {
    /// Verteilt Abschnitte auf bis zu `maxColumns` Spalten mit höchstens ca. `maxRows` Zeilen.
    static func columns(for sections: [ShortcutSection], maxRows: Int, maxColumns: Int) -> [[OverlayRow]] {
        var rows: [OverlayRow] = []
        for section in sections {
            rows.append(.header(section.title))
            rows += section.items.map { .item($0) }
        }
        guard !rows.isEmpty else { return [] }

        let capacity = maxRows * maxColumns
        if rows.count > capacity {
            let hidden = rows[(capacity - 1)...].filter { $0.isItem }.count
            rows = Array(rows.prefix(capacity - 1)) + [.note(T("… und {0} weitere", "\(hidden)"))]
        }

        let columnCount = max(1, min(maxColumns, Int((Double(rows.count) / Double(maxRows)).rounded(.up))))
        let perColumn = Int((Double(rows.count) / Double(columnCount)).rounded(.up))

        var columns: [[OverlayRow]] = []
        var current: [OverlayRow] = []
        var lastHeader = ""
        for row in rows {
            if current.count >= perColumn, columns.count < columnCount - 1 {
                if let last = current.last, last.isHeader {
                    // Überschrift nicht allein am Spaltenende stehen lassen
                    current.removeLast()
                    columns.append(current)
                    current = [last]
                } else {
                    columns.append(current)
                    current = []
                    if row.isItem { current.append(.header(lastHeader + T(" (Forts.)"))) }
                }
            }
            if case .header(let t) = row { lastHeader = t }
            current.append(row)
        }
        if !current.isEmpty { columns.append(current) }
        return columns
    }
}

// MARK: - Beispielinhalt (Vorschau)

extension OverlayContent {
    static var sample: OverlayContent {
        func item(_ key: String, _ title: String) -> ShortcutItem {
            ShortcutItem(key: T(key), title: T(title), modifiers: ModifierCombo(command: true))
        }
        return OverlayContent(
            combo: ModifierCombo(command: true),
            appName: T("Vorschau"),
            appIcon: NSApp.applicationIconImage,
            sections: [
                ShortcutSection(title: T("Ablage"), items: [
                    item("N", "Neues Fenster"), item("O", "Öffnen …"),
                    item("S", "Sichern"), item("W", "Fenster schließen")]),
                ShortcutSection(title: T("Bearbeiten"), items: [
                    item("Z", "Widerrufen"), item("X", "Ausschneiden"),
                    item("C", "Kopieren"), item("V", "Einsetzen"), item("A", "Alles auswählen")]),
                ShortcutSection(title: T("System"), items: [
                    item("Leertaste", "Spotlight-Suche"), item("⇥", "Zwischen Apps wechseln")]),
            ],
            loading: false,
            accessibilityMissing: false)
    }
}

/// Aktionen im Modus „Eigene Position festlegen“.
struct PlacementActions {
    let dragChanged: () -> Void
    let dragEnded: () -> Void
    let done: () -> Void
}

// MARK: - SwiftUI-Ansicht

struct OverlayView: View {
    let content: OverlayContent
    let columns: [[OverlayRow]]
    let theme: OverlayTheme
    var placement: PlacementActions? = nil

    var body: some View {
        if let placement {
            core
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 2, coordinateSpace: .global)
                    .onChanged { _ in placement.dragChanged() }
                    .onEnded { _ in placement.dragEnded() })
        } else {
            core
        }
    }

    private var core: some View {
        VStack(alignment: .leading, spacing: theme.padding * 0.6) {
            header
            if let placement {
                placementBar(placement)
            }
            if content.accessibilityMissing {
                Text(T("Bedienungshilfen-Zugriff fehlt: App-Kürzel können nicht gelesen werden. Siehe Menüleisten-Symbol."))
                    .font(theme.font(theme.smallFontSize + 1))
                    .foregroundColor(.orange)
                    .frame(maxWidth: 520, alignment: .leading)
            }
            if columns.isEmpty {
                Text(T(content.loading ? "Kürzel werden gelesen …" : "Keine Kürzel für diese Kombination gefunden."))
                    .font(theme.font(theme.fontSize))
                    .foregroundColor(theme.secondary)
                    .frame(width: 280, alignment: .leading)
            } else {
                HStack(alignment: .top, spacing: theme.columnSpacing) {
                    ForEach(columns.indices, id: \.self) { c in
                        VStack(alignment: .leading, spacing: theme.rowSpacing) {
                            ForEach(columns[c].indices, id: \.self) { r in
                                rowView(columns[c][r])
                            }
                        }
                        .frame(width: theme.columnWidth, alignment: .leading)
                    }
                }
            }
        }
        .padding(theme.padding)
        .fixedSize()
    }

    private var header: some View {
        HStack(spacing: 10) {
            if theme.showsAppIcon, let icon = content.appIcon {
                Image(nsImage: icon).resizable().frame(width: 30, height: 30)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(content.combo.symbols)
                    .font(theme.font(theme.titleFontSize, .semibold))
                    .foregroundColor(theme.primary)
                Text(content.appName.isEmpty ? content.combo.names : "\(content.combo.names)  ·  \(content.appName)")
                    .font(theme.font(theme.smallFontSize + 1))
                    .foregroundColor(theme.secondary)
            }
            Spacer(minLength: 0)
            if content.loading {
                ProgressView().controlSize(.small)
            }
        }
    }

    private func placementBar(_ placement: PlacementActions) -> some View {
        HStack(spacing: 12) {
            Text(T("Ziehe dieses Fenster mit der Maus an die gewünschte Stelle."))
                .font(theme.font(theme.fontSize, .medium))
                .foregroundColor(theme.primary)
            Spacer(minLength: 0)
            Button(T("Fertig")) { placement.done() }
                .keyboardShortcut(.defaultAction)
        }
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 6).fill(theme.keyBackground.opacity(0.6)))
    }

    @ViewBuilder
    private func keyCap(_ key: String) -> some View {
        switch theme.keyStyle {
        case .capsule:
            Text(key)
                .font(theme.keyFont)
                .foregroundColor(theme.keyText ?? theme.primary)
                .lineLimit(1)
                .padding(.horizontal, 5)
                .padding(.vertical, 1)
                .frame(minWidth: 26)
                .background(RoundedRectangle(cornerRadius: 4).fill(theme.keyBackground))
        case .brackets:
            Text("[ \(key) ]")
                .font(theme.keyFont)
                .foregroundColor(theme.keyText ?? theme.primary)
                .lineLimit(1)
                .frame(minWidth: 48, alignment: .leading)
        }
    }

    @ViewBuilder
    private func rowView(_ row: OverlayRow) -> some View {
        switch row {
        case .header(let title):
            Text(theme.monospaced ? "# " + title.uppercased() : title.uppercased())
                .font(theme.font(theme.smallFontSize, .bold))
                .foregroundColor(theme.secondary)
                .lineLimit(1)
                .padding(.top, theme.rowSpacing + 2)
        case .note(let text):
            Text(text)
                .font(theme.font(theme.smallFontSize + 1))
                .foregroundColor(theme.secondary)
                .padding(.top, 4)
        case .item(let item):
            HStack(spacing: 8) {
                keyCap(item.key)
                Text(item.title)
                    .font(theme.font(theme.fontSize))
                    .foregroundColor(theme.primary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            .opacity(item.enabled ? 1 : 0.45)
        }
    }
}

// MARK: - Fenster

final class OverlayPanel: NSPanel {
    /// Nur im Modus „Eigene Position festlegen“ darf das Fenster Klicks/Tasten bekommen.
    var allowsKey = false

    init() {
        super.init(contentRect: .zero,
                   styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered, defer: true)
        isFloatingPanel = true
        level = .statusBar
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        ignoresMouseEvents = true
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
    }

    override var canBecomeKey: Bool { allowsKey }
    override var canBecomeMain: Bool { false }
}

private final class GradientView: NSView {
    init(colors: [NSColor]) {
        super.init(frame: .zero)
        wantsLayer = true
        let gradient = CAGradientLayer()
        gradient.colors = colors.map { $0.cgColor }
        gradient.startPoint = CGPoint(x: 0, y: 1)   // oben links
        gradient.endPoint = CGPoint(x: 1, y: 0)     // unten rechts
        layer = gradient
    }

    required init?(coder: NSCoder) { fatalError() }
}

final class OverlayController {
    private let panel = OverlayPanel()
    private let container = NSView()
    private var backgroundView: NSView?
    private var appliedThemeID: String?
    private var hosting: NSHostingView<OverlayView>?
    private var previewTimer: Timer?
    private var dragStart: (mouse: NSPoint, origin: NSPoint)?
    private var placementDone: ((CGPoint) -> Void)?

    /// Abstand zum Bildschirmrand bei Ecken/Rändern.
    private let margin: CGFloat = 20

    var theme = OverlayTheme.glass
    var position = OverlayPosition.center
    /// Mittelpunkt für „Eigene Position“ als Bruchteil des sichtbaren Bildschirmbereichs (0…1).
    var customCenter = CGPoint(x: 0.5, y: 0.5)

    init() {
        container.wantsLayer = true
        container.layer?.masksToBounds = true
        panel.contentView = container
    }

    var isVisible: Bool { panel.isVisible }
    private(set) var isPlacing = false

    // MARK: Anzeigen

    func show(_ content: OverlayContent) {
        guard !isPlacing else { return }
        previewTimer?.invalidate()
        previewTimer = nil
        render(content, placement: nil, positionPanel: true)
    }

    /// Zeigt kurz eine Vorschau mit Beispiel-Kürzeln (nach Wahl von Design oder Position).
    func preview(duration: TimeInterval = 2.5) {
        guard !isPlacing else { return }
        render(.sample, placement: nil, positionPanel: true)
        previewTimer?.invalidate()
        previewTimer = Timer.scheduledTimer(withTimeInterval: duration, repeats: false) { [weak self] _ in
            self?.previewTimer = nil
            self?.hide()
        }
    }

    func hide() {
        guard !isPlacing else { return }
        previewTimer?.invalidate()
        previewTimer = nil
        if panel.isVisible { panel.orderOut(nil) }
    }

    // MARK: Eigene Position festlegen

    /// Zeigt eine verschiebbare Vorschau. `onDone` bekommt den Mittelpunkt als Bruchteil des visibleFrame.
    func beginPlacement(onDone: @escaping (CGPoint) -> Void) {
        previewTimer?.invalidate()
        previewTimer = nil
        placementDone = onDone
        isPlacing = true
        panel.ignoresMouseEvents = false
        panel.allowsKey = true

        let actions = PlacementActions(
            dragChanged: { [weak self] in self?.dragChanged() },
            dragEnded: { [weak self] in self?.dragStart = nil },
            done: { [weak self] in self?.finishPlacement() })
        render(.sample, placement: actions, positionPanel: true)
        panel.makeKeyAndOrderFront(nil)
    }

    private func dragChanged() {
        let mouse = NSEvent.mouseLocation
        if dragStart == nil { dragStart = (mouse, panel.frame.origin) }
        guard let start = dragStart else { return }
        panel.setFrameOrigin(NSPoint(x: start.origin.x + mouse.x - start.mouse.x,
                                     y: start.origin.y + mouse.y - start.mouse.y))
    }

    private func finishPlacement() {
        let frame = panel.frame
        let center = NSPoint(x: frame.midX, y: frame.midY)
        let screen = NSScreen.screens.first { NSMouseInRect(center, $0.frame, false) } ?? NSScreen.main
        var fraction = CGPoint(x: 0.5, y: 0.5)
        if let visible = screen?.visibleFrame, visible.width > 0, visible.height > 0 {
            fraction = CGPoint(x: min(1, max(0, (center.x - visible.minX) / visible.width)),
                               y: min(1, max(0, (center.y - visible.minY) / visible.height)))
        }
        isPlacing = false
        dragStart = nil
        panel.allowsKey = false
        panel.ignoresMouseEvents = true
        panel.orderOut(nil)
        let done = placementDone
        placementDone = nil
        done?(fraction)
    }

    // MARK: Darstellung

    private func render(_ content: OverlayContent, placement: PlacementActions?, positionPanel: Bool) {
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) } ?? NSScreen.main
        guard let visible = screen?.visibleFrame else { return }

        apply(theme)

        let maxRows = max(8, Int((visible.height * 0.85 - theme.chromeHeight) / theme.rowHeight))
        let columnStep = theme.columnWidth + theme.columnSpacing
        let maxColumns = max(1, min(4, Int((visible.width * 0.9 - theme.padding * 2 + theme.columnSpacing) / columnStep)))
        let columns = OverlayLayout.columns(for: content.sections, maxRows: maxRows, maxColumns: maxColumns)
        let view = OverlayView(content: content, columns: columns, theme: theme, placement: placement)

        let host: NSHostingView<OverlayView>
        if let existing = hosting {
            existing.rootView = view
            host = existing
        } else {
            host = NSHostingView(rootView: view)
            container.addSubview(host)
            hosting = host
        }
        let size = host.fittingSize
        host.frame = NSRect(origin: .zero, size: size)
        container.frame = NSRect(origin: .zero, size: size)
        backgroundView?.frame = container.bounds

        let origin = positionPanel ? self.origin(for: size, visible: visible, mouse: mouse) : panel.frame.origin
        panel.setFrame(NSRect(origin: origin, size: size), display: true)
        panel.invalidateShadow()
        if !panel.isVisible { panel.orderFrontRegardless() }
    }

    private func origin(for size: NSSize, visible v: NSRect, mouse: NSPoint) -> NSPoint {
        let w = size.width, h = size.height
        var x: CGFloat, y: CGFloat
        switch position {
        case .center:       x = v.midX - w / 2;        y = v.midY - h / 2
        case .topCenter:    x = v.midX - w / 2;        y = v.maxY - margin - h
        case .bottomCenter: x = v.midX - w / 2;        y = v.minY + margin
        case .topLeft:      x = v.minX + margin;       y = v.maxY - margin - h
        case .topRight:     x = v.maxX - margin - w;   y = v.maxY - margin - h
        case .bottomLeft:   x = v.minX + margin;       y = v.minY + margin
        case .bottomRight:  x = v.maxX - margin - w;   y = v.minY + margin
        case .mouse:
            // rechts unterhalb des Mauszeigers; passt es nicht, auf die andere Seite
            x = mouse.x + 18
            y = mouse.y - 18 - h
            if x + w > v.maxX - 8 { x = mouse.x - 18 - w }
            if y < v.minY + 8 { y = mouse.y + 18 }
        case .custom:
            x = v.minX + customCenter.x * v.width - w / 2
            y = v.minY + customCenter.y * v.height - h / 2
        }
        // immer vollständig auf dem Bildschirm halten
        x = min(max(x, v.minX), max(v.minX, v.maxX - w))
        y = min(max(y, v.minY), max(v.minY, v.maxY - h))
        return NSPoint(x: x.rounded(), y: y.rounded())
    }

    private func apply(_ theme: OverlayTheme) {
        guard appliedThemeID != theme.id else { return }
        appliedThemeID = theme.id

        panel.appearance = theme.appearance.flatMap { NSAppearance(named: $0) }
        backgroundView?.removeFromSuperview()

        let background: NSView
        switch theme.background {
        case .glass:
            let effect = NSVisualEffectView()
            effect.material = .hudWindow
            effect.blendingMode = .behindWindow
            effect.state = .active
            effect.maskImage = Self.roundedMask(radius: theme.cornerRadius)
            background = effect
        case .solid(let color):
            let view = NSView()
            view.wantsLayer = true
            view.layer?.backgroundColor = color.cgColor
            background = view
        case .gradient(let from, let to):
            background = GradientView(colors: [from, to])
        }
        background.frame = container.bounds
        background.autoresizingMask = [.width, .height]
        container.addSubview(background, positioned: .below, relativeTo: nil)
        backgroundView = background

        container.layer?.cornerRadius = theme.cornerRadius
        container.layer?.borderWidth = theme.borderColor == nil ? 0 : 1
        container.layer?.borderColor = theme.borderColor?.cgColor
    }

    private static func roundedMask(radius: CGFloat) -> NSImage? {
        guard radius > 0 else { return nil }
        let edge = radius * 2 + 1
        let image = NSImage(size: NSSize(width: edge, height: edge), flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
            return true
        }
        image.capInsets = NSEdgeInsets(top: radius, left: radius, bottom: radius, right: radius)
        image.resizingMode = .stretch
        return image
    }
}
