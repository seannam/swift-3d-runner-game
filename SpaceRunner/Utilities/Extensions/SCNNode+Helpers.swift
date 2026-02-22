import SceneKit

// MARK: - SCNNode Helpers

extension SCNNode {

    // MARK: - Child Node Management

    /// Removes all child nodes from this node.
    func removeAllChildNodes() {
        childNodes.forEach { $0.removeFromParentNode() }
    }

    /// Recursively removes all child nodes and their actions.
    func removeAllChildNodesRecursively() {
        childNodes.forEach { child in
            child.removeAllActions()
            child.removeAllChildNodesRecursively()
            child.removeFromParentNode()
        }
    }

    // MARK: - Glow / Emission

    /// Adds a glow (emission) effect to all geometry materials on this node and its children.
    /// - Parameters:
    ///   - color: The emission color.
    ///   - intensity: The emission intensity. Defaults to 0.5.
    func addGlow(color: UIColor, intensity: CGFloat = 0.5) {
        if let geometry = self.geometry {
            for material in geometry.materials {
                material.emission.contents = color
                material.emission.intensity = intensity
            }
        }
        for child in childNodes {
            child.addGlow(color: color, intensity: intensity)
        }
    }

    /// Removes the glow (emission) from all geometry materials on this node and its children.
    func removeGlow() {
        if let geometry = self.geometry {
            for material in geometry.materials {
                material.emission.contents = UIColor.black
                material.emission.intensity = 0
            }
        }
        for child in childNodes {
            child.removeGlow()
        }
    }

    // MARK: - Fade Animations

    /// Fades the node in by animating opacity from 0 to 1.
    /// - Parameter duration: The animation duration in seconds. Defaults to 0.3.
    func fadeIn(duration: TimeInterval = 0.3) {
        opacity = 0
        let fadeAction = SCNAction.fadeIn(duration: duration)
        fadeAction.timingMode = .easeInEaseOut
        runAction(fadeAction)
    }

    /// Fades the node out by animating opacity to 0.
    /// - Parameters:
    ///   - duration: The animation duration in seconds. Defaults to 0.3.
    ///   - completion: An optional closure called when the animation completes.
    func fadeOut(duration: TimeInterval = 0.3, completion: (() -> Void)? = nil) {
        let fadeAction = SCNAction.fadeOut(duration: duration)
        fadeAction.timingMode = .easeInEaseOut
        if let completion = completion {
            runAction(fadeAction) {
                completion()
            }
        } else {
            runAction(fadeAction)
        }
    }

    /// Crossfades the node opacity to a target value.
    /// - Parameters:
    ///   - targetOpacity: The target opacity value (0.0 to 1.0).
    ///   - duration: The animation duration.
    func fadeTo(opacity targetOpacity: CGFloat, duration: TimeInterval = 0.3) {
        let fadeAction = SCNAction.fadeOpacity(to: targetOpacity, duration: duration)
        fadeAction.timingMode = .easeInEaseOut
        runAction(fadeAction)
    }

    // MARK: - Pulse Animation

    /// Applies a repeating pulse (scale) animation.
    /// - Parameters:
    ///   - scaleFactor: The peak scale multiplier. Defaults to 1.2.
    ///   - duration: The total duration for one pulse cycle. Defaults to 1.0.
    func pulseAnimation(scale scaleFactor: CGFloat = 1.2, duration: TimeInterval = 1.0) {
        let halfDuration = duration / 2.0
        let scaleUp = SCNAction.scale(to: scaleFactor, duration: halfDuration)
        scaleUp.timingMode = .easeInEaseOut
        let scaleDown = SCNAction.scale(to: 1.0, duration: halfDuration)
        scaleDown.timingMode = .easeInEaseOut
        let pulse = SCNAction.sequence([scaleUp, scaleDown])
        let repeatPulse = SCNAction.repeatForever(pulse)
        runAction(repeatPulse, forKey: "pulseAnimation")
    }

