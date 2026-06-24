import SwiftUI

/// A brief, tasteful burst of warm confetti for the "Fait!" celebration. Respects
/// reduced-motion: when motion is suppressed it simply doesn't emit (the calling view
/// shows a glow instead).
struct ConfettiBurst: View {
    var fire: Bool
    var reduceMotion: Bool

    @State private var pieces: [Piece] = []

    private let palette: [Color] = [
        BocalTheme.amber, BocalTheme.honey,
        Color(red: 0.96, green: 0.78, blue: 0.36),
        Color(red: 0.85, green: 0.45, blue: 0.30),
        Color(red: 0.99, green: 0.90, blue: 0.70),
    ]

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(pieces) { p in
                    RoundedRectangle(cornerRadius: 1.5)
                        .fill(p.color)
                        .frame(width: p.size, height: p.size * 0.5)
                        .rotationEffect(.degrees(p.rotation))
                        .position(x: p.x, y: p.y)
                        .opacity(p.opacity)
                }
            }
            .onChange(of: fire) { _, now in
                if now { emit(in: geo.size) }
            }
        }
        .allowsHitTesting(false)
    }

    private func emit(in size: CGSize) {
        guard !reduceMotion else { return }
        let cx = size.width / 2
        let cy = size.height * 0.42
        var fresh: [Piece] = []
        for _ in 0..<70 {
            fresh.append(Piece(
                color: palette.randomElement()!,
                x: cx, y: cy,
                size: .random(in: 7...13),
                rotation: .random(in: 0...360),
                opacity: 1
            ))
        }
        pieces = fresh

        // Animate each piece outward + down, then fade.
        for i in pieces.indices {
            let angle = Double.random(in: -Double.pi ... 0) // upward-ish fan
            let dist = Double.random(in: 80...260)
            let dx = cos(angle) * dist
            let dy = sin(angle) * dist
            withAnimation(.easeOut(duration: Double.random(in: 0.9...1.5))) {
                pieces[i].x += dx
                pieces[i].y += dy + 220 // gravity pull
                pieces[i].rotation += Double.random(in: -240...240)
            }
            withAnimation(.easeIn(duration: 1.2).delay(0.5)) {
                pieces[i].opacity = 0
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            pieces = []
        }
    }

    struct Piece: Identifiable {
        let id = UUID()
        var color: Color
        var x: CGFloat
        var y: CGFloat
        var size: CGFloat
        var rotation: Double
        var opacity: Double
    }
}
