import SwiftUI

// MARK: - HUD View

/// In-game heads-up display showing score, distance, currency, active
/// power-ups, and a pause button. Overlays the SceneKit view during gameplay.
struct HUDView: View {

    let gameState: GameState

    var body: some View {
        VStack {
            // Top bar: score on the left, currency on the right.
            HStack(alignment: .top) {
                scoreSection
                Spacer()
                CurrencyDisplay(
                    coins: gameState.coinsCollected,
                    gems: gameState.gemsCollected
                )
            }
            .padding(.horizontal)
            .padding(.top, 8)

            // Distance readout below top bar.
            HStack {
                Text("\(Int(gameState.distance))m")
                    .font(.system(size: 16, weight: .medium, design: .monospaced))
                    .foregroundStyle(Color.textSecondary)
                Spacer()
            }
            .padding(.horizontal)

            Spacer()

            // Active power-up indicators anchored to the bottom.
            if !gameState.activePowerUps.isEmpty {
                HStack(spacing: 12) {
                    ForEach(
                        Array(gameState.activePowerUps.keys),
                        id: \.self
                    ) { powerUp in
                        if let remaining = gameState.activePowerUps[powerUp] {
                            PowerUpIndicator(
                                type: powerUp,
                                remainingTime: remaining
                            )
                        }
                    }
                }
                .padding(.bottom, 20)
            }
        }
        .overlay(alignment: .topTrailing) {
            pauseButton
        }
    }

    // MARK: - Subviews

    private var scoreSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("SCORE")
                .font(.caption)
                .foregroundStyle(Color.textSecondary)
            Text("\(gameState.score)")
                .font(.system(size: 28, weight: .bold, design: .monospaced))
                .foregroundStyle(Color.neonCyan)
        }
    }

    private var pauseButton: some View {
        Button {
            AppRouter.shared.pauseGame()
        } label: {
            Image(systemName: "pause.fill")
                .font(.title2)
                .foregroundStyle(.white)
                .padding(12)
                .background(Circle().fill(.ultraThinMaterial))
        }
        .padding(.trailing, 16)
        .padding(.top, 8)
    }
}
