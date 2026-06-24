import SwiftUI
import SwiftData

@main
struct LeBocalApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra {
            MenuBarContent()
        } label: {
            Image(systemName: "archivebox.fill")
        }
        .menuBarExtraStyle(.menu)

        Window("Le Bocal", id: WindowID.main) {
            RootView()
                .modelContainer(BocalStore.shared)
        }
        .defaultSize(width: 600, height: 720)
        .windowResizability(.contentMinSize)

        Settings {
            SettingsView()
        }
    }
}

enum WindowID {
    static let main = "lebocal.main"
}
