import SwiftUI
import Observation

// MARK: - App Screen

enum AppScreen: Equatable {
    case mainMenu
    case gameplay
    case paused
    case gameOver
    case shop
    case settings
    case dailyReward
}

// MARK: - App Router

/// Centralized navigation controller using @Observable for SwiftUI reactivity.
/// Manages screen transitions with animation support and back-navigation history.
@Observable
final class AppRouter {

    // MARK: - Singleton

    static let shared = AppRouter()

    // MARK: - State

    var currentScreen: AppScreen = .mainMenu
    var previousScreen: AppScreen = .mainMenu
    var isTransitioning: Bool = false

    // MARK: - Navigation

    func navigate(to screen: AppScreen) {
        guard !isTransitioning else { return }
        isTransitioning = true
        previousScreen = currentScreen
        withAnimation(.easeInOut(duration: 0.3)) {
            currentScreen = screen
        }
        // Clear transitioning flag after the animation duration.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.isTransitioning = false
        }
    }

    func goBack() {
        navigate(to: previousScreen)
    }

    // MARK: - Convenience Navigation

    func startGame() { navigate(to: .gameplay) }
    func pauseGame() { navigate(to: .paused) }
    func resumeGame() { navigate(to: .gameplay) }
    func showGameOver() { navigate(to: .gameOver) }
    func returnToMenu() { navigate(to: .mainMenu) }
    func openShop() { navigate(to: .shop) }
    func openSettings() { navigate(to: .settings) }
    func showDailyReward() { navigate(to: .dailyReward) }
}
