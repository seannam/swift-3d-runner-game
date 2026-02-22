import SceneKit

// MARK: - CollectiblePool

/// Generic object pool for collectible `SCNNode` instances.
///
/// Mirrors the design of `ObstaclePool` but tuned for collectible items.
/// Nodes are built lazily via `AssetFactory.shared` when it becomes
/// available, or on-demand using placeholder geometry as a fallback.
///
/// Usage:
/// 1. Call `preload()` once during scene setup to warm the pool.
/// 2. Call `get(type:)` to retrieve a ready-to-place node.
/// 3. Call `returnToPool(_:)` when the collectible is picked up or scrolls off.
/// 4. Call `returnAll()` at the end of a run to reclaim everything.
final class CollectiblePool {

    // MARK: - Storage

    /// Nodes available for reuse, keyed by collectible type.
    private var available: [CollectibleType: [SCNNode]] = [:]

    /// All nodes currently placed in the scene.
    private var inUse: [SCNNode] = []

    /// How many nodes to pre-create per collectible type.
    private let poolSize: Int

    /// Running counter per type for unique node naming.
    private var counters: [CollectibleType: Int] = [:]

    // MARK: - Initialization

    /// Creates a new collectible pool.
    /// - Parameter poolSize: Total pre-allocated nodes spread across all
    ///   collectible types. Defaults to `GameConfig.Pool.collectiblePoolSize`.
    init(poolSize: Int = GameConfig.Pool.collectiblePoolSize) {
        self.poolSize = poolSize
        for type in CollectibleType.allCases {
            available[type] = []
            counters[type] = 0
        }
    }

    // MARK: - Public API

    /// Retrieves a node for the given collectible type from the pool.
    /// If no nodes are available, a new one is created on demand.
    /// The returned node is un-hidden and ready to be added to the scene.
    func get(type: CollectibleType) -> SCNNode {
        let node: SCNNode

        if var bucket = available[type], !bucket.isEmpty {
            node = bucket.removeLast()
            available[type] = bucket
        } else {
            node = createNode(for: type)
        }

        node.isHidden = false
        node.opacity = 1.0
        inUse.append(node)
        return node
    }

