import SwiftUI

// MARK: - Root View

/// The top-level view that composes the SceneKit 3D background with SwiftUI
/// screen overlays. Screen routing is driven by the shared AppRouter.
struct RootView: View {

    @State private var router = AppRouter.shared
    @State private var gameEngine = GameEngine()

    var body: some View {
        ZStack {
            // SceneKit 3D view renders continuously behind all UI.
            SceneCoordinator(gameEngine: gameEngine)
                .ignoresSafeArea()

            // SwiftUI overlay selected by the router's current screen.
            screenOverlay
        }
        .preferredColorScheme(.dark)
        .onAppear {
            gameEngine.initialize()
        }
    }

    // MARK: - Screen Overlay

    @ViewBuilder
    private var screenOverlay: some View {
        switch router.currentScreen {
        case .mainMenu:
            MainMenuView(gameEngine: gameEngine)
                .transition(.opacity)

        case .gameplay:
            GamePlayView(gameEngine: gameEngine)
                .transition(.opacity)

        case .paused:
            PauseMenuView(gameEngine: gameEngine)
                .transition(.opacity)

        case .gameOver:
            GameOverView(gameEngine: gameEngine)
                .transition(.opacity)

        case .shop:
            ShopView()
                .transition(.move(edge: .trailing))

        case .settings:
            SettingsView()
                .transition(.move(edge: .trailing))

        case .dailyReward:
            DailyRewardView()
                .transition(.scale)
        }
    }
}
