import SceneKit

// MARK: - Lane

/// Represents one of the three running lanes in the corridor.
/// Lane x-positions match `GameConfig.Lanes.positions`: [-2.5, 0.0, 2.5].
enum Lane: Int, CaseIterable, Codable, Sendable {
    case left = 0
    case center = 1
    case right = 2

    // MARK: - Position

    /// The world-space x coordinate for this lane.
    var xPosition: Float {
        switch self {
        case .left:   return -2.5
        case .center: return 0.0
        case .right:  return 2.5
        }
    }

    // MARK: - Factory Methods

    /// Returns the lane for a given index, clamped to valid range.
    /// - Parameter index: 0 = left, 1 = center, 2 = right. Values outside
    ///   this range are clamped to the nearest valid lane.
    static func fromIndex(_ index: Int) -> Lane {
        let clamped = max(0, min(index, 2))
        return Lane(rawValue: clamped) ?? .center
    }

    /// Returns the lane whose x-position is closest to the given value.
    /// - Parameter x: A world-space x coordinate.
    static func closestLane(toX x: Float) -> Lane {
        var best: Lane = .center
        var bestDistance: Float = .greatestFiniteMagnitude
        for lane in Lane.allCases {
            let distance = abs(lane.xPosition - x)
            if distance < bestDistance {
                bestDistance = distance
                best = lane
            }
        }
        return best
    }

    // MARK: - Neighbors

    /// The lane to the left of this lane, or nil if already leftmost.
    var leftNeighbor: Lane? {
        switch self {
        case .left:   return nil
        case .center: return .left
        case .right:  return .center
        }
    }

    /// The lane to the right of this lane, or nil if already rightmost.
    var rightNeighbor: Lane? {
        switch self {
        case .left:   return .center
        case .center: return .right
        case .right:  return nil
        }
    }
}

// MARK: - LanePosition

/// Describes a precise position within the corridor, anchored to a lane
/// with optional vertical and depth offsets.
struct LanePosition {

    /// The lane this position is anchored to.
    let lane: Lane

    /// Vertical offset from ground level. 0 = ground, positive = elevated.
    /// Used for collectibles that float above the floor.
    let yOffset: Float

    /// Depth offset within a chunk (0 to chunk length).
    let zOffset: Float

    /// Converts this lane position to a world-space coordinate.
    /// The x comes from the lane, y from `yOffset`, and z from `zOffset`.
    var worldPosition: SCNVector3 {
        SCNVector3(lane.xPosition, yOffset, zOffset)
    }

    // MARK: - Convenience Initializers

    /// Creates a ground-level position in the given lane at the given depth.
    static func ground(lane: Lane, z: Float) -> LanePosition {
        LanePosition(lane: lane, yOffset: 0.0, zOffset: z)
    }

    /// Creates an elevated position for floating collectibles.
    static func elevated(lane: Lane, z: Float, height: Float = 1.0) -> LanePosition {
        LanePosition(lane: lane, yOffset: height, zOffset: z)
    }
}