    /// Returns a single node back to the pool for future reuse.
    /// The node is hidden, stripped of actions, and removed from its parent.
    func returnToPool(_ node: SCNNode) {
        node.removeAllActions()
        node.removeFromParentNode()
        node.isHidden = true
        node.opacity = 1.0
        node.position = SCNVector3Zero
        node.eulerAngles = SCNVector3Zero
        node.scale = SCNVector3(1, 1, 1)

        inUse.removeAll { $0 === node }

        if let type = collectibleType(from: node) {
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

    /// Pre-creates nodes to fill the pool. Coins get a larger share since
    /// they spawn far more frequently than power-ups.
    /// Call once during scene setup to avoid allocation hitches mid-run.
    func preload() {
        let typeCount = CollectibleType.allCases.count
        guard typeCount > 0 else { return }

        for type in CollectibleType.allCases {
            // Coins get roughly half the pool; other types split the rest
            let perType: Int
            if type == .coin {
                perType = poolSize / 2
            } else {
                let remaining = poolSize - (poolSize / 2)
                perType = max(remaining / (typeCount - 1), 2)
            }

            let currentCount = available[type]?.count ?? 0
            let needed = max(perType - currentCount, 0)

            for _ in 0..<needed {
                let node = createNode(for: type)
                node.isHidden = true
                available[type, default: []].append(node)
            }
        }

        logDebug(
            "CollectiblePool preloaded: \(available.values.map(\.count).reduce(0, +)) nodes",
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

    /// Builds a new collectible node for the given type using AssetFactory if
    /// available, otherwise falls back to placeholder geometry.
    private func createNode(for type: CollectibleType) -> SCNNode {
        let index = counters[type, default: 0]
        counters[type] = index + 1

        let node: SCNNode

        let factory = AssetFactory.shared
        let factoryNode = factory.getCollectible(type: type)
        if factoryNode.childNodes.isEmpty && factoryNode.geometry == nil {
            node = makePlaceholderNode(for: type)
        } else {
            node = factoryNode
        }

        node.name = "\(type.nodeNamePrefix)_\(index)"

        // Attach physics body
        configurePhysics(on: node, for: type)

        // Add idle animation (spin + bob)
        addIdleAnimation(to: node, for: type)

        return node
    }

    /// Creates a simple placeholder node when AssetFactory is not yet ready.
    private func makePlaceholderNode(for type: CollectibleType) -> SCNNode {
        let node = SCNNode()
        let materials = MaterialLibrary.shared

        switch type {
        case .coin:
            let cylinder = SCNCylinder(radius: 0.3, height: 0.06)
            cylinder.radialSegmentCount = 24
            cylinder.firstMaterial = materials.metalMaterial(
                color: UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0),
                roughness: 0.2
            )
            node.geometry = cylinder
            node.eulerAngles = SCNVector3(Float.pi / 2, 0, 0)

        case .gem:
            let diamond = SCNSphere(radius: 0.25)
            diamond.segmentCount = 8 // low-poly gem look
            diamond.firstMaterial = materials.glassMaterial(
                color: UIColor(red: 0.0, green: 0.8, blue: 1.0, alpha: 1.0),
                transparency: 0.4
            )
            node.geometry = diamond

        case .magnetPowerUp:
            let box = SCNBox(width: 0.4, height: 0.4, length: 0.4, chamferRadius: 0.08)
            box.firstMaterial = materials.neonMaterial(
                color: UIColor(red: 0.3, green: 0.3, blue: 1.0, alpha: 1.0),
                intensity: 2.0
            )
            node.geometry = box

        case .shieldPowerUp:
            let sphere = SCNSphere(radius: 0.3)
            sphere.segmentCount = 24
            sphere.firstMaterial = materials.glassMaterial(
                color: UIColor(red: 0.0, green: 0.6, blue: 1.0, alpha: 1.0),
                transparency: 0.3
            )
            node.geometry = sphere

        case .doubleScorePowerUp:
            let box = SCNBox(width: 0.4, height: 0.4, length: 0.4, chamferRadius: 0.08)
            box.firstMaterial = materials.neonMaterial(
                color: UIColor(red: 1.0, green: 1.0, blue: 0.0, alpha: 1.0),
                intensity: 2.5
            )
            node.geometry = box

        case .speedBoostPowerUp:
            let cone = SCNCone(topRadius: 0.0, bottomRadius: 0.25, height: 0.5)
            cone.radialSegmentCount = 16
            cone.firstMaterial = materials.neonMaterial(
                color: UIColor(red: 0.0, green: 1.0, blue: 0.3, alpha: 1.0),
                intensity: 2.0
            )
            node.geometry = cone

        case .mysteryBox:
            let box = SCNBox(width: 0.5, height: 0.5, length: 0.5, chamferRadius: 0.05)
            box.firstMaterial = materials.purpleNeon()
            node.geometry = box
        }

        return node
    }

    /// Attaches a kinematic physics body configured for the given collectible type.
    private func configurePhysics(on node: SCNNode, for type: CollectibleType) {
        let sphere = SCNSphere(radius: CGFloat(type.collectRadius))
        let shape = SCNPhysicsShape(geometry: sphere, options: nil)

        let body = SCNPhysicsBody(type: .kinematic, shape: shape)
        body.isAffectedByGravity = false
        body.categoryBitMask = type.categoryBitMask
        body.collisionBitMask = PhysicsCategory.none
        body.contactTestBitMask = type.contactTestBitMask

        node.physicsBody = body
    }

    /// Adds a gentle spin and vertical bob so collectibles feel alive.
    private func addIdleAnimation(to node: SCNNode, for type: CollectibleType) {
        // Y-axis spin
        let spinDuration: TimeInterval = type.isPowerUp ? 1.5 : 2.0
        let spin = SCNAction.rotateBy(x: 0, y: .pi * 2, z: 0, duration: spinDuration)
        let spinForever = SCNAction.repeatForever(spin)
        node.runAction(spinForever, forKey: "collectibleSpin")

        // Gentle vertical bob
        let bobHeight: CGFloat = type.isPowerUp ? 0.15 : 0.1
        let bobUp = SCNAction.moveBy(x: 0, y: bobHeight, z: 0, duration: 0.6)
        bobUp.timingMode = .easeInEaseOut
        let bobDown = SCNAction.moveBy(x: 0, y: -bobHeight, z: 0, duration: 0.6)
        bobDown.timingMode = .easeInEaseOut
        let bob = SCNAction.sequence([bobUp, bobDown])
        let bobForever = SCNAction.repeatForever(bob)
        node.runAction(bobForever, forKey: "collectibleBob")
    }

    /// Extracts the `CollectibleType` from a node's name by matching the prefix.
    private func collectibleType(from node: SCNNode) -> CollectibleType? {
        guard let name = node.name else { return nil }
        return CollectibleType.allCases.first { name.hasPrefix($0.nodeNamePrefix) }
    }
}
