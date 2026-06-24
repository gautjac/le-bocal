import SwiftUI
import SwiftData
import AppKit

/// The menu that drops from the status-bar jar icon. Quick fling, quick draw, open window.
struct MenuBarContent: View {
    @Environment(\.openWindow) private var openWindow
    @ObservedObject private var fling = FlingPanelController.shared

    var body: some View {
        Button("Pitche une idée…") {
            fling.show()
        }
        if let cfg = fling.registeredConfig {
            Text("Raccourci : \(cfg.displayString)")
        }

        Divider()

        Button("Ouvrir le bocal") {
            NSApp.activate(ignoringOtherApps: true)
            openWindow(id: WindowID.main)
        }

        Button("Pige une idée") {
            NSApp.activate(ignoringOtherApps: true)
            openWindow(id: WindowID.main)
            NotificationCenter.default.post(name: .bocalPigeRequested, object: nil)
        }

        SettingsLink {
            Text("Réglages…")
        }

        Divider()

        Button("Quitter Le Bocal") {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}

extension Notification.Name {
    static let bocalPigeRequested = Notification.Name("lebocal.pigeRequested")
}
