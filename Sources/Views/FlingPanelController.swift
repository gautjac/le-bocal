import AppKit
import SwiftUI
import SwiftData

/// Owns the floating capture panel and the global shortcut that summons it. One per app.
@MainActor
final class FlingPanelController: ObservableObject {
    static let shared = FlingPanelController()

    @Published private(set) var isVisible = false
    @Published private(set) var registeredConfig: HotKeyConfig?
    @Published private(set) var lastRegistrationError: String?
    /// Bumped each time the panel appears so the SwiftUI field re-focuses and clears.
    @Published private(set) var focusToken = 0

    private var panel: FlingPanel?
    private var hotkey: GlobalHotKey?

    private let size = CGSize(width: 440, height: 132)

    private init() {}

    func start() {
        applyConfig(HotKeyConfig.loadFling())
    }

    /// Re-register the fling shortcut. The old hotkey is released first. Returns true on success.
    @discardableResult
    func applyConfig(_ config: HotKeyConfig) -> Bool {
        hotkey?.invalidate()
        hotkey = nil
        registeredConfig = nil
        lastRegistrationError = nil

        guard config.isValid else {
            lastRegistrationError = "Le raccourci a besoin d'au moins un modificateur (⌘ ⌥ ⌃ ⇧)."
            return false
        }

        let hk = GlobalHotKey(keyCode: config.keyCode, modifiers: config.modifiers) { [weak self] in
            Task { @MainActor in self?.toggle() }
        }
        guard let hk else {
            lastRegistrationError = "Impossible d'enregistrer \(config.displayString) — une autre app le possède probablement."
            return false
        }
        hotkey = hk
        registeredConfig = config
        config.saveFling()
        Log.hotkey.info("Fling shortcut active on \(config.displayString, privacy: .public)")
        return true
    }

    func toggle() { isVisible ? hide() : show() }

    func show() {
        if panel == nil { buildPanel() }
        guard let panel else { return }

        // Reposition near the mouse's screen each time it's summoned.
        let screen = Self.screenForMouseCursor()
        let visible = screen.visibleFrame
        let frame = CGRect(
            x: visible.midX - size.width / 2,
            y: visible.midY + visible.height * 0.18,
            width: size.width, height: size.height
        )
        panel.setFrame(frame, display: false)

        NSApp.activate(ignoringOtherApps: true)
        panel.makeKeyAndOrderFront(nil)
        isVisible = true
        DispatchQueue.main.async { [weak self] in self?.focusToken &+= 1 }
        Log.app.info("Fling panel shown")
    }

    func hide() {
        panel?.orderOut(nil)
        isVisible = false
        Log.app.info("Fling panel hidden")
    }

    /// Save the idea straight to the shared store, then vanish.
    func drop(_ texte: String) {
        let trimmed = texte.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { hide(); return }
        let context = BocalStore.shared.mainContext
        context.insert(Idee(texte: trimmed))
        try? context.save()
        Log.store.info("Idea flung into the jar.")
        // Tell the main window which note is the fresh one (so it animates a drop).
        NotificationCenter.default.post(name: .bocalIdeaAdded, object: nil)
        hide()
    }

    private func buildPanel() {
        let panel = FlingPanel(contentRect: CGRect(origin: .zero, size: size))
        let host = NSHostingController(rootView: FlingView())
        host.view.frame = CGRect(origin: .zero, size: size)
        host.view.autoresizingMask = [.width, .height]
        panel.contentView = host.view
        self.panel = panel
    }

    private static func screenForMouseCursor() -> NSScreen {
        let mouse = NSEvent.mouseLocation
        for screen in NSScreen.screens where screen.frame.contains(mouse) { return screen }
        return NSScreen.main ?? NSScreen.screens.first ?? NSScreen()
    }
}

extension Notification.Name {
    static let bocalIdeaAdded = Notification.Name("lebocal.ideaAdded")
}
