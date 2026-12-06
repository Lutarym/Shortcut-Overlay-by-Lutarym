import AppKit
import ServiceManagement

/// Autostart beim Anmelden.
/// macOS 13+: SMAppService (erscheint unter Systemeinstellungen › Allgemein › Anmeldeobjekte).
/// macOS 12: LaunchAgent in ~/Library/LaunchAgents, der die App per `open` startet.
enum LoginItem {
    enum State { case enabled, disabled, requiresApproval }

    static let agentLabel = "local.shortcutoverlay"
    private static var agentURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents/\(agentLabel).plist")
    }

    static var state: State {
        if #available(macOS 13.0, *) {
            switch SMAppService.mainApp.status {
            case .enabled: return .enabled
            case .requiresApproval: return .requiresApproval
            default: return .disabled
            }
        }
        return FileManager.default.fileExists(atPath: agentURL.path) ? .enabled : .disabled
    }

    static var isEnabled: Bool { state != .disabled }

    static func setEnabled(_ enabled: Bool) throws {
        if #available(macOS 13.0, *) {
            // Einen evtl. vorhandenen LaunchAgent aus macOS 12 aufräumen, damit die App nicht doppelt startet.
            try? FileManager.default.removeItem(at: agentURL)
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            return
        }
        if enabled {
            let plist: [String: Any] = [
                "Label": agentLabel,
                "ProgramArguments": ["/usr/bin/open", "-a", Bundle.main.bundlePath],
                "RunAtLoad": true,
                "LimitLoadToSessionType": "Aqua",
            ]
            let data = try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
            try FileManager.default.createDirectory(at: agentURL.deletingLastPathComponent(),
                                                    withIntermediateDirectories: true)
            try data.write(to: agentURL, options: .atomic)
        } else if FileManager.default.fileExists(atPath: agentURL.path) {
            try FileManager.default.removeItem(at: agentURL)
        }
    }

    /// Öffnet Systemeinstellungen › Allgemein › Anmeldeobjekte.
    static func openSettings() {
        if #available(macOS 13.0, *) {
            SMAppService.openSystemSettingsLoginItems()
        } else if let url = URL(string: "x-apple.systempreferences:com.apple.preferences.users") {
            NSWorkspace.shared.open(url)
        }
    }
}