    /// Stops the pulse animation if running.
    func stopPulseAnimation() {
        removeAction(forKey: "pulseAnimation")
        let resetScale = SCNAction.scale(to: 1.0, duration: 0.15)
        runAction(resetScale)
    }

    // MARK: - Rotation Animation

    /// Applies a continuous rotation around the given axis.
    /// - Parameters:
    ///   - axis: The rotation axis (e.g., SCNVector3(0, 1, 0) for Y-axis).
    ///   - duration: The time for one full rotation. Defaults to 2.0.
    func spinForever(around axis: SCNVector3 = SCNVector3(0, 1, 0), duration: TimeInterval = 2.0) {
        let rotation = SCNAction.rotate(
            by: .pi * 2,
            around: axis,
            duration: duration
        )
        let repeatRotation = SCNAction.repeatForever(rotation)
        runAction(repeatRotation, forKey: "spinAnimation")
    }

    /// Stops the spin animation if running.
    func stopSpinAnimation() {
        removeAction(forKey: "spinAnimation")
    }

    // MARK: - Position Convenience

    /// Sets the position of the node using individual axis values.
    /// Pass `nil` for any axis to keep its current value.
    /// - Parameters:
    ///   - x: The x position, or nil to keep current.
    ///   - y: The y position, or nil to keep current.
    ///   - z: The z position, or nil to keep current.
    func setPosition(x: Float? = nil, y: Float? = nil, z: Float? = nil) {
        var pos = position
        if let x = x { pos.x = x }
        if let y = y { pos.y = y }
        if let z = z { pos.z = z }
        position = pos
    }

    // MARK: - Node Search

    /// Finds the first child node whose name starts with the given prefix.
    /// Searches recursively.
    /// - Parameter prefix: The name prefix to search for.
    /// - Returns: The first matching child node, or nil if not found.
    func findChildNode(withPrefix prefix: String) -> SCNNode? {
        for child in childNodes {
            if let name = child.name, name.hasPrefix(prefix) {
                return child
            }
            if let found = child.findChildNode(withPrefix: prefix) {
                return found
            }
        }
        return nil
    }

    /// Finds all child nodes whose names start with the given prefix.
    /// Searches recursively.
    /// - Parameter prefix: The name prefix to search for.
    /// - Returns: An array of matching child nodes.
    func findChildNodes(withPrefix prefix: String) -> [SCNNode] {
        var results: [SCNNode] = []
        for child in childNodes {
            if let name = child.name, name.hasPrefix(prefix) {
                results.append(child)
            }
            results.append(contentsOf: child.findChildNodes(withPrefix: prefix))
        }
        return results
    }

    // MARK: - World Direction Convenience

    /// The node's forward direction in world space (negative Z axis).
    var worldFront: SCNVector3 {
        let localFront = SCNVector3(0, 0, -1)
        let worldFront = presentation.convertVector(localFront, to: nil)
        return worldFront
    }

    /// The node's right direction in world space (positive X axis).
    var worldRight: SCNVector3 {
        let localRight = SCNVector3(1, 0, 0)
        let worldRight = presentation.convertVector(localRight, to: nil)
        return worldRight
    }

    /// The node's up direction in world space (positive Y axis).
    var worldUp: SCNVector3 {
        let localUp = SCNVector3(0, 1, 0)
        let worldUp = presentation.convertVector(localUp, to: nil)
        return worldUp
    }

    // MARK: - Bounding Box Helpers

    /// Returns the size of the node's bounding box.
    var boundingBoxSize: SCNVector3 {
        let (minBound, maxBound) = boundingBox
        return SCNVector3(
            maxBound.x - minBound.x,
            maxBound.y - minBound.y,
            maxBound.z - minBound.z
        )
    }

    /// Returns the center of the node's bounding box in local space.
    var boundingBoxCenter: SCNVector3 {
        let (minBound, maxBound) = boundingBox
        return SCNVector3(
            (minBound.x + maxBound.x) / 2,
            (minBound.y + maxBound.y) / 2,
            (minBound.z + maxBound.z) / 2
        )
    }
}
