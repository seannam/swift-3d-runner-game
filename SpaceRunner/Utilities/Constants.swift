import Foundation
import UIKit

// MARK: - Game Constants

enum Constants {

    // MARK: - Lane Positions

    enum Lane {
        static let left: Float = -2.5
        static let center: Float = 0.0
        static let right: Float = 2.5

        static let all: [Float] = [left, center, right]

        /// Returns the lane position at a given index (0 = left, 1 = center, 2 = right).
        static func position(for index: Int) -> Float {
            guard index >= 0, index < all.count else { return center }
            return all[index]
        }
    }

    // MARK: - Corridor Dimensions

    enum Corridor {
        static let width: Float = 10.0
        static let height: Float = 6.0
        static let chunkLength: Float = 50.0
    }

    // MARK: - Player

    enum Player {
        static let runHeight: Float = 1.0
        static let jumpHeight: Float = 3.5
        static let slideHeight: Float = 0.3
        static let laneChangeSpeed: TimeInterval = 0.15
    }

    // MARK: - Physics Categories (Bitmasks)

    enum PhysicsCategory {
        static let player: Int       = 1 << 0   // 1
        static let obstacle: Int     = 1 << 1   // 2
        static let collectible: Int  = 1 << 2   // 4
        static let ground: Int       = 1 << 3   // 8
        static let wall: Int         = 1 << 4   // 16
        static let trigger: Int      = 1 << 5   // 32

        static let all: Int = player | obstacle | collectible | ground | wall | trigger
    }

    // MARK: - Speed

    enum Speed {
        static let initial: Float = 15.0
        static let max: Float = 35.0
        static let accelerationRate: Float = 0.05
    }

    // MARK: - Scoring

    enum Scoring {
        static let pointsPerMeter: Int = 1
        static let coinValue: Int = 10
        static let gemValue: Int = 100
    }

    // MARK: - Object Pooling

    enum Pool {
        static let maxObstacles: Int = 30
        static let maxCollectibles: Int = 50
        static let activeChunks: Int = 5
    }

    // MARK: - Z Positions

    enum ZPosition {
        static let spawn: Float = -200.0
        static let despawn: Float = 60.0
    }

    // MARK: - Animation Durations

    enum Animation {
        static let jumpDuration: TimeInterval = 0.6
        static let slideDuration: TimeInterval = 0.8
        static let laneChangeDuration: TimeInterval = 0.15
        static let deathDuration: TimeInterval = 1.0
        static let reviveDuration: TimeInterval = 0.5
        static let invincibilityDuration: TimeInterval = 2.0
        static let fadeInDuration: TimeInterval = 0.3
        static let fadeOutDuration: TimeInterval = 0.3
        static let countdownInterval: TimeInterval = 1.0
        static let powerUpDuration: TimeInterval = 10.0
    }

    // MARK: - Theme Colors (UIColor)

    enum Colors {
        static let neonCyan = UIColor(red: 0.0, green: 1.0, blue: 1.0, alpha: 1.0)
        static let neonPink = UIColor(red: 1.0, green: 0.0, blue: 0.6, alpha: 1.0)
        static let neonPurple = UIColor(red: 0.7, green: 0.0, blue: 1.0, alpha: 1.0)
        static let neonGreen = UIColor(red: 0.0, green: 1.0, blue: 0.4, alpha: 1.0)
        static let neonOrange = UIColor(red: 1.0, green: 0.5, blue: 0.0, alpha: 1.0)

        static let background = UIColor(red: 0.02, green: 0.02, blue: 0.08, alpha: 1.0)
        static let surface = UIColor(red: 0.06, green: 0.06, blue: 0.15, alpha: 1.0)
        static let overlay = UIColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.6)
    }

    // MARK: - AdMob (Test IDs)

    enum AdMob {
        static let bannerID = "ca-app-pub-3940256099942544/2934735716"
        static let interstitialID = "ca-app-pub-3940256099942544/4411468910"
        static let rewardedID = "ca-app-pub-3940256099942544/1712485313"
    }

    // MARK: - In-App Purchase Product IDs

    enum IAP {
        static let removeAds = "com.spacerunner.removeads"
        static let starterPack = "com.spacerunner.starterpack"
        static let coinBundle1000 = "com.spacerunner.coins1000"
        static let coinBundle5000 = "com.spacerunner.coins5000"
        static let coinBundle10000 = "com.spacerunner.coins10000"
        static let premiumPass = "com.spacerunner.premiumpass"

        static let allProducts: Set<String> = [
            removeAds,
            starterPack,
            coinBundle1000,
            coinBundle5000,
            coinBundle10000,
            premiumPass
        ]
    }

    // MARK: - Game Center

    enum GameCenter {
        enum Leaderboard {
            static let highScore = "com.spacerunner.leaderboard.highscore"
            static let totalDistance = "com.spacerunner.leaderboard.distance"
            static let totalCoins = "com.spacerunner.leaderboard.coins"
        }

        enum Achievement {
            static let firstRun = "com.spacerunner.achievement.firstrun"
            static let reach1000m = "com.spacerunner.achievement.1000m"
            static let reach5000m = "com.spacerunner.achievement.5000m"
            static let reach10000m = "com.spacerunner.achievement.10000m"
            static let collect100Coins = "com.spacerunner.achievement.100coins"
            static let collect1000Coins = "com.spacerunner.achievement.1000coins"
            static let noHitRun500m = "com.spacerunner.achievement.nohit500m"
            static let allPowerUps = "com.spacerunner.achievement.allpowerups"
        }
    }
}
