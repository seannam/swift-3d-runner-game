import SceneKit

// MARK: - ObstacleType

/// Defines every kind of obstacle the player can encounter in the corridor.
/// Each type carries metadata used by the chunk generator, difficulty system,
/// physics configuration, and scoring logic.
enum ObstacleType: String, CaseIterable, Codable, Sendable {

    case barrier          // Jump over (height ~1.5)
    case lowBarrier       // Slide under (bar at y ~2.0)
    case wall             // Dodge sideways (full height, blocks 1-2 lanes)
    case laserGate        // Timed laser beam (toggles on/off)
    case movingObstacle   // Drone/orb that patrols between lanes
    case gap              // Gap in the floor (jump over)
    case doubleBarrier    // Two barriers side-by-side (only 1 lane safe)

    // MARK: - Physical Dimensions

    /// The physical height of this obstacle in world units.
    var height: Float {
        switch self {
        case .barrier:        return GameConfig.Obstacle.barrierHeight   // 1.5
        case .lowBarrier:     return 0.5   // thin bar mounted high
        case .wall:           return GameConfig.Obstacle.wallHeight      // 4.0
        case .laserGate:      return 3.0
        case .movingObstacle: return 1.0
        case .gap:            return 0.0   // floor-level hazard
        case .doubleBarrier:  return GameConfig.Obstacle.barrierHeight   // 1.5
        }
    }

    // MARK: - Player Interaction

    /// Whether the player can clear this obstacle by jumping.
    var canJumpOver: Bool {
        switch self {
        case .barrier, .gap, .doubleBarrier:
            return true
        case .lowBarrier, .wall, .laserGate, .movingObstacle:
            return false
        }
    }

    /// Whether the player can clear this obstacle by sliding.
    var canSlideUnder: Bool {
        switch self {
        case .lowBarrier:
            return true
        case .barrier, .wall, .laserGate, .movingObstacle, .gap, .doubleBarrier:
            return false
        }
    }

    /// The number of lanes this obstacle blocks when placed.
    var blocksLanes: Int {
        switch self {
        case .barrier, .lowBarrier, .gap, .movingObstacle:
            return 1
        case .wall, .doubleBarrier, .laserGate:
            return 2
        }
    }

    // MARK: - Difficulty & Scoring

    /// The minimum difficulty tier at which this obstacle type can appear.
    /// Tiers are defined in `GameConfig.difficultyThresholds`.
    var minDifficultyTier: Int {
        switch self {
        case .barrier:        return 1
        case .lowBarrier:     return 1
        case .wall:           return 1
        case .gap:            return 2
        case .laserGate:      return 2
        case .movingObstacle: return 3
        case .doubleBarrier:  return 3
        }
    }

    /// A danger rating from 1 (minor) to 3 (severe), used for scoring bonuses
    /// when the player narrowly dodges or passes an obstacle.
    var dangerLevel: Int {
        switch self {
        case .barrier, .lowBarrier:
            return 1
        case .wall, .gap:
            return 2
        case .laserGate, .movingObstacle, .doubleBarrier:
            return 3
        }
    }

    // MARK: - Physics Configuration

    /// All obstacles use kinematic bodies so the world generator controls movement.
    var physicsBodyType: SCNPhysicsBodyType { .kinematic }

    /// The physics category assigned to this obstacle's body.
    var categoryBitMask: Int { PhysicsCategory.obstacle }

    /// Obstacles do not physically collide with anything on their own.
    var collisionBitMask: Int { PhysicsCategory.none }

    /// Contact detection fires when the player touches this obstacle.
    var contactTestBitMask: Int { PhysicsCategory.player }

    // MARK: - Node Naming

    /// A stable node name prefix used for pooling and identification.
    var nodeNamePrefix: String { "obstacle_\(rawValue)" }
}

// MARK: - ObstacleData

/// Lightweight value describing where and how to spawn a single obstacle
/// within a chunk. Created by the chunk generator and consumed by the
/// obstacle spawner.
struct ObstacleData {

    /// The obstacle variant to spawn.
    let type: ObstacleType

    /// The primary lane this obstacle occupies.
    let lane: Lane

    /// The z-position within the chunk (0 = chunk start, positive = deeper).
    let zPosition: Float

    /// Additional lanes blocked by multi-lane obstacles (e.g., walls).
    let additionalLanes: [Lane]

    /// Whether this obstacle is currently active and dangerous.
    /// Set to false for timed obstacles (laser gates) during their off-phase.
    var isActive: Bool

    init(
        type: ObstacleType,
        lane: Lane,
        zPosition: Float,
        additionalLanes: [Lane] = [],
        isActive: Bool = true
    ) {
        self.type = type
        self.lane = lane
        self.zPosition = zPosition
        self.additionalLanes = additionalLanes
        self.isActive = isActive
    }

    /// All lanes this obstacle occupies (primary + additional).
    var allBlockedLanes: [Lane] {
        [lane] + additionalLanes
    }

    /// Returns true if this obstacle blocks the given lane.
    func blocks(_ targetLane: Lane) -> Bool {
        allBlockedLanes.contains(targetLane)
    }
}
