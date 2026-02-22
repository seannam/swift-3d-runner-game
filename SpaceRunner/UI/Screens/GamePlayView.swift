import SwiftUI

// MARK: - Game Play View

/// Overlay displayed during active gameplay. Shows the heads-up display
/// once the countdown completes, and presents the countdown overlay at
/// the start of each run.
struct GamePlayView: View {

    let gameEngine: GameEngine

    @State private var showCountdown: Bool = true

    var body: some View {
        ZStack {
            // HUD overlay
            if gameEngine.gameState.phase == .playing {
                HUDView(gameState: gameEngine.gameState)
                    .transition(.opacity)
            }

            // Countdown overlay
            if gameEngine.gameState.phase == .countdown || showCountdown {
                CountdownOverlay {
                    showCountdown = false
                }
            }
        }
        .onAppear {
            showCountdown = true
        }
    }
}
