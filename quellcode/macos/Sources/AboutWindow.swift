import AppKit
import SwiftUI

/// Infos zur App: Herkunft, Version, Lizenz, Haftungsausschluss, Quellcode.
enum AppInfo {
    static let name = "Shortcut Overlay by Lutarym"
    static let author = "Lutarym"
    static let repoURL = URL(string: "https://github.com/Lutarym/Shortcut-Overlay-by-Lutarym")!
    static let repoDisplay = "github.com/Lutarym/Shortcut-Overlay-by-Lutarym"
    static let issuesURL = URL(string: "https://github.com/Lutarym/Shortcut-Overlay-by-Lutarym/issues")!

    static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "–"
    }
    static var build: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "–"
    }
    static var architecture: String {
        #if arch(arm64)
        return "Apple Silicon (arm64)"
        #elseif arch(x86_64)
        return "Intel (x86_64)"
        #else
        return "unbekannt"
        #endif
    }

    static let disclaimer = """
    Diese Software wird ohne Gewähr bereitgestellt. Für die Richtigkeit und \
    Vollständigkeit der angezeigten Tastenkürzel wird keine Garantie übernommen. \
    Nutzung auf eigene Gefahr.
    """

    static let license = """
    MIT License

    Copyright (c) 2026 Lutarym

    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"), to deal
    in the Software without restriction, including without limitation the rights
    to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
    copies of the Software, and to permit persons to whom the Software is
    furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included in all
    copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
    FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
    AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
    LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
    OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
    SOFTWARE.
    """
}

struct AboutView: View {
    var onShowLicense: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 12) {
                Text("⌘")
                    .font(.system(size: 30, weight: .semibold))
                    .frame(width: 52, height: 52)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.accentColor.opacity(0.18)))
                VStack(alignment: .leading, spacing: 2) {
                    Text(AppInfo.name).font(.title2.bold())
                    Text("Version \(AppInfo.version) (Build \(AppInfo.build)) · \(AppInfo.architecture)")
                        .font(.callout).foregroundColor(.secondary)
                    Text("Entwickelt von \(AppInfo.author)").font(.callout)
                }
            }

            Text("Zeigt beim Halten von ⌘, ⌥, ⌃ oder fn alle Tastenkürzel der aktiven App und des Systems für genau diese Tastenkombination an.")
                .fixedSize(horizontal: false, vertical: true)

            section("Open Source") {
                Text("Open Source unter der MIT-Lizenz. Der Quellcode ist frei einsehbar.")
                    .fixedSize(horizontal: false, vertical: true)
                Button("Lizenz anzeigen …", action: onShowLicense)
            }

            section("Quellcode · Fehler melden") {
                link(AppInfo.repoDisplay, AppInfo.repoURL)
                link("Fehler melden (GitHub Issues)", AppInfo.issuesURL)
            }

            section("Haftungsausschluss") {
                Text(AppInfo.disclaimer).fixedSize(horizontal: false, vertical: true)
            }

            section("Datenschutz & Berechtigungen") {
                Text("Die Bedienungshilfen-Freigabe wird nur lokal genutzt: zum Lesen der Menüs der aktiven App und zum Erkennen der Modifier-Tasten. Es werden keine Daten gesendet, die App baut keine Netzwerkverbindung auf.")
                    .fixedSize(horizontal: false, vertical: true)
            }

            section("Autostart") {
                Text("Im ⌘-Menü unter „Beim Anmelden starten“ ein- oder ausschalten (macOS 13+: Systemeinstellungen › Allgemein › Anmeldeobjekte).")
                    .fixedSize(horizontal: false, vertical: true)
            }

            section("Systemvoraussetzungen") {
                Text("macOS 12 oder neuer (Intel-Version: macOS 12.3 oder neuer empfohlen).")
                    .fixedSize(horizontal: false, vertical: true)
            }

            Text("© 2026 Lutarym · MIT-Lizenz").font(.footnote).foregroundColor(.secondary)
        }
        .padding(22)
        .frame(width: 460, alignment: .leading)
    }

    @ViewBuilder
    private func section<Content: View>(_ title: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).font(.headline)
            content()
        }
    }

    private func link(_ title: String, _ url: URL) -> some View {
        Button(action: { NSWorkspace.shared.open(url) }) {
            Text(title).underline().foregroundColor(.accentColor)
        }
        .buttonStyle(.plain)
        .onHover { inside in
            if inside { NSCursor.pointingHand.push() } else { NSCursor.pop() }
        }
    }
}

struct LicenseView: View {
    var body: some View {
        ScrollView {
            Text(AppInfo.license)
                .font(.system(size: 11, design: .monospaced))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
        }
        .frame(width: 620, height: 400)
    }
}

final class AboutWindowController {
    private var window: NSWindow?
    private var licenseWindow: NSWindow?

    func showLicense() {
        if licenseWindow == nil {
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 620, height: 400),
                             styleMask: [.titled, .closable],
                             backing: .buffered, defer: false)
            w.title = "Lizenz – Shortcut Overlay (MIT)"
            w.contentView = NSHostingView(rootView: LicenseView())
            w.isReleasedWhenClosed = false
            w.center()
            licenseWindow = w
        }
        NSApp.activate(ignoringOtherApps: true)
        licenseWindow?.makeKeyAndOrderFront(nil)
    }

    func show() {
        if window == nil {
            let hosting = NSHostingView(rootView: AboutView(onShowLicense: { [weak self] in self?.showLicense() }))
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 460, height: 600),
                             styleMask: [.titled, .closable],
                             backing: .buffered, defer: false)
            w.title = "Über Shortcut Overlay"
            w.contentView = hosting
            w.isReleasedWhenClosed = false
            w.setContentSize(hosting.fittingSize)
            w.center()
            window = w
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}
