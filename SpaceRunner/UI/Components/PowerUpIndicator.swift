import SwiftUI

// MARK: - Power-Up Indicator

/// Circular indicator that shows which power-up is active and its remaining
/// duration via a diminishing ring and countdown label.
struct PowerUpIndicator: View {

    let type: PowerUpType
    let remainingTime: TimeInterval

    var body: some View {
        VStack(spacing: 2) {
            ZStack {
                // Background ring.
                Circle()
                    .stroke(accentColor.opacity(0.3), lineWidth: 3)
                    .frame(width: 40, height: 40)

                // Animated progress ring.
                Circle()
                    .trim(from: 0, to: remainingFraction)
                    .stroke(
                        accentColor,
                        style: StrokeStyle(lineWidth: 3, lineCap: .round)
                    )
                    .frame(width: 40, height: 40)
                    .rotationEffect(.degrees(-90))

                // Power-up icon.
                icon
                    .font(.system(size: 18))
                    .foregroundStyle(accentColor)
            }

            // Remaining seconds.
            Text(String(format: "%.1f", remainingTime))
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundStyle(accentColor)
        }
    }

    // MARK: - Computed Properties

    /// Fraction of time remaining, normalized against the power-up's default duration.
    private var remainingFraction: Double {
        let maxDuration = type.defaultDuration
        guard maxDuration > 0 else { return 0 }
        return max(0, min(1, remainingTime / maxDuration))
    }

    private var accentColor: Color {
        switch type {
        case .magnet:     return .blue
        case .shield:     return .neonCyan
        case .doubleScore: return .yellow
        case .speedBoost: return .neonGreen
        }
    }

    private var icon: Image {
        switch type {
        case .magnet:     return Image(systemName: "magnet")
        case .shield:     return Image(systemName: "shield.fill")
        case .doubleScore: return Image(systemName: "2.circle.fill")
        case .speedBoost: return Image(systemName: "bolt.fill")
        }
    }
}
