import SwiftUI

// MARK: - Game Over View

/// Displayed when the player dies. Shows final run statistics, high score
/// detection, ad-based revive and double-coins options, and retry/menu
/// navigation.
struct GameOverView: View {

    let gameEngine: GameEngine

    @State private var router = AppRouter.shared
    @State private var dataStore = PlayerDataStore.shared
    @State private var showReviveOption: Bool = true
    @State private var hasDoubledCoins: Bool = false
    @State private var animateIn: Bool = false

    private var isNewHighScore: Bool {
        gameEngine.gameState.score >= dataStore.profile.highScore
            && gameEngine.gameState.score > 0
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                // Game Over title
                Text("GAME OVER")
                    .font(.system(size: 44, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.red, .neonOrange],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .shadow(color: .red.opacity(0.5), radius: 10)
                    .opacity(animateIn ? 1 : 0)
                    .offset(y: animateIn ? 0 : -20)

                // Stats card
                statsCard
                    .opacity(animateIn ? 1 : 0)
                    .offset(y: animateIn ? 0 : 20)

                // Revive option (watch ad) -- only if the player has not already revived
                if showReviveOption && !gameEngine.gameState.hasRevived {
                    reviveButton
                        .transition(.opacity.combined(with: .scale))
                }

                // Double coins option (watch ad) -- only available once per game over
                if !hasDoubledCoins {
                    doubleCoinsButton
                }

                // Action buttons
                actionButtons
            }
            .padding()
        }
        .onAppear {
            showReviveOption = !gameEngine.gameState.hasRevived
            hasDoubledCoins = false
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.2)) {
                animateIn = true
            }
        }
    }

    // MARK: - Stats Card

    private var statsCard: some View {
        VStack(spacing: 12) {
            statRow(
                label: "Score",
                value: "\(gameEngine.gameState.score)",
                highlight: isNewHighScore
            )
            statRow(
                label: "Distance",
                value: "\(Int(gameEngine.gameState.distance))m",
                highlight: false
            )

            Divider()
                .background(Color.textSecondary.opacity(0.4))

            CurrencyDisplay(
                coins: gameEngine.gameState.coinsCollected,
                gems: gameEngine.gameState.gemsCollected
            )

            if isNewHighScore {
                Text("NEW HIGH SCORE!")
                    .font(.headline.bold())
                    .foregroundStyle(.yellow)
                    .shadow(color: .yellow.opacity(0.5), radius: 5)
                    .shimmer(color: .yellow, duration: 2.0)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
        .padding(.horizontal, 20)
    }

    // MARK: - Revive Button

    private var reviveButton: some View {
        Button(action: handleRevive) {
            HStack {
                Image(systemName: "play.rectangle.fill")
                Text("REVIVE (Watch Ad)")
                    .bold()
            }
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                Capsule().fill(
                    LinearGradient(
                        colors: [.neonGreen, .green],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            )
        }
        .padding(.horizontal, 40)
    }

    // MARK: - Double Coins Button

    private var doubleCoinsButton: some View {
        Button(action: handleDoubleCoins) {
            HStack {
                Image(systemName: "play.rectangle.fill")
                Text("DOUBLE COINS (Watch Ad)")
                    .bold()
            }
            .foregroundStyle(.yellow)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(
                Capsule()
                    .stroke(.yellow, lineWidth: 2)
            )
        }
        .padding(.horizontal, 40)
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        HStack(spacing: 16) {
            // Retry
            Button(action: {
                AudioManager.shared.playMenuSelect()
                gameEngine.startNewGame()
                router.startGame()
            }) {
                HStack {
                    Image(systemName: "arrow.counterclockwise")
                    Text("RETRY")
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

            // Main menu
            Button(action: {
                AudioManager.shared.playMenuSelect()
                router.returnToMenu()
            }) {
                HStack {
                    Image(systemName: "house.fill")
                    Text("MENU")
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
        }
        .padding(.horizontal, 40)
    }

    // MARK: - Actions

    private func handleRevive() {
        guard let rootVC = AdManager.shared.getRootViewController() else { return }
        AdManager.shared.showRewardedAd(from: rootVC, type: .revive) { success in
            if success {
                gameEngine.revive()
                router.navigate(to: .gameplay)
            }
            showReviveOption = false
        }
    }

    private func handleDoubleCoins() {
        guard let rootVC = AdManager.shared.getRootViewController() else { return }
        AdManager.shared.showRewardedAd(from: rootVC, type: .doubleCoins) { success in
            if success {
                dataStore.addCoins(gameEngine.gameState.coinsCollected)
                hasDoubledCoins = true
            }
        }
    }

    // MARK: - Subviews

    private func statRow(label: String, value: String, highlight: Bool) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(Color.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 24, weight: .bold, design: .monospaced))
                .foregroundStyle(highlight ? .yellow : .white)
        }
    }
}
