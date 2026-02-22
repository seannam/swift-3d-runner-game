import Foundation

// MARK: - Chunk Template Library

/// Singleton library of all pre-designed chunk templates, organized by difficulty tier.
/// Templates are validated at initialization in debug builds to ensure every layout
/// has at least one safe path through the three lanes.
final class ChunkTemplateLibrary {

    static let shared = ChunkTemplateLibrary()

    /// Templates keyed by difficulty tier (1-4).
    private var templates: [Int: [ChunkTemplate]] = [:]

    // MARK: - Initialization

    init() {
        templates[1] = Self.buildTier1()
        templates[2] = Self.buildTier2()
        templates[3] = Self.buildTier3()
        templates[4] = Self.buildTier4()

        #if DEBUG
        for (tier, tierTemplates) in templates {
            for template in tierTemplates {
                if !template.validate() {
                    print("WARNING: ChunkTemplate '\(template.id)' in tier \(tier) failed validation")
                }
            }
        }
        #endif
    }

    // MARK: - Public API

    /// Returns a random template for the given difficulty tier.
    func getTemplate(forTier tier: Int) -> ChunkTemplate {
        let clamped = max(1, min(4, tier))
        guard let bucket = templates[clamped], let pick = bucket.randomElement() else {
            return getEmptyTemplate()
        }
        return pick
    }

    /// Returns an empty template with no obstacles and a center coin line.
    func getEmptyTemplate() -> ChunkTemplate {
        ChunkTemplate(
            id: "empty",
            difficultyTier: 0,
            obstacles: [],
            collectibles: CollectiblePattern.coinLine(
                lane: .center, startZ: 10, count: 8, spacing: 4.0
            ),
            hasGap: false
        )
    }
}

// MARK: - Tier Builders

private extension ChunkTemplateLibrary {

    // MARK: Tier 1 (0-500m) -- single obstacles, basic coin rows

    static func buildTier1() -> [ChunkTemplate] {
        [
            ChunkTemplate(
                id: "t1_barrier_left", difficultyTier: 1,
                obstacles: [
                    ObstacleData(type: .barrier, lane: .left, zPosition: 25)
                ],
                collectibles: CollectiblePattern.coinLine(lane: .center, startZ: 10, count: 6, spacing: 5),
                hasGap: false
            ),
            ChunkTemplate(
                id: "t1_barrier_center", difficultyTier: 1,
                obstacles: [
                    ObstacleData(type: .barrier, lane: .center, zPosition: 25)
                ],
                collectibles: CollectiblePattern.coinLine(lane: .right, startZ: 8, count: 6, spacing: 5),
                hasGap: false
            ),
            ChunkTemplate(
                id: "t1_barrier_right", difficultyTier: 1,
                obstacles: [
                    ObstacleData(type: .barrier, lane: .right, zPosition: 25)
                ],
                collectibles: CollectiblePattern.coinLine(lane: .left, startZ: 10, count: 6, spacing: 5),
                hasGap: false
            ),
            ChunkTemplate(
                id: "t1_low_center", difficultyTier: 1,
                obstacles: [
                    ObstacleData(type: .lowBarrier, lane: .center, zPosition: 20)
                ],
                collectibles: CollectiblePattern.coinLine(lane: .center, startZ: 30, count: 5, spacing: 4),
                hasGap: false
            ),
            ChunkTemplate(
                id: "t1_two_barriers", difficultyTier: 1,
                obstacles: [
                    ObstacleData(type: .barrier, lane: .left, zPosition: 15),
                    ObstacleData(type: .barrier, lane: .right, zPosition: 35)
                ],
                collectibles: CollectiblePattern.coinLine(lane: .center, startZ: 5, count: 8, spacing: 5),
                hasGap: false
            ),
            ChunkTemplate(
                id: "t1_coins_only", difficultyTier: 1,
                obstacles: [],
                collectibles:
                    CollectiblePattern.coinLine(lane: .left, startZ: 5, count: 4, spacing: 5) +
                    CollectiblePattern.coinLine(lane: .center, startZ: 7, count: 4, spacing: 5) +
                    CollectiblePattern.coinLine(lane: .right, startZ: 9, count: 4, spacing: 5),
                hasGap: false
            ),
            ChunkTemplate(
                id: "t1_low_left", difficultyTier: 1,
                obstacles: [
                    ObstacleData(type: .lowBarrier, lane: .left, zPosition: 25)
                ],
                collectibles: CollectiblePattern.coinLine(lane: .right, startZ: 10, count: 6, spacing: 5),
                hasGap: false
            ),
            ChunkTemplate(
                id: "t1_barrier_gem", difficultyTier: 1,
                obstacles: [
                    ObstacleData(type: .barrier, lane: .center, zPosition: 20)
                ],
                collectibles: [
                    CollectibleData(type: .gem, lane: .left, zPosition: 25)
                ] + CollectiblePattern.coinLine(lane: .right, startZ: 10, count: 4, spacing: 4),
                hasGap: false
            )
        ]
    }

