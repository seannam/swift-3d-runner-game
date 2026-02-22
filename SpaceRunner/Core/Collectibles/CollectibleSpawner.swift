import SceneKit

// MARK: - CollectibleSpawner

/// Places collectible nodes into chunks based on template data.
///
/// Works with `CollectiblePool` to retrieve pre-allocated nodes, positions
/// them at the correct lane, height, and Z offset, and configures ghost
/// physics bodies for trigger-based collection by the player.
final class CollectibleSpawner {

    // MARK: - Properties

    private let collectiblePool: CollectiblePool

    // MARK: - Initialization

    init(collectiblePool: CollectiblePool) {
        self.collectiblePool = collectiblePool
    }

    // MARK: - Spawning

    /// Spawns all collectibles defined in the template and parents them to the given node.
    ///
    /// - Parameters:
    ///   - template: The chunk template describing collectible placements.
    ///   - parentNode: The chunk's root node to parent collectible nodes to.
    ///   - chunkLocalOffset: The Z offset applied so template positions (0-50)
    ///     map correctly into the chunk's local coordinate space.
    /// - Returns: An array of the spawned collectible nodes.
    func spawnCollectibles(
        for template: ChunkTemplate,
        in parentNode: SCNNode,
        chunkLocalOffset: Float
    ) -> [SCNNode] {
        var spawned: [SCNNode] = []

        for data in template.collectibles {
            let node = collectiblePool.get(type: data.type)

            // Position: lane X, float height Y, template Z mapped to local space
            let xPos = data.lane.xPosition
            let yPos = data.yPosition
            let zPos = data.zPosition + chunkLocalOffset

            node.position = SCNVector3(xPos, yPos, zPos)

            // Reset transforms from previous use
            node.isHidden = false
            node.opacity = 1.0
            node.scale = SCNVector3(1, 1, 1)

            // Ensure physics is configured as a ghost trigger
            configurePhysics(for: node, type: data.type)

            parentNode.addChildNode(node)
            spawned.append(node)
        }

        return spawned
    }

    // MARK: - Convenience Patterns

    /// Spawns a line of coins in a single lane.
    ///
    /// - Parameters:
    ///   - lane: The lane to place coins in.
    ///   - startZ: Starting Z position in chunk-local space.
    ///   - count: Number of coins.
    ///   - spacing: Distance between coins along Z.
    ///   - parentNode: Node to parent coins to.
    /// - Returns: The spawned coin nodes.
    func spawnCoinLine(
        lane: Lane,
        startZ: Float,
        count: Int,
        spacing: Float = 3.0,
        in parentNode: SCNNode
    ) -> [SCNNode] {
        var spawned: [SCNNode] = []
        let yPos = CollectibleType.coin.floatHeight

        for i in 0..<count {
            let node = collectiblePool.get(type: .coin)
            let zPos = startZ + Float(i) * spacing
            node.position = SCNVector3(lane.xPosition, yPos, zPos)
            node.isHidden = false
            node.opacity = 1.0
            configurePhysics(for: node, type: .coin)
            parentNode.addChildNode(node)
            spawned.append(node)
        }

        return spawned
    }

    /// Spawns an arc of coins that follows a jump trajectory.
    ///
    /// - Parameters:
    ///   - lane: The lane to place the arc in.
    ///   - startZ: Starting Z position in chunk-local space.
    ///   - count: Number of coins in the arc.
    ///   - parentNode: Node to parent coins to.
    /// - Returns: The spawned coin nodes.
    func spawnCoinArc(
        lane: Lane,
        startZ: Float,
        count: Int,
        in parentNode: SCNNode
    ) -> [SCNNode] {
        var spawned: [SCNNode] = []
        let baseHeight = CollectibleType.coin.floatHeight
        let peakIndex = count / 2
        let spacing: Float = 2.0

        for i in 0..<count {
            let node = collectiblePool.get(type: .coin)
            let zPos = startZ + Float(i) * spacing

            // Arc: highest at the middle, tapering to base at edges
            let distFromPeak = abs(i - peakIndex)
            let arcHeight = baseHeight + Float(peakIndex - distFromPeak) * 0.5

            node.position = SCNVector3(lane.xPosition, arcHeight, zPos)
            node.isHidden = false
            node.opacity = 1.0
            configurePhysics(for: node, type: .coin)
            parentNode.addChildNode(node)
            spawned.append(node)
        }

        return spawned
    }

    // MARK: - Physics Configuration

    /// Configures a ghost/trigger physics body on a collectible node.
    /// The body does not participate in physical collisions but fires
    /// contact callbacks when the player overlaps with it.
    func configurePhysics(for node: SCNNode, type: CollectibleType) {
        if let existing = node.physicsBody {
            existing.categoryBitMask = type.categoryBitMask
            existing.collisionBitMask = PhysicsCategory.none
            existing.contactTestBitMask = type.contactTestBitMask
            existing.isAffectedByGravity = false
            return
        }

        let radius = CGFloat(type.collectRadius)
        let sphere = SCNSphere(radius: radius)
        let shape = SCNPhysicsShape(geometry: sphere, options: nil)

        let body = SCNPhysicsBody(type: .kinematic, shape: shape)
        body.isAffectedByGravity = false
        body.categoryBitMask = type.categoryBitMask
        body.collisionBitMask = PhysicsCategory.none
        body.contactTestBitMask = type.contactTestBitMask

        node.physicsBody = body
    }
}
