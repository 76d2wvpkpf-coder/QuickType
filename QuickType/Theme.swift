import SwiftUI

/// Colors taken from the app icon.
enum Theme {
    static let blue = Color(hex: 0x2F7BFF)
    static let purple = Color(hex: 0x7A2FE0)
    /// The text cursor on the icon.
    static let orange = Color(hex: 0xFF8A00)
    /// The letter on the icon.
    static let ink = Color(hex: 0x232650)
    /// The side of the keycap.
    static let keycapSide = Color(hex: 0xC9CEE8)
    static let heart = Color(hex: 0xF0335A)
    /// Stands out on the background better than red.
    static let warning = Color(hex: 0xFFD60A)

    static let background = LinearGradient(
        colors: [blue, purple], startPoint: .topLeading, endPoint: .bottomTrailing
    )

    /// Light gradients for titles. Soft enough to sit on the blue and purple background.
    static let sunrise = LinearGradient(colors: [Color(hex: 0xFFE17A), Color(hex: 0xFF9AD5)], startPoint: .leading, endPoint: .trailing)
    static let lagoon = LinearGradient(colors: [Color(hex: 0x9BFFE0), Color(hex: 0x8FD3FF)], startPoint: .leading, endPoint: .trailing)
    static let candy = LinearGradient(colors: [Color(hex: 0xFFB3E6), Color(hex: 0xC7B8FF)], startPoint: .leading, endPoint: .trailing)
    static let gold = LinearGradient(colors: [Color(hex: 0xFFF0A0), Color(hex: 0xFFB340)], startPoint: .leading, endPoint: .trailing)

    /// Gold, silver and bronze for the top three; the icon blue for the rest.
    static func rankColor(_ position: Int) -> Color {
        switch position {
        case 1: Color(hex: 0xE0A100)
        case 2: Color(hex: 0x8A93A8)
        case 3: Color(hex: 0xC27A3A)
        default: blue
        }
    }

    /// Used for every change of screen.
    static let screenAnimation = Animation.smooth(duration: 0.55)

}

// MARK: - Background

/// The icon gradient, slowly drifting between nearby shades of blue and purple.
struct LivingBackground: View {
    /// The furthest the hue moves from the icon colors, in degrees.
    private static let hueRange = 16.0
    /// Seconds for a full cycle.
    private static let period = 18.0

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 20, paused: reduceMotion)) { context in
            let time = context.date.timeIntervalSinceReferenceDate
            let angle = time.truncatingRemainder(dividingBy: Self.period) / Self.period * 2 * .pi

            Theme.background
                .hueRotation(.degrees(reduceMotion ? 0 : sin(angle) * Self.hueRange))
                // Larger than the screen, so moving it never shows an edge.
                .scaleEffect(1.1)
                .parallax(-8)
        }
    }
}

// MARK: - Topics

extension Topic {
    /// Each topic has its own color.
    var color: Color {
        switch self {
        case .technology: Color(hex: 0x2F7BFF)
        case .games: Color(hex: 0x7A2FE0)
        case .health: Color(hex: 0xF0335A)
        case .food: Color(hex: 0xFF8A00)
        case .beauty: Color(hex: 0xFF5CA8)
        case .education: Color(hex: 0x14B8A6)
        case .sports: Color(hex: 0x22C55E)
        }
    }
}

/// The topic symbol on a colored tile.
struct TopicChip: View {
    let topic: Topic
    var size: CGFloat = 36

    var body: some View {
        Image(systemName: topic.symbol)
            .font(.system(size: size * 0.5, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(topic.color.gradient, in: RoundedRectangle(cornerRadius: size * 0.3, style: .continuous))
            .accessibilityHidden(true)
    }
}

// MARK: - Titles

extension View {
    /// A title filled with a light gradient, floating a little above the rest.
    func titleStyle(_ gradient: LinearGradient) -> some View {
        foregroundStyle(gradient)
            .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
            .parallax(5)
    }

    /// Liquid Glass where the system has it, a plain translucent shape before.
    @ViewBuilder
    func glassBackground(in shape: some Shape) -> some View {
        if #available(iOS 26, macOS 26, *) {
            glassEffect(.regular, in: shape)
        } else {
            background(.white.opacity(0.18), in: shape)
        }
    }
}

// MARK: - Transitions

extension AnyTransition {
    /// The new screen rises into place while the old one grows and fades away.
    static var screen: AnyTransition {
        .asymmetric(
            insertion: .offset(y: 24).combined(with: .scale(scale: 0.96)).combined(with: .opacity),
            removal: .scale(scale: 1.04).combined(with: .opacity)
        )
    }
}

// MARK: - Buttons

/// The main action: a white keycap that goes down when pressed.
struct KeycapButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let isPressed = configuration.isPressed

        configuration.label
            .font(.title3.bold())
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Theme.keycapSide)
                        .offset(y: isPressed ? 1 : 6)
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(.white)
                }
            }
            .offset(y: isPressed ? 5 : 0)
            .parallax(3)
            .opacity(isEnabled ? 1 : 0.5)
            .animation(.snappy(duration: 0.15), value: isPressed)
            .animation(.smooth, value: isEnabled)
    }
}

/// Any other action: a translucent button.
struct GlassButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .glassBackground(in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .parallax(3)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.75 : 1)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == KeycapButtonStyle {
    static var keycap: KeycapButtonStyle { KeycapButtonStyle() }
}

extension ButtonStyle where Self == GlassButtonStyle {
    static var glass: GlassButtonStyle { GlassButtonStyle() }
}

extension Color {
    init(hex: Int) {
        self.init(
            red: Double(hex >> 16 & 0xFF) / 255,
            green: Double(hex >> 8 & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

extension View {
    /// A white keycap like the one on the icon. Colored text stays readable on it.
    func keycap() -> some View {
        background {
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Theme.keycapSide)
                    .offset(y: 8)
                    .shadow(color: .black.opacity(0.25), radius: 12, y: 6)
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(.white)
            }
        }
        .parallax(3)
    }
}
