import SwiftUI

// MARK: - Glow Border Modifier

struct GlowBorderModifier: ViewModifier {
    let color: Color
    let lineWidth: CGFloat

    func body(content: Content) -> some View {
        content
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(color, lineWidth: lineWidth)
            )
            .shadow(color: color.opacity(0.6), radius: 8, x: 0, y: 0)
            .shadow(color: color.opacity(0.3), radius: 16, x: 0, y: 0)
    }
}

// MARK: - Pulsing Opacity Modifier

struct PulsingOpacityModifier: ViewModifier {
    let duration: Double
    @State private var isPulsing = false

    func body(content: Content) -> some View {
        content
            .opacity(isPulsing ? 0.4 : 1.0)
            .animation(
                .easeInOut(duration: duration).repeatForever(autoreverses: true),
                value: isPulsing
            )
            .onAppear {
                isPulsing = true
            }
    }
}

// MARK: - Slide Transition Modifier

struct SlideTransitionModifier: ViewModifier {
    let edge: Edge

    func body(content: Content) -> some View {
        content
            .transition(.move(edge: edge).combined(with: .opacity))
    }
}

// MARK: - Card Style Modifier

struct CardStyleModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(Color.spaceSurface)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.neonCyan.opacity(0.2), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.4), radius: 10, x: 0, y: 4)
    }
}

// MARK: - Neon Button Style

struct NeonButtonStyle: ButtonStyle {
    var color: Color = .neonCyan

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .fontWeight(.bold)
            .foregroundColor(configuration.isPressed ? color.opacity(0.7) : color)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(color.opacity(configuration.isPressed ? 0.15 : 0.1))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(color, lineWidth: 2)
            )
            .shadow(color: color.opacity(configuration.isPressed ? 0.2 : 0.5), radius: 8, x: 0, y: 0)
            .shadow(color: color.opacity(configuration.isPressed ? 0.1 : 0.3), radius: 16, x: 0, y: 0)
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Neon Icon Button Style

struct NeonIconButtonStyle: ButtonStyle {
    var color: Color = .neonCyan
    var size: CGFloat = 44

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(configuration.isPressed ? color.opacity(0.7) : color)
            .frame(width: size, height: size)
            .background(
                Circle()
                    .fill(color.opacity(configuration.isPressed ? 0.15 : 0.1))
            )
            .overlay(
                Circle()
                    .stroke(color, lineWidth: 1.5)
            )
            .shadow(color: color.opacity(configuration.isPressed ? 0.1 : 0.4), radius: 6, x: 0, y: 0)
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
            .animation(.easeInOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Shimmer Effect Modifier

struct ShimmerModifier: ViewModifier {
    let color: Color
    let duration: Double
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geometry in
                    LinearGradient(
                        colors: [
                            .clear,
                            color.opacity(0.3),
                            .clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geometry.size.width * 0.5)
                    .offset(x: -geometry.size.width * 0.25 + phase * geometry.size.width * 1.5)
                    .animation(
                        .linear(duration: duration).repeatForever(autoreverses: false),
                        value: phase
                    )
                }
                .mask(content)
            )
            .onAppear {
                phase = 1
            }
    }
}

// MARK: - View Extension

extension View {

    /// Adds a neon glow border around the view.
    /// - Parameters:
    ///   - color: The glow color. Defaults to neon cyan.
    ///   - lineWidth: The border width. Defaults to 2.
    func glowBorder(color: Color = .neonCyan, lineWidth: CGFloat = 2) -> some View {
        modifier(GlowBorderModifier(color: color, lineWidth: lineWidth))
    }

    /// Animates the view's opacity with a pulsing effect.
    /// - Parameter duration: The duration of one pulse cycle. Defaults to 1.0.
    func pulsingOpacity(duration: Double = 1.0) -> some View {
        modifier(PulsingOpacityModifier(duration: duration))
    }

    /// Applies a slide transition from the specified edge.
    /// - Parameter edge: The edge to slide from. Defaults to .bottom.
    func slideTransition(edge: Edge = .bottom) -> some View {
        modifier(SlideTransitionModifier(edge: edge))
    }

    /// Applies a card style with rounded corners, surface background, and shadow.
    func cardStyle() -> some View {
        modifier(CardStyleModifier())
    }

    /// Applies a shimmer effect overlay.
    /// - Parameters:
    ///   - color: The shimmer color. Defaults to white.
    ///   - duration: The shimmer animation duration. Defaults to 2.0.
    func shimmer(color: Color = .white, duration: Double = 2.0) -> some View {
        modifier(ShimmerModifier(color: color, duration: duration))
    }
}

// MARK: - ButtonStyle Extension

extension ButtonStyle where Self == NeonButtonStyle {
    /// A neon-styled button with glow, border, and press feedback.
    static var neon: NeonButtonStyle { NeonButtonStyle() }

    /// A neon-styled button with a custom accent color.
    static func neon(color: Color) -> NeonButtonStyle { NeonButtonStyle(color: color) }
}

extension ButtonStyle where Self == NeonIconButtonStyle {
    /// A neon-styled circular icon button.
    static var neonIcon: NeonIconButtonStyle { NeonIconButtonStyle() }

    /// A neon-styled circular icon button with custom color and size.
    static func neonIcon(color: Color = .neonCyan, size: CGFloat = 44) -> NeonIconButtonStyle {
        NeonIconButtonStyle(color: color, size: size)
    }
}
