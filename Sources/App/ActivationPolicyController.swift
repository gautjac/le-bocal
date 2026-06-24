import AppKit
import Combine

/// Toggles `NSApp.activationPolicy` between `.regular` (Dock icon + ⌘-Tab) when the main
/// window is open and `.accessory` (menu-bar only) otherwise.
///
/// The fling panel is deliberately *not* counted: it's a `.nonactivatingPanel`, and letting
/// it flip the app to `.regular` would reshuffle activation and fight the "pop on top
/// without stealing focus" behavior. (Adapted from Punaise.)
@MainActor
final class ActivationPolicyController {
    static let shared = ActivationPolicyController()

    private var cancellables = Set<AnyCancellable>()
    private var debounceTask: Task<Void, Never>?

    private init() {}

    func start() {
        let nc = NotificationCenter.default
        for name in [
            NSWindow.didBecomeKeyNotification,
            NSWindow.willCloseNotification,
            NSWindow.didMiniaturizeNotification,
            NSWindow.didDeminiaturizeNotification,
        ] {
            nc.publisher(for: name)
                .receive(on: RunLoop.main)
                .sink { [weak self] _ in
                    MainActor.assumeIsolated { self?.scheduleReconcile() }
                }
                .store(in: &cancellables)
        }
        scheduleReconcile()
    }

    private func scheduleReconcile() {
        debounceTask?.cancel()
        debounceTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(50))
            self?.reconcile()
        }
    }

    private func reconcile() {
        let openCount = NSApp.windows.filter { Self.isUserFacing($0) }.count
        let desired: NSApplication.ActivationPolicy = openCount > 0 ? .regular : .accessory
        if NSApp.activationPolicy() != desired {
            NSApp.setActivationPolicy(desired)
            Log.app.info("Activation policy → \(desired == .regular ? "regular" : "accessory", privacy: .public) (\(openCount, privacy: .public) windows open)")
        }
    }

    private static func isUserFacing(_ window: NSWindow) -> Bool {
        guard window.isVisible, !window.isMiniaturized else { return false }
        if window.frame.size.width < 50 || window.frame.size.height < 50 { return false }
        let className = String(describing: type(of: window))
        if className.contains("StatusBar") || className.contains("PopoverWindow") { return false }
        if window is FlingPanel { return false }
        if window.styleMask.contains(.nonactivatingPanel) { return false }
        let style = window.styleMask
        guard style.contains(.titled) || style.contains(.resizable) else { return false }
        return true
    }
}
