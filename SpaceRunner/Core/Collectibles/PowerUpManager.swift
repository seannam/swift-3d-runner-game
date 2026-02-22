import SceneKit

// MARK: - Power-Up Manager

/// Manages the lifecycle of active power-up effects. Handles activation,
/// per-frame updates, expiration, and forced deactivation.
final class PowerUpManager {

    // MARK: - Properties

    private var activeEffects: [PowerUpType: PowerUpEffect] = [:]
    private weak var playerController: PlayerController?
    private weak var gameState: GameState?

    // MARK: - Initialization

    init(playerController: PlayerController, gameState: GameState) {
        self.playerController = playerController
        self.gameState = gameState

        logDebug("PowerUpManager initialized.", category: .gameplay)
    }

    // MARK: - Activation

    /// Activates a power-up of the given type. If the same power-up is
    /// already active, its duration is refreshed instead of stacking.
    func activatePowerUp(_ type: PowerUpType) {
        guard let controller = playerController, let state = gameState else {
            logWarning("Cannot activate power-up: missing controller or game state.", category: .gameplay)
            return
        }

        // If already active, refresh the duration.
        if let existing = activeEffects[type] {
            existing.remainingTime = existing.duration
            state.activatePowerUp(type, duration: existing.duration)
            logDebug("Power-up \(type.rawValue) refreshed.", category: .gameplay)
        } else {
            // Create a new effect instance.
            let effect = createEffect(for: type)
            effect.activate(on: controller, in: state)
            activeEffects[type] = effect
            logInfo("Power-up \(type.rawValue) activated.", category: .gameplay)
        }

        // Play feedback.
        HapticsManager.shared.playPowerUp()
        if let buffer = SoundSynthesizer.powerUpSound() {
            AudioEngine.shared.playBuffer(buffer, loop: false, volume: 0.6, isMusic: false)
        }
    }

    // MARK: - Per-Frame Update

    /// Updates all active effects, removing any that have expired.
    func update(deltaTime: TimeInterval) {
        guard let controller = playerController, let state = gameState else { return }

        var expiredTypes: [PowerUpType] = []

        for (type, effect) in activeEffects {
            effect.update(deltaTime: deltaTime)

            if effect.remainingTime <= 0 {
                expiredTypes.append(type)
            }
        }

        // Deactivate expired effects.
        for type in expiredTypes {
            if let effect = activeEffects[type] {
                effect.deactivate(on: controller, in: state)
                activeEffects.removeValue(forKey: type)
                logInfo("Power-up \(type.rawValue) expired.", category: .gameplay)
            }
        }
    }

    // MARK: - Deactivate All

    /// Immediately deactivates and removes all active effects.
    /// Typically called on player death.
    func deactivateAll() {
        guard let controller = playerController, let state = gameState else { return }

        for (_, effect) in activeEffects {
            effect.deactivate(on: controller, in: state)
        }
        activeEffects.removeAll()

        logDebug("All power-ups deactivated.", category: .gameplay)
    }

    // MARK: - Queries

    /// Returns whether a specific power-up type is currently active.
    func isActive(_ type: PowerUpType) -> Bool {
        return activeEffects[type]?.isActive ?? false
    }

    /// Returns the remaining time for a specific power-up, or nil if not active.
    func remainingTime(for type: PowerUpType) -> TimeInterval? {
        guard let effect = activeEffects[type], effect.isActive else { return nil }
        return effect.remainingTime
    }

    /// Whether the magnet power-up is currently active.
    var isMagnetActive: Bool {
        return isActive(.magnet)
    }

    /// Whether the shield power-up is currently active.
    var isShieldActive: Bool {
        return isActive(.shield)
    }

    // MARK: - Shield Hit Absorption

    /// Attempts to absorb a hit using the active shield.
    /// Returns true if the shield was active and absorbed the collision.
    func shieldAbsorbHit() -> Bool {
        guard let shieldEffect = activeEffects[.shield] as? ShieldEffect else {
            return false
        }

        let absorbed = shieldEffect.absorbHit()

        if absorbed {
            // Play shield hit feedback.
            HapticsManager.shared.playCollision()
            if let buffer = SoundSynthesizer.shieldHitSound() {
                AudioEngine.shared.playBuffer(buffer, loop: false, volume: 0.7, isMusic: false)
            }
        }

        return absorbed
    }

    // MARK: - Effect Factory

    /// Creates the appropriate PowerUpEffect instance for a given type.
    private func createEffect(for type: PowerUpType) -> PowerUpEffect {
        switch type {
        case .magnet:
            return MagnetEffect()
        case .shield:
            return ShieldEffect()
        case .doubleScore:
            return DoubleScoreEffect()
        case .speedBoost:
            return SpeedBoostEffect()
        }
    }
}
