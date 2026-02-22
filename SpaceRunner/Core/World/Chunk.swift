import SceneKit

// MARK: - Chunk

/// Represents a single active corridor segment in the world.
///
/// Each chunk owns a root node that contains a corridor segment plus any
/// obstacle and collectible nodes spawned from its template. Chunks are
/// recycled through `ChunkPool` -- `setup` populates them from a template
/// and `teardown` returns all pooled nodes before the chunk is reused.
final class Chunk {

    // MARK: - Properties

    /// Top-level node; all chunk content is parented here.
    let rootNode: SCNNode

    /// The corridor geometry node (floor, walls, ceiling).
    private(set) var corridorNode: SCNNode?

    /// Obstacle nodes currently placed in this chunk.
    private(set) var obstacleNodes: [SCNNode] = []

    /// Collectible nodes currently placed in this chunk.
    private(set) var collectibleNodes: [SCNNode] = []

    /// The template used to populate this chunk, if any.
    private(set) var template: ChunkTemplate?

    /// The world-space Z position of the chunk's back edge.
    var zPosition: Float = 0

    /// Whether this chunk is currently in use.
    var isActive: Bool = false

    // MARK: - Computed Properties

    /// The Z position of the front (player-facing) edge.
    var frontZ: Float { zPosition + GameConfig.World.chunkLength }

    /// The Z position of the back edge (same as zPosition).
    var backZ: Float { zPosition }

    /// Returns true when the entire chunk has passed the despawn threshold.
    var isPastPlayer: Bool { frontZ > GameConfig.World.despawnDistance }

    // MARK: - Initialization

    init() {
        rootNode = SCNNode()
        rootNode.name = "chunk"
    }

    // MARK: - Setup

    /// Populates this chunk with a corridor segment and spawns obstacles and
    /// collectibles according to the given template.
    ///
    /// - Parameters:
    ///   - template: The layout defining obstacle and collectible placements.
    ///   - corridor: A pre-built corridor geometry node to use.
    ///   - obstacleSpawner: Spawner that places obstacles from pool.
    ///   - collectibleSpawner: Spawner that places collectibles from pool.
    ///   - zPosition: The world-space Z for the back edge of this chunk.
    func setup(
        template: ChunkTemplate,
        corridor: SCNNode,
        obstacleSpawner: ObstacleSpawner,
        collectibleSpawner: CollectibleSpawner,
        at zPosition: Float
    ) {
        self.template = template
        self.zPosition = zPosition
        self.isActive = true

        // Position the root node. The corridor is built centered on its local
        // origin, so offset it to the chunk's midpoint along Z.
        let chunkMidZ = zPosition + GameConfig.World.chunkLength / 2.0
        rootNode.position = SCNVector3(0, 0, chunkMidZ)

        // Attach corridor
        self.corridorNode = corridor
        corridor.position = SCNVector3.zero
        rootNode.addChildNode(corridor)

        // Spawn obstacles relative to the chunk root.
        // Template Z positions are 0-50 from chunk start, but the root node
        // is positioned at chunkMidZ, so local Z = templateZ - chunkLength/2.
        let halfChunk = GameConfig.World.chunkLength / 2.0
        obstacleNodes = obstacleSpawner.spawnObstacles(
            for: template,
            in: rootNode,
            chunkLocalOffset: -halfChunk
        )

        // Spawn collectibles
        collectibleNodes = collectibleSpawner.spawnCollectibles(
            for: template,
            in: rootNode,
            chunkLocalOffset: -halfChunk
        )
    }

    // MARK: - Teardown

    /// Returns all obstacle and collectible nodes to their respective pools,
    /// removes the corridor, and resets the chunk for reuse.
    func teardown(
        obstaclePool: ObstaclePool,
        collectiblePool: CollectiblePool
    ) {
        for node in obstacleNodes {
            obstaclePool.returnToPool(node)
        }
        obstacleNodes.removeAll()

        for node in collectibleNodes {
            collectiblePool.returnToPool(node)
        }
        collectibleNodes.removeAll()

        corridorNode?.removeFromParentNode()
        corridorNode = nil

        rootNode.removeFromParentNode()
        template = nil
        isActive = false
        zPosition = 0
    }

    // MARK: - Per-Frame Update

    /// Moves the chunk toward the player along the positive Z axis.
    /// - Parameter delta: Distance to move this frame (speed * deltaTime).
    func updatePosition(delta: Float) {
        zPosition += delta
        let chunkMidZ = zPosition + GameConfig.World.chunkLength / 2.0
        rootNode.position.z = chunkMidZ
    }

    // MARK: - Collectible Removal

    /// Removes a collected node from this chunk's tracking list.
    /// The actual pool return is handled externally by the world generator.
    func removeCollectibleNode(_ node: SCNNode) {
        collectibleNodes.removeAll { $0 === node }
    }
}
