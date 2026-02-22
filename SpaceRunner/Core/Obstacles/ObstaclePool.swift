import SceneKit

// MARK: - ObstaclePool

/// Generic object pool for obstacle `SCNNode` instances.
///
/// Avoids runtime allocation by pre-creating and recycling nodes.
/// Nodes are built lazily via `AssetFactory.shared` when it becomes
/// available, or on-demand using placeholder geometry as a fallback.
///
/// Usage:
/// 1. Call `preload()` once during scene setup to warm the pool.
/// 2. Call `get(type:)` to retrieve a ready-to-place node.
/// 3. Call `returnToPool(_:)` when the obstacle scrolls off-screen.
/// 4. Call `returnAll()` at the end of a run to reclaim everything.
final class ObstaclePool {

    // MARK: - Storage

    /// Nodes available for reuse, keyed by obstacle type.
    private var available: [ObstacleType: [SCNNode]] = [:]

    /// All nodes currently placed in the scene.
    private var inUse: [SCNNode] = []

    /// How many nodes to pre-create per obstacle type.
    private let poolSize: Int

    /// Running counter per type for unique node naming.
    private var counters: [ObstacleType: Int] = [:]

    // MARK: - Initialization

    /// Creates a new obstacle pool.
    /// - Parameter poolSize: Total pre-allocated nodes spread across all
    ///   obstacle types. Defaults to `GameConfig.Pool.obstaclePoolSize`.
    init(poolSize: Int = GameConfig.Pool.obstaclePoolSize) {
        self.poolSize = poolSize
        for type in ObstacleType.allCases {
            available[type] = []
            counters[type] = 0
        }
    }

    // MARK: - Public API

    /// Retrieves a node for the given obstacle type from the pool.
    /// If no nodes are available, a new one is created on demand.
    /// The returned node is un-hidden and ready to be added to the scene.
    func get(type: ObstacleType) -> SCNNode {
        let node: SCNNode

        if var bucket = available[type], !bucket.isEmpty {
            node = bucket.removeLast()
            available[type] = bucket
        } else {
            node = createNode(for: type)
        }

        node.isHidden = false
        node.physicsBody?.isAffectedByGravity = false
        inUse.append(node)
        return node
    }

    /// Returns a single node back to the pool for future reuse.
    /// The node is hidden, stripped of actions, and removed from its parent.
    func returnToPool(_ node: SCNNode) {
        node.removeAllActions()
        node.removeFromParentNode()
        node.isHidden = true
        node.position = SCNVector3Zero
        node.eulerAngles = SCNVector3Zero
        node.scale = SCNVector3(1, 1, 1)

        inUse.removeAll { $0 === node }

        if let type = obstacleType(from: node) {
            available[type, default: []].append(node)
        }
    }

    /// Returns every in-use node back to the pool. Call this when the run
    /// ends or the scene is being rebuilt.
    func returnAll() {
        let currentlyInUse = inUse
        for node in currentlyInUse {
            returnToPool(node)
        }
    }

    /// Pre-creates nodes to fill the pool, spreading evenly across types.
    /// Call once during scene setup to avoid allocation hitches mid-run.
    func preload() {
        let typeCount = ObstacleType.allCases.count
        guard typeCount > 0 else { return }

        let perType = max(poolSize / typeCount, 2)

        for type in ObstacleType.allCases {
            let currentCount = available[type]?.count ?? 0
            let needed = max(perType - currentCount, 0)

            for _ in 0..<needed {
                let node = createNode(for: type)
                node.isHidden = true
                available[type, default: []].append(node)
            }
        }

        logDebug(
            "ObstaclePool preloaded: \(available.values.map(\.count).reduce(0, +)) nodes",
            category: .performance
        )
    }

    // MARK: - Pool Stats

    /// The total number of nodes available across all types.
    var availableCount: Int {
        available.values.reduce(0) { $0 + $1.count }
    }

    /// The number of nodes currently placed in the scene.
    var inUseCount: Int {
        inUse.count
    }

    // MARK: - Private Helpers

    /// Builds a new obstacle node for the given type using AssetFactory if
    /// available, otherwise falls back to placeholder geometry.
    private func createNode(for type: ObstacleType) -> SCNNode {
        let index = counters[type, default: 0]
        counters[type] = index + 1

        let node: SCNNode

        // Attempt to use AssetFactory if it exists. The factory is expected
        // to be a singleton created during scene setup. We reference it
        // lazily so the pool can be instantiated before the factory.
        let factory = AssetFactory.shared
        let factoryNode = factory.getObstacle(type: type)
        if factoryNode.childNodes.isEmpty && factoryNode.geometry == nil {
            node = makePlaceholderNode(for: type)
        } else {
            node = factoryNode
        }

        node.name = "\(type.nodeNamePrefix)_\(index)"

        // Attach physics body
        configurePhysics(on: node, for: type)

        return node
    }

