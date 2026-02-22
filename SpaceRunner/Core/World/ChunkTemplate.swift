import Foundation

// MARK: - Chunk Template

/// A pre-designed layout for a single 50-unit corridor chunk.
/// Each template belongs to a difficulty tier and contains obstacle and collectible placements.
/// Templates are validated to ensure at least one safe lane exists at every obstacle Z slice.
struct ChunkTemplate {

    /// Unique identifier for this template.
    let id: String

    /// Difficulty tier (1-4) this template belongs to.
    let difficultyTier: Int

    /// Positioned obstacles within this chunk.
    let obstacles: [ObstacleData]

    /// Positioned collectibles within this chunk.
    let collectibles: [CollectibleData]

    /// Whether this chunk contains a gap in the floor.
    let hasGap: Bool

    // MARK: - Validation

    /// Validates that the template has at least one safe path through all 3 lanes
    /// at every obstacle Z position, and that same-lane obstacles respect minGap spacing.
    func validate() -> Bool {
        let minGap = GameConfig.Obstacle.minGap
        let sortedObstacles = obstacles.sorted { $0.zPosition < $1.zPosition }

        // Check same-lane obstacle spacing
        if sortedObstacles.count > 1 {
            for i in 1..<sortedObstacles.count {
                let current = sortedObstacles[i]
                let previous = sortedObstacles[i - 1]
                let gap = current.zPosition - previous.zPosition

                // Only enforce minGap between obstacles in overlapping lanes
                let currentLanes = Set(current.allBlockedLanes)
                let previousLanes = Set(previous.allBlockedLanes)
                if !currentLanes.isDisjoint(with: previousLanes) && gap < minGap {
                    return false
                }
            }
        }

        // Check that at each Z slice, at least one lane is free
        var zSlices: [Float: Set<Lane>] = [:]
        for obstacle in obstacles {
            let sliceKey = (obstacle.zPosition / 2.0).rounded() * 2.0
            var blocked = zSlices[sliceKey, default: Set<Lane>()]
            for lane in obstacle.allBlockedLanes {
                blocked.insert(lane)
            }
            zSlices[sliceKey] = blocked
        }

        let allLanes: Set<Lane> = Set(Lane.allCases)
        for (_, blockedLanes) in zSlices {
            if allLanes.subtracting(blockedLanes).isEmpty {
                return false
            }
        }

        return true
    }
}

// MARK: - Collectible Data Helpers

/// Convenience factory methods for common collectible patterns in chunk templates.
enum CollectiblePattern {

    /// Creates a line of coins in the given lane.
    static func coinLine(
        lane: Lane,
        startZ: Float,
        count: Int,
        spacing: Float = 3.0
    ) -> [CollectibleData] {
        (0..<count).map { i in
            CollectibleData(
                type: .coin,
                lane: lane,
                zPosition: startZ + Float(i) * spacing
            )
        }
    }

    /// Creates an arc of coins for jump patterns. The arc peaks at the middle coin.
    static func coinArc(
        lane: Lane,
        startZ: Float,
        count: Int,
        spacing: Float = 2.0
    ) -> [CollectibleData] {
        let peakIndex = count / 2
        let baseHeight: Float = CollectibleType.coin.floatHeight
        return (0..<count).map { i in
            let distFromPeak = abs(i - peakIndex)
            let arcHeight = baseHeight + Float(peakIndex - distFromPeak) * 0.5
            return CollectibleData(
                type: .coin,
                lane: lane,
                zPosition: startZ + Float(i) * spacing,
                yPosition: arcHeight
            )
        }
    }
}
