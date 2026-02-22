import SwiftUI

// MARK: - Main Menu View

/// The primary landing screen displayed when the app launches or when the
/// player returns from gameplay. Provides access to play, shop, settings,
/// daily rewards, and Game Center leaderboards.
struct MainMenuView: View {

    let gameEngine: GameEngine

    @State private var router = AppRouter.shared
    @State private var dataStore = PlayerDataStore.shared
    @State private var titleScale: CGFloat = 1.0
    @State private var titleGlow: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Title
            VStack(spacing: 8) {
                Text("SPACE")
                    .font(.system(size: 56, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.neonCyan, .blue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                Text("RUNNER")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.neonPurple, .neonPink],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            }
            .shadow(color: .neonCyan.opacity(0.6), radius: titleGlow ? 20 : 10)
            .scaleEffect(titleScale)
            .onAppear {
                withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                    titleScale = 1.03
                    titleGlow = true
                }
            }

            Spacer()

            // Currency display
            CurrencyDisplay(coins: dataStore.profile.coins, gems: dataStore.profile.gems)
                .padding(.bottom, 20)

            // High score
            Text("Best: \(dataStore.profile.highScore)")
                .font(.system(size: 16, weight: .medium, design: .monospaced))
                .foregroundStyle(Color.textSecondary)
                .padding(.bottom, 30)

            // Main buttons
            VStack(spacing: 16) {
                // Play button (prominent)
                Button(action: {
                    AudioManager.shared.playMenuSelect()
                    gameEngine.startNewGame()
                    router.startGame()
                }) {
                    HStack {
                        Image(systemName: "play.fill")
                        Text("PLAY")
                            .font(.title2.bold())
                    }
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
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
                .padding(.horizontal, 40)

                // Secondary buttons row
                HStack(spacing: 16) {
                    menuButton(icon: "cart.fill", label: "Shop") {
                        AudioManager.shared.playMenuSelect()
                        router.openShop()
                    }
                    menuButton(icon: "gearshape.fill", label: "Settings") {
                        AudioManager.shared.playMenuSelect()
                        router.openSettings()
                    }
                    menuButton(icon: "gift.fill", label: "Daily") {
                        AudioManager.shared.playMenuSelect()
                        router.showDailyReward()
                    }
                    menuButton(icon: "trophy.fill", label: "Ranks") {
                        AudioManager.shared.playMenuSelect()
                        if let rootVC = AdManager.shared.getRootViewController() {
                            GameCenterManager.shared.showLeaderboard(from: rootVC)
                        }
                    }
                }
                .padding(.horizontal, 20)
            }

            Spacer()
                .frame(height: 40)

            // Banner ad placeholder
            if !dataStore.profile.adsRemoved {
                BannerAdView(adUnitID: AdConfig.bannerAdUnitID)
                    .frame(height: 50)
            }
        }
        .background(Color.clear) // SceneKit scene shows through
    }

    // MARK: - Subviews

    private func menuButton(
        icon: String,
        label: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title3)
                Text(label)
                    .font(.caption2.bold())
            }
            .foregroundStyle(.white)
            .frame(width: 72, height: 72)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.neonCyan.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }
}
