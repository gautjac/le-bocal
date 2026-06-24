import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    @MainActor
    func applicationDidFinishLaunching(_ notification: Notification) {
        Log.app.info("Le Bocal launching, build \(Bundle.main.shortVersion, privacy: .public) (\(Bundle.main.buildVersion, privacy: .public))")

        // Menu-bar-first: no Dock icon until a real window opens.
        NSApp.setActivationPolicy(.accessory)
        ActivationPolicyController.shared.start()

        // Warm the shared store.
        _ = BocalStore.shared

        // Register the global fling hotkey.
        FlingPanelController.shared.start()

        // Reconcile the Sunday nudge with the saved preference.
        NudgeController.shared.reconcile(enabled: AppSettings.shared.sundayNudge)
    }
}

extension Bundle {
    var shortVersion: String { (infoDictionary?["CFBundleShortVersionString"] as? String) ?? "?" }
    var buildVersion: String { (infoDictionary?["CFBundleVersion"] as? String) ?? "?" }
}
