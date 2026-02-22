import GameKit
import UIKit
import Observation

@Observable
class GameCenterManager: NSObject {
    static let shared = GameCenterManager()

    private(set) var isAuthenticated: Bool = false
    private(set) var localPlayerName: String = "Player"
    private(set) var isEnabled: Bool = false

    let leaderboardService = LeaderboardService()
    let achievementService = AchievementService()

    func authenticate() {
        GKLocalPlayer.local.authenticateHandler = { [weak self] viewController, error in
            if let vc = viewController {
                // Present authentication view controller
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let rootVC = windowScene.windows.first?.rootViewController {
                    rootVC.present(vc, animated: true)
                }
                return
            }

            if error != nil {
                self?.isAuthenticated = false
                self?.isEnabled = false
                return
            }

            self?.isAuthenticated = GKLocalPlayer.local.isAuthenticated
            self?.isEnabled = GKLocalPlayer.local.isAuthenticated
            self?.localPlayerName = GKLocalPlayer.local.displayName
        }
    }

    // High-level methods called by GameEngine
    func reportGameOver(score: Int, distance: Double, coinsCollected: Int, gamesPlayed: Int, survivalTime: Double) {
        guard isEnabled else { return }

        Task {
            await leaderboardService.submitScore(score)
            await leaderboardService.submitDistance(Int(distance))
        }

        achievementService.checkScoreAchievements(score: score)
        achievementService.checkDistanceAchievements(distance: distance)
        achievementService.checkCoinAchievements(totalCoins: coinsCollected)
        achievementService.reportGamesPlayed(count: gamesPlayed)
        achievementService.reportSurvivalTime(seconds: survivalTime)
        achievementService.reportCoinsInRun(count: coinsCollected)
    }

    func reportFirstGame() {
        guard isEnabled else { return }
        achievementService.reportFirstRun()
    }

    func reportPowerUpUsed() {
        guard isEnabled else { return }
        achievementService.reportPowerUpUsed()
    }

    func showLeaderboard(from viewController: UIViewController) {
        guard isEnabled else { return }
        let gcVC = GKGameCenterViewController(leaderboardID: LeaderboardService.highScoreLeaderboardID,
                                               playerScope: .global,
                                               timeScope: .allTime)
        gcVC.gameCenterDelegate = self
        viewController.present(gcVC, animated: true)
    }

    func showAchievements(from viewController: UIViewController) {
        guard isEnabled else { return }
        let gcVC = GKGameCenterViewController(state: .achievements)
        gcVC.gameCenterDelegate = self
        viewController.present(gcVC, animated: true)
    }
}

extension GameCenterManager: GKGameCenterControllerDelegate {
    func gameCenterViewControllerDidFinish(_ gameCenterViewController: GKGameCenterViewController) {
        gameCenterViewController.dismiss(animated: true)
    }
}
