import SceneKit
import UIKit

// MARK: - AssetFactory

/// Central facade singleton that coordinates all procedural asset builders.
/// Provides caching via prototype nodes and returns clones for performance.
final class AssetFactory {

    static let shared = AssetFactory()

    // MARK: - Builder References

    let materialLibrary = MaterialLibrary.shared
    let characterBuilder = CharacterBuilder()
    let environmentBuilder = EnvironmentBuilder()
    let obstacleBuilder = ObstacleBuilder()
    let collectibleBuilder = CollectibleBuilder()
    let particleFactory = ParticleFactory()
    let skinManager = SkinManager.shared

    // MARK: - Prototype Caches

    private var obstaclePrototypes: [ObstacleType: SCNNode] = [:]
    private var collectiblePrototypes: [CollectibleType: SCNNode] = [:]
    private var characterPrototypes: [String: SCNNode] = [:]
    private var corridorPrototype: SCNNode?
    private var startPlatformPrototype: SCNNode?
    private var skyboxPrototype: SCNNode?

    private let cacheQueue = DispatchQueue(label: "com.spacerunner.assetfactory.cache", attributes: .concurrent)

    private init() {}

    // MARK: - Preloading

    /// Pre-creates commonly used assets and stores them as prototypes for fast cloning.
    /// Call this during app launch or loading screen.
    func preloadAssets() {
        // Preload all obstacle prototypes
        for type in ObstacleType.allCases {
            let node = buildObstaclePrototype(type: type)
            cacheQueue.async(flags: .barrier) {
                self.obstaclePrototypes[type] = node
            }
        }

        // Preload all collectible prototypes
        for type in CollectibleType.allCases {
            let node = buildCollectiblePrototype(type: type)
            cacheQueue.async(flags: .barrier) {
                self.collectiblePrototypes[type] = node
            }
        }

        // Preload default character
        let defaultChar = characterBuilder.buildCharacter(skinId: "default")
        cacheQueue.async(flags: .barrier) {
            self.characterPrototypes["default"] = defaultChar
        }

        // Preload corridor chunk
        let corridor = environmentBuilder.buildCorridorChunk(length: 50.0)
        cacheQueue.async(flags: .barrier) {
            self.corridorPrototype = corridor
        }

        // Preload start platform
        let start = environmentBuilder.buildStartPlatform()
        cacheQueue.async(flags: .barrier) {
            self.startPlatformPrototype = start
        }

        // Preload skybox
        let sky = environmentBuilder.buildSkybox()
        cacheQueue.async(flags: .barrier) {
            self.skyboxPrototype = sky
        }
    }

    // MARK: - Obstacle Access

    /// Returns a cloned obstacle node of the given type.
    func getObstacle(type: ObstacleType) -> SCNNode {
        var prototype: SCNNode?
        cacheQueue.sync {
            prototype = obstaclePrototypes[type]
        }

        if let proto = prototype {
            return cloneNode(proto)
        }

        // Build on demand if not preloaded
        let node = buildObstaclePrototype(type: type)
        cacheQueue.async(flags: .barrier) {
            self.obstaclePrototypes[type] = node
        }
        return cloneNode(node)
    }

    // MARK: - Collectible Access

    /// Returns a cloned collectible node of the given type.
    func getCollectible(type: CollectibleType) -> SCNNode {
        var prototype: SCNNode?
        cacheQueue.sync {
            prototype = collectiblePrototypes[type]
        }

        if let proto = prototype {
            return cloneNode(proto)
        }

        // Build on demand if not preloaded
        let node = buildCollectiblePrototype(type: type)
        cacheQueue.async(flags: .barrier) {
            self.collectiblePrototypes[type] = node
        }
        return cloneNode(node)
    }

    // MARK: - Character Access

    /// Returns a character node with the given skin.
    /// Characters are not flattened to preserve named child nodes for animation.
    func getCharacter(skin: String = "default") -> SCNNode {
        var prototype: SCNNode?
        cacheQueue.sync {
            prototype = characterPrototypes[skin]
        }

        if let proto = prototype {
            return proto.clone()
        }

        // Build on demand
        let node = characterBuilder.buildCharacter(skinId: skin)
        cacheQueue.async(flags: .barrier) {
            self.characterPrototypes[skin] = node
        }
        return node.clone()
    }

    // MARK: - Environment Access

    /// Returns a cloned corridor chunk (50 units long).
    func getCorridorChunk() -> SCNNode {
        var prototype: SCNNode?
        cacheQueue.sync {
            prototype = corridorPrototype
        }

        if let proto = prototype {
            return cloneNode(proto)
        }

        let node = environmentBuilder.buildCorridorChunk(length: 50.0)
        cacheQueue.async(flags: .barrier) {
            self.corridorPrototype = node
        }
        return cloneNode(node)
    }