    // MARK: Tier 2 (500-1500m) -- two obstacles, walls, combo patterns

    static func buildTier2() -> [ChunkTemplate] {
        [
            ChunkTemplate(
                id: "t2_wall_left", difficultyTier: 2,
                obstacles: [
                    ObstacleData(type: .wall, lane: .left, zPosition: 25,
                                 additionalLanes: [.center])
                ],
                collectibles: CollectiblePattern.coinLine(lane: .right, startZ: 10, count: 6, spacing: 5),
                hasGap: false
            ),
            ChunkTemplate(
                id: "t2_wall_right", difficultyTier: 2,
                obstacles: [
                    ObstacleData(type: .wall, lane: .right, zPosition: 25,
                                 additionalLanes: [.center])
                ],
                collectibles: CollectiblePattern.coinLine(lane: .left, startZ: 10, count: 6, spacing: 5),
                hasGap: false
            ),
            ChunkTemplate(
                id: "t2_barrier_low_combo", difficultyTier: 2,
                obstacles: [
                    ObstacleData(type: .barrier, lane: .center, zPosition: 15),
                    ObstacleData(type: .lowBarrier, lane: .center, zPosition: 35)
                ],
                collectibles:
                    CollectiblePattern.coinLine(lane: .left, startZ: 5, count: 5, spacing: 4) +
                    CollectiblePattern.coinLine(lane: .right, startZ: 25, count: 3, spacing: 4),
                hasGap: false
            ),
            ChunkTemplate(
                id: "t2_double_barrier", difficultyTier: 2,
                obstacles: [
                    ObstacleData(type: .doubleBarrier, lane: .left, zPosition: 25,
                                 additionalLanes: [.center])
                ],
                collectibles: CollectiblePattern.coinLine(lane: .right, startZ: 15, count: 5, spacing: 4),
                hasGap: false
            ),
            ChunkTemplate(
                id: "t2_staggered", difficultyTier: 2,
                obstacles: [
                    ObstacleData(type: .barrier, lane: .left, zPosition: 15),
                    ObstacleData(type: .barrier, lane: .right, zPosition: 30)
                ],
                collectibles: CollectiblePattern.coinLine(lane: .center, startZ: 5, count: 8, spacing: 5),
                hasGap: false
            ),
            ChunkTemplate(
                id: "t2_mixed", difficultyTier: 2,
                obstacles: [
                    ObstacleData(type: .lowBarrier, lane: .left, zPosition: 15),
                    ObstacleData(type: .barrier, lane: .right, zPosition: 30)
                ],
                collectibles: CollectiblePattern.coinLine(lane: .center, startZ: 10, count: 6, spacing: 5) + [
                    CollectibleData(type: .gem, lane: .center, zPosition: 45)
                ],
                hasGap: false
            ),
            ChunkTemplate(
                id: "t2_powerup_reward", difficultyTier: 2,
                obstacles: [
                    ObstacleData(type: .barrier, lane: .center, zPosition: 15),
                    ObstacleData(type: .barrier, lane: .left, zPosition: 30)
                ],
                collectibles: [
                    CollectibleData(type: .shieldPowerUp, lane: .right, zPosition: 40)
                ] + CollectiblePattern.coinLine(lane: .right, startZ: 5, count: 3, spacing: 4),
                hasGap: false
            ),
            ChunkTemplate(
                id: "t2_coin_arc", difficultyTier: 2,
                obstacles: [
                    ObstacleData(type: .barrier, lane: .center, zPosition: 25)
                ],
                collectibles:
                    CollectiblePattern.coinArc(lane: .center, startZ: 24, count: 5) +
                    CollectiblePattern.coinLine(lane: .left, startZ: 10, count: 3, spacing: 4),
                hasGap: false
            )
        ]
    }

    // MARK: Tier 3 (1500-3000m) -- lasers, moving obstacles, tight patterns

