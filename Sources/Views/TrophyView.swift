import SwiftUI
import SwiftData

/// Le tableau des trophées — the quiet log of ideas you actually DID, newest first, with the
/// date you closed the loop. The reward pile. No metrics, no streak guilt — just proof.
struct TrophyView: View {
    @Query private var faites: [Idee]

    init() {
        // Only done ideas, most-recently-done first.
        _faites = Query(
            filter: #Predicate<Idee> { $0.dateFaite != nil },
            sort: [SortDescriptor(\Idee.dateFaite, order: .reverse)]
        )
    }

    var body: some View {
        ZStack {
            BocalTheme.roomGradient.ignoresSafeArea()

            if faites.isEmpty {
                empty
            } else {
                ScrollView {
                    VStack(spacing: 0) {
                        header
                        LazyVStack(spacing: 12) {
                            ForEach(faites) { idee in
                                TrophyRow(idee: idee)
                            }
                        }
                        .padding(.horizontal, 22)
                        .padding(.bottom, 30)
                    }
                }
            }
        }
    }

    private var header: some View {
        VStack(spacing: 4) {
            Text("Le tableau des trophées")
                .font(BocalTheme.display(22, weight: .bold))
                .foregroundStyle(BocalTheme.ink)
            Text("\(faites.count) idée\(faites.count == 1 ? "" : "s") raflée\(faites.count == 1 ? "" : "s") au bocal")
                .font(BocalTheme.body(13))
                .foregroundStyle(BocalTheme.ink.opacity(0.55))
        }
        .padding(.top, 26)
        .padding(.bottom, 18)
    }

    private var empty: some View {
        VStack(spacing: 12) {
            Image(systemName: "trophy")
                .font(.system(size: 38))
                .foregroundStyle(BocalTheme.amber.opacity(0.7))
            Text("Pas encore de trophée.")
                .font(BocalTheme.display(18, weight: .semibold))
                .foregroundStyle(BocalTheme.ink.opacity(0.75))
            Text("Pige une idée, fais-la, pis elle atterrit icitte.")
                .font(BocalTheme.body(13))
                .foregroundStyle(BocalTheme.ink.opacity(0.55))
        }
    }
}

private struct TrophyRow: View {
    let idee: Idee

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 20))
                .foregroundStyle(BocalTheme.amber)

            VStack(alignment: .leading, spacing: 3) {
                Text(idee.texte)
                    .font(BocalTheme.body(15, weight: .medium))
                    .foregroundStyle(BocalTheme.ink)
                    .lineLimit(2)
                if let done = idee.dateFaite {
                    Text(done.formatted(.dateTime.day().month(.wide).year().locale(Locale(identifier: "fr_CA"))))
                        .font(BocalTheme.body(11))
                        .foregroundStyle(BocalTheme.ink.opacity(0.5))
                }
            }
            Spacer()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(BocalTheme.cream)
                .overlay(
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .stroke(BocalTheme.ruleLine.opacity(0.4), lineWidth: 1)
                )
        )
        .bocalShadow(4, y: 2)
    }
}
