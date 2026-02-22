import SceneKit
import AVFoundation

// MARK: - Player Controller

/// Central player controller that coordinates input handling, animation,
/// physics, and visual state for the player character.
final class PlayerController: InputHandlerDelegate {

    // MARK: - Properties

    let playerNode: SCNNode
    let inputHandler: InputHandler
    let animator: PlayerAnimator

    /// Current lane as an index: 0 = left, 1 = center, 2 = right.
    private(set) var currentLane: Int = 1

    var isAlive: Bool = true
    var isInvincible: Bool = false

    private var invincibilityTimer: TimeInterval = 0

    /// Weak reference to the shared game state for synchronization.
    weak var gameState: GameState?

    // MARK: - Visual Effect Nodes

    private var shieldNode: SCNNode?
    private var speedTrailNode: SCNNode?

    // MARK: - Initialization

    init() {
        // Build the player character using AssetFactory for cached cloning.
        playerNode = AssetFactory.shared.getCharacter(skin: "default")
        playerNode.name = "player"
        playerNode.position = SCNVector3(
            Lane.center.xPosition,
            0,
            0
        )

        inputHandler = InputHandler()
        animator = PlayerAnimator()
        animator.setup(playerNode: playerNode)

        inputHandler.delegate = self

        setupPhysicsBody()

        logInfo("PlayerController initialized.", category: .gameplay)
    }

    // MARK: - InputHandlerDelegate

    func didReceiveInput(_ action: InputAction) {
        guard isAlive, gameState?.phase == .playing else { return }

        switch action {
        case .swipeLeft:
            moveToLane(currentLane - 1)

        case .swipeRight:
            moveToLane(currentLane + 1)

        case .swipeUp:
            jump()

        case .swipeDown:
            slide()

        case .tap:
            // Tap can be used for context-sensitive actions in the future.
            break
        }
    }

    // MARK: - Lane Movement

    /// Moves the player to the specified lane index if it is within bounds.
    func moveToLane(_ laneIndex: Int) {
        guard laneIndex >= 0, laneIndex < GameConfig.Lanes.count else { return }
        guard laneIndex != currentLane else { return }

        currentLane = laneIndex

        let targetX = GameConfig.Lanes.positions[laneIndex]
        animator.playLaneChange(to: targetX)

        // Sync with game state.
        gameState?.currentLane = laneIndex

        HapticsManager.shared.playLaneChange()
        playSFX(SoundSynthesizer.menuSelectSound())

        logDebug("Lane changed to index \(laneIndex) (x: \(targetX)).", category: .gameplay)
    }

    // MARK: - Jump

    /// Triggers a jump if the player is grounded (not already jumping).
    func jump() {
        guard !animator.isJumping else { return }

        // Cancel slide if active.
        if animator.isSliding {
            playerNode.removeAction(forKey: "slide")
        }

        animator.playJumpAnimation()
        gameState?.isJumping = true

        HapticsManager.shared.playJump()
        playSFX(SoundSynthesizer.jumpSound())

        // Reset the isJumping flag on game state after the jump completes.
        let jumpDuration = GameConfig.Player.jumpDuration
        DispatchQueue.main.asyncAfter(deadline: .now() + jumpDuration) { [weak self] in
            self?.gameState?.isJumping = false
        }

        logDebug("Player jumped.", category: .gameplay)
    }

    // MARK: - Slide

    /// Triggers a slide if the player is not jumping.
    func slide() {
        guard !animator.isJumping, !animator.isSliding else { return }

        animator.playSlideAnimation()
        gameState?.isSliding = true

        HapticsManager.shared.playSlide()
        playSFX(SoundSynthesizer.slideSound())

        // Reset the isSliding flag on game state after the slide completes.
        let slideDuration = GameConfig.Player.slideDuration
        DispatchQueue.main.asyncAfter(deadline: .now() + slideDuration) { [weak self] in
            self?.gameState?.isSliding = false
        }

        logDebug("Player slid.", category: .gameplay)
    }

    // MARK: - Death & Revive

    /// Handles player death: plays death animation and updates state.
    func die() {
        guard isAlive else { return }
        isAlive = false

        inputHandler.setEnabled(false)
        gameState?.phase = .gameOver
        gameState?.deathCount += 1

        animator.playDeathAnimation { [weak self] in
            logInfo("Death animation completed.", category: .gameplay)
            // The game coordinator/scene will handle showing the game over UI.
            _ = self
        }

        HapticsManager.shared.playDeath()
        playSFX(SoundSynthesizer.deathSound())

        logInfo("Player died.", category: .gameplay)
    }

    /// Revives the player at the center lane with invincibility frames.
    func revive() {
        isAlive = true
        isInvincible = true
        invincibilityTimer = GameConfig.Player.invincibilityDuration

        // Reset to center lane.
        currentLane = 1
        let centerX = GameConfig.Lanes.positions[1]
        playerNode.position = SCNVector3(centerX, 0, 0)
        playerNode.eulerAngles = SCNVector3(0, 0, 0)
        playerNode.scale = SCNVector3(1, 1, 1)
        playerNode.opacity = 1.0

        animator.playReviveAnimation(duration: GameConfig.Player.invincibilityDuration)
        inputHandler.setEnabled(true)

        // Sync game state.
        gameState?.currentLane = 1
        gameState?.isInvincible = true
        gameState?.isJumping = false
        gameState?.isSliding = false
        gameState?.hasRevived = true
        gameState?.phase = .playing

        HapticsManager.shared.playPowerUp()

        logInfo("Player revived with \(GameConfig.Player.invincibilityDuration)s invincibility.", category: .gameplay)
    }

