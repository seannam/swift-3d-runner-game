import SceneKit
import UIKit

// MARK: - GameScene

/// Sets up and manages the SceneKit scene graph, including container nodes,
/// lighting, fog, and physics world configuration.
///
/// The scene hierarchy:
/// ```
/// rootNode
///   +-- environmentNode   (skybox, ambient elements)
///   +-- worldNode          (corridor chunks, obstacles, collectibles -- moves toward player)
///   +-- playerNode slot    (added by GameEngine)
///   +-- camera slot        (added by GameEngine)
///   +-- uiNode             (reserved for 3D UI overlays)
/// ```
final class GameScene {

    // MARK: - Scene

    let scene: SCNScene
    let rootNode: SCNNode

    // MARK: - Container Nodes

    let worldNode: SCNNode
    let playerNode: SCNNode
    let environmentNode: SCNNode
    let uiNode: SCNNode

    // MARK: - Lighting

    private var ambientLightNode: SCNNode!
    private var directionalLightNode: SCNNode!
    private var playerSpotlightNode: SCNNode!

    // MARK: - Initialization

    init() {
        scene = SCNScene()
        rootNode = scene.rootNode

        worldNode = SCNNode()
        worldNode.name = "world"

        playerNode = SCNNode()
        playerNode.name = "playerContainer"

        environmentNode = SCNNode()
        environmentNode.name = "environment"

        uiNode = SCNNode()
        uiNode.name = "ui"
    }

    // MARK: - Setup

    /// Performs full scene setup: adds container nodes, configures lighting,
    /// sets background/fog, and prepares the physics world.
    func setup() {
        // Add container nodes to root.
        rootNode.addChildNode(environmentNode)
        rootNode.addChildNode(worldNode)
        rootNode.addChildNode(playerNode)
        rootNode.addChildNode(uiNode)

        setupLighting()
        setupBackground()
        setupFog()
        setupPhysicsWorld()

        logInfo("GameScene setup complete.", category: .rendering)
    }

    // MARK: - Mode Configuration

    /// Configures the scene for active gameplay: full brightness, normal
    /// speed physics, and fog enabled.
    func setupForGameplay() {
        ambientLightNode?.light?.intensity = 200
        directionalLightNode?.light?.intensity = 600
        playerSpotlightNode?.light?.intensity = 400
        scene.physicsWorld.speed = 1.0
        setFogEnabled(true)
    }

    /// Configures the scene for the menu background: dimmer lighting,
    /// slower physics (if anything is animating), and softer atmosphere.
    func setupForMenu() {
        ambientLightNode?.light?.intensity = 120
        directionalLightNode?.light?.intensity = 350
        playerSpotlightNode?.light?.intensity = 200
        scene.physicsWorld.speed = 0.5
        setFogEnabled(true)
    }

    // MARK: - World Node Management

    /// Adds a child node to the world container (used for corridor chunks,
    /// obstacles, and collectibles).
    func addToWorld(_ node: SCNNode) {
        worldNode.addChildNode(node)
    }

    /// Removes a child node from the world container.
    func removeFromWorld(_ node: SCNNode) {
        if node.parent === worldNode {
            node.removeFromParentNode()
        }
    }

    // MARK: - Fog

    /// Enables or disables distance fog. When enabled, fog starts far down
    /// the corridor and fades objects into the background color, reinforcing
    /// depth and hiding pop-in.
    func setFogEnabled(_ enabled: Bool) {
        if enabled {
            scene.fogStartDistance = 150
            scene.fogEndDistance = 250
            scene.fogDensityExponent = 1.5
            scene.fogColor = UIColor(red: 0.01, green: 0.01, blue: 0.05, alpha: 1.0)
        } else {
            scene.fogStartDistance = 0
            scene.fogEndDistance = 0
        }
    }

    // MARK: - Cleanup

