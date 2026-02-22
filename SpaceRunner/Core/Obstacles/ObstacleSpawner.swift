import SceneKit

// MARK: - ObstacleSpawner

/// Places obstacle nodes into chunks based on template data.
///
/// Works with `ObstaclePool` to retrieve pre-allocated nodes, positions them
/// at the correct lane and Z offset, and configures physics bodies for
/// collision/contact detection with the player.
final class ObstacleSpawner {

    // MARK: - Properties

    private let obstaclePool: ObstaclePool
    private let obstacleBuilder = ObstacleBuilder()

    // MARK: - Initialization

    init(obstaclePool: ObstaclePool) {
        self.obstaclePool = obstaclePool
    }

    // MARK: - Spawning

    /// Spawns all obstacles defined in the template and parents them to the given node.
    ///
    /// - Parameters:
    ///   - template: The chunk template describing obstacle placements.
    ///   - parentNode: The chunk's root node to parent obstacle nodes to.
    ///   - chunkLocalOffset: The Z offset applied so template positions (0-50)
    ///     map correctly into the chunk's local coordinate space.
    /// - Returns: An array of the spawned obstacle nodes.
    func spawnObstacles(
        for template: ChunkTemplate,
        in parentNode: SCNNode,
        chunkLocalOffset: Float
    ) -> [SCNNode] {
        var spawned: [SCNNode] = []

        for data in template.obstacles {
            let node = obstaclePool.get(type: data.type)

            // Position: lane X, ground Y, template Z mapped to local space
            let xPos = data.lane.xPosition
            let yPos = yPosition(for: data.type)
            let zPos = data.zPosition + chunkLocalOffset

            node.position = SCNVector3(xPos, yPos, zPos)

            // Reset transforms that may linger from previous use
            node.eulerAngles = SCNVector3.zero
            node.scale = SCNVector3(1, 1, 1)
            node.isHidden = false
            node.opacity = 1.0

            // Ensure physics is configured correctly
            configurePhysics(for: node, type: data.type)

            parentNode.addChildNode(node)
            spawned.append(node)
        }

        return spawned
    }

    // MARK: - Physics Configuration

    /// Configures the physics body on an obstacle node with the appropriate
    /// shape, body type, and bitmasks for the given obstacle type.
    func configurePhysics(for node: SCNNode, type: ObstacleType) {
        // Skip if the node already has a properly configured body.
        // The pool pre-configures bodies, but we verify here for safety.
        if let existing = node.physicsBody {
            existing.categoryBitMask = type.categoryBitMask
            existing.collisionBitMask = type.collisionBitMask
            existing.contactTestBitMask = type.contactTestBitMask
            existing.isAffectedByGravity = false
            return
        }

        // Build a shape from the node's geometry or children
        let shape: SCNPhysicsShape
        if node.geometry != nil {
            shape = SCNPhysicsShape(node: node, options: [
                .type: SCNPhysicsShape.ShapeType.boundingBox
            ])
        } else {
            shape = SCNPhysicsShape(node: node, options: [
                .type: SCNPhysicsShape.ShapeType.concavePolyhedron
            ])
        }

        let body = SCNPhysicsBody(type: type.physicsBodyType, shape: shape)
        body.isAffectedByGravity = false
        body.categoryBitMask = type.categoryBitMask
        body.collisionBitMask = type.collisionBitMask
        body.contactTestBitMask = type.contactTestBitMask

        node.physicsBody = body
    }

    // MARK: - Private Helpers

    /// Returns the appropriate Y position for an obstacle type.
    /// Most obstacles sit on the ground (Y=0 for their pivot),
    /// but some types have different anchor points.
    private func yPosition(for type: ObstacleType) -> Float {
        switch type {
        case .barrier, .wall, .doubleBarrier, .laserGate, .gap:
            return 0
        case .lowBarrier:
            return 0
        case .movingObstacle:
            return 0
        }
    }
}
