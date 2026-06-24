import SwiftUI

/// The contents of the floating capture panel: one line, one Enter, gone. No tags, no
/// folders, no due dates — that's the whole point.
struct FlingView: View {
    @ObservedObject private var controller = FlingPanelController.shared
    @State private var texte = ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .foregroundStyle(BocalTheme.honey)
                Text("Pitche une idée dans le bocal")
                    .font(BocalTheme.display(13, weight: .semibold))
                    .foregroundStyle(BocalTheme.ink.opacity(0.8))
                Spacer()
                Text("⏎ pour pitcher · Échap pour fermer")
                    .font(BocalTheme.body(10))
                    .foregroundStyle(BocalTheme.ink.opacity(0.4))
            }

            TextField("Une recette, un accord, un mot, une place…", text: $texte, axis: .horizontal)
                .textFieldStyle(.plain)
                .font(BocalTheme.body(18, weight: .medium))
                .foregroundStyle(BocalTheme.ink)
                .focused($focused)
                .onSubmit(submit)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 11)
                        .fill(BocalTheme.cream)
                        .overlay(
                            RoundedRectangle(cornerRadius: 11)
                                .stroke(BocalTheme.amber.opacity(0.5), lineWidth: 1.5)
                        )
                )
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(BocalTheme.roomGradient)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(BocalTheme.honey.opacity(0.35), lineWidth: 1)
                )
        )
        .onChange(of: controller.focusToken) {
            texte = ""
            focused = true
        }
        .onAppear { focused = true }
    }

    private func submit() {
        controller.drop(texte)
        texte = ""
    }
}
