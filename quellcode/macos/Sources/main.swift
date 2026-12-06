import AppKit

let app = NSApplication.shared
let controller = AppController()
app.delegate = controller
app.setActivationPolicy(.accessory)   // kein Dock-Symbol, nur Menüleiste
app.run()
