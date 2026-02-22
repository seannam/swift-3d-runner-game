import SceneKit

// MARK: - WorldGenerator

/// Manages the endless corridor by spawning, moving, and recycling chunks.
///
/// The world moves toward the player along the positive Z axis at the current
/// game speed. Chunks that pass `despawnZ` are recycled and new chunks are
/// spawned at `nextChunkZ` to maintain a rolling window of active corridor
/// segments. Special obstacles (laser gates, moving obstacles) are tracked
/// separately so they receive per-frame updates.
final class WorldGenerator {

    // MARK: - Dependencies

    private let chunkPool: ChunkPool
    private let obstaclePool: ObstaclePool
    private let collectiblePool: CollectiblePool
    private let obstacleSpawner: ObstacleSpawner
    private let collectibleSpawner: CollectibleSpawner
    private let templateLibrary: ChunkTemplateLibrary
    private let environmentBuilder = EnvironmentBuilder()

    // MARK: - State

    /// Chunks currently placed in the scene, in spawn order.
    private var activeChunks: [Chunk] = []

    /// The Z position where the next chunk will be placed (its back edge).
    private var nextChunkZ: Float = 0

    /// Total distance the world has scrolled (used for difficulty).
    private(set) var totalDistance: Float = 0

    /// Number of chunks spawned so far (used for warmup logic).
    private var chunksSpawned: Int = 0

    /// How many initial chunks skip obstacles for a gentle start.
    private let warmupChunks: Int = 2

    // MARK: - Special Obstacle Tracking

    /// Active laser gates that need per-frame toggle updates.
    private var activeLaserGates: [LaserGate] = []

    /// Active moving obstacles that need per-frame patrol updates.
    private var activeMovingObstacles: [MovingObstacle] = []

    // MARK: - External References

    /// Weak reference to the game state for reading difficulty info.
    weak var gameState: GameState?

    /// The scene node to parent all chunk root nodes to.
    var parentNode: SCNNode?

    // MARK: - Initialization

    init() {
        self.chunkPool = ChunkPool()
        self.obstaclePool = ObstaclePool()
        self.collectiblePool = CollectiblePool()
        self.obstacleSpawner = ObstacleSpawner(obstaclePool: obstaclePool)
        self.collectibleSpawner = CollectibleSpawner(collectiblePool: collectiblePool)
        self.templateLibrary = ChunkTemplateLibrary.shared
    }

    /// Initializer with dependency injection for testing.
    init(
        chunkPool: ChunkPool,
        obstaclePool: ObstaclePool,
        collectiblePool: CollectiblePool,
        templateLibrary: ChunkTemplateLibrary
    ) {
        self.chunkPool = chunkPool
        self.obstaclePool = obstaclePool
        self.collectiblePool = collectiblePool
        self.obstacleSpawner = ObstacleSpawner(obstaclePool: obstaclePool)
        self.collectibleSpawner = CollectibleSpawner(collectiblePool: collectiblePool)
        self.templateLibrary = templateLibrary
    }

    // MARK: - Setup / Reset

    /// Initializes pools and spawns the initial set of chunks.
    /// - Parameter parentNode: The scene node that will host all chunks.
    func setup(parentNode: SCNNode) {
        self.parentNode = parentNode

        // Pre-warm object pools
        obstaclePool.preload()
        collectiblePool.preload()

        // Reset counters
        totalDistance = 0
        chunksSpawned = 0
        nextChunkZ = GameConfig.World.spawnDistance

        // Spawn initial chunks to fill the visible corridor
        let initialCount = GameConfig.World.activeChunks
        for _ in 0..<initialCount {
            let tier = getCurrentDifficultyTier()
            spawnChunk(at: nextChunkZ, tier: tier)
            nextChunkZ -= GameConfig.World.chunkLength
        }

        logInfo("WorldGenerator setup: \(activeChunks.count) initial chunks", category: .gameplay)
    }

    /// Returns everything to pools and re-spawns a fresh set of chunks.
    func reset() {
        // Clean up special obstacles
        activeLaserGates.removeAll()
        activeMovingObstacles.removeAll()

        // Teardown and return all active chunks
        for chunk in activeChunks {
            chunk.teardown(obstaclePool: obstaclePool, collectiblePool: collectiblePool)
        }
        activeChunks.removeAll()
        chunkPool.returnAll()

        // Return any remaining pooled nodes
        obstaclePool.returnAll()
        collectiblePool.returnAll()

        // Re-setup
        totalDistance = 0
        chunksSpawned = 0

        if let parent = parentNode {
            setup(parentNode: parent)
        }
    }

    // MARK: - Per-Frame Update