    static func buildTier3() -> [ChunkTemplate] {
        [
            ChunkTemplate(
                id: "t3_laser_barrier", difficultyTier: 3,
                obstacles: [
                    ObstacleData(type: .laserGate, lane: .center, zPosition: 15),
                    ObstacleData(type: .barrier, lane: .left, zPosition: 35)
                ],
                collectibles: CollectiblePattern.coinLine(lane: .right, startZ: 5, count: 6, spacing: 5),
                hasGap: false
            ),
            ChunkTemplate(
                id: "t3_moving_wall", difficultyTier: 3,
                obstacles: [
                    ObstacleData(type: .movingObstacle, lane: .center, zPosition: 20),
                    ObstacleData(type: .wall, lane: .right, zPosition: 40,
                                 additionalLanes: [.center])
                ],
                collectibles: CollectiblePattern.coinLine(lane: .left, startZ: 5, count: 4, spacing: 4) + [
                    CollectibleData(type: .gem, lane: .left, zPosition: 35)
                ],
                hasGap: false
            ),
            ChunkTemplate(
                id: "t3_triple_stagger", difficultyTier: 3,
                obstacles: [
                    ObstacleData(type: .barrier, lane: .left, zPosition: 10),
                    ObstacleData(type: .barrier, lane: .center, zPosition: 25),
                    ObstacleData(type: .barrier, lane: .right, zPosition: 40)
                ],
                collectibles: [
                    CollectibleData(type: .coin, lane: .right, zPosition: 10),
                    CollectibleData(type: .coin, lane: .left, zPosition: 25),
                    CollectibleData(type: .coin, lane: .center, zPosition: 40)
                ],
                hasGap: false
            ),
            ChunkTemplate(
                id: "t3_laser_side", difficultyTier: 3,
                obstacles: [
                    ObstacleData(type: .laserGate, lane: .left, zPosition: 20),
                    ObstacleData(type: .lowBarrier, lane: .right, zPosition: 35)
                ],
                collectibles: CollectiblePattern.coinLine(lane: .center, startZ: 5, count: 5, spacing: 5) + [
                    CollectibleData(type: .magnetPowerUp, lane: .center, zPosition: 42)
                ],
                hasGap: false
            ),
            ChunkTemplate(
                id: "t3_moving_low", difficultyTier: 3,
                obstacles: [
                    ObstacleData(type: .movingObstacle, lane: .center, zPosition: 15),
                    ObstacleData(type: .lowBarrier, lane: .center, zPosition: 35)
                ],
                collectibles: CollectiblePattern.coinLine(lane: .left, startZ: 25, count: 4, spacing: 3),
                hasGap: false
            ),
            ChunkTemplate(
                id: "t3_double_laser", difficultyTier: 3,
                obstacles: [
                    ObstacleData(type: .doubleBarrier, lane: .left, zPosition: 15,
                                 additionalLanes: [.center]),
                    ObstacleData(type: .laserGate, lane: .right, zPosition: 35)
                ],
                collectibles:
                    CollectiblePattern.coinLine(lane: .right, startZ: 5, count: 3, spacing: 3) +
                    CollectiblePattern.coinLine(lane: .left, startZ: 38, count: 3, spacing: 3),
                hasGap: false
            ),
            ChunkTemplate(
                id: "t3_gap_coins", difficultyTier: 3,
                obstacles: [
                    ObstacleData(type: .gap, lane: .center, zPosition: 25),
                    ObstacleData(type: .barrier, lane: .left, zPosition: 40)
                ],
                collectibles: CollectiblePattern.coinArc(lane: .center, startZ: 24, count: 5) + [
                    CollectibleData(type: .gem, lane: .right, zPosition: 40)
                ],
                hasGap: true
            ),
            ChunkTemplate(
                id: "t3_hard_reward", difficultyTier: 3,
                obstacles: [
                    ObstacleData(type: .barrier, lane: .left, zPosition: 10),
                    ObstacleData(type: .barrier, lane: .right, zPosition: 22),
                    ObstacleData(type: .lowBarrier, lane: .center, zPosition: 34)
                ],
                collectibles: [
                    CollectibleData(type: .doubleScorePowerUp, lane: .center, zPosition: 45)
                ] + CollectiblePattern.coinLine(lane: .center, startZ: 5, count: 3, spacing: 3),
                hasGap: false
            )
        ]
    }

    // MARK: Tier 4 (3000m+) -- dense, challenging combinations

