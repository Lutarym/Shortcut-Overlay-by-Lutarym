import AppKit
import ApplicationServices

final class AppController: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private let overlay = OverlayController()
    private let reader = MenuShortcutReader()
    private let about = AboutWindowController()
    private let scanQueue = DispatchQueue(label: "ShortcutOverlay.menuScan", qos: .userInitiated)

    private var monitors: [Any] = []
    private var showTimer: Timer?
    private var trustTimer: Timer?
    private var currentCombo = ModifierCombo()
    /// Wird gesetzt, sobald während gehaltener Modifier eine andere Taste/Maus benutzt wird
    /// (dann führt man gerade ein Kürzel aus und will kein Fenster sehen).
    private var suppressed = false
    private var trusted = false
    /// Ob die fn-/Globus-Taste physisch gedrückt ist (Tastencode 63).
    private var fnDown = false

    private var cache: [pid_t: (date: Date, sections: [ShortcutSection])] = [:]
    private var loadingPIDs = Set<pid_t>()

    // MARK: Einstellungen

    private let defaults = UserDefaults.standard
    private var delay: Double {
        get { defaults.object(forKey: "delay") as? Double ?? 0.6 }
        set { defaults.set(newValue, forKey: "delay") }
    }
    private var showSystem: Bool {
        get { defaults.object(forKey: "showSystem") as? Bool ?? true }
        set { defaults.set(newValue, forKey: "showSystem") }
    }
    private var showChars: Bool {
        get { defaults.object(forKey: "showChars") as? Bool ?? true }
        set { defaults.set(newValue, forKey: "showChars") }
    }
    private var position: OverlayPosition {
        get { OverlayPosition(rawValue: defaults.string(forKey: "position") ?? "") ?? .center }
        set { defaults.set(newValue.rawValue, forKey: "position") }
    }
    private var themeID: String {
        get { defaults.string(forKey: "theme") ?? OverlayTheme.glass.id }
        set { defaults.set(newValue, forKey: "theme") }
    }
    private var customCenter: CGPoint {
        get {
            CGPoint(x: defaults.object(forKey: "customX") as? Double ?? 0.5,
                    y: defaults.object(forKey: "customY") as? Double ?? 0.5)
        }
        set {
            defaults.set(Double(newValue.x), forKey: "customX")
            defaults.set(Double(newValue.y), forKey: "customY")
        }
    }

    private func syncOverlaySettings() {
        overlay.theme = OverlayTheme.named(themeID)
        overlay.position = position
        overlay.customCenter = customCenter
    }

    // MARK: Start

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let image = NSImage(systemSymbolName: "command", accessibilityDescription: "Shortcut Overlay") {
            statusItem.button?.image = image
        } else {
            statusItem.button?.title = "⌘"
        }

        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        trusted = AXIsProcessTrustedWithOptions(options)
        if !trusted {
            trustTimer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
                self?.pollTrust()
            }
        }

        syncOverlaySettings()
        installMonitors()
        rebuildMenu()
        NSLog("ShortcutOverlay: Bedienungshilfen-Zugriff = %@", trusted ? "ja" : "nein")

        let nc = NSWorkspace.shared.notificationCenter
        nc.addObserver(self, selector: #selector(appActivated(_:)),
                       name: NSWorkspace.didActivateApplicationNotification, object: nil)
        nc.addObserver(self, selector: #selector(appTerminated(_:)),
                       name: NSWorkspace.didTerminateApplicationNotification, object: nil)

        // Beim allerersten Start einmal nach dem Autostart fragen.
        if !defaults.bool(forKey: "askedLoginItem") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in self?.askLoginItemOnce() }
        }
        prefetchFrontmost()
    }

    private func pollTrust() {
        guard AXIsProcessTrusted() else { return }
        trusted = true
        trustTimer?.invalidate()
        trustTimer = nil
        installMonitors()   // globale Monitore nach Rechtevergabe neu registrieren
        rebuildMenu()
        prefetchFrontmost()
    }

    // MARK: Tastatur-/Maus-Überwachung

    private func installMonitors() {
        monitors.forEach { NSEvent.removeMonitor($0) }
        monitors.removeAll()

        if let m = NSEvent.addGlobalMonitorForEvents(matching: .flagsChanged, handler: { [weak self] event in
            self?.handleFlags(event)
        }) { monitors.append(m) }

        let otherInput: NSEvent.EventTypeMask = [.keyDown, .leftMouseDown, .rightMouseDown, .otherMouseDown, .scrollWheel]
        if let m = NSEvent.addGlobalMonitorForEvents(matching: otherInput, handler: { [weak self] _ in
            self?.handleOtherInput()
        }) { monitors.append(m) }

        if let m = NSEvent.addLocalMonitorForEvents(matching: .flagsChanged, handler: { [weak self] event in
            self?.handleFlags(event)
            return event
        }) { monitors.append(m) }

        if let m = NSEvent.addLocalMonitorForEvents(matching: .keyDown, handler: { [weak self] event in
            self?.handleOtherInput()
            return event
        }) { monitors.append(m) }
    }

    private func handleFlags(_ event: NSEvent) {
        if overlay.isPlacing { return }
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        // fn nur über die Taste selbst erkennen: Pfeil-/F-Tasten setzen .function auch ohne fn.
        if event.keyCode == 63 { fnDown = flags.contains(.function) }
        if !flags.contains(.function) { fnDown = false }
        let combo = ModifierCombo(flags: flags, function: fnDown)

        // Keine der Tasten ⌘ ⌥ ⌃ mehr gedrückt → alles zurücksetzen
        guard combo.isTrigger else {
            suppressed = false
            currentCombo = ModifierCombo()
            cancelTimer()
            overlay.hide()
            return
        }
        guard combo != currentCombo else { return }
        currentCombo = combo
        if suppressed { return }

        if overlay.isVisible {
            presentOverlay()          // Kombination geändert → sofort neuen Inhalt zeigen
        } else {
            cancelTimer()
            showTimer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
                self?.presentOverlay()
            }
        }
    }

    private func handleOtherInput() {
        guard !overlay.isPlacing, currentCombo.isTrigger else { return }
        suppressed = true
        cancelTimer()
        overlay.hide()
    }

    private func cancelTimer() {
        showTimer?.invalidate()
        showTimer = nil
    }

    // MARK: Overlay

    private func presentOverlay() {
        guard currentCombo.isTrigger, !suppressed else { return }
        let app = NSWorkspace.shared.frontmostApplication
        let pid = app?.processIdentifier ?? 0

        var appSections: [ShortcutSection] = []
        if trusted, pid != 0 {
            if let cached = cache[pid] {
                appSections = cached.sections
                if Date().timeIntervalSince(cached.date) > 5 { refresh(pid) }
            } else {
                refresh(pid)
            }
        }

        overlay.show(OverlayContent(
            combo: currentCombo,
            appName: app?.localizedName ?? "",
            appIcon: app?.icon,
            sections: buildSections(appSections: appSections, combo: currentCombo),
            loading: loadingPIDs.contains(pid),
            accessibilityMissing: !trusted))
    }

    private func buildSections(appSections: [ShortcutSection], combo: ModifierCombo) -> [ShortcutSection] {
        var result: [ShortcutSection] = []
        var seen = Set<String>()

        // Nur Kürzel mit GENAU dieser Modifier-Kombination
        for section in appSections {
            let items = section.items.filter { $0.modifiers == combo && seen.insert($0.key).inserted }
            if !items.isEmpty { result.append(ShortcutSection(title: section.title, items: items)) }
        }

        if showSystem {
            for var section in SystemShortcuts.sections(for: combo) {
                section.items = section.items.filter { seen.insert($0.key).inserted }
                if !section.items.isEmpty { result.append(section) }
            }
        }

        if showChars, combo.option, !combo.command, !combo.control,
           let chars = KeyboardLayoutChars.section(shift: combo.shift) {
            result.append(chars)
        }
        return result
    }

    // MARK: Menü-Cache

    private func refresh(_ pid: pid_t) {
        guard trusted, pid != 0, !loadingPIDs.contains(pid) else { return }
        loadingPIDs.insert(pid)
        let reader = self.reader
        scanQueue.async { [weak self] in
            let sections = reader.readShortcuts(pid: pid)
            DispatchQueue.main.async {
                guard let self else { return }
                self.cache[pid] = (Date(), sections)
                self.loadingPIDs.remove(pid)
                if self.overlay.isVisible,
                   NSWorkspace.shared.frontmostApplication?.processIdentifier == pid {
                    self.presentOverlay()
                }
            }
        }
    }

    private func prefetchFrontmost() {
        if let pid = NSWorkspace.shared.frontmostApplication?.processIdentifier { refresh(pid) }
    }

    @objc private func appActivated(_ note: Notification) {
        if let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication {
            refresh(app.processIdentifier)
        }
    }

    @objc private func appTerminated(_ note: Notification) {
        if let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication {
            cache.removeValue(forKey: app.processIdentifier)
        }
    }

    // MARK: Menüleisten-Menü

    private func rebuildMenu() {
        let menu = NSMenu()
        let title = NSMenuItem(title: "Shortcut Overlay", action: nil, keyEquivalent: "")
        title.isEnabled = false
        menu.addItem(title)
        menu.addItem(makeItem("Über Shortcut Overlay …", #selector(showAbout)))

        if trusted {
            let ok = NSMenuItem(title: T("✓ Bedienungshilfen-Zugriff erteilt"), action: nil, keyEquivalent: "")
            ok.isEnabled = false
            menu.addItem(ok)
        } else {
            menu.addItem(makeItem("⚠︎ Bedienungshilfen-Zugriff erteilen …", #selector(openAccessibilitySettings)))
        }
        menu.addItem(.separator())

        let delayItem = NSMenuItem(title: T("Verzögerung"), action: nil, keyEquivalent: "")
        let delayMenu = NSMenu()
        for value in [0.0, 0.3, 0.6, 1.0, 1.5] {
            let item = makeItem(value == 0 ? "Sofort" : String(format: "%.1f s", locale: Locale(identifier: Lang.code), value), #selector(setDelay(_:)))
            item.representedObject = value
            item.state = abs(delay - value) < 0.01 ? .on : .off
            delayMenu.addItem(item)
        }
        delayItem.submenu = delayMenu
        menu.addItem(delayItem)

        let positionItem = NSMenuItem(title: T("Position"), action: nil, keyEquivalent: "")
        let positionMenu = NSMenu()
        for pos in OverlayPosition.allCases where pos != .custom {
            let item = makeItem(pos.title, #selector(setPosition(_:)))
            item.representedObject = pos.rawValue
            item.state = position == pos ? .on : .off
            positionMenu.addItem(item)
        }
        positionMenu.addItem(.separator())
        let custom = makeItem("Eigene Position festlegen …", #selector(placeCustom))
        custom.state = position == .custom ? .on : .off
        positionMenu.addItem(custom)
        positionItem.submenu = positionMenu
        menu.addItem(positionItem)

        let designItem = NSMenuItem(title: T("Design"), action: nil, keyEquivalent: "")
        let designMenu = NSMenu()
        for theme in OverlayTheme.all {
            let item = makeItem(theme.name, #selector(setTheme(_:)))
            item.representedObject = theme.id
            item.state = themeID == theme.id ? .on : .off
            designMenu.addItem(item)
        }
        designItem.submenu = designMenu
        menu.addItem(designItem)
        menu.addItem(.separator())

        let sys = makeItem("Systemweite Kürzel anzeigen", #selector(toggleSystem))
        sys.state = showSystem ? .on : .off
        menu.addItem(sys)

        let chars = makeItem("Sonderzeichen bei ⌥ anzeigen", #selector(toggleChars))
        chars.state = showChars ? .on : .off
        menu.addItem(chars)

        menu.addItem(.separator())
        let login = makeItem("Beim Anmelden starten", #selector(toggleLoginItem))
        switch LoginItem.state {
        case .enabled: login.state = .on
        case .requiresApproval:
            login.state = .mixed
            login.title = T("Beim Anmelden starten (Freigabe nötig …)")
        case .disabled: login.state = .off
        }
        menu.addItem(login)

        menu.addItem(.separator())
        menu.addItem(makeItem("Beenden", #selector(quit), key: "q"))
        statusItem.menu = menu
    }

    private func makeItem(_ title: String, _ action: Selector, key: String = "") -> NSMenuItem {
        let item = NSMenuItem(title: T(title), action: action, keyEquivalent: key)
        item.target = self
        return item
    }

    @objc private func openAccessibilitySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc private func setDelay(_ sender: NSMenuItem) {
        if let value = sender.representedObject as? Double { delay = value }
        rebuildMenu()
    }

    @objc private func setPosition(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String, let pos = OverlayPosition(rawValue: raw) else { return }
        position = pos
        syncOverlaySettings()
        rebuildMenu()
        // nach dem Schließen des Menüs kurz zeigen, wo das Fenster erscheint
        DispatchQueue.main.async { [weak self] in self?.overlay.preview() }
    }

    @objc private func placeCustom() {
        cancelTimer()
        DispatchQueue.main.async { [weak self] in
            self?.overlay.beginPlacement { [weak self] center in
                guard let self else { return }
                self.customCenter = center
                self.position = .custom
                self.syncOverlaySettings()
                self.rebuildMenu()
            }
        }
    }

    @objc private func setTheme(_ sender: NSMenuItem) {
        guard let id = sender.representedObject as? String else { return }
        themeID = id
        syncOverlaySettings()
        rebuildMenu()
        DispatchQueue.main.async { [weak self] in self?.overlay.preview() }
    }

    @objc private func toggleSystem() { showSystem.toggle(); rebuildMenu() }
    @objc private func toggleChars() { showChars.toggle(); rebuildMenu() }
    @objc private func showAbout() {
        cancelTimer()
        DispatchQueue.main.async { [weak self] in self?.about.show() }
    }
    @objc private func toggleLoginItem() {
        let state = LoginItem.state
        if state == .requiresApproval {
            LoginItem.openSettings()
            return
        }
        setLoginItem(state == .disabled)
    }

    private func setLoginItem(_ enabled: Bool) {
        do {
            try LoginItem.setEnabled(enabled)
        } catch {
            showAlert(T(enabled ? "Autostart konnte nicht eingeschaltet werden." : "Autostart konnte nicht ausgeschaltet werden."),
                      error.localizedDescription)
        }
        if enabled && LoginItem.state == .requiresApproval {
            showAlert(T("Autostart muss noch freigegeben werden."),
                      T("Bitte unter Systemeinstellungen › Allgemein › Anmeldeobjekte „ShortcutOverlay“ erlauben."))
            LoginItem.openSettings()
        }
        rebuildMenu()
    }

    private func askLoginItemOnce() {
        defaults.set(true, forKey: "askedLoginItem")
        guard !LoginItem.isEnabled else { return }
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = T("Shortcut Overlay beim Anmelden automatisch starten?")
        alert.informativeText = T("Du kannst das jederzeit im ⌘-Menü unter „Beim Anmelden starten“ ändern.")
        alert.addButton(withTitle: T("Ja"))
        alert.addButton(withTitle: T("Nein"))
        if alert.runModal() == .alertFirstButtonReturn {
            setLoginItem(true)
        }
    }

    private func showAlert(_ title: String, _ text: String) {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = text
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }

    @objc private func quit() { NSApp.terminate(nil) }
}
