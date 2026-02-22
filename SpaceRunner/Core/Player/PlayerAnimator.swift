import SceneKit

// MARK: - Player Animator

/// Manages all SceneKit node animations for the player character,
/// including running, jumping, sliding, lane changes, death, revive,
/// and collection feedback.
final class PlayerAnimator {

    // MARK: - Action Keys

    private enum ActionKey {
        static let running = "running"
        static let jump = "jump"
        static let slide = "slide"
        static let laneChange = "laneChange"
        static let death = "death"
        static let revive = "revive"
        static let collect = "collect"
    }

    // MARK: - Properties

    private weak var playerNode: SCNNode?

    private(set) var isJumping: Bool = false
    private(set) var isSliding: Bool = false
    private var isRunning: Bool = false

    // MARK: - Child Node References

    private weak var leftLeg: SCNNode?
    private weak var rightLeg: SCNNode?
    private weak var leftArm: SCNNode?
    private weak var rightArm: SCNNode?
    private weak var body: SCNNode?
    private weak var head: SCNNode?

    // MARK: - Setup

    /// Binds the animator to a player node built by CharacterBuilder.
    /// Caches references to named child nodes for animation.
    func setup(playerNode: SCNNode) {
        self.playerNode = playerNode

        // CharacterBuilder names these nodes directly on the root.
        leftLeg = playerNode.childNode(withName: "leftLeg", recursively: true)
        rightLeg = playerNode.childNode(withName: "rightLeg", recursively: true)
        leftArm = playerNode.childNode(withName: "leftArm", recursively: true)
        rightArm = playerNode.childNode(withName: "rightArm", recursively: true)
        body = playerNode.childNode(withName: "body", recursively: true)
        head = playerNode.childNode(withName: "head", recursively: true)

        logDebug("PlayerAnimator configured with child nodes.", category: .gameplay)
    }

    // MARK: - Running Animation

    /// Starts a continuous running animation that oscillates legs and arms.
    func startRunAnimation() {
        guard !isRunning else { return }
        isRunning = true

        let swingAngle: CGFloat = 0.6
        let duration: TimeInterval = 0.25

        // Left leg swings forward while right leg swings back, and vice versa.
        let swingForward = SCNAction.rotateTo(
            x: -swingAngle, y: 0, z: 0,
            duration: duration,
            usesShortestUnitArc: true
        )
        swingForward.timingMode = .easeInEaseOut

        let swingBack = SCNAction.rotateTo(
            x: swingAngle, y: 0, z: 0,
            duration: duration,
            usesShortestUnitArc: true
        )
        swingBack.timingMode = .easeInEaseOut

        let legCycleA = SCNAction.sequence([swingForward, swingBack])
        let legCycleB = SCNAction.sequence([swingBack, swingForward])

        leftLeg?.runAction(SCNAction.repeatForever(legCycleA), forKey: ActionKey.running)
        rightLeg?.runAction(SCNAction.repeatForever(legCycleB), forKey: ActionKey.running)

        // Arms swing in opposition to legs (smaller swing).
        let armAngle: CGFloat = 0.4

        let armForward = SCNAction.rotateTo(
            x: -armAngle, y: 0, z: 0,
            duration: duration,
            usesShortestUnitArc: true
        )
        armForward.timingMode = .easeInEaseOut

        let armBack = SCNAction.rotateTo(
            x: armAngle, y: 0, z: 0,
            duration: duration,
            usesShortestUnitArc: true
        )
        armBack.timingMode = .easeInEaseOut

        leftArm?.runAction(
            SCNAction.repeatForever(SCNAction.sequence([armBack, armForward])),
            forKey: ActionKey.running
        )
        rightArm?.runAction(
            SCNAction.repeatForever(SCNAction.sequence([armForward, armBack])),
            forKey: ActionKey.running
        )
    }

    /// Stops the continuous running animation and resets limb rotations.
    func stopRunAnimation() {
        guard isRunning else { return }
        isRunning = false

        let resetDuration: TimeInterval = 0.1
        let resetRotation = SCNAction.rotateTo(
            x: 0, y: 0, z: 0,
            duration: resetDuration,
            usesShortestUnitArc: true
        )

        for limb in [leftLeg, rightLeg, leftArm, rightArm] {
            limb?.removeAction(forKey: ActionKey.running)
            limb?.runAction(resetRotation)
        }
    }

    // MARK: - Jump Animation

