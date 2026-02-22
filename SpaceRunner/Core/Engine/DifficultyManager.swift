import Foundation

// MARK: - DifficultyManager

/// Manages the game's progressive difficulty scaling.
///
/// Speed increases logarithmically with distance, and discrete difficulty tiers
/// unlock harder obstacle templates at defined distance thresholds. The manager
/// notifies callers when the tier changes so the UI can react (e.g., flash a
/// "DANGER" warning).
final class DifficultyManager {

    // MARK: - Difficulty Tier Definition

    struct DifficultyTier {
        /// Tier number (1-4).
        let tier: Int
        /// Distance in meters at which this tier activates.
        let distanceThreshold: Float
        /// Multiplier applied to the base speed at this tier.
        let speedMultiplier: Float
        /// Proportion of chunks that contain obstacles (0-1).
        let obstacleFrequency: Float
        /// Proportion of chunks that contain power-ups (0-1).
        let powerUpFrequency: Float
    }

    // MARK: - Properties

    /// The currently active difficulty tier (1-4).
    private(set) var currentTier: Int = 1

    /// The current calculated speed in units per second.
    private(set) var currentSpeed: Float

    /// Base speed at the start of a run.
    private let initialSpeed: Float

    /// Absolute maximum speed the game can reach.
    private let maxSpeed: Float

    /// Controls how aggressively speed ramps with distance.
    private let speedIncreaseRate: Float

    /// All difficulty tier definitions, ordered by distance threshold.
    let tiers: [DifficultyTier] = [
        DifficultyTier(
            tier: 1, distanceThreshold: 0,
            speedMultiplier: 1.0,
            obstacleFrequency: 0.3, powerUpFrequency: 0.1
        ),
        DifficultyTier(
            tier: 2, distanceThreshold: 500,
            speedMultiplier: 1.2,
            obstacleFrequency: 0.5, powerUpFrequency: 0.15
        ),
        DifficultyTier(
            tier: 3, distanceThreshold: 1500,
            speedMultiplier: 1.5,
            obstacleFrequency: 0.7, powerUpFrequency: 0.2
        ),
        DifficultyTier(
            tier: 4, distanceThreshold: 3000,
            speedMultiplier: 1.8,
            obstacleFrequency: 0.85, powerUpFrequency: 0.25
        )
    ]

    // MARK: - Initialization

    init() {
        self.initialSpeed = Float(GameConfig.Speed.initial)
        self.maxSpeed = Float(GameConfig.Speed.max)
        self.speedIncreaseRate = Float(GameConfig.Speed.increaseRate)
        self.currentSpeed = self.initialSpeed
    }

    // MARK: - Update

    /// Updates the difficulty based on the current distance traveled.
    ///
    /// Speed follows a logarithmic curve:
    /// `speed = initialSpeed + log(1 + distance / 100) * speedIncreaseRate * initialSpeed`
    ///
    /// - Parameter distance: Total meters traveled in this run.
    /// - Returns: `true` if the difficulty tier changed this update.
    @discardableResult
    func update(distance: Float) -> Bool {
        // Calculate speed using logarithmic growth
        currentSpeed = getCurrentSpeed(distance: distance)

        // Determine the new tier
        let previousTier = currentTier
        currentTier = calculateTier(for: distance)

        return currentTier != previousTier
    }

    /// Calculates the speed for a given distance without updating internal state.
    /// - Parameter distance: Distance traveled in meters.
    /// - Returns: The speed in units per second.
    func getCurrentSpeed(distance: Float) -> Float {
        let logComponent = log(1.0 + distance / 100.0) * speedIncreaseRate * initialSpeed
        let tierMultiplier = currentTierDefinition.speedMultiplier
        let rawSpeed = (initialSpeed + logComponent) * tierMultiplier

        return min(rawSpeed, maxSpeed)
    }

    // MARK: - Reset

    /// Resets the manager to its initial state for a new run.
    func reset() {
        currentTier = 1
        currentSpeed = initialSpeed
    }

    // MARK: - Tier Queries

    /// Returns the `DifficultyTier` definition for the current tier.
    var currentTierDefinition: DifficultyTier {
        tiers.first { $0.tier == currentTier } ?? tiers[0]
    }

    /// Returns the obstacle frequency for the current tier (0-1).
    var obstacleFrequency: Float {
        currentTierDefinition.obstacleFrequency
    }

    /// Returns the power-up frequency for the current tier (0-1).
    var powerUpFrequency: Float {
        currentTierDefinition.powerUpFrequency
    }

    /// The distance remaining until the next tier activates, or nil if at max tier.
    var distanceToNextTier: Float? {
        guard let nextTier = tiers.first(where: { $0.tier == currentTier + 1 }) else {
            return nil
        }
        return nextTier.distanceThreshold
    }

    // MARK: - Private

    /// Determines the difficulty tier for a given distance.
    private func calculateTier(for distance: Float) -> Int {
        var tier = 1
        for def in tiers where distance >= def.distanceThreshold {
            tier = def.tier
        }
        return tier
    }
}