    /// Advances the world by one frame.
    ///
    /// - Parameters:
    ///   - deltaTime: Seconds elapsed since the last frame.
    ///   - speed: Current game speed (units per second).
    func update(deltaTime: TimeInterval, speed: Float) {
        let movement = speed * Float(deltaTime)

        // 1. Move all active chunks toward the player (positive Z)
        for chunk in activeChunks {
            chunk.updatePosition(delta: movement)
        }

        // 2. Track total distance for difficulty calculations
        totalDistance += movement

        // 3. Recycle chunks that have passed the player
        var recycledAny = false
        activeChunks.removeAll { chunk in
            if chunk.isPastPlayer {
                recycleChunk(chunk)
                recycledAny = true
                return true
            }
            return false
        }

        // 4. Spawn new chunks to maintain the active count
        let targetCount = GameConfig.World.activeChunks
        while activeChunks.count < targetCount {
            let tier = getCurrentDifficultyTier()
            spawnChunk(at: nextChunkZ, tier: tier)
            nextChunkZ -= GameConfig.World.chunkLength
        }

        // 5. Update special obstacles
        for laserGate in activeLaserGates {
            laserGate.update(deltaTime: deltaTime)
        }

        for movingObstacle in activeMovingObstacles {
            movingObstacle.update(deltaTime: deltaTime)
        }
    }

    // MARK: - Chunk Spawning

    /// Spawns a single chunk at the given Z position with a template from the
    /// given difficulty tier.
    func spawnChunk(at z: Float, tier: Int) {
        guard let parent = parentNode else { return }

        let chunk = chunkPool.get()

        // Pick a template: warmup chunks get empty templates
        let template: ChunkTemplate
        if chunksSpawned < warmupChunks {
            template = templateLibrary.getEmptyTemplate()
        } else {
            template = templateLibrary.getTemplate(forTier: tier)
        }

        // Build a fresh corridor segment
        let corridor = environmentBuilder.buildCorridorChunk(
            length: GameConfig.World.chunkLength
        )

        // Set up the chunk
        chunk.setup(
            template: template,
            corridor: corridor,
            obstacleSpawner: obstacleSpawner,
            collectibleSpawner: collectibleSpawner,
            at: z
        )

        // Add to scene
        parent.addChildNode(chunk.rootNode)
        activeChunks.append(chunk)
        chunksSpawned += 1

        // Register special obstacles for per-frame updates
        registerSpecialObstacles(in: chunk, template: template)
    }

    // MARK: - Chunk Recycling

    /// Tears down and returns a chunk to the pool.
    private func recycleChunk(_ chunk: Chunk) {
        // Remove special obstacle controllers for this chunk
        unregisterSpecialObstacles(in: chunk)

        chunk.teardown(obstaclePool: obstaclePool, collectiblePool: collectiblePool)
        chunkPool.returnToPool(chunk)
    }

    // MARK: - Difficulty

    /// Returns the current difficulty tier based on total distance traveled.
    func getCurrentDifficultyTier() -> Int {
        GameConfig.difficultyTier(forDistance: Double(totalDistance))
    }

    // MARK: - Collectible Removal

    /// Called when the player collects an item. Returns the node to the pool
    /// and removes it from its parent chunk's tracking.
    func removeCollectible(_ node: SCNNode) {
        // Find the chunk that owns this collectible
        for chunk in activeChunks {
            if chunk.collectibleNodes.contains(where: { $0 === node }) {
                chunk.removeCollectibleNode(node)
                break
            }
        }

        collectiblePool.returnToPool(node)
    }

    // MARK: - Special Obstacle Registration

    /// Scans a chunk's obstacle nodes for laser gates and moving obstacles,
    /// creates controllers for them, and activates them.
    private func registerSpecialObstacles(
        in chunk: Chunk,
        template: ChunkTemplate
    ) {
        for (index, data) in template.obstacles.enumerated() {
            guard index < chunk.obstacleNodes.count else { break }
            let node = chunk.obstacleNodes[index]

            switch data.type {
            case .laserGate:
                let laser = LaserGate(node: node)
                laser.activate()
                activeLaserGates.append(laser)

            case .movingObstacle:
                let mover = MovingObstacle(node: node, startLane: data.lane)
                mover.activate(startLane: data.lane)
                activeMovingObstacles.append(mover)

            default:
                break
            }
        }
    }

    /// Removes special obstacle controllers associated with a chunk.
    private func unregisterSpecialObstacles(in chunk: Chunk) {
        let chunkNodes = Set(chunk.obstacleNodes.map { ObjectIdentifier($0) })

        activeLaserGates.removeAll { laser in
            if chunkNodes.contains(ObjectIdentifier(laser.node)) {
                laser.deactivate()
                return true
            }
            return false
        }

        activeMovingObstacles.removeAll { mover in
            if chunkNodes.contains(ObjectIdentifier(mover.node)) {
                mover.deactivate()
                return true
            }
            return false
        }
    }
}
