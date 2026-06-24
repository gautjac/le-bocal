import SwiftUI
import AppKit
import Carbon.HIToolbox

/// A click-to-record control for a global shortcut. Click it, press a chord, and it reports
/// the captured `HotKeyConfig`. Press Escape while recording to cancel.
///
/// While recording it installs a *local* key-down monitor (events destined for this app
/// only), so it never needs Accessibility — it's just reading the user's keypress inside
/// our own window. (Adapted from Punaise.)
struct HotKeyRecorder: View {
    @Binding var config: HotKeyConfig

    @State private var isRecording = false
    @State private var monitor: Any?

    var body: some View {
        Button(action: toggleRecording) {
            Text(label)
                .font(.system(.body, design: .rounded).weight(.medium))
                .monospacedDigit()
                .frame(minWidth: 110)
                .padding(.vertical, 6)
                .padding(.horizontal, 14)
                .background(
                    RoundedRectangle(cornerRadius: 9)
                        .fill(isRecording ? BocalTheme.amber.opacity(0.22) : Color(nsColor: .controlBackgroundColor))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 9)
                        .stroke(isRecording ? BocalTheme.amber : Color(nsColor: .separatorColor), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .help(isRecording ? "Pèse un raccourci, ou Échap pour annuler" : "Clique pour enregistrer un raccourci")
        .onDisappear(perform: stopRecording)
    }

    private var label: String {
        if isRecording { return "En écoute…" }
        return config.displayString
    }

    private func toggleRecording() {
        isRecording ? stopRecording() : startRecording()
    }

    private func startRecording() {
        isRecording = true
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .flagsChanged]) { event in
            guard event.type == .keyDown else { return event }

            // Escape cancels without changing anything.
            if event.keyCode == UInt16(kVK_Escape) {
                stopRecording()
                return nil
            }

            let mods = KeyCodeNames.carbonModifiers(from: event.modifierFlags)
            let candidate = HotKeyConfig(keyCode: UInt32(event.keyCode), modifiers: mods)
            // Require a valid chord; ignore bare keypresses so the user can't trap typing.
            guard candidate.isValid else { return nil }

            config = candidate
            stopRecording()
            return nil
        }
    }

    private func stopRecording() {
        if let monitor {
            NSEvent.removeMonitor(monitor)
            self.monitor = nil
        }
        isRecording = false
    }
}
