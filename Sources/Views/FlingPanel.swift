import AppKit

/// The tiny always-on-top capture field that the global hotkey pops anywhere.
///
/// It's an `NSPanel`, not a plain window:
///   * `.nonactivatingPanel` lets it take keyboard focus (so you can type the idea)
///     without making Le Bocal the active app and shuffling the app you were in to the back.
///   * `.floating` level + `.canJoinAllSpaces`/`.fullScreenAuxiliary` keep it above normal
///     windows, on every Space, and visible even over full-screen apps.
///
/// Unlike the persistent Punaise note, this one is a Spotlight-style fling-and-vanish:
/// it dismisses on Escape, and the controller tears it down once the idea is dropped.
final class FlingPanel: NSPanel {
    init(contentRect: NSRect) {
        super.init(
            contentRect: contentRect,
            styleMask: [.nonactivatingPanel, .fullSizeContentView, .titled],
            backing: .buffered,
            defer: false
        )
        isFloatingPanel = true
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        titleVisibility = .hidden
        titlebarAppearsTransparent = true
        standardWindowButton(.closeButton)?.isHidden = true
        standardWindowButton(.miniaturizeButton)?.isHidden = true
        standardWindowButton(.zoomButton)?.isHidden = true

        isMovableByWindowBackground = true
        hidesOnDeactivate = false
        hasShadow = true
        isReleasedWhenClosed = false
        isOpaque = false
        backgroundColor = .clear
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    /// Escape tucks it away without saving.
    override func cancelOperation(_ sender: Any?) {
        FlingPanelController.shared.hide()
    }
}
