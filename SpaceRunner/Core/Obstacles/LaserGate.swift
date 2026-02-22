import SceneKit
import UIKit

// MARK: - LaserGate

/// Manages the timed on/off behavior of a laser gate obstacle.
///
/// When active, the laser beam is visible, glowing red, and its physics body
/// detects contact with the player. When off, the beam is hidden, physics
/// is disabled, and the posts dim. A brief warning flash plays before the
/// laser turns back on.
final class LaserGate {

    // MARK: - Properties

    /// The top-level obstacle node containing the laser gate geometry.
    let node: SCNNode

    /// The horizontal beam node(s). Found by searching for "laserBeam" children.
    private let beamNodes: [SCNNode]

    /// The emitter/post nodes (glow spheres at connection points).
    private let emitterNodes: [SCNNode]

    /// Whether the laser is currently on (dangerous).
    private(set) var isOn: Bool = true

    /// Duration the laser stays on before turning off.
    private let onDuration: TimeInterval = 2.0

    /// Duration the laser stays off before turning back on.
    private let offDuration: TimeInterval = 1.5

    /// How long before turning on the warning flash starts.
    private let warningDuration: TimeInterval = 0.3

    /// Accumulated time in the current phase.
    private var timer: TimeInterval = 0

    /// Whether the laser is in the warning flash state (about to turn on).
    private var isWarning: Bool = false

    /// Whether the toggle cycle is running.
    private var isActivated: Bool = false

    // MARK: - Initialization

    /// Creates a LaserGate controller from an existing laser gate node.
    /// The node should have been built by `ObstacleBuilder.buildLaserGate()`.
    ///
    /// - Parameter node: The laser gate SCNNode from the obstacle pool.
    init(node: SCNNode) {
        self.node = node

        // Find beam nodes (the horizontal laser cylinders)
        var beams: [SCNNode] = []
        var emitters: [SCNNode] = []

        node.enumerateChildNodes { child, _ in
            if let name = child.name, name.contains("laserBeam") {
                beams.append(child)
            }
            // Emitter spheres are small glow nodes near the posts
            if let geo = child.geometry as? SCNSphere,
               geo.radius < 0.15 {
                emitters.append(child)
            }
        }

        // If no named beams found, look for cylinder children rotated on Z
        if beams.isEmpty {
            node.enumerateChildNodes { child, _ in
                if child.geometry is SCNCylinder,
                   abs(child.eulerAngles.z - Float.pi / 2.0) < 0.1 {
                    beams.append(child)
                }
            }
        }

        self.beamNodes = beams
        self.emitterNodes = emitters
    }

    // MARK: - Update

    /// Call each frame to advance the on/off toggle cycle.
    /// - Parameter deltaTime: Time elapsed since last frame.
    func update(deltaTime: TimeInterval) {
        guard isActivated else { return }

        timer += deltaTime

        if isOn {
            // Currently on -- check if it's time to turn off
            if timer >= onDuration {
                turnOff()
                timer = 0
            }
        } else {
            // Currently off -- check for warning flash, then turn on
            let timeUntilOn = offDuration - timer

            if !isWarning && timeUntilOn <= warningDuration {
                startWarningFlash()
                isWarning = true
            }

            if timer >= offDuration {
                turnOn()
                timer = 0
                isWarning = false
            }
        }
    }

    // MARK: - Lifecycle

    /// Starts the toggle cycle. The laser begins in the "on" state.
    func activate() {
        isActivated = true
        isOn = true
        timer = 0
        isWarning = false
        applyOnState()
    }

    /// Stops the toggle cycle and turns the laser off.
    func deactivate() {
        isActivated = false
        turnOff()
    }

    /// Resets the timer and state for reuse from the pool.
    func reset() {
        timer = 0
        isOn = true
        isWarning = false
        isActivated = false
        applyOnState()
    }

    /// Whether the laser is currently dangerous to the player.
    var isDangerous: Bool { isOn }

    // MARK: - Private State Transitions

    private func turnOn() {
        isOn = true
        applyOnState()
    }

    private func turnOff() {
        isOn = false
        applyOffState()
    }

    private func applyOnState() {
        // Beams visible and solid
        for beam in beamNodes {
            beam.isHidden = false
            beam.opacity = 1.0
            beam.removeAction(forKey: "warningFlash")
        }

        // Enable physics contact detection
        if let body = node.physicsBody {
            body.contactTestBitMask = PhysicsCategory.player
            body.categoryBitMask = PhysicsCategory.obstacle
        }

        // Bright emitters
        for emitter in emitterNodes {
            emitter.opacity = 1.0
        }
    }

    private func applyOffState() {
        // Beams hidden
        for beam in beamNodes {
            beam.isHidden = true
            beam.opacity = 0.0
            beam.removeAction(forKey: "warningFlash")
        }

        // Disable physics contact
        if let body = node.physicsBody {
            body.contactTestBitMask = PhysicsCategory.none
            body.categoryBitMask = PhysicsCategory.none
        }

        // Dim emitters
        for emitter in emitterNodes {
            emitter.opacity = 0.3
        }
    }

    private func startWarningFlash() {
        // Rapid blink on the emitters to warn the player
        let flashOn = SCNAction.fadeOpacity(to: 1.0, duration: 0.08)
        let flashOff = SCNAction.fadeOpacity(to: 0.2, duration: 0.08)
        let flash = SCNAction.sequence([flashOn, flashOff])
        let repeatFlash = SCNAction.repeat(flash, count: 3)

        for emitter in emitterNodes {
            emitter.runAction(repeatFlash, forKey: "warningFlash")
        }

        // Also briefly show the beams at low opacity
        for beam in beamNodes {
            beam.isHidden = false
            let ghostFlash = SCNAction.sequence([
                SCNAction.fadeOpacity(to: 0.3, duration: 0.1),
                SCNAction.fadeOpacity(to: 0.0, duration: 0.1)
            ])
            beam.runAction(
                SCNAction.repeat(ghostFlash, count: 2),
                forKey: "warningFlash"
            )
        }
    }
}
