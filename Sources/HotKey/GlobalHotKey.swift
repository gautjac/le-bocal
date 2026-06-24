import AppKit
import Carbon.HIToolbox

/// Thin wrapper around the Carbon `RegisterEventHotKey` API for app-global keyboard
/// shortcuts. Carbon hotkeys are the only macOS mechanism that fires regardless of which
/// app is focused *without* requiring Accessibility permission — so the "flinger une idée"
/// shortcut works the moment the app launches, no prompts.
///
/// (Pattern borrowed from the Punaise/Témoin codebase; the only changes are the four-char
/// signature and the logging category.)
///
/// `@MainActor` because every entry point — `init`, `deinit`, and the Carbon event callback
/// (which dispatches to the main queue) — runs on the main thread. This satisfies Swift 6's
/// strict-concurrency checks for the shared registration table without any locking.
@MainActor
final class GlobalHotKey {
    typealias Handler = () -> Void

    /// Identifies our hotkeys to the Carbon event system. Four-char-code "Bcal".
    private static let signature: OSType = {
        let chars = "Bcal".utf8.prefix(4).enumerated().reduce(into: UInt32(0)) { acc, e in
            acc |= UInt32(e.element) << (8 * (3 - e.offset))
        }
        return OSType(chars)
    }()

    private static var nextID: UInt32 = 1
    private static var registrations: [UInt32: GlobalHotKey] = [:]
    private static var eventHandlerRef: EventHandlerRef?

    private let id: UInt32
    private var hotKeyRef: EventHotKeyRef?
    private let handler: Handler

    let keyCode: UInt32
    let modifiers: UInt32

    /// Registers a hotkey. Returns nil if the OS refused (most likely because another
    /// app already owns the combination).
    init?(keyCode: UInt32, modifiers: UInt32, handler: @escaping Handler) {
        Self.ensureEventHandler()

        self.handler = handler
        self.keyCode = keyCode
        self.modifiers = modifiers

        Self.nextID += 1
        self.id = Self.nextID
        let hotKeyID = EventHotKeyID(signature: Self.signature, id: id)

        var ref: EventHotKeyRef?
        let status = RegisterEventHotKey(
            keyCode,
            modifiers,
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &ref
        )
        guard status == noErr, let ref else {
            Log.hotkey.error("RegisterEventHotKey failed: status=\(status)")
            return nil
        }
        self.hotKeyRef = ref
        Self.registrations[id] = self
        Log.hotkey.info("Registered global hotkey id=\(self.id, privacy: .public) keyCode=\(self.keyCode, privacy: .public) modifiers=\(self.modifiers, privacy: .public)")
    }

    /// Explicit teardown — call before dropping the last reference. The controller always
    /// releases the previous hotkey by assigning `nil` and then re-registering, so this runs
    /// on the main actor where the registration table lives.
    func invalidate() {
        if let hotKeyRef {
            UnregisterEventHotKey(hotKeyRef)
            self.hotKeyRef = nil
        }
        Self.registrations[id] = nil
    }

    // No `deinit` cleanup: owners always call `invalidate()` (on the main actor) before
    // releasing the last reference, which unregisters the Carbon hotkey and clears the
    // registration entry. A nonisolated deinit can't touch the non-Sendable `hotKeyRef`
    // under Swift 6 strict concurrency, and there's nothing to clean up once invalidated.

    // MARK: - Carbon event plumbing

    private static func ensureEventHandler() {
        guard eventHandlerRef == nil else { return }
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let status = InstallEventHandler(
            GetApplicationEventTarget(),
            { _, eventRef, _ -> OSStatus in
                guard let eventRef else { return noErr }
                var hkID = EventHotKeyID()
                let result = GetEventParameter(
                    eventRef,
                    EventParamName(kEventParamDirectObject),
                    EventParamType(typeEventHotKeyID),
                    nil,
                    MemoryLayout<EventHotKeyID>.size,
                    nil,
                    &hkID
                )
                guard result == noErr else { return noErr }
                let firedID = hkID.id
                DispatchQueue.main.async {
                    MainActor.assumeIsolated {
                        GlobalHotKey.registrations[firedID]?.handler()
                    }
                }
                return noErr
            },
            1,
            &spec,
            nil,
            &eventHandlerRef
        )
        if status != noErr {
            Log.hotkey.error("InstallEventHandler failed: status=\(status)")
        }
    }
}
