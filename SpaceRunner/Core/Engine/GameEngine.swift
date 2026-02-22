import SceneKit
import AVFoundation
import Combine
import Observation

// MARK: - GameEngine

/// Central game engine that coordinates all sub-systems: scene management,
/// player control, world generation, difficulty scaling, camera, physics,
/// power-ups, audio, and haptics.
///
/// The engine exposes `@Observable` state so SwiftUI views can react to
/// changes (score, phase, power-ups, etc.) without manual binding.
@Observable
final class GameEngine: CollisionHandlerDelegate {

    // MARK: - Sub-systems

    let gameScene: GameScene
    let gameState: GameState
    let playerController: PlayerController
    let worldGenerator: WorldGenerator
    let difficultyManager: DifficultyManager
    let cameraController: CameraController
    let collisionHandler: CollisionHandler
    let powerUpManager: PowerUpManager

    // MARK: - Services

    private let audioEngine = AudioEngine.shared
    private let hapticsManager = HapticsManager.shared
    private let dataStore = PlayerDataStore.shared
    private let particleFactory = ParticleFactory()

    // MARK: - State

    var isInitialized: Bool = false

    // MARK: - Initialization

    init() {
        gameScene = GameScene()
        gameState = GameState()
        playerController = PlayerController()
        worldGenerator = WorldGenerator()
        difficultyManager = DifficultyManager()
        cameraController = CameraController()
        collisionHandler = CollisionHandler()
        powerUpManager = PowerUpManager(
            playerController: playerController,
            gameState: gameState
        )

        // Wire up delegates.
        collisionHandler.delegate = self
        playerController.gameState = gameState
        worldGenerator.gameState = gameState
    }

    // MARK: - Scene Initialization

    /// Performs one-time setup of the scene graph, adding the player and
    /// camera nodes and initializing the world generator.
    func initialize() {
        guard !isInitialized else { return }

        gameScene.setup()
        gameScene.rootNode.addChildNode(cameraController.cameraNode)
        gameScene.rootNode.addChildNode(playerController.playerNode)
        worldGenerator.setup(parentNode: gameScene.worldNode)

        isInitialized = true
        logInfo("GameEngine initialized.", category: .gameplay)
    }

    // MARK: - Game Flow

    /// Resets all systems and begins a new game with a countdown.
    func startNewGame() {
        guard isInitialized else {
            logWarning("Attempted to start game before initialization.", category: .gameplay)
            return
        }

        gameState.reset()
        playerController.reset()
        worldGenerator.reset()
        difficultyManager.reset()
        cameraController.reset()
        powerUpManager.deactivateAll()

        gameScene.setupForGameplay()
        cameraController.setGameplayPosition()

        gameState.phase = .countdown
        startCountdown()
    }

    /// Runs a 3-2-1-GO countdown before switching to the playing phase.
    func startCountdown() {
        playerController.inputHandler.setEnabled(false)

        let interval = Constants.Animation.countdownInterval

        // 3
        DispatchQueue.main.asyncAfter(deadline: .now() + interval * 0) { [weak self] in
            self?.playCountdownBeep()
        }
        // 2
        DispatchQueue.main.asyncAfter(deadline: .now() + interval * 1) { [weak self] in
            self?.playCountdownBeep()
        }
        // 1
        DispatchQueue.main.asyncAfter(deadline: .now() + interval * 2) { [weak self] in
            self?.playCountdownBeep()
        }
        // GO
        DispatchQueue.main.asyncAfter(deadline: .now() + interval * 3) { [weak self] in
            guard let self = self else { return }
            self.playCountdownGo()
            self.gameState.phase = .playing
            self.playerController.inputHandler.setEnabled(true)
            self.playerController.animator.startRunAnimation()
            self.startGameplayMusic()
        }
    }

    /// Pauses the game if currently playing.
    func pauseGame() {
        guard gameState.phase == .playing else { return }
        gameState.phase = .paused
        playerController.inputHandler.setEnabled(false)
        audioEngine.pause()
        logInfo("Game paused.", category: .gameplay)
    }

    /// Resumes the game from a paused state.
    func resumeGame() {
        guard gameState.phase == .paused else { return }
        gameState.phase = .playing
        playerController.inputHandler.setEnabled(true)
        audioEngine.resume()
        logInfo("Game resumed.", category: .gameplay)
    }

    /// Ends the current run: triggers death animation, saves stats, and
    /// transitions to the game-over phase.
    func gameOver() {
        guard gameState.phase == .playing || gameState.phase == .reviving else { return }

        gameState.phase = .gameOver
        playerController.die()
        powerUpManager.deactivateAll()

        // Audio and haptic feedback.
        playSFX(SoundSynthesizer.deathSound())
        audioEngine.stopMusic()
        hapticsManager.playDeath()
        cameraController.shake(intensity: 0.5, duration: 0.5)

        // Persist stats.
        let _ = dataStore.updateHighScore(gameState.score)
        dataStore.addCoins(gameState.coinsCollected)
        dataStore.profile.totalDistance += gameState.distance
        dataStore.profile.totalGamesPlayed += 1
        dataStore.save()

        gameState.deathCount += 1

        logInfo("Game over. Score: \(gameState.score), Distance: \(Int(gameState.distance))m",
                category: .gameplay)
    }

