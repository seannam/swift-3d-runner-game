import SceneKit

// MARK: - CameraController

/// Manages the game camera node, including gameplay positioning, menu
/// positioning, speed-based FOV adjustments, shake effects, and subtle
/// follow behavior on the X axis.
final class CameraController {

    // MARK: - Nodes

    let cameraNode: SCNNode
    private let camera: SCNCamera

    // MARK: - Default Values

    private static let defaultPosition = SCNVector3(0, 4, 8)
    private static let defaultLookAt = SCNVector3(0, 1.5, -10)
    private static let defaultFOV: CGFloat = 65
    private static let maxFOV: CGFloat = 75
    private static let defaultMotionBlur: CGFloat = 0.0
    private static let maxMotionBlur: CGFloat = 0.3

    // MARK: - Camera Sway State

    private var swayTime: TimeInterval = 0
    private let swayAmplitude: Float = 0.02
    private let swayFrequency: Float = 1.2

    // MARK: - Initialization

    init() {
        camera = SCNCamera()
        camera.zNear = 0.1
        camera.zFar = 300
        camera.fieldOfView = Self.defaultFOV

        // HDR / bloom post-processing for neon sci-fi aesthetic.
        camera.wantsHDR = true
        camera.bloomIntensity = 0.5
        camera.bloomThreshold = 0.8
        camera.colorFringeIntensity = 1.0
        camera.motionBlurIntensity = Self.defaultMotionBlur

        cameraNode = SCNNode()
        cameraNode.name = "gameCamera"
        cameraNode.camera = camera
        cameraNode.position = Self.defaultPosition
        cameraNode.look(at: Self.defaultLookAt)
    }

    // MARK: - Preset Positions

    /// Configures the camera for standard gameplay: behind and above
    /// the player, looking slightly down the corridor.
    func setGameplayPosition() {
        cameraNode.position = Self.defaultPosition
        cameraNode.look(at: Self.defaultLookAt)
        camera.fieldOfView = Self.defaultFOV
        camera.motionBlurIntensity = Self.defaultMotionBlur
    }

    /// Configures the camera for the menu background: wider angle,
    /// pulled back slightly for a more cinematic framing.
    func setMenuPosition() {
        cameraNode.position = SCNVector3(0, 5, 12)
        cameraNode.look(at: SCNVector3(0, 1.0, -15))
        camera.fieldOfView = 70
        camera.motionBlurIntensity = 0.0
    }

    // MARK: - Camera Shake

    /// Applies a short random-offset shake to the camera, useful for
    /// collision and death feedback.
    ///
    /// - Parameters:
    ///   - intensity: Maximum offset in world units. Defaults to 0.3.
    ///   - duration: Total shake duration in seconds. Defaults to 0.3.
    func shake(intensity: Float = 0.3, duration: TimeInterval = 0.3) {
        let steps = 8
        let stepDuration = duration / Double(steps)

        var actions: [SCNAction] = []

        for _ in 0..<steps {
            let dx = Float.random(in: -intensity...intensity)
            let dy = Float.random(in: -intensity...intensity)
            let offset = SCNAction.moveBy(
                x: CGFloat(dx),
                y: CGFloat(dy),
                z: 0,
                duration: stepDuration
            )
            offset.timingMode = .easeOut
            actions.append(offset)
        }

        // Return to the position the camera had before the shake started.
        let restore = SCNAction.move(
            to: cameraNode.position,
            duration: stepDuration
        )
        restore.timingMode = .easeInEaseOut
        actions.append(restore)

        cameraNode.runAction(SCNAction.sequence(actions), forKey: "cameraShake")
    }

    // MARK: - Speed-based Adjustments

    /// Adjusts FOV and motion blur based on current world speed to
    /// heighten the sense of velocity at higher speeds.
    ///
    /// - Parameter speed: Current world speed in units per second.
    func adjustForSpeed(_ speed: Float) {
        let minSpeed = Float(GameConfig.Speed.initial)
        let maxSpeed = Float(GameConfig.Speed.max)
        let t = CGFloat((speed - minSpeed) / (maxSpeed - minSpeed)).clamped(to: 0...1)

        camera.fieldOfView = Self.defaultFOV + (Self.maxFOV - Self.defaultFOV) * t
        camera.motionBlurIntensity = Self.defaultMotionBlur + (Self.maxMotionBlur - Self.defaultMotionBlur) * t
    }

    // MARK: - Reset

    /// Resets the camera to its default gameplay position and settings.
    func reset() {
        cameraNode.removeAction(forKey: "cameraShake")
        cameraNode.position = Self.defaultPosition
        cameraNode.look(at: Self.defaultLookAt)
        camera.fieldOfView = Self.defaultFOV
        camera.motionBlurIntensity = Self.defaultMotionBlur
        swayTime = 0
    }

    // MARK: - Per-Frame Update

    /// Called each frame during gameplay to smoothly follow the player's
    /// X position and add a subtle sway for dynamic feel.
    ///
    /// - Parameters:
    ///   - deltaTime: Seconds elapsed since the last frame.
    ///   - playerX: The player node's current X position (lane position).
    func update(deltaTime: TimeInterval, playerX: Float) {
        // Smooth follow on the X axis.
        let followFactor: Float = 0.08
        let targetX = playerX * 0.4 // Camera tracks partially, not 1:1.
        let currentX = cameraNode.position.x
        let newX = currentX + (targetX - currentX) * followFactor

        // Subtle sway for liveliness.
        swayTime += deltaTime
        let swayOffset = sin(Float(swayTime) * swayFrequency) * swayAmplitude

        cameraNode.position.x = newX + swayOffset

        // Slight vertical bob.
        let bobOffset = sin(Float(swayTime) * swayFrequency * 0.7) * (swayAmplitude * 0.5)
        cameraNode.position.y = Self.defaultPosition.y + bobOffset
    }
}

// MARK: - CGFloat Clamping

private extension CGFloat {
    func clamped(to range: ClosedRange<CGFloat>) -> CGFloat {
        return Swift.min(Swift.max(self, range.lowerBound), range.upperBound)
    }
}
