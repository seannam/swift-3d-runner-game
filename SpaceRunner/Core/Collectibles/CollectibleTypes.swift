import SceneKit

// MARK: - CollectibleType

/// Defines every kind of collectible item that can appear in the corridor.
/// Each type carries metadata used by the chunk generator, scoring system,
/// power-up manager, and physics configuration.
enum CollectibleType: String, CaseIterable, Codable, Sendable {

    case coin
    case gem
    case magnetPowerUp
    case shieldPowerUp
    case doubleScorePowerUp
    case speedBoostPowerUp
    case mysteryBox

    // MARK: - Classification

    /// Whether this collectible grants a temporary power-up effect.
    var isPowerUp: Bool {
        switch self {
        case .magnetPowerUp, .shieldPowerUp, .doubleScorePowerUp, .speedBoostPowerUp:
            return true
        case .coin, .gem, .mysteryBox:
            return false
        }
    }

    /// Whether this collectible is considered rare for spawn-weighting purposes.
    var isRare: Bool {
        switch self {
        case .coin:
            return false
        case .gem, .mysteryBox,
             .magnetPowerUp, .shieldPowerUp, .doubleScorePowerUp, .speedBoostPowerUp:
            return true
        }
    }

    // MARK: - Scoring

    /// The base score or currency value awarded when collected.
    var baseValue: Int {
        switch self {
        case .coin:                return GameConfig.Scoring.coinValue    // 10
        case .gem:                 return GameConfig.Scoring.gemValue     // 100
        case .magnetPowerUp:       return 50
        case .shieldPowerUp:       return 50
        case .doubleScorePowerUp:  return 50
        case .speedBoostPowerUp:   return 25
        case .mysteryBox:          return 200
        }
    }

    // MARK: - Positioning

    /// The default y-position (float height) for this collectible when spawned.
    /// Coins hover near player hand height; power-ups float slightly higher
    /// so they stand out visually.
    var floatHeight: Float {
        switch self {
        case .coin:                return 1.0
        case .gem:                 return 1.2
        case .magnetPowerUp:       return 1.5
        case .shieldPowerUp:       return 1.5
        case .doubleScorePowerUp:  return 1.5
        case .speedBoostPowerUp:   return 1.5
        case .mysteryBox:          return 1.5
        }
    }

    // MARK: - Spawn Weighting

    /// Relative probability weight used when the chunk generator picks a
    /// random collectible type. Higher values mean more frequent spawns.
    var spawnWeight: Float {
        switch self {
        case .coin:                return 60.0
        case .gem:                 return 8.0
        case .magnetPowerUp:       return 5.0
        case .shieldPowerUp:       return 5.0
        case .doubleScorePowerUp:  return 4.0
        case .speedBoostPowerUp:   return 4.0
        case .mysteryBox:          return 2.0
        }
    }

    // MARK: - Collection Radius

    /// How close (in world units) the player must be to collect this item.
    /// Power-ups and the mystery box have a larger pickup radius for
    /// a more forgiving feel.
    var collectRadius: Float {
        switch self {
        case .coin:                return 0.8
        case .gem:                 return 1.0
        case .magnetPowerUp:       return 1.2
        case .shieldPowerUp:       return 1.2
        case .doubleScorePowerUp:  return 1.2
        case .speedBoostPowerUp:   return 1.2
        case .mysteryBox:          return 1.4
        }
    }

    // MARK: - Power-Up Duration

    /// The duration of the power-up effect, or nil for non-power-up items.
    /// Durations are sourced from `GameConfig.PowerUp`.
    var powerUpDuration: TimeInterval? {
        switch self {
        case .magnetPowerUp:       return GameConfig.PowerUp.magnetDuration       // 8
        case .shieldPowerUp:       return GameConfig.PowerUp.shieldDuration       // 10
        case .doubleScorePowerUp:  return GameConfig.PowerUp.doubleScoreDuration  // 15
        case .speedBoostPowerUp:   return GameConfig.PowerUp.speedBoostDuration   // 5
        case .coin, .gem, .mysteryBox:
            return nil
        }
    }

    // MARK: - Physics Configuration

    /// The physics category for all collectible items.
    var categoryBitMask: Int { PhysicsCategory.collectible }

    /// Contact detection fires when the player touches this collectible.
    var contactTestBitMask: Int { PhysicsCategory.player }

    // MARK: - Node Naming

    /// A stable node name prefix used for pooling and identification.
    var nodeNamePrefix: String { "collectible_\(rawValue)" }
}

// MARK: - CollectibleData

/// Lightweight value describing where and how to spawn a single collectible
/// within a chunk. Created by the chunk generator and consumed by the
/// collectible spawner.
struct CollectibleData {

    /// The collectible variant to spawn.
    let type: CollectibleType

    /// The lane this collectible occupies.
    let lane: Lane

    /// The z-position within the chunk (0 = chunk start, positive = deeper).
    let zPosition: Float

    /// The y-position (height above ground).
    let yPosition: Float

    /// Whether this collectible has already been picked up this cycle.
    var isCollected: Bool

    init(
        type: CollectibleType,
        lane: Lane,
        zPosition: Float,
        yPosition: Float? = nil,
        isCollected: Bool = false
    ) {
        self.type = type
        self.lane = lane
        self.zPosition = zPosition
        self.yPosition = yPosition ?? type.floatHeight
        self.isCollected = isCollected
    }

    /// The world-space position derived from lane, height, and depth.
    var worldPosition: SCNVector3 {
        SCNVector3(lane.xPosition, yPosition, zPosition)
    }
}