    /// Creates a simple placeholder node when AssetFactory is not yet ready.
    /// These stand-in geometries match the approximate dimensions so physics
    /// behaves correctly even before final art is loaded.
    private func makePlaceholderNode(for type: ObstacleType) -> SCNNode {
        let node = SCNNode()
        let materials = MaterialLibrary.shared

        switch type {
        case .barrier:
            let box = SCNBox(width: 2.0, height: CGFloat(type.height), length: 0.5, chamferRadius: 0.05)
            box.firstMaterial = materials.dangerRedNeon()
            node.geometry = box

        case .lowBarrier:
            let box = SCNBox(width: 2.0, height: 0.3, length: 0.3, chamferRadius: 0.02)
            box.firstMaterial = materials.warningOrangeNeon()
            let barNode = SCNNode(geometry: box)
            // Mount the thin bar at y ~2.0 so the player slides under it
            barNode.position = SCNVector3(0, 2.0, 0)
            node.addChildNode(barNode)

        case .wall:
            let box = SCNBox(width: 2.5, height: CGFloat(type.height), length: 0.5, chamferRadius: 0.05)
            box.firstMaterial = materials.darkMetalMaterial()
            node.geometry = box

        case .laserGate:
            let cylinder = SCNCylinder(radius: 0.05, height: CGFloat(type.height))
            cylinder.firstMaterial = materials.dangerRedNeon()
            let beamNode = SCNNode(geometry: cylinder)
            beamNode.eulerAngles = SCNVector3(0, 0, Float.pi / 2)
            beamNode.name = "laserBeam"
            node.addChildNode(beamNode)

            // Emitter posts on each side
            for xSide: Float in [-2.5, 2.5] {
                let post = SCNCylinder(radius: 0.1, height: CGFloat(type.height))
                post.firstMaterial = materials.darkMetalMaterial()
                let postNode = SCNNode(geometry: post)
                postNode.position = SCNVector3(xSide, type.height / 2, 0)
                node.addChildNode(postNode)
            }

        case .movingObstacle:
            let sphere = SCNSphere(radius: 0.5)
            sphere.firstMaterial = materials.purpleNeon()
            node.geometry = sphere

        case .gap:
            // Gaps are invisible triggers; the floor chunk removes its
            // section. Use a thin trigger volume at ground level.
            let box = SCNBox(width: 2.0, height: 0.2, length: CGFloat(GameConfig.Obstacle.gapLength), chamferRadius: 0)
            box.firstMaterial = SCNMaterial()
            box.firstMaterial?.transparency = 0.0
            node.geometry = box

        case .doubleBarrier:
            let box = SCNBox(width: 5.0, height: CGFloat(type.height), length: 0.5, chamferRadius: 0.05)
            box.firstMaterial = materials.dangerRedNeon()
            node.geometry = box
        }

        return node
    }

    /// Attaches a kinematic physics body configured for the given obstacle type.
    private func configurePhysics(on node: SCNNode, for type: ObstacleType) {
        let shape: SCNPhysicsShape

        if !node.childNodes.isEmpty && node.geometry == nil {
            // Compound shape from child geometries
            shape = SCNPhysicsShape(node: node, options: [
                .type: SCNPhysicsShape.ShapeType.concavePolyhedron
            ])
        } else if let geometry = node.geometry {
            shape = SCNPhysicsShape(geometry: geometry, options: nil)
        } else {
            // Fallback bounding box
            let fallback = SCNBox(width: 2.0, height: CGFloat(type.height), length: 0.5, chamferRadius: 0)
            shape = SCNPhysicsShape(geometry: fallback, options: nil)
        }

        let body = SCNPhysicsBody(type: type.physicsBodyType, shape: shape)
        body.isAffectedByGravity = false
        body.categoryBitMask = type.categoryBitMask
        body.collisionBitMask = type.collisionBitMask
        body.contactTestBitMask = type.contactTestBitMask

        node.physicsBody = body
    }

    /// Extracts the `ObstacleType` from a node's name by matching the prefix.
    private func obstacleType(from node: SCNNode) -> ObstacleType? {
        guard let name = node.name else { return nil }
        return ObstacleType.allCases.first { name.hasPrefix($0.nodeNamePrefix) }
    }
}

