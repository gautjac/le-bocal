import SwiftUI

/// Light onboarding explaining the one rule. Shown once on first launch.
struct OnboardingView: View {
    var flingShortcut: String
    var onDone: () -> Void

    var body: some View {
        ZStack {
            BocalTheme.roomGradient.ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer()

                ZStack {
                    JarGlass().frame(width: 120, height: 150)
                    JarGlassOverlay().frame(width: 120, height: 150)
                }
                .bocalShadow(12, y: 8)

                Text("Le Bocal")
                    .font(BocalTheme.display(34, weight: .bold))
                    .foregroundStyle(BocalTheme.ink)

                Text("Le pot à ennui de ton Mac.")
                    .font(BocalTheme.display(16, weight: .medium))
                    .foregroundStyle(BocalTheme.honey)

                VStack(alignment: .leading, spacing: 16) {
                    rule(icon: "sparkles",
                         title: "Pitche, sans ranger",
                         body: "Une « ah, faudrait que j'essaie ça » te passe par la tête ? \(flingShortcut) de n'importe où, une ligne, ⏎. C'est dans le bocal. Pas d'étiquettes, pas de dossiers, pas d'échéances.")
                    rule(icon: "hand.draw",
                         title: "Pige, ne planifie pas",
                         body: "Quand t'as le goût, le bocal te ressort UNE seule idée au hasard, pis te met au défi de la faire aujourd'hui.")
                    rule(icon: "trophy",
                         title: "Raflé, pas raturé",
                         body: "Une liste faite pour être pillée par plaisir — jamais vidée par culpabilité. Ce que tu fais atterrit dans tes trophées.")
                }
                .padding(.horizontal, 38)
                .padding(.vertical, 10)

                Spacer()

                Button {
                    onDone()
                } label: {
                    Text("Commencer")
                        .frame(minWidth: 160)
                }
                .buttonStyle(BocalButtonStyle(kind: .primary))
                .padding(.bottom, 40)
            }
            .frame(maxWidth: 560)
        }
    }

    private func rule(icon: String, title: String, body: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundStyle(BocalTheme.amber)
                .frame(width: 30)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(BocalTheme.display(15, weight: .semibold))
                    .foregroundStyle(BocalTheme.ink)
                Text(body)
                    .font(BocalTheme.body(13))
                    .foregroundStyle(BocalTheme.ink.opacity(0.7))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