    /// Full reset for starting a new game.
    func reset() {
        isAlive = true
        isInvincible = false
        invincibilityTimer = 0
        currentLane = 1

        // Reset node transform.
        let centerX = GameConfig.Lanes.positions[1]
        playerNode.position = SCNVector3(centerX, 0, 0)
        playerNode.eulerAngles = SCNVector3(0, 0, 0)
        playerNode.scale = SCNVector3(1, 1, 1)
        playerNode.opacity = 1.0

        // Reset animations.
        animator.resetAll()

        // Remove visual effects.
        deactivateShieldVisual()
        deactivateSpeedVisual()

        // Reset physics body.
        setupPhysicsBody()

        inputHandler.setEnabled(false)

        logDebug("PlayerController fully reset.", category: .gameplay)
    }

    // MARK: - Per-Frame Update

    /// Called each frame to update invincibility timer and continuous state.
    func update(deltaTime: TimeInterval) {
        guard isAlive else { return }

        // Tick down invincibility.
        if isInvincible {
            invincibilityTimer -= deltaTime
            if invincibilityTimer <= 0 {
                isInvincible = false
                invincibilityTimer = 0
                gameState?.isInvincible = false
                playerNode.opacity = 1.0
                logDebug("Invincibility expired.", category: .gameplay)
            }
        }
    }

    // MARK: - Physics Body

    /// Configures a capsule physics body for the player with appropriate
    /// category and contact test bitmasks.
    func setupPhysicsBody() {
        let capsuleRadius: CGFloat = 0.3
        let capsuleHeight: CGFloat = 1.6

        let shape = SCNPhysicsShape(
            geometry: SCNCapsule(capRadius: capsuleRadius, height: capsuleHeight),
            options: nil
        )

        let physicsBody = SCNPhysicsBody(type: .kinematic, shape: shape)
        physicsBody.categoryBitMask = PhysicsCategory.player
        physicsBody.contactTestBitMask = PhysicsCategory.playerContact
        physicsBody.collisionBitMask = PhysicsCategory.ground

        playerNode.physicsBody = physicsBody
    }

    // MARK: - Shield Visual

    /// Adds a translucent shield bubble around the player.
    func activateShieldVisual() {
        guard shieldNode == nil else { return }

        let sphere = SCNSphere(radius: 1.2)
        sphere.segmentCount = 32
        sphere.firstMaterial = MaterialLibrary.shared.glassMaterial(
            color: Constants.Colors.neonCyan,
            transparency: 0.2
        )
        sphere.firstMaterial?.emission.contents = Constants.Colors.neonCyan
        sphere.firstMaterial?.emission.intensity = 1.5

        let node = SCNNode(geometry: sphere)
        node.name = "shieldBubble"
        node.position = SCNVector3(0, 0.9, 0)
        node.opacity = 0.6

        // Gentle pulsing.
        node.pulseAnimation(scale: 1.08, duration: 1.2)

        playerNode.addChildNode(node)
        shieldNode = node

        logDebug("Shield visual activated.", category: .gameplay)
    }

    /// Removes the shield bubble from the player.
    func deactivateShieldVisual() {
        shieldNode?.removeAllActions()
        shieldNode?.removeFromParentNode()
        shieldNode = nil
    }

    // MARK: - Speed Visual

    /// Adds a speed trail particle effect behind the player.
    func activateSpeedVisual() {
        guard speedTrailNode == nil else { return }

        // Build a simple particle-based speed trail.
        let particleSystem = SCNParticleSystem()
        particleSystem.particleColor = Constants.Colors.neonOrange
        particleSystem.particleColorVariation = SCNVector4(0, 0.2, 0.3, 0)
        particleSystem.particleSize = 0.15
        particleSystem.particleSizeVariation = 0.05
        particleSystem.birthRate = 80
        particleSystem.particleLifeSpan = 0.3
        particleSystem.particleLifeSpanVariation = 0.1
        particleSystem.emitterShape = SCNSphere(radius: 0.2)
        particleSystem.spreadingAngle = 15
        particleSystem.emittingDirection = SCNVector3(0, 0, 1)
        particleSystem.speedFactor = 3.0
        particleSystem.particleVelocity = 5.0
        particleSystem.blendMode = .additive
        particleSystem.isLightingEnabled = false

        let trailNode = SCNNode()
        trailNode.name = "speedTrail"
        trailNode.position = SCNVector3(0, 0.5, 0.4)
        trailNode.addParticleSystem(particleSystem)

        playerNode.addChildNode(trailNode)
        speedTrailNode = trailNode

        logDebug("Speed visual activated.", category: .gameplay)
    }

    /// Removes the speed trail particle effect.
    func deactivateSpeedVisual() {
        speedTrailNode?.removeAllParticleSystems()
        speedTrailNode?.removeFromParentNode()
        speedTrailNode = nil
    }

    // MARK: - Skin

    /// Rebuilds the player character with a different skin.
    func applySkin(_ skinId: String) {
        let newCharacter = AssetFactory.shared.getCharacter(skin: skinId)

        // Remove existing child nodes (the character parts).
        playerNode.removeAllChildNodes()

        // Add new character children to the existing playerNode.
        for child in newCharacter.childNodes {
            child.removeFromParentNode()
            playerNode.addChildNode(child)
        }

        // Re-bind the animator to pick up new child nodes.
        animator.setup(playerNode: playerNode)
    }

    // MARK: - Audio Helpers

    private func playSFX(_ buffer: AVFoundation.AVAudioPCMBuffer?) {
        guard let buffer = buffer else { return }
        AudioEngine.shared.playBuffer(buffer, loop: false, volume: 0.5, isMusic: false)
    }
}
