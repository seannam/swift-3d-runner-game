import Foundation

struct GameConfig {

    private init() {}

    // MARK: - Lanes

    struct Lanes {
        static let width: Float = 2.5
        static let positions: [Float] = [-2.5, 0, 2.5]
        static let count: Int = 3
    }

    // MARK: - Speed

    struct Speed {
        static let initial: Double = 15.0
        static let max: Double = 35.0
        /// Speed increase applied per 100 meters of distance traveled.
        static let increaseRate: Double = 0.5
    }

    // MARK: - Player

    struct Player {
        static let jumpDuration: Double = 0.5
        static let slideDuration: Double = 0.8
        static let laneChangeDuration: Double = 0.15
        static let jumpHeight: Float = 3.0
        static let slideScaleY: Float = 0.3
        static let invincibilityDuration: Double = 2.0
    }

    // MARK: - World

    struct World {
        static let chunkLength: Float = 50.0
        static let activeChunks: Int = 5
        static let corridorWidth: Float = 10.0
        static let corridorHeight: Float = 6.0
        static let spawnDistance: Float = -200.0
        static let despawnDistance: Float = 60.0
    }

    // MARK: - Difficulty

    struct DifficultyThreshold {
        let distance: Double
        let tier: Int
    }

    static let difficultyThresholds: [DifficultyThreshold] = [
        DifficultyThreshold(distance: 0,    tier: 1),
        DifficultyThreshold(distance: 500,  tier: 2),
        DifficultyThreshold(distance: 1500, tier: 3),
        DifficultyThreshold(distance: 3000, tier: 4)
    ]

    /// Returns the difficulty tier for a given distance traveled.
    static func difficultyTier(forDistance distance: Double) -> Int {
        var tier = 1
        for threshold in difficultyThresholds where distance >= threshold.distance {
            tier = threshold.tier
        }
        return tier
    }

    // MARK: - Obstacles

    struct Obstacle {
        static let minGap: Float = 8.0
        static let barrierHeight: Float = 1.5
        static let wallHeight: Float = 4.0
        static let gapLength: Float = 6.0
    }

    // MARK: - Scoring

    struct Scoring {
        static let pointsPerMeter: Double = 1.0
        static let coinValue: Int = 10
        static let gemValue: Int = 100
    }

    // MARK: - Power-Up Durations

    struct PowerUp {
        static let magnetDuration: Double = 8.0
        static let shieldDuration: Double = 10.0
        static let doubleScoreDuration: Double = 15.0
        static let speedBoostDuration: Double = 5.0
    }

    // MARK: - Object Pool Sizes

    struct Pool {
        static let obstaclePoolSize: Int = 30
        static let collectiblePoolSize: Int = 50
    }
}
