import Foundation

// MARK: - Power-Up Effect Protocol

/// Defines the behavior of an active power-up effect.
/// Each concrete effect manages its own activation, deactivation,
/// and per-frame update logic.
protocol PowerUpEffect: AnyObject {
    var type: PowerUpType { get }
    var duration: TimeInterval { get }
    var isActive: Bool { get set }
    var remainingTime: TimeInterval { get set }

    func activate(on controller: PlayerController, in gameState: GameState)
    func deactivate(on controller: PlayerController, in gameState: GameState)
    func update(deltaTime: TimeInterval)
}

// MARK: - Default Update

extension PowerUpEffect {
    /// Default per-frame update that decrements the remaining timer.
    func update(deltaTime: TimeInterval) {
        guard isActive else { return }
        remainingTime -= deltaTime
    }
}

// MARK: - Magnet Effect

/// While active, collectibles within a certain radius are automatically
/// attracted to the player. The actual attraction logic lives in the
/// collectible/world manager; this effect simply sets a flag.
final class MagnetEffect: PowerUpEffect {

    let type: PowerUpType = .magnet
    let duration: TimeInterval = GameConfig.PowerUp.magnetDuration
    var isActive: Bool = false
    var remainingTime: TimeInterval = 0

    func activate(on controller: PlayerController, in gameState: GameState) {
        isActive = true
        remainingTime = duration
        gameState.activatePowerUp(.magnet, duration: duration)
        logDebug("Magnet effect activated for \(duration)s.", category: .gameplay)
    }

    func deactivate(on controller: PlayerController, in gameState: GameState) {
        isActive = false
        remainingTime = 0
        gameState.activePowerUps.removeValue(forKey: .magnet)
        logDebug("Magnet effect deactivated.", category: .gameplay)
    }
}

// MARK: - Shield Effect

/// Makes the player invincible and shows a shield visual.
/// The shield can either expire by time or absorb a single hit.
final class ShieldEffect: PowerUpEffect {

    let type: PowerUpType = .shield
    let duration: TimeInterval = GameConfig.PowerUp.shieldDuration
    var isActive: Bool = false
    var remainingTime: TimeInterval = 0

    /// Set to true when the shield absorbs a hit, triggering deactivation
    /// on the next update cycle.
    private(set) var hasAbsorbedHit: Bool = false

    func activate(on controller: PlayerController, in gameState: GameState) {
        isActive = true
        hasAbsorbedHit = false
        remainingTime = duration
        controller.isInvincible = true
        gameState.isInvincible = true
        gameState.activatePowerUp(.shield, duration: duration)
        controller.activateShieldVisual()
        logDebug("Shield effect activated for \(duration)s.", category: .gameplay)
    }

    func deactivate(on controller: PlayerController, in gameState: GameState) {
        isActive = false
        remainingTime = 0
        hasAbsorbedHit = false

        // Only remove invincibility if the player is not in a revive
        // invincibility window already.
        if gameState.activePowerUps[.speedBoost] == nil {
            controller.isInvincible = false
            gameState.isInvincible = false
        }

        gameState.activePowerUps.removeValue(forKey: .shield)
        controller.deactivateShieldVisual()
        logDebug("Shield effect deactivated.", category: .gameplay)
    }

    /// Call when the shield absorbs a collision. Returns true if the
    /// shield was active and absorbed the hit.
    @discardableResult
    func absorbHit() -> Bool {
        guard isActive, !hasAbsorbedHit else { return false }
        hasAbsorbedHit = true
        remainingTime = 0 // Forces deactivation on next update.
        logDebug("Shield absorbed a hit.", category: .gameplay)
        return true
    }
}

// MARK: - Double Score Effect

/// Doubles the scoring multiplier while active.
final class DoubleScoreEffect: PowerUpEffect {

    let type: PowerUpType = .doubleScore
    let duration: TimeInterval = GameConfig.PowerUp.doubleScoreDuration
    var isActive: Bool = false
    var remainingTime: TimeInterval = 0

    func activate(on controller: PlayerController, in gameState: GameState) {
        isActive = true
        remainingTime = duration
        // The GameState.updateScore already checks for .doubleScore in
        // activePowerUps, but we also set the base multiplier for
        // any external reads.
        gameState.activatePowerUp(.doubleScore, duration: duration)
        logDebug("Double score effect activated for \(duration)s.", category: .gameplay)
    }

    func deactivate(on controller: PlayerController, in gameState: GameState) {
        isActive = false
        remainingTime = 0
        gameState.activePowerUps.removeValue(forKey: .doubleScore)
        logDebug("Double score effect deactivated.", category: .gameplay)
    }
}

// MARK: - Speed Boost Effect

/// Temporarily increases the game speed by 30%, adds a speed visual,
/// and grants invincibility for the duration.
final class SpeedBoostEffect: PowerUpEffect {

    let type: PowerUpType = .speedBoost
    let duration: TimeInterval = GameConfig.PowerUp.speedBoostDuration
    var isActive: Bool = false
    var remainingTime: TimeInterval = 0

    private var originalSpeed: Double = 0

    func activate(on controller: PlayerController, in gameState: GameState) {
        isActive = true
        remainingTime = duration

        // Store the current speed so we can restore it.
        originalSpeed = gameState.speed

        // Increase speed by 30%.
        gameState.speed *= 1.3

        // Grant invincibility during boost.
        controller.isInvincible = true
        gameState.isInvincible = true
        gameState.activatePowerUp(.speedBoost, duration: duration)

        controller.activateSpeedVisual()

        logDebug("Speed boost activated for \(duration)s. Speed: \(gameState.speed).", category: .gameplay)
    }

    func deactivate(on controller: PlayerController, in gameState: GameState) {
        isActive = false
        remainingTime = 0

        // Restore speed. Use the original speed as the base, but account
        // for any natural speed increases that occurred during the boost.
        let speedGainDuringBoost = gameState.speed - (originalSpeed * 1.3)
        gameState.speed = originalSpeed + max(0, speedGainDuringBoost)

        // Clamp speed to configured maximum.
        gameState.speed = min(gameState.speed, GameConfig.Speed.max)

        // Only remove invincibility if no shield is active.
        if gameState.activePowerUps[.shield] == nil {
            controller.isInvincible = false
            gameState.isInvincible = false
        }

        gameState.activePowerUps.removeValue(forKey: .speedBoost)
        controller.deactivateSpeedVisual()

        logDebug("Speed boost deactivated. Speed restored to \(gameState.speed).", category: .gameplay)
    }
}
