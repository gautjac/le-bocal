import Foundation
import AppKit
import Carbon.HIToolbox

/// A key-code + modifier-mask pair describing a global shortcut.
/// (Adapted from Punaise/Témoin; trimmed to what Le Bocal needs.)
struct HotKeyConfig: Codable, Equatable {
    var keyCode: UInt32
    var modifiers: UInt32

    /// Default "flinger une idée" shortcut — ⌃⌥B (B for Bocal).
    static let defaultFling = HotKeyConfig(
        keyCode: UInt32(kVK_ANSI_B),
        modifiers: UInt32(controlKey) | UInt32(optionKey)
    )

    /// Human-readable rendering: "⌃⌥B", "⌘⇧K", etc.
    var displayString: String {
        var parts = ""
        if modifiers & UInt32(controlKey) != 0 { parts += "⌃" }
        if modifiers & UInt32(optionKey)  != 0 { parts += "⌥" }
        if modifiers & UInt32(shiftKey)   != 0 { parts += "⇧" }
        if modifiers & UInt32(cmdKey)     != 0 { parts += "⌘" }
        parts += KeyCodeNames.name(for: keyCode)
        return parts
    }

    /// Needs at least one modifier, otherwise it would swallow normal typing. Function keys
    /// are the one exception — they're fine bare.
    var isValid: Bool {
        if modifiers != 0 { return true }
        return KeyCodeNames.isFunctionKey(keyCode)
    }
}

extension HotKeyConfig {
    private static let flingKey = "lebocal.flingHotkey"

    /// Read the fling shortcut; falls back to ⌃⌥B if unset.
    static func loadFling() -> HotKeyConfig {
        guard let data = UserDefaults.standard.data(forKey: flingKey),
              let cfg = try? JSONDecoder().decode(HotKeyConfig.self, from: data) else {
            return .defaultFling
        }
        return cfg
    }

    func saveFling() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        UserDefaults.standard.set(data, forKey: HotKeyConfig.flingKey)
    }
}

/// Bridges Carbon key codes to display strings and converts `NSEvent` modifier flags into
/// Carbon masks. Covers the common keys; falls back to "Key N" for the long tail.
enum KeyCodeNames {
    static func name(for keyCode: UInt32) -> String {
        if let s = special[keyCode] { return s }
        if let s = letters[keyCode] { return s }
        if let s = digits[keyCode] { return s }
        if let s = functionKeys[keyCode] { return s }
        return "Key \(keyCode)"
    }

    static func isFunctionKey(_ keyCode: UInt32) -> Bool {
        functionKeys[keyCode] != nil
    }

    /// Convert `NSEvent.modifierFlags` to a Carbon modifier mask. Returns only the four
    /// chord modifiers — Caps Lock and others are ignored.
    static func carbonModifiers(from nsFlags: NSEvent.ModifierFlags) -> UInt32 {
        var m: UInt32 = 0
        if nsFlags.contains(.command) { m |= UInt32(cmdKey) }
        if nsFlags.contains(.option)  { m |= UInt32(optionKey) }
        if nsFlags.contains(.control) { m |= UInt32(controlKey) }
        if nsFlags.contains(.shift)   { m |= UInt32(shiftKey) }
        return m
    }

    private static let special: [UInt32: String] = [
        UInt32(kVK_Space): "Space",
        UInt32(kVK_Return): "Return",
        UInt32(kVK_Tab): "Tab",
        UInt32(kVK_Escape): "Esc",
        UInt32(kVK_Delete): "Delete",
        UInt32(kVK_ForwardDelete): "⌦",
        UInt32(kVK_LeftArrow): "←",
        UInt32(kVK_RightArrow): "→",
        UInt32(kVK_UpArrow): "↑",
        UInt32(kVK_DownArrow): "↓",
        UInt32(kVK_Home): "Home",
        UInt32(kVK_End): "End",
        UInt32(kVK_PageUp): "PgUp",
        UInt32(kVK_PageDown): "PgDn",
    ]

    private static let letters: [UInt32: String] = [
        UInt32(kVK_ANSI_A): "A", UInt32(kVK_ANSI_B): "B", UInt32(kVK_ANSI_C): "C",
        UInt32(kVK_ANSI_D): "D", UInt32(kVK_ANSI_E): "E", UInt32(kVK_ANSI_F): "F",
        UInt32(kVK_ANSI_G): "G", UInt32(kVK_ANSI_H): "H", UInt32(kVK_ANSI_I): "I",
        UInt32(kVK_ANSI_J): "J", UInt32(kVK_ANSI_K): "K", UInt32(kVK_ANSI_L): "L",
        UInt32(kVK_ANSI_M): "M", UInt32(kVK_ANSI_N): "N", UInt32(kVK_ANSI_O): "O",
        UInt32(kVK_ANSI_P): "P", UInt32(kVK_ANSI_Q): "Q", UInt32(kVK_ANSI_R): "R",
        UInt32(kVK_ANSI_S): "S", UInt32(kVK_ANSI_T): "T", UInt32(kVK_ANSI_U): "U",
        UInt32(kVK_ANSI_V): "V", UInt32(kVK_ANSI_W): "W", UInt32(kVK_ANSI_X): "X",
        UInt32(kVK_ANSI_Y): "Y", UInt32(kVK_ANSI_Z): "Z",
    ]

    private static let digits: [UInt32: String] = [
        UInt32(kVK_ANSI_0): "0", UInt32(kVK_ANSI_1): "1", UInt32(kVK_ANSI_2): "2",
        UInt32(kVK_ANSI_3): "3", UInt32(kVK_ANSI_4): "4", UInt32(kVK_ANSI_5): "5",
        UInt32(kVK_ANSI_6): "6", UInt32(kVK_ANSI_7): "7", UInt32(kVK_ANSI_8): "8",
        UInt32(kVK_ANSI_9): "9",
    ]

    private static let functionKeys: [UInt32: String] = [
        UInt32(kVK_F1): "F1",  UInt32(kVK_F2): "F2",  UInt32(kVK_F3): "F3",
        UInt32(kVK_F4): "F4",  UInt32(kVK_F5): "F5",  UInt32(kVK_F6): "F6",
        UInt32(kVK_F7): "F7",  UInt32(kVK_F8): "F8",  UInt32(kVK_F9): "F9",
        UInt32(kVK_F10): "F10", UInt32(kVK_F11): "F11", UInt32(kVK_F12): "F12",
        UInt32(kVK_F13): "F13", UInt32(kVK_F14): "F14", UInt32(kVK_F15): "F15",
        UInt32(kVK_F16): "F16", UInt32(kVK_F17): "F17", UInt32(kVK_F18): "F18",
        UInt32(kVK_F19): "F19", UInt32(kVK_F20): "F20",
    ]
}