    /// Removes all children from every container node and resets scene
    /// properties. Call before setting up a fresh run or when deallocating.
    func cleanup() {
        worldNode.removeAllChildNodes()
        playerNode.removeAllChildNodes()
        environmentNode.removeAllChildNodes()
        uiNode.removeAllChildNodes()

        // Remove lighting nodes (they are direct rootNode children).
        ambientLightNode?.removeFromParentNode()
        directionalLightNode?.removeFromParentNode()
        playerSpotlightNode?.removeFromParentNode()

        ambientLightNode = nil
        directionalLightNode = nil
        playerSpotlightNode = nil

        logDebug("GameScene cleaned up.", category: .rendering)
    }

    // MARK: - Private Setup Helpers

    private func setupLighting() {
        // Ambient light: provides a base fill so nothing is pure black.
        let ambientLight = SCNLight()
        ambientLight.type = .ambient
        ambientLight.color = UIColor(red: 0.08, green: 0.08, blue: 0.15, alpha: 1.0)
        ambientLight.intensity = 200

        ambientLightNode = SCNNode()
        ambientLightNode.name = "ambientLight"
        ambientLightNode.light = ambientLight
        rootNode.addChildNode(ambientLightNode)

        // Directional light: simulates overhead corridor lighting, casts shadows.
        let directionalLight = SCNLight()
        directionalLight.type = .directional
        directionalLight.color = UIColor(red: 0.85, green: 0.9, blue: 1.0, alpha: 1.0)
        directionalLight.intensity = 600
        directionalLight.castsShadow = true
        directionalLight.shadowMode = .deferred
        directionalLight.shadowColor = UIColor(white: 0.0, alpha: 0.5)
        directionalLight.shadowMapSize = CGSize(width: 2048, height: 2048)
        directionalLight.shadowRadius = 3.0
        directionalLight.shadowSampleCount = 4
        directionalLight.automaticallyAdjustsShadowProjection = true
        directionalLight.maximumShadowDistance = 100
        directionalLight.shadowCascadeCount = 2

        directionalLightNode = SCNNode()
        directionalLightNode.name = "directionalLight"
        directionalLightNode.light = directionalLight
        // Point down and slightly forward to cast shadows behind objects.
        directionalLightNode.eulerAngles = SCNVector3(
            -Float.pi * 0.35,  // pitch down
            Float.pi * 0.1,    // slight yaw
            0
        )
        rootNode.addChildNode(directionalLightNode)

        // Player spotlight: cyan-tinted light that follows the player from above,
        // highlighting the character against the dark corridor.
        let spotlight = SCNLight()
        spotlight.type = .spot
        spotlight.color = UIColor(red: 0.6, green: 0.9, blue: 1.0, alpha: 1.0)
        spotlight.intensity = 400
        spotlight.castsShadow = false
        spotlight.spotInnerAngle = 20
        spotlight.spotOuterAngle = 50
        spotlight.attenuationStartDistance = 5
        spotlight.attenuationEndDistance = 20
        spotlight.attenuationFalloffExponent = 2

        playerSpotlightNode = SCNNode()
        playerSpotlightNode.name = "playerSpotlight"
        playerSpotlightNode.light = spotlight
        // Position above the player origin, looking down.
        playerSpotlightNode.position = SCNVector3(0, 8, 2)
        playerSpotlightNode.eulerAngles = SCNVector3(-Float.pi * 0.45, 0, 0)
        rootNode.addChildNode(playerSpotlightNode)
    }

    private func setupBackground() {
        // Very dark blue-black to match the sci-fi corridor theme.
        scene.background.contents = UIColor(
            red: 0.01,
            green: 0.01,
            blue: 0.04,
            alpha: 1.0
        )
    }

    private func setupFog() {
        setFogEnabled(true)
    }

    private func setupPhysicsWorld() {
        // Stronger gravity than default (-9.8) for snappier jumps.
        scene.physicsWorld.gravity = SCNVector3(0, -20, 0)
        scene.physicsWorld.speed = 1.0
        // Continuous collision detection threshold for fast-moving objects.
        scene.physicsWorld.timeStep = 1.0 / 120.0
    }
}
