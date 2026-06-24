import SwiftUI
import SwiftData

/// The draw — Le Bocal's signature. Presents exactly ONE idea, alone, big, framed as a dare:
/// "Aujourd'hui: essaie ça." Two responses: Fait! (celebrate + archive) or Remets-la.
struct PigeView: View {
    let idee: Idee
    var reduceMotion: Bool
    var onFait: () -> Void
    var onRemets: () -> Void

    @State private var revealed = false
    @State private var celebrate = false
    @State private var glow = false

    private let dares = [
        "Aujourd'hui : essaie ça.",
        "Pis si c'était aujourd'hui ?",
        "Le bocal t'a choisi ça.",
        "Envoye, juste ça, aujourd'hui.",
        "Ton défi du jour, tiré au sort.",
    ]

    var body: some View {
        ZStack {
            BocalTheme.roomGradient.ignoresSafeArea()

            VStack(spacing: 28) {
                Spacer()

                Text(dares[abs(idee.texte.hashValue) % dares.count])
                    .font(BocalTheme.display(20, weight: .semibold))
                    .foregroundStyle(BocalTheme.honey)
                    .opacity(revealed ? 1 : 0)
                    .offset(y: revealed ? 0 : 8)

                // The drawn idea, large and alone, on a generous paper card.
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(idee.graine < 0.5 ? BocalTheme.cream : BocalTheme.creamAlt)
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(BocalTheme.ruleLine.opacity(0.5), lineWidth: 1.5)
                        )
                        .bocalShadow(18, y: 10)
                        .overlay(
                            // celebratory glow ring (also the reduced-motion celebration)
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(BocalTheme.amber, lineWidth: glow ? 6 : 0)
                                .blur(radius: 8)
                                .opacity(glow ? 0.9 : 0)
                        )

                    Text(idee.texte)
                        .font(BocalTheme.display(30, weight: .bold))
                        .foregroundStyle(BocalTheme.ink)
                        .multilineTextAlignment(.center)
                        .padding(36)
                        .minimumScaleFactor(0.5)
                }
                .frame(maxWidth: 520, minHeight: 220)
                .padding(.horizontal, 40)
                .scaleEffect(revealed ? 1 : 0.9)
                .rotationEffect(.degrees(revealed ? 0 : -3))
                .opacity(revealed ? 1 : 0)

                Text("Pitchée \(relativeAdded) · attend depuis \(idee.joursDAttente) jour\(idee.joursDAttente == 1 ? "" : "s")")
                    .font(BocalTheme.body(12))
                    .foregroundStyle(BocalTheme.ink.opacity(0.5))
                    .opacity(revealed ? 1 : 0)

                Spacer()

                HStack(spacing: 16) {
                    Button {
                        remets()
                    } label: {
                        Label("Remets-la", systemImage: "arrow.uturn.backward")
                    }
                    .buttonStyle(BocalButtonStyle(kind: .ghost))

                    Button {
                        fait()
                    } label: {
                        Label("Fait !", systemImage: "checkmark.seal.fill")
                    }
                    .buttonStyle(BocalButtonStyle(kind: .primary))
                }
                .opacity(revealed ? 1 : 0)
                .padding(.bottom, 36)
            }

            ConfettiBurst(fire: celebrate, reduceMotion: reduceMotion)
                .ignoresSafeArea()
        }
        .onAppear {
            if reduceMotion {
                withAnimation(.easeOut(duration: 0.45)) { revealed = true }
            } else {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.62).delay(0.05)) {
                    revealed = true
                }
            }
        }
    }

    private var relativeAdded: String {
        let f = RelativeDateTimeFormatter()
        f.locale = Locale(identifier: "fr_CA")
        f.unitsStyle = .full
        return f.localizedString(for: idee.dateAjout, relativeTo: .now)
    }

    private func fait() {
        // Celebrate: confetti (or glow if reduced motion), then archive.
        glow = true
        celebrate = true
        let haptic = NSHapticFeedbackManager.defaultPerformer
        haptic.perform(.levelChange, performanceTime: .now)
        DispatchQueue.main.asyncAfter(deadline: .now() + (reduceMotion ? 0.7 : 1.1)) {
            onFait()
        }
    }

    private func remets() {
        withAnimation(.easeIn(duration: 0.25)) { revealed = false }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { onRemets() }
    }
}
