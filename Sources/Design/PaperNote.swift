import SwiftUI

/// A little folded paper scrap — the visual unit of one idea, both in the jar pile and on
/// the trophy board. Cream stock, a faint ruled line, a soft drop shadow, gently tilted.
struct PaperNote: View {
    var texte: String
    var graine: Double
    /// Width drives the whole scrap; height follows.
    var width: CGFloat = 150
    /// When true (jar pile) the scrap is compact and the text is clipped to a couple lines.
    var compact: Bool = true
    var tilt: Double = 0

    private var paper: Color {
        graine < 0.5 ? BocalTheme.cream : BocalTheme.creamAlt
    }

    var body: some View {
        let h = compact ? width * 0.62 : width * 0.7
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(paper)
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .stroke(BocalTheme.ruleLine.opacity(0.5), lineWidth: 1)
                )
                // a faint top ruled line to read as paper
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(BocalTheme.ruleLine.opacity(0.35))
                        .frame(height: 1)
                        .padding(.horizontal, 10)
                        .padding(.top, h * 0.32)
                }

            Text(texte)
                .font(BocalTheme.body(compact ? 12 : 14, weight: .medium))
                .foregroundStyle(BocalTheme.ink)
                .lineLimit(compact ? 3 : 5)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 11)
                .padding(.vertical, 9)
        }
        .frame(width: width, height: h)
        .rotationEffect(.degrees(tilt))
        .bocalShadow(5, y: 3)
    }
}