    /// Returns a cloned start platform.
    func getStartPlatform() -> SCNNode {
        var prototype: SCNNode?
        cacheQueue.sync {
            prototype = startPlatformPrototype
        }

        if let proto = prototype {
            return cloneNode(proto)
        }

        let node = environmentBuilder.buildStartPlatform()
        cacheQueue.async(flags: .barrier) {
            self.startPlatformPrototype = node
        }
        return cloneNode(node)
    }

    /// Returns the skybox node. Only one instance needed (not cloned, just returned).
    func getSkybox() -> SCNNode {
        var prototype: SCNNode?
        cacheQueue.sync {
            prototype = skyboxPrototype
        }

        if let proto = prototype {
            return proto.clone()
        }

        let node = environmentBuilder.buildSkybox()
        cacheQueue.async(flags: .barrier) {
            self.skyboxPrototype = node
        }
        return node.clone()
    }

    // MARK: - Particle Access (Convenience)

    func getCoinCollectParticles() -> SCNParticleSystem {
        return particleFactory.coinCollectParticles()
    }

    func getGemCollectParticles() -> SCNParticleSystem {
        return particleFactory.gemCollectParticles()
    }

    func getDeathParticles() -> SCNParticleSystem {
        return particleFactory.deathParticles()
    }

    func getShieldParticles() -> SCNParticleSystem {
        return particleFactory.shieldParticles()
    }

    func getSpeedTrailParticles() -> SCNParticleSystem {
        return particleFactory.speedTrailParticles()
    }

    func getJetpackParticles() -> SCNParticleSystem {
        return particleFactory.jetpackParticles()
    }

    func getPowerUpActivateParticles(color: UIColor) -> SCNParticleSystem {
        return particleFactory.powerUpActivateParticles(color: color)
    }

    func getLaserParticles() -> SCNParticleSystem {
        return particleFactory.laserParticles()
    }

    // MARK: - Skin Preview Access

    func getSkinPreview(id: String) -> SCNNode {
        return skinManager.buildSkinPreview(id: id)
    }

    // MARK: - Private Helpers

    /// Builds the prototype node for a given obstacle type.
    private func buildObstaclePrototype(type: ObstacleType) -> SCNNode {
        switch type {
        case .barrier:
            return obstacleBuilder.buildBarrier()
        case .lowBarrier:
            return obstacleBuilder.buildLowBarrier()
        case .wall:
            return obstacleBuilder.buildWall(lanes: 1)
        case .laserGate:
            return obstacleBuilder.buildLaserGate()
        case .movingObstacle:
            return obstacleBuilder.buildMovingObstacle()
        case .gap:
            return obstacleBuilder.buildGap()
        case .doubleBarrier:
            return obstacleBuilder.buildDoubleBarrier()
        }
    }

    /// Builds the prototype node for a given collectible type.
    private func buildCollectiblePrototype(type: CollectibleType) -> SCNNode {
        switch type {
        case .coin:
            return collectibleBuilder.buildCoin()
        case .gem:
            return collectibleBuilder.buildGem()
        case .magnetPowerUp:
            return collectibleBuilder.buildMagnetPowerUp()
        case .shieldPowerUp:
            return collectibleBuilder.buildShieldPowerUp()
        case .doubleScorePowerUp:
            return collectibleBuilder.buildDoubleScorePowerUp()
        case .speedBoostPowerUp:
            return collectibleBuilder.buildSpeedBoostPowerUp()
        case .mysteryBox:
            return collectibleBuilder.buildMysteryBox()
        }
    }

    /// Clones a node. Uses recursive clone to preserve child structure and actions.
    /// For environment chunks (which are mostly static geometry), uses flattenedClone for performance.
    private func cloneNode(_ prototype: SCNNode) -> SCNNode {
        return prototype.clone()
    }

    /// Clears all cached prototypes. Useful for memory pressure situations.
    func clearCache() {
        cacheQueue.async(flags: .barrier) {
            self.obstaclePrototypes.removeAll()
            self.collectiblePrototypes.removeAll()
            self.characterPrototypes.removeAll()
            self.corridorPrototype = nil
            self.startPlatformPrototype = nil
            self.skyboxPrototype = nil
        }
    }

    /// Returns the number of currently cached prototypes.
    var cachedPrototypeCount: Int {
        var count = 0
        cacheQueue.sync {
            count = obstaclePrototypes.count
                + collectiblePrototypes.count
                + characterPrototypes.count
                + (corridorPrototype != nil ? 1 : 0)
                + (startPlatformPrototype != nil ? 1 : 0)
                + (skyboxPrototype != nil ? 1 : 0)
        }
        return count
    }
}