    /// Revives the player at center lane with brief invincibility.
    /// Only allowed once per run.
    func revive() {
        guard gameState.phase == .gameOver, !gameState.hasRevived else { return }

        gameState.hasRevived = true
        gameState.phase = .reviving

        playerController.revive()
        cameraController.reset()

        // After the invincibility duration, resume normal play.
        let invincibilityDuration = GameConfig.Player.invincibilityDuration
        DispatchQueue.main.asyncAfter(deadline: .now() + invincibilityDuration) { [weak self] in
            guard let self = self, self.gameState.phase == .reviving else { return }
            self.gameState.phase = .playing
            self.startGameplayMusic()
        }
    }

    // MARK: - Game Loop

    /// Called every frame by the SCNSceneRendererDelegate.
    /// Advances all game systems by the given delta time.
    func update(deltaTime: TimeInterval) {
        // Allow updates during playing and reviving phases.
        guard gameState.phase == .playing || gameState.phase == .reviving else { return }

        let dt = min(deltaTime, 1.0 / 30.0)

        // Compute current speed from difficulty curve.
        let speed = difficultyManager.getCurrentSpeed(distance: Float(gameState.distance))
        gameState.speed = Double(speed)

        // Advance distance and score.
        // Note: GameState.updateScore internally increments distance,
        // so we do not add distanceDelta to gameState.distance here.
        let distanceDelta = Double(speed) * dt
        gameState.updateScore(deltaDistance: distanceDelta)

        // Update sub-systems.
        playerController.update(deltaTime: dt)
        worldGenerator.update(deltaTime: dt, speed: speed)
        powerUpManager.update(deltaTime: dt)
        cameraController.update(deltaTime: dt, playerX: playerController.playerNode.position.x)
        cameraController.adjustForSpeed(speed)

        // Check for difficulty tier changes.
        if difficultyManager.update(distance: Float(gameState.distance)) {
            logDebug("Difficulty tier changed to \(gameState.currentDifficultyTier).", category: .gameplay)
        }

        // Reset per-frame collision tracking.
        collisionHandler.resetProcessedContacts()
    }

    // MARK: - CollisionHandlerDelegate

    func playerHitObstacle(_ obstacle: SCNNode, type: ObstacleType) {
        // Shield absorbs the hit if active.
        if powerUpManager.shieldAbsorbHit() {
            playSFX(SoundSynthesizer.shieldHitSound())
            hapticsManager.playCollision()
            cameraController.shake(intensity: 0.2, duration: 0.2)
            return
        }

        // Invincibility frames ignore the collision.
        if playerController.isInvincible { return }

        gameOver()
    }

    func playerCollectedItem(_ item: SCNNode, type: CollectibleType) {
        switch type {
        case .coin:
            gameState.addCoins(1)
            playSFX(SoundSynthesizer.coinCollectSound())
            hapticsManager.playCollect()

        case .gem:
            gameState.gemsCollected += 1
            playSFX(SoundSynthesizer.gemCollectSound())
            hapticsManager.playCollect()

        case .magnetPowerUp:
            powerUpManager.activatePowerUp(.magnet)
        case .shieldPowerUp:
            powerUpManager.activatePowerUp(.shield)
        case .doubleScorePowerUp:
            powerUpManager.activatePowerUp(.doubleScore)
        case .speedBoostPowerUp:
            powerUpManager.activatePowerUp(.speedBoost)
            playSFX(SoundSynthesizer.powerUpSound())
            hapticsManager.playPowerUp()

        case .mysteryBox:
            // Award a random collectible type's value as bonus points.
            gameState.addCoins(5)
            playSFX(SoundSynthesizer.powerUpSound())
            hapticsManager.playPowerUp()
        }

        // Remove the collectible from the world.
        worldGenerator.removeCollectible(item)

        // Spawn collection particles at the item's world position.
        if let particles = particlesForCollection(type) {
            let particleNode = SCNNode()
            particleNode.position = item.presentation.worldPosition
            particleNode.addParticleSystem(particles)
            gameScene.rootNode.addChildNode(particleNode)

            // Auto-remove the particle node after the effect finishes.
            particleNode.runAction(.sequence([
                .wait(duration: 2.0),
                .removeFromParentNode()
            ]))
        }

        // Play the player body pulse animation.
        playerController.animator.playCollectAnimation()
    }

    func playerEnteredTrigger(_ trigger: SCNNode) {
        // Handle trigger zones (e.g., gap warnings, chapter transitions).
        // Currently a placeholder for future trigger-based events.
        logDebug("Player entered trigger: \(trigger.name ?? "unnamed")", category: .gameplay)
    }

    // MARK: - Private Helpers

    private func particlesForCollection(_ type: CollectibleType) -> SCNParticleSystem? {
        switch type {
        case .coin:
            return particleFactory.coinCollectParticles()
        case .gem:
            return particleFactory.gemCollectParticles()
        default:
            return particleFactory.powerUpActivateParticles(color: .cyan)
        }
    }

    private func playSFX(_ buffer: AVAudioPCMBuffer?) {
        guard let buffer = buffer else { return }
        audioEngine.playBuffer(buffer, loop: false, volume: 0.6, isMusic: false)
    }

    private func playCountdownBeep() {
        playSFX(SoundSynthesizer.countdownBeep())
        hapticsManager.playImpact(style: .light)
    }

    private func playCountdownGo() {
        playSFX(SoundSynthesizer.countdownGo())
        hapticsManager.playImpact(style: .heavy)
    }

    private func startGameplayMusic() {
        guard let music = MusicGenerator.generateGameplayMusic() else {
            logWarning("Failed to generate gameplay music.", category: .audio)
            return
        }
        audioEngine.playBuffer(music, loop: true, volume: 0.5, isMusic: true)
    }
}