    static func buildTier4() -> [ChunkTemplate] {
        [
            ChunkTemplate(
                id: "t4_double_moving", difficultyTier: 4,
                obstacles: [
                    ObstacleData(type: .movingObstacle, lane: .left, zPosition: 12),
                    ObstacleData(type: .movingObstacle, lane: .right, zPosition: 30),
                    ObstacleData(type: .barrier, lane: .center, zPosition: 45)
                ],
                collectibles: [CollectibleData(type: .gem, lane: .center, zPosition: 20)],
                hasGap: false
            ),
            ChunkTemplate(
                id: "t4_gauntlet", difficultyTier: 4,
                obstacles: [
                    ObstacleData(type: .laserGate, lane: .center, zPosition: 10),
                    ObstacleData(type: .wall, lane: .left, zPosition: 25,
                                 additionalLanes: [.center]),
                    ObstacleData(type: .barrier, lane: .right, zPosition: 40)
                ],
                collectibles: CollectiblePattern.coinLine(lane: .right, startZ: 12, count: 3, spacing: 3) + [
                    CollectibleData(type: .shieldPowerUp, lane: .left, zPosition: 45)
                ],
                hasGap: false
            ),
            ChunkTemplate(
                id: "t4_gap_landing", difficultyTier: 4,
                obstacles: [
                    ObstacleData(type: .gap, lane: .center, zPosition: 15),
                    ObstacleData(type: .barrier, lane: .left, zPosition: 30),
                    ObstacleData(type: .barrier, lane: .right, zPosition: 38)
                ],
                collectibles: CollectiblePattern.coinArc(lane: .center, startZ: 14, count: 5) + [
                    CollectibleData(type: .gem, lane: .center, zPosition: 45)
                ],
                hasGap: true
            ),
            ChunkTemplate(
                id: "t4_barrier_maze", difficultyTier: 4,
                obstacles: [
                    ObstacleData(type: .barrier, lane: .left, zPosition: 8),
                    ObstacleData(type: .barrier, lane: .right, zPosition: 18),
                    ObstacleData(type: .lowBarrier, lane: .center, zPosition: 28),
                    ObstacleData(type: .barrier, lane: .left, zPosition: 38)
                ],
                collectibles: [
                    CollectibleData(type: .coin, lane: .center, zPosition: 8),
                    CollectibleData(type: .coin, lane: .left, zPosition: 18),
                    CollectibleData(type: .coin, lane: .right, zPosition: 38),
                    CollectibleData(type: .gem, lane: .right, zPosition: 45)
                ],
                hasGap: false
            ),
            ChunkTemplate(
                id: "t4_moving_laser", difficultyTier: 4,
                obstacles: [
                    ObstacleData(type: .movingObstacle, lane: .center, zPosition: 12),
                    ObstacleData(type: .laserGate, lane: .left, zPosition: 28),
                    ObstacleData(type: .barrier, lane: .right, zPosition: 42)
                ],
                collectibles: CollectiblePattern.coinLine(lane: .left, startZ: 5, count: 2, spacing: 3) + [
                    CollectibleData(type: .magnetPowerUp, lane: .center, zPosition: 45)
                ],
                hasGap: false
            ),
            ChunkTemplate(
                id: "t4_wall_chase", difficultyTier: 4,
                obstacles: [
                    ObstacleData(type: .wall, lane: .right, zPosition: 12,
                                 additionalLanes: [.center]),
                    ObstacleData(type: .movingObstacle, lane: .left, zPosition: 28),
                    ObstacleData(type: .lowBarrier, lane: .center, zPosition: 42)
                ],
                collectibles: [
                    CollectibleData(type: .coin, lane: .left, zPosition: 8),
                    CollectibleData(type: .coin, lane: .center, zPosition: 20),
                    CollectibleData(type: .gem, lane: .left, zPosition: 38)
                ],
                hasGap: false
            ),
            ChunkTemplate(
                id: "t4_laser_corridor", difficultyTier: 4,
                obstacles: [
                    ObstacleData(type: .laserGate, lane: .left, zPosition: 10),
                    ObstacleData(type: .laserGate, lane: .center, zPosition: 25),
                    ObstacleData(type: .laserGate, lane: .right, zPosition: 40)
                ],
                collectibles: [
                    CollectibleData(type: .speedBoostPowerUp, lane: .center, zPosition: 5),
                    CollectibleData(type: .gem, lane: .center, zPosition: 45)
                ],
                hasGap: false
            ),
            ChunkTemplate(
                id: "t4_everything", difficultyTier: 4,
                obstacles: [
                    ObstacleData(type: .doubleBarrier, lane: .left, zPosition: 10,
                                 additionalLanes: [.center]),
                    ObstacleData(type: .gap, lane: .center, zPosition: 25),
                    ObstacleData(type: .movingObstacle, lane: .right, zPosition: 40)
                ],
                collectibles: [
                    CollectibleData(type: .coin, lane: .right, zPosition: 5),
                    CollectibleData(type: .coin, lane: .right, zPosition: 8),
                    CollectibleData(type: .shieldPowerUp, lane: .left, zPosition: 45)
                ],
                hasGap: true
            )
        ]
    }
}
