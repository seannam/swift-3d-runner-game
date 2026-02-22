import SwiftUI
import SceneKit

// MARK: - SceneCoordinator

/// UIViewRepresentable that wraps an SCNView and bridges SceneKit rendering
/// into a SwiftUI view hierarchy. The game loop runs through
/// SCNSceneRendererDelegate, and physics contacts are routed through
/// the engine's CollisionHandler.
struct SceneCoordinator: UIViewRepresentable {

    let gameEngine: GameEngine

    // MARK: - UIViewRepresentable

    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.scene = gameEngine.gameScene.scene
        scnView.pointOfView = gameEngine.cameraController.cameraNode
        scnView.allowsCameraControl = false
        scnView.autoenablesDefaultLighting = false
        scnView.backgroundColor = .black
        scnView.antialiasingMode = .multisampling4X
        scnView.isPlaying = true
        scnView.preferredFramesPerSecond = 60
        scnView.rendersContinuously = true

        // Scene renderer delegate drives the per-frame game loop.
        scnView.delegate = context.coordinator

        // Physics contact delegate routes collision events.
        scnView.scene?.physicsWorld.contactDelegate = gameEngine.collisionHandler

        // Attach gesture recognizers for player input.
        gameEngine.playerController.inputHandler.setupGestures(on: scnView)

        #if DEBUG
        scnView.showsStatistics = true
        #endif

        logDebug("SCNView configured via SceneCoordinator.", category: .rendering)

        return scnView
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        // SwiftUI may call this when state changes. Currently no dynamic
        // property binding is needed since the engine manages its own state.
    }

    func makeCoordinator() -> SceneRendererCoordinator {
        SceneRendererCoordinator(gameEngine: gameEngine)
    }

    // MARK: - SceneRendererCoordinator

    /// Acts as the SCNSceneRendererDelegate, computing delta time and
    /// forwarding each frame tick to the game engine.
    class SceneRendererCoordinator: NSObject, SCNSceneRendererDelegate {

        let gameEngine: GameEngine

        /// Timestamp of the last update, used to compute delta time.
        private var lastUpdateTime: TimeInterval = 0

        init(gameEngine: GameEngine) {
            self.gameEngine = gameEngine
            super.init()
        }

        func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) {
            // On the very first frame, initialize lastUpdateTime so we do
            // not get a massive delta from zero.
            if lastUpdateTime == 0 {
                lastUpdateTime = time
                return
            }

            var deltaTime = time - lastUpdateTime
            lastUpdateTime = time

            // Cap delta time at 1/30 second to prevent a "spiral of death"
            // where a single long frame causes physics to step too far,
            // creating even longer frames.
            deltaTime = min(deltaTime, 1.0 / 30.0)

            gameEngine.update(deltaTime: deltaTime)
        }
    }
}
