import SwiftUI
import UIKit

// MARK: - SwiftUI Color Theme

extension Color {

    // MARK: Neon Accent Colors

    /// Bright cyan neon accent (R:0 G:255 B:255).
    static let neonCyan = Color(red: 0.0, green: 1.0, blue: 1.0)

    /// Hot pink neon accent (R:255 G:0 B:153).
    static let neonPink = Color(red: 1.0, green: 0.0, blue: 0.6)

    /// Vivid purple neon accent (R:178 G:0 B:255).
    static let neonPurple = Color(red: 0.7, green: 0.0, blue: 1.0)

    /// Bright green neon accent (R:0 G:255 B:102).
    static let neonGreen = Color(red: 0.0, green: 1.0, blue: 0.4)

    /// Vivid orange neon accent (R:255 G:128 B:0).
    static let neonOrange = Color(red: 1.0, green: 0.5, blue: 0.0)

    // MARK: Background Colors

    /// Dark space blue background.
    static let spaceBackground = Color(red: 0.02, green: 0.02, blue: 0.08)

    /// Slightly lighter surface color for cards and panels.
    static let spaceSurface = Color(red: 0.06, green: 0.06, blue: 0.15)

    /// Semi-transparent overlay for modals and popups.
    static let spaceOverlay = Color.black.opacity(0.6)

    // MARK: Text Colors

    /// Primary text color -- bright white with slight blue tint.
    static let textPrimary = Color(red: 0.9, green: 0.92, blue: 1.0)

    /// Secondary text color -- dimmer for subtitles.
    static let textSecondary = Color(red: 0.55, green: 0.58, blue: 0.7)

    // MARK: Gradients

    /// A neon gradient from cyan to purple.
    static var neonGradient: LinearGradient {
        LinearGradient(
            colors: [.neonCyan, .neonPurple],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    /// A neon gradient from pink to orange.
    static var warmNeonGradient: LinearGradient {
        LinearGradient(
            colors: [.neonPink, .neonOrange],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    /// A vertical gradient for background styling.
    static var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.02, green: 0.02, blue: 0.12),
                Color(red: 0.02, green: 0.02, blue: 0.05)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

// MARK: - UIColor Theme

extension UIColor {

    // MARK: Neon Accent Colors

    /// Bright cyan neon accent.
    static let neonCyan = UIColor(red: 0.0, green: 1.0, blue: 1.0, alpha: 1.0)

    /// Hot pink neon accent.
    static let neonPink = UIColor(red: 1.0, green: 0.0, blue: 0.6, alpha: 1.0)

    /// Vivid purple neon accent.
    static let neonPurple = UIColor(red: 0.7, green: 0.0, blue: 1.0, alpha: 1.0)

    /// Bright green neon accent.
    static let neonGreen = UIColor(red: 0.0, green: 1.0, blue: 0.4, alpha: 1.0)

    /// Vivid orange neon accent.
    static let neonOrange = UIColor(red: 1.0, green: 0.5, blue: 0.0, alpha: 1.0)

    // MARK: Background Colors

    /// Dark space blue background.
    static let spaceBackground = UIColor(red: 0.02, green: 0.02, blue: 0.08, alpha: 1.0)

    /// Slightly lighter surface color for cards and panels.
    static let spaceSurface = UIColor(red: 0.06, green: 0.06, blue: 0.15, alpha: 1.0)

    /// Semi-transparent overlay.
    static let spaceOverlay = UIColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.6)
}
