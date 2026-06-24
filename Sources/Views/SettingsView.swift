import SwiftUI

/// Preferences: the fling shortcut, the draw weighting, and the optional Sunday nudge.
struct SettingsView: View {
    @ObservedObject private var fling = FlingPanelController.shared
    @ObservedObject private var settings = AppSettings.shared

    @State private var hotkey = HotKeyConfig.loadFling()

    var body: some View {
        Form {
            Section("Pitcher") {
                LabeledContent("Raccourci global") {
                    HotKeyRecorder(config: $hotkey)
                        .onChange(of: hotkey) { _, new in
                            fling.applyConfig(new)
                        }
                }
                if let err = fling.lastRegistrationError {
                    Text(err)
                        .font(.callout)
                        .foregroundStyle(.red)
                }
                Text("Pèse ce raccourci de n'importe où pour pitcher une idée dans le bocal.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("La pige") {
                Toggle("Favoriser les vieilles idées", isOn: $settings.weightOlder)
                Text("Penche doucement le tirage vers les idées qui attendent depuis longtemps, pour que rien ne pourrisse au fond du bocal.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Le dimanche tranquille") {
                Toggle("Me rappeler de piger le dimanche", isOn: $settings.sundayNudge)
                    .onChange(of: settings.sundayNudge) { _, on in
                        NudgeController.shared.reconcile(enabled: on)
                    }
                Text("Une notification douce le dimanche vers 10 h 30. Aucune obligation.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Mouvement") {
                Toggle("Réduire les animations", isOn: $settings.reduceMotionOverride)
                Text("Le bocal respecte déjà le réglage système « Réduire les animations ». Active ceci pour le forcer.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .frame(width: 460)
        .onAppear { hotkey = fling.registeredConfig ?? HotKeyConfig.loadFling() }
    }
}
