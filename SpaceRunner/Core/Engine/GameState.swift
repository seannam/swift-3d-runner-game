import Foundation
import Observation

// MARK: - Supporting Types

enum GamePhase: String, Equatable {
    case idle
    case countdown
    case playing
    case paused
    case gameOver
    case reviving
}

enum PowerUpType: String, CaseIterable, Equatable {
    case magnet
    case shield
    case doubleScore
    case speedBoost

    /// The default duration for this power-up type, pulled from GameConfig.
    var defaultDuration: Double {
        switch self {
        case .magnet:      return GameConfig.PowerUp.magnetDuration
        case .shield:      return GameConfig.PowerUp.shieldDuration
        case .doubleScore: return GameConfig.PowerUp.doubleScoreDuration
        case .speedBoost:  return GameConfig.PowerUp.speedBoostDuration
        }
    }
}

// MARK: - Game State

@Observable
final class GameState {

    // MARK: - Phase

    var phase: GamePhase = .idle

    // MARK: - Run Stats

    var score: Int = 0
    var distance: Double = 0
    var speed: Double = GameConfig.Speed.initial
    var coinsCollected: Int = 0
    var gemsCollected: Int = 0

    // MARK: - Player State

    /// Current lane index (0 = left, 1 = center, 2 = right).
    var currentLane: Int = 1
    var isJumping: Bool = false
    var isSliding: Bool = false
    var isInvincible: Bool = false

    // MARK: - Power-Ups

    /// Maps each active power-up to its remaining duration in seconds.
    var activePowerUps: [PowerUpType: TimeInterval] = [:]

    // MARK: - Scoring

    var multiplier: Double = 1.0
    var comboCount: Int = 0
    var maxCombo: Int = 0

    // MARK: - Meta

    var deathCount: Int = 0
    var distanceSinceLastObstacle: Double = 0
    var currentDifficultyTier: Int = 1
    var hasRevived: Bool = false

    // MARK: - Methods

    /// Resets all state for a fresh run.
    func reset() {
        phase = .idle
        score = 0
        distance = 0
        speed = GameConfig.Speed.initial
        coinsCollected = 0
        gemsCollected = 0
        currentLane = 1
        isJumping = false
        isSliding = false
        isInvincible = false
        activePowerUps.removeAll()
        multiplier = 1.0
        comboCount = 0
        maxCombo = 0
        deathCount = 0
        distanceSinceLastObstacle = 0
        currentDifficultyTier = 1
        hasRevived = false
    }

    /// Call each frame to advance the score based on distance traveled.
    func updateScore(deltaDistance: Double) {
        distance += deltaDistance
        distanceSinceLastObstacle += deltaDistance

        // Update speed based on total distance.
        let speedGain = (distance / 100.0) * GameConfig.Speed.increaseRate
        speed = min(GameConfig.Speed.initial + speedGain, GameConfig.Speed.max)

        // Calculate score increment, factoring in active multipliers.
        var effectiveMultiplier = multiplier
        if activePowerUps[.doubleScore] != nil {
            effectiveMultiplier *= 2.0
        }

        let points = deltaDistance * GameConfig.Scoring.pointsPerMeter * effectiveMultiplier
        score += Int(points)

        // Update difficulty tier.
        currentDifficultyTier = GameConfig.difficultyTier(forDistance: distance)
    }

    /// Adds coins to the current session and increments the combo counter.
    func addCoins(_ amount: Int) {
        coinsCollected += amount
        comboCount += 1
        if comboCount > maxCombo {
            maxCombo = comboCount
        }
    }

    /// Activates a power-up with a given duration. If the power-up is already
    /// active, the remaining time is replaced (not stacked) with whichever
    /// value is larger.
    func activatePowerUp(_ type: PowerUpType, duration: TimeInterval? = nil) {
        let dur = duration ?? type.defaultDuration
        if let existing = activePowerUps[type] {
            activePowerUps[type] = max(existing, dur)
        } else {
            activePowerUps[type] = dur
        }
    }

    /// Decrements all active power-up timers and removes any that have expired.
    func updatePowerUps(deltaTime: TimeInterval) {
        for (type, remaining) in activePowerUps {
            let newRemaining = remaining - deltaTime
            if newRemaining <= 0 {
                activePowerUps.removeValue(forKey: type)
            } else {
                activePowerUps[type] = newRemaining
            }
        }
    }
}
