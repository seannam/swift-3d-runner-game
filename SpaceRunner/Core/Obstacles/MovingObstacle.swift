import SceneKit

// MARK: - MovingObstacle

/// Controls an obstacle that patrols back and forth between lanes.
///
/// The obstacle ping-pongs across lanes: left -> center -> right -> center -> left.
/// It moves at a configurable speed and pauses briefly when it reaches each
/// target lane before picking the next one.
final class MovingObstacle {

    // MARK: - Properties

    /// The obstacle node being moved.
    let node: SCNNode

    /// The lane the obstacle is currently closest to or heading from.
    private(set) var currentLane: Lane = .center

    /// The lane the obstacle is moving toward.
    private(set) var targetLane: Lane = .left

    /// Horizontal movement speed in units per second.
    private var moveSpeed: Float = 3.0

    /// Time remaining in the pause at a lane before moving to the next.
    private var pauseTimer: TimeInterval = 0

    /// Duration of the pause at each lane.
    private let pauseDuration: TimeInterval = 0.5

    /// Whether the obstacle is currently paused at a lane.
    private var isPaused: Bool = false

    /// Whether this controller is actively running its patrol.
    private var isActivated: Bool = false

    /// The direction of the ping-pong: +1 = moving right, -1 = moving left.
    private var direction: Int = -1

    // MARK: - Initialization

    /// Creates a MovingObstacle controller for the given node.
    /// - Parameters:
    ///   - node: The obstacle SCNNode from the pool.
    ///   - startLane: The lane where the obstacle begins.
    init(node: SCNNode, startLane: Lane = .center) {
        self.node = node
        self.currentLane = startLane
    }

    // MARK: - Update

    /// Call each frame to advance the patrol movement.
    /// - Parameter deltaTime: Time elapsed since the last frame.
    func update(deltaTime: TimeInterval) {
        guard isActivated else { return }

        if isPaused {
            pauseTimer -= deltaTime
            if pauseTimer <= 0 {
                isPaused = false
                pickNextTarget()
            }
            return
        }

        // Move toward the target lane's X position
        let targetX = targetLane.xPosition
        let currentX = node.position.x
        let distance = targetX - currentX
        let step = moveSpeed * Float(deltaTime)

        if abs(distance) <= step {
            // Reached the target lane
            node.position.x = targetX
            currentLane = targetLane
            isPaused = true
            pauseTimer = pauseDuration
        } else {
            // Move toward target
            let moveDirection: Float = distance > 0 ? 1.0 : -1.0
            node.position.x += moveDirection * step
        }

        // Update physics body position
        node.physicsBody?.resetTransform()
    }

    // MARK: - Lifecycle

    /// Starts the patrol from the given lane.
    /// - Parameter startLane: The lane to begin patrolling from.
    func activate(startLane: Lane = .center) {
        isActivated = true
        currentLane = startLane
        node.position.x = startLane.xPosition
        isPaused = false
        pauseTimer = 0

        // Start by moving left from center, or toward center from edges
        switch startLane {
        case .left:
            direction = 1
            targetLane = .center
        case .center:
            direction = -1
            targetLane = .left
        case .right:
            direction = -1
            targetLane = .center
        }
    }

    /// Stops the patrol. The obstacle remains at its current position.
    func deactivate() {
        isActivated = false
    }

    /// Resets the controller for reuse from the pool.
    func reset() {
        isActivated = false
        currentLane = .center
        targetLane = .left
        direction = -1
        isPaused = false
        pauseTimer = 0
    }

    // MARK: - Private

    /// Picks the next target lane in the ping-pong sequence.
    /// Pattern: left -> center -> right -> center -> left -> ...
    private func pickNextTarget() {
        switch currentLane {
        case .left:
            direction = 1
            targetLane = .center
        case .center:
            if direction > 0 {
                targetLane = .right
            } else {
                targetLane = .left
            }
        case .right:
            direction = -1
            targetLane = .center
        }
    }
}
