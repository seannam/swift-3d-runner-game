import SwiftUI

// MARK: - Currency Display

/// Compact inline display of coin and gem counts. Used in the HUD during
/// gameplay and in menu headers to show the player's current balance.
struct CurrencyDisplay: View {

    let coins: Int
    let gems: Int
    var showLabels: Bool = false

    var body: some View {
        HStack(spacing: 16) {
            coinBadge
            gemBadge
        }
    }

    // MARK: - Subviews

    private var coinBadge: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(Color.yellow)
                .frame(width: 18, height: 18)
                .overlay(
                    Text("$")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.orange)
                )

            if showLabels {
                Text("Coins")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.textSecondary)
            }

            Text("\(coins)")
                .font(.system(size: 16, weight: .semibold, design: .monospaced))
                .foregroundStyle(.yellow)
        }
    }

    private var gemBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: "diamond.fill")
                .font(.system(size: 14))
                .foregroundStyle(Color.neonPurple)

            if showLabels {
                Text("Gems")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.textSecondary)
            }

            Text("\(gems)")
                .font(.system(size: 16, weight: .semibold, design: .monospaced))
                .foregroundStyle(Color.neonPurple)
        }
    }
}
