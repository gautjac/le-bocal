import SwiftUI
import SwiftData

/// The main window. Houses the jar, the big "Pige une idée" button, an inline add field,
/// and a tab to the trophy board. Presents the draw as a full-cover sheet.
struct RootView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @ObservedObject private var settings = AppSettings.shared

    @Query(sort: [SortDescriptor(\Idee.dateAjout, order: .reverse)])
    private var toutes: [Idee]

    @State private var tab: Tab = .bocal
    @State private var ajout = ""
    @State private var freshID: PersistentIdentifier?
    @State private var pigee: Idee?
    @State private var showOnboarding = false
    @FocusState private var addFocused: Bool

    enum Tab { case bocal, trophees }

    private var dansLeBocal: [Idee] { toutes.filter { $0.estDansLeBocal } }
    private var reduceMotion: Bool { systemReduceMotion || settings.reduceMotionOverride }

    var body: some View {
        ZStack {
            BocalTheme.roomGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                tabBar
                Divider().opacity(0.4)

                switch tab {
                case .bocal: bocalScreen
                case .trophees: TrophyView()
                }
            }
        }
        .frame(minWidth: 540, minHeight: 640)
        .onReceive(NotificationCenter.default.publisher(for: .bocalIdeaAdded)) { _ in
            // Surface the just-flung note so it animates a drop into the jar.
            freshID = dansLeBocal.first?.persistentModelID
            tab = .bocal
        }
        .onReceive(NotificationCenter.default.publisher(for: .bocalPigeRequested)) { _ in
            tab = .bocal
            pige()
        }
        .fullScreenCoverCompat(item: $pigee) { idee in
            PigeView(
                idee: idee,
                reduceMotion: reduceMotion,
                onFait: { marquerFaite(idee) },
                onRemets: { pigee = nil }
            )
        }
        .sheet(isPresented: $showOnboarding) {
            OnboardingView(
                flingShortcut: FlingPanelController.shared.registeredConfig?.displayString ?? "⌃⌥B"
            ) {
                settings.hasOnboarded = true
                showOnboarding = false
            }
            .frame(width: 620, height: 660)
        }
        .onAppear {
            if !settings.hasOnboarded { showOnboarding = true }
        }
    }

    // MARK: - Tabs

    private var tabBar: some View {
        HStack(spacing: 6) {
            tabButton("Le bocal", system: "archivebox.fill", value: .bocal)
            tabButton("Trophées", system: "trophy.fill", value: .trophees)
            Spacer()
            SettingsLink {
                Image(systemName: "gearshape")
                    .foregroundStyle(BocalTheme.ink.opacity(0.6))
            }
            .buttonStyle(.plain)
            .help("Réglages")
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
    }

    private func tabButton(_ title: String, system: String, value: Tab) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.18)) { tab = value }
        } label: {
            Label(title, systemImage: system)
                .font(BocalTheme.display(13, weight: .semibold))
                .padding(.vertical, 6)
                .padding(.horizontal, 14)
                .foregroundStyle(tab == value ? .white : BocalTheme.ink.opacity(0.7))
                .background(
                    Capsule().fill(tab == value ? BocalTheme.amber : Color.clear)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Bocal screen

    private var bocalScreen: some View {
        VStack(spacing: 0) {
            JarView(idees: dansLeBocal, freshlyAdded: freshID, reduceMotion: reduceMotion)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.top, 8)

            countLabel

            addRow

            Button {
                pige()
            } label: {
                Label("Pige une idée", systemImage: "hand.draw.fill")
                    .frame(minWidth: 200)
            }
            .buttonStyle(BocalButtonStyle(kind: .primary))
            .disabled(dansLeBocal.isEmpty)
            .opacity(dansLeBocal.isEmpty ? 0.5 : 1)
            .padding(.top, 14)
            .padding(.bottom, 22)
            .keyboardShortcut("p", modifiers: [.command])
            .help("Pige une idée au hasard (⌘P)")
        }
    }

    private var countLabel: some View {
        let n = dansLeBocal.count
        return Text("\(n) idée\(n == 1 ? "" : "s") dans le bocal")
            .font(BocalTheme.display(14, weight: .medium))
            .foregroundStyle(BocalTheme.ink.opacity(0.7))
            .padding(.top, 4)
    }

    private var addRow: some View {
        HStack(spacing: 10) {
            Image(systemName: "sparkles").foregroundStyle(BocalTheme.honey)
            TextField("Pitche une idée ici…", text: $ajout)
                .textFieldStyle(.plain)
                .font(BocalTheme.body(15, weight: .medium))
                .foregroundStyle(BocalTheme.ink)
                .focused($addFocused)
                .onSubmit(ajouter)
            if !ajout.isEmpty {
                Button(action: ajouter) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(BocalTheme.amber)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
        .background(
            RoundedRectangle(cornerRadius: 13)
                .fill(BocalTheme.cream)
                .overlay(RoundedRectangle(cornerRadius: 13).stroke(BocalTheme.amber.opacity(0.35), lineWidth: 1))
        )
        .padding(.horizontal, 28)
        .padding(.top, 12)
    }

    // MARK: - Actions

    private func ajouter() {
        let t = ajout.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return }
        let idee = Idee(texte: t)
        context.insert(idee)
        try? context.save()
        ajout = ""
        freshID = idee.persistentModelID
        addFocused = true
    }

    private func pige() {
        let pool = dansLeBocal
        guard !pool.isEmpty else { return }
        let chosen = Pige.tirer(pool) { idee in
            Pige.poids(joursDAttente: idee.joursDAttente, weightOlder: settings.weightOlder)
        }
        if let chosen {
            pigee = chosen
        }
    }

    private func marquerFaite(_ idee: Idee) {
        idee.dateFaite = .now
        try? context.save()
        pigee = nil
        Log.store.info("Idea marked done → trophy board.")
    }
}

// MARK: - Full-screen cover shim (macOS has no fullScreenCover)

extension View {
    /// macOS lacks `fullScreenCover`; a large sheet gives the same "alone, full-ish" feel.
    @ViewBuilder
    func fullScreenCoverCompat<Item: Identifiable, Content: View>(
        item: Binding<Item?>,
        @ViewBuilder content: @escaping (Item) -> Content
    ) -> some View {
        self.sheet(item: item) { value in
            content(value)
                .frame(minWidth: 640, idealWidth: 720, minHeight: 560, idealHeight: 640)
        }
    }
}

extension Idee: Identifiable {}