    /// Plays a jump arc animation. The player moves up with ease-out,
    /// then down with ease-in, followed by a landing squash.
    func playJumpAnimation(
        height: Float = GameConfig.Player.jumpHeight,
        duration: TimeInterval = GameConfig.Player.jumpDuration
    ) {
        guard let node = playerNode, !isJumping else { return }
        isJumping = true

        // Temporarily stop running during jump.
        stopRunAnimation()

        // Tuck legs during jump.
        let tuckLegs = SCNAction.rotateTo(
            x: -0.8, y: 0, z: 0,
            duration: 0.1,
            usesShortestUnitArc: true
        )
        let untuckLegs = SCNAction.rotateTo(
            x: 0, y: 0, z: 0,
            duration: 0.1,
            usesShortestUnitArc: true
        )

        leftLeg?.runAction(SCNAction.sequence([tuckLegs, SCNAction.wait(duration: duration - 0.2), untuckLegs]))
        rightLeg?.runAction(SCNAction.sequence([tuckLegs, SCNAction.wait(duration: duration - 0.2), untuckLegs]))

        // Raise arms during jump.
        let armsUp = SCNAction.rotateTo(
            x: -1.2, y: 0, z: 0,
            duration: 0.1,
            usesShortestUnitArc: true
        )
        let armsDown = SCNAction.rotateTo(
            x: 0, y: 0, z: 0,
            duration: 0.1,
            usesShortestUnitArc: true
        )

        leftArm?.runAction(SCNAction.sequence([armsUp, SCNAction.wait(duration: duration - 0.2), armsDown]))
        rightArm?.runAction(SCNAction.sequence([armsUp, SCNAction.wait(duration: duration - 0.2), armsDown]))

        // Main body arc: up then down.
        let halfDuration = duration / 2.0

        let moveUp = SCNAction.moveBy(x: 0, y: CGFloat(height), z: 0, duration: halfDuration)
        moveUp.timingMode = .easeOut

        let moveDown = SCNAction.moveBy(x: 0, y: CGFloat(-height), z: 0, duration: halfDuration)
        moveDown.timingMode = .easeIn

        // Landing squash and stretch.
        let squash = SCNAction.scaleY(to: 0.8, duration: 0.06)
        squash.timingMode = .easeOut
        let stretch = SCNAction.scaleY(to: 1.0, duration: 0.08)
        stretch.timingMode = .easeOut

        let jumpSequence = SCNAction.sequence([
            moveUp,
            moveDown,
            squash,
            stretch,
            SCNAction.run { [weak self] _ in
                self?.isJumping = false
                self?.startRunAnimation()
            }
        ])

        node.runAction(jumpSequence, forKey: ActionKey.jump)
    }

    // MARK: - Slide Animation

    /// Plays a slide animation. The player's Y scale is compressed and
    /// the node shifts down, then restores after the duration.
    func playSlideAnimation(duration: TimeInterval = GameConfig.Player.slideDuration) {
        guard let node = playerNode, !isSliding, !isJumping else { return }
        isSliding = true

        stopRunAnimation()

        let slideScaleY = CGFloat(GameConfig.Player.slideScaleY)

        // Scale down Y to simulate ducking.
        let scaleDown = SCNAction.customAction(duration: 0.1) { actionNode, elapsed in
            let t = CGFloat(elapsed) / 0.1
            let yScale = 1.0 + (slideScaleY - 1.0) * t
            actionNode.scale = SCNVector3(1.0, Float(yScale), 1.0)
            // Shift the node down so the bottom stays on the floor.
            actionNode.position.y = Float((1.0 - yScale) * 0.9)
        }

        let hold = SCNAction.wait(duration: duration - 0.2)

        // Restore scale and position.
        let scaleUp = SCNAction.customAction(duration: 0.1) { actionNode, elapsed in
            let t = CGFloat(elapsed) / 0.1
            let yScale = slideScaleY + (1.0 - slideScaleY) * t
            actionNode.scale = SCNVector3(1.0, Float(yScale), 1.0)
            actionNode.position.y = Float((1.0 - yScale) * 0.9)
        }

        let slideSequence = SCNAction.sequence([
            scaleDown,
            hold,
            scaleUp,
            SCNAction.run { [weak self] actionNode in
                actionNode.scale = SCNVector3(1, 1, 1)
                actionNode.position.y = 0
                self?.isSliding = false
                self?.startRunAnimation()
            }
        ])

        node.runAction(slideSequence, forKey: ActionKey.slide)
    }

    // MARK: - Lane Change Animation

    /// Smoothly moves the player to a new lane X position with a slight
    /// body tilt in the movement direction.
    func playLaneChange(
        to xPosition: Float,
        duration: TimeInterval = GameConfig.Player.laneChangeDuration
    ) {
        guard let node = playerNode else { return }

        // Determine tilt direction based on movement.
        let currentX = node.position.x
        let deltaX = xPosition - currentX
        let direction: Float = deltaX > 0 ? 1.0 : -1.0
        let tiltAngle: Float = direction * 0.15

        // Use a custom action that interpolates from the captured start
        // position to the target so we avoid re-reading position each frame.
        let startX = currentX
        let moveAction = SCNAction.customAction(duration: duration) { actionNode, elapsed in
            let t = Float(elapsed / CGFloat(duration))
            let smooth = t * t * (3.0 - 2.0 * t) // Smoothstep ease in-out
            actionNode.position.x = startX + (xPosition - startX) * smooth
        }

        // Tilt body slightly toward movement direction, then straighten.
        let tilt = SCNAction.rotateTo(
            x: 0, y: 0, z: CGFloat(-tiltAngle),
            duration: duration * 0.5,
            usesShortestUnitArc: true
        )
        tilt.timingMode = .easeOut

        let straighten = SCNAction.rotateTo(
            x: 0, y: 0, z: 0,
            duration: duration * 0.5,
            usesShortestUnitArc: true
        )
        straighten.timingMode = .easeIn

        let tiltSequence = SCNAction.sequence([tilt, straighten])

        node.runAction(moveAction, forKey: ActionKey.laneChange)
        body?.runAction(tiltSequence)
    }

