import SwiftUI
import SwiftData

/// The warm glass jar with the captured ideas settled inside as a gentle, tasteful pile —
/// never a spreadsheet. The jar shape is hand-drawn; notes are laid out in a soft heap that
/// fills from the bottom. New notes "drop" with a spring settle (reduced-motion → calm fade).
struct JarView: View {
    var idees: [Idee]
    /// Identity of the most-recently-added idea, so only IT animates a drop.
    var freshlyAdded: PersistentIdentifier?
    var reduceMotion: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            // Jar geometry inside the available frame.
            let jarW = min(w * 0.82, 360)
            let jarH = min(h * 0.86, 460)
            let jarX = (w - jarW) / 2
            let jarY = (h - jarH) / 2

            ZStack {
                JarGlass()
                    .frame(width: jarW, height: jarH)
                    .position(x: w / 2, y: h / 2)

                // The pile of notes, clipped to the glass interior.
                pile(jarW: jarW, jarH: jarH, jarX: jarX, jarY: jarY)

                JarGlassOverlay()
                    .frame(width: jarW, height: jarH)
                    .position(x: w / 2, y: h / 2)
                    .allowsHitTesting(false)

                if idees.isEmpty {
                    emptyHint
                        .position(x: w / 2, y: h / 2 + 20)
                }
            }
        }
    }

    @ViewBuilder
    private func pile(jarW: CGFloat, jarH: CGFloat, jarX: CGFloat, jarY: CGFloat) -> some View {
        // Interior bounds (leave room for glass walls + neck).
        let insetX = jarW * 0.13
        let neck = jarH * 0.16
        let interiorX = jarX + insetX
        let interiorW = jarW - insetX * 2
        let interiorTop = jarY + neck
        let interiorH = jarH - neck - jarH * 0.06

        // Show up to a comfortable number of scraps so the pile stays tasteful; the count
        // label communicates the true total.
        let shown = Array(idees.prefix(26))

        ZStack {
            ForEach(Array(shown.enumerated()), id: \.element.persistentModelID) { index, idee in
                let p = placement(
                    seed: idee.graine,
                    index: index,
                    count: max(1, shown.count),
                    interiorX: interiorX,
                    interiorW: interiorW,
                    interiorTop: interiorTop,
                    interiorH: interiorH
                )
                NotePile(
                    idee: idee,
                    width: p.size,
                    tilt: p.tilt,
                    isFresh: idee.persistentModelID == freshlyAdded,
                    reduceMotion: reduceMotion,
                    dropFrom: interiorTop - 120
                )
                .position(x: p.x, y: p.y)
                .zIndex(Double(index))
            }
        }
        .mask(
            JarGlass(strokeless: true)
                .frame(width: jarW, height: jarH)
                .position(x: jarX + jarW / 2, y: jarY + jarH / 2)
        )
    }

    /// Deterministic placement from the idea's stored seed. Fills from the bottom, jittered
    /// horizontally, so it reads as a settled heap rather than a grid.
    private func placement(
        seed: Double, index: Int, count: Int,
        interiorX: CGFloat, interiorW: CGFloat,
        interiorTop: CGFloat, interiorH: CGFloat
    ) -> (x: CGFloat, y: CGFloat, size: CGFloat, tilt: Double) {
        let size = interiorW * 0.46
        // Rows from the bottom up; ~3 per row.
        let perRow = 3
        let rows = max(1, Int(ceil(Double(count) / Double(perRow))))
        let row = index / perRow
        let col = index % perRow
        let rowH = min(interiorH / CGFloat(rows + 1), size * 0.55)

        // Base position: bottom row is row 0.
        let baseY = interiorTop + interiorH - rowH * (CGFloat(row) + 1)
        // Horizontal slot with seed jitter.
        let slotW = interiorW / CGFloat(perRow)
        let jitter = (seed - 0.5) * slotW * 0.7
        let baseX = interiorX + slotW * (CGFloat(col) + 0.5) + jitter
        // Tilt from seed, ±16°.
        let tilt = (seed - 0.5) * 32
        // Slight vertical jitter so rows aren't perfectly flat.
        let vJitter = (sin(seed * .pi * 4) ) * rowH * 0.12
        return (baseX, baseY + vJitter, size, tilt)
    }

    private var emptyHint: some View {
        VStack(spacing: 8) {
            Image(systemName: "sparkles")
                .font(.system(size: 30))
                .foregroundStyle(BocalTheme.honey.opacity(0.7))
            Text("Le bocal est vide.")
                .font(BocalTheme.display(17, weight: .semibold))
                .foregroundStyle(BocalTheme.ink.opacity(0.75))
            Text("Pitche-z'y une idée.")
                .font(BocalTheme.body(13))
                .foregroundStyle(BocalTheme.ink.opacity(0.55))
        }
        .padding(.horizontal, 20)
    }
}

