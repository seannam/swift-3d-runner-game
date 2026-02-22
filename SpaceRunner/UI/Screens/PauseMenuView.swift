import SwiftUI

// MARK: - Pause Menu View

/// Modal overlay shown when the player pauses the game. Displays current
/// run statistics and provides options to resume, quit, or open settings.
struct PauseMenuView: View {

    let gameEngine: GameEngine

    @State private var router = AppRouter.shared

    var body: some View {
        ZStack {
            // Dim background
            Color.black.opacity(0.6)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                // Title
                Text("PAUSED")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundStyle(.white)

                // Current stats
                VStack(spacing: 8) {
                    statRow(label: "Score", value: "\(gameEngine.gameState.score)")
                    statRow(label: "Distance", value: "\(Int(gameEngine.gameState.distance))m")
                    statRow(label: "Coins", value: "\(gameEngine.gameState.coinsCollected)")
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.neonCyan.opacity(0.2), lineWidth: 1)
                        )
                )

                // Buttons
                VStack(spacing: 12) {
                    // Resume
                    Button(action: {
                        AudioManager.shared.playMenuSelect()
                        gameEngine.resumeGame()
                        router.resumeGame()
                    }) {
                        HStack {
                            Image(systemName: "play.fill")
                            Text("RESUME")
                                .bold()
                        }
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            Capsule().fill(
                                LinearGradient(
                                    colors: [.neonCyan, .blue],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        )
                    }

                    // Main Menu
                    Button(action: {
                        AudioManager.shared.playMenuSelect()
                        gameEngine.gameOver()
                        router.returnToMenu()
                    }) {
                        HStack {
                            Image(systemName: "house.fill")
                            Text("MAIN MENU")
                                .bold()
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            Capsule()
                                .stroke(.white.opacity(0.8), lineWidth: 2)
                        )
                    }

                    // Settings
                    Button(action: {
                        AudioManager.shared.playMenuSelect()
                        router.openSettings()
                    }) {
                        HStack {
                            Image(systemName: "gearshape.fill")
                            Text("SETTINGS")
                        }
                        .foregroundStyle(Color.textSecondary)
                        .font(.subheadline)
                    }
                    .padding(.top, 4)
                }
                .padding(.horizontal, 40)
            }
            .padding()
        }
    }

    // MARK: - Subviews

    private func statRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(Color.textSecondary)
            Spacer()
            Text(value)
                .font(.system(.body, design: .monospaced))
                .foregroundStyle(.white)
        }
    }
}