    // MARK: - Death Animation

    /// Plays a death animation where the player tumbles backward, falls,
    /// and fades out. Calls the completion handler when finished.
    func playDeathAnimation(completion: @escaping () -> Void) {
        guard let node = playerNode else {
            completion()
            return
        }

        isJumping = false
        isSliding = false
        stopRunAnimation()

        // Remove any in-progress animations.
        node.removeAction(forKey: ActionKey.jump)
        node.removeAction(forKey: ActionKey.slide)
        node.removeAction(forKey: ActionKey.laneChange)

        // Reset scale in case we were sliding.
        node.scale = SCNVector3(1, 1, 1)

        let tumble = SCNAction.rotateBy(
            x: -CGFloat.pi * 1.5,
            y: CGFloat.pi * 0.3,
            z: 0,
            duration: 0.6
        )
        tumble.timingMode = .easeOut

        let flyBack = SCNAction.moveBy(x: 0, y: 2.0, z: 3.0, duration: 0.3)
        flyBack.timingMode = .easeOut

        let fall = SCNAction.moveBy(x: 0, y: -4.0, z: 1.0, duration: 0.4)
        fall.timingMode = .easeIn

        let fadeOut = SCNAction.fadeOpacity(to: 0.0, duration: 0.3)

        let deathSequence = SCNAction.sequence([
            SCNAction.group([tumble, flyBack]),
            SCNAction.group([fall, fadeOut]),
            SCNAction.run { _ in
                completion()
            }
        ])

        node.runAction(deathSequence, forKey: ActionKey.death)
    }

    // MARK: - Revive Animation

    /// Plays a blinking/flashing opacity animation to indicate invincibility
    /// after a revive.
    func playReviveAnimation(duration: TimeInterval = GameConfig.Player.invincibilityDuration) {
        guard let node = playerNode else { return }

        // Reset the node to a visible, upright state.
        node.opacity = 1.0
        node.eulerAngles = SCNVector3(0, 0, 0)
        node.scale = SCNVector3(1, 1, 1)
        node.position.y = 0

        isJumping = false
        isSliding = false

        // Flash by alternating opacity.
        let flashOn = SCNAction.fadeOpacity(to: 1.0, duration: 0.1)
        let flashOff = SCNAction.fadeOpacity(to: 0.3, duration: 0.1)
        let flashCycle = SCNAction.sequence([flashOff, flashOn])
        let flashCount = Int(duration / 0.2)
        let flashSequence = SCNAction.repeat(flashCycle, count: flashCount)

        let finalize = SCNAction.fadeOpacity(to: 1.0, duration: 0.05)

        node.runAction(
            SCNAction.sequence([flashSequence, finalize]),
            forKey: ActionKey.revive
        )

        startRunAnimation()
    }

    // MARK: - Collect Animation

    /// Plays a quick scale pulse on the player body to indicate collection.
    func playCollectAnimation() {
        guard let bodyNode = body else { return }

        let scaleUp = SCNAction.scale(to: 1.15, duration: 0.08)
        scaleUp.timingMode = .easeOut
        let scaleDown = SCNAction.scale(to: 1.0, duration: 0.08)
        scaleDown.timingMode = .easeIn

        bodyNode.runAction(
            SCNAction.sequence([scaleUp, scaleDown]),
            forKey: ActionKey.collect
        )
    }

    // MARK: - Reset

    /// Resets all animation state and restores the player node to default pose.
    func resetAll() {
        guard let node = playerNode else { return }

        isJumping = false
        isSliding = false
        isRunning = false

        node.removeAllActions()
        leftLeg?.removeAllActions()
        rightLeg?.removeAllActions()
        leftArm?.removeAllActions()
        rightArm?.removeAllActions()
        body?.removeAllActions()
        head?.removeAllActions()

        node.opacity = 1.0
        node.scale = SCNVector3(1, 1, 1)
        node.eulerAngles = SCNVector3(0, 0, 0)
        node.position.y = 0

        let resetRotation = SCNAction.rotateTo(
            x: 0, y: 0, z: 0,
            duration: 0.05,
            usesShortestUnitArc: true
        )
        leftLeg?.runAction(resetRotation)
        rightLeg?.runAction(resetRotation)
        leftArm?.runAction(resetRotation)
        rightArm?.runAction(resetRotation)
    }
}

// MARK: - SCNAction Extension

private extension SCNAction {

    /// Convenience to scale only the Y axis of a node over a duration.
    static func scaleY(to yScale: CGFloat, duration: TimeInterval) -> SCNAction {
        return SCNAction.customAction(duration: duration) { node, elapsed in
            let t = elapsed / CGFloat(duration)
            let current = CGFloat(node.scale.y)
            let target = yScale
            let value = current + (target - current) * t
            node.scale = SCNVector3(
                node.scale.x,
                Float(value),
                node.scale.z
            )
        }
    }
}