/// One scrap in the pile, with its drop-and-settle animation.
private struct NotePile: View {
    var idee: Idee
    var width: CGFloat
    var tilt: Double
    var isFresh: Bool
    var reduceMotion: Bool
    var dropFrom: CGFloat

    @State private var appeared = false

    var body: some View {
        PaperNote(texte: idee.texte, graine: idee.graine, width: width, compact: true, tilt: tilt)
            .offset(y: offsetY)
            .opacity(opacity)
            .onAppear {
                guard isFresh else { appeared = true; return }
                if reduceMotion {
                    withAnimation(.easeOut(duration: 0.4)) { appeared = true }
                } else {
                    withAnimation(.spring(response: 0.55, dampingFraction: 0.62)) {
                        appeared = true
                    }
                }
            }
    }

    private var offsetY: CGFloat {
        guard isFresh, !reduceMotion else { return 0 }
        return appeared ? 0 : -(width)
    }

    private var opacity: Double {
        if !isFresh { return 1 }
        return appeared ? 1 : 0
    }
}

/// The jar silhouette: a wide-mouthed rounded vessel with a short neck, filled with honey
/// glass. `strokeless` is used for the interior mask.
struct JarGlass: View {
    var strokeless: Bool = false

    var body: some View {
        GeometryReader { geo in
            let shape = JarShape()
            ZStack {
                shape.fill(BocalTheme.glassGradient)
                if !strokeless {
                    shape.stroke(BocalTheme.honey.opacity(0.55), lineWidth: 3)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}

/// Glass shine + lid drawn on top of the pile so notes look like they're *inside* the jar.
struct JarGlassOverlay: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Vertical shine band on the left of the glass.
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.35), Color.white.opacity(0.0)],
                            startPoint: .leading, endPoint: .trailing
                        )
                    )
                    .frame(width: w * 0.12, height: h * 0.55)
                    .blur(radius: 6)
                    .position(x: w * 0.30, y: h * 0.55)

                // Lid / rim.
                Capsule()
                    .fill(
                        LinearGradient(colors: [BocalTheme.amber, BocalTheme.honey],
                                       startPoint: .top, endPoint: .bottom)
                    )
                    .frame(width: w * 0.66, height: h * 0.085)
                    .overlay(
                        Capsule().stroke(BocalTheme.honey.opacity(0.6), lineWidth: 1.5)
                    )
                    .position(x: w / 2, y: h * 0.055)
                    .bocalShadow(4, y: 2)

                // Thin glass rim under the lid.
                Capsule()
                    .stroke(BocalTheme.honey.opacity(0.5), lineWidth: 2)
                    .frame(width: w * 0.74, height: h * 0.05)
                    .position(x: w / 2, y: h * 0.135)
            }
        }
    }
}

/// The jar outline as a path: rounded shoulders, short neck, rounded base.
struct JarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        let neckTop = h * 0.10
        let shoulder = h * 0.22
        let corner = w * 0.22
        let neckInset = w * 0.13

        // Start at top-left of neck.
        p.move(to: CGPoint(x: rect.minX + neckInset, y: rect.minY + neckTop))
        // Neck down to shoulder.
        p.addLine(to: CGPoint(x: rect.minX + neckInset, y: rect.minY + shoulder * 0.7))
        // Curve out to the body's left wall.
        p.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.minY + shoulder + corner * 0.4),
            control: CGPoint(x: rect.minX, y: rect.minY + shoulder * 0.7)
        )
        // Left wall down.
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - corner))
        // Rounded bottom-left.
        p.addQuadCurve(
            to: CGPoint(x: rect.minX + corner, y: rect.maxY),
            control: CGPoint(x: rect.minX, y: rect.maxY)
        )
        // Base.
        p.addLine(to: CGPoint(x: rect.maxX - corner, y: rect.maxY))
        // Rounded bottom-right.
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY - corner),
            control: CGPoint(x: rect.maxX, y: rect.maxY)
        )
        // Right wall up.
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + shoulder + corner * 0.4))
        // Curve in to neck.
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX - neckInset, y: rect.minY + shoulder * 0.7),
            control: CGPoint(x: rect.maxX, y: rect.minY + shoulder * 0.7)
        )
        // Neck up.
        p.addLine(to: CGPoint(x: rect.maxX - neckInset, y: rect.minY + neckTop))
        // Close across the mouth.
        p.closeSubpath()
        return p
    }
}
