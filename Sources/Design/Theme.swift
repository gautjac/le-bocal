import SwiftUI

/// Le Bocal's cozy amber-glass identity. Warm honey jar, soft cream paper notes, a rounded
/// friendly display face. The deliberate opposite of a productivity app's cold sterility.
enum BocalTheme {

    // MARK: - Core palette

    /// Signature jar amber.
    static let amber = Color(red: 0.882, green: 0.560, blue: 0.180)
    /// Deeper honey, for the bottom of the glass and pressed states.
    static let honey = Color(red: 0.792, green: 0.435, blue: 0.118)
    /// Warm dark sign-writing brown — primary text on cream.
    static let ink = Color(red: 0.275, green: 0.188, blue: 0.106)
    /// Soft cream paper for the little notes.
    static let cream = Color(red: 0.992, green: 0.965, blue: 0.910)
    /// A second, slightly pinker paper so the pile reads as varied scraps.
    static let creamAlt = Color(red: 0.988, green: 0.937, blue: 0.875)
    /// Faint ruled-line color on the notes.
    static let ruleLine = Color(red: 0.804, green: 0.667, blue: 0.490)

    // MARK: - Backgrounds

    /// The warm room the jar sits in (top of the gradient).
    static let roomTop = Color(red: 1.0, green: 0.953, blue: 0.882)
    /// Bottom of the room gradient.
    static let roomBottom = Color(red: 0.984, green: 0.886, blue: 0.745)

    static var roomGradient: LinearGradient {
        LinearGradient(
            colors: [roomTop, roomBottom],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    /// The honey glass fill, vertical gradient from light at the rim to rich at the base.
    static var glassGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 1.0, green: 0.812, blue: 0.486).opacity(0.55),
                Color(red: 0.937, green: 0.616, blue: 0.243).opacity(0.78),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    // MARK: - Type

    /// Rounded, friendly display face for headings and the dare.
    static func display(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }

    static func body(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

/// A warm pill button used for primary actions (Pige une idée, Fait!, etc.).
struct BocalButtonStyle: ButtonStyle {
    enum Kind { case primary, soft, ghost }
    var kind: Kind = .primary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(BocalTheme.display(16, weight: .semibold))
            .padding(.vertical, 11)
            .padding(.horizontal, 22)
            .foregroundStyle(foreground)
            .background(background(pressed: configuration.isPressed))
            .clipShape(Capsule())
            .overlay(
                Capsule().stroke(stroke, lineWidth: kind == .ghost ? 1.5 : 0)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }

    private var foreground: Color {
        switch kind {
        case .primary: return .white
        case .soft: return BocalTheme.ink
        case .ghost: return BocalTheme.honey
        }
    }

    private func background(pressed: Bool) -> some View {
        Group {
            switch kind {
            case .primary:
                LinearGradient(
                    colors: pressed
                        ? [BocalTheme.honey, BocalTheme.honey]
                        : [BocalTheme.amber, BocalTheme.honey],
                    startPoint: .top, endPoint: .bottom
                )
            case .soft:
                BocalTheme.cream.opacity(pressed ? 0.7 : 1)
            case .ghost:
                Color.clear
            }
        }
    }

    private var stroke: Color {
        kind == .ghost ? BocalTheme.honey.opacity(0.6) : .clear
    }
}

extension View {
    func bocalShadow(_ radius: CGFloat = 8, y: CGFloat = 4) -> some View {
        shadow(color: BocalTheme.ink.opacity(0.14), radius: radius, x: 0, y: y)
    }
}
