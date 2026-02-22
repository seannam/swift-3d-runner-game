import SceneKit
import UIKit

// MARK: - CollectibleBuilder
/// Builds collectible 3D models from SceneKit primitives.
/// All collectibles float at y=1.0 and have continuous rotation/bob animations.
final class CollectibleBuilder {

    private let materials = MaterialLibrary.shared

    /// Standard float height for all collectibles.
    private let floatHeight: Float = 1.0

    // MARK: - Coin

    /// Flat gold cylinder with spinning animation and subtle glow.
    func buildCoin() -> SCNNode {
        let root = SCNNode()
        root.name = "coin"

        let coin = SCNCylinder(radius: 0.3, height: 0.05)
        coin.radialSegmentCount = 24
        coin.firstMaterial = materials.metalMaterial(
            color: UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0), roughness: 0.2
        )
        let coinNode = SCNNode(geometry: coin)
        // Tilt so the flat face is visible from the front
        coinNode.eulerAngles = SCNVector3(Float.pi / 2.0, 0, 0)
        root.addChildNode(coinNode)

        // Subtle outer glow ring
        let glow = SCNTorus(ringRadius: 0.32, pipeRadius: 0.02)
        glow.firstMaterial = materials.neonMaterial(
            color: UIColor(red: 1.0, green: 0.9, blue: 0.3, alpha: 1.0), intensity: 2.0
        )
        let glowNode = SCNNode(geometry: glow)
        root.addChildNode(glowNode)

        // Center emblem (small raised circle)
        let emblem = SCNCylinder(radius: 0.12, height: 0.06)
        emblem.radialSegmentCount = 16
        emblem.firstMaterial = materials.neonMaterial(
            color: UIColor(red: 1.0, green: 0.95, blue: 0.4, alpha: 1.0), intensity: 1.5
        )
        let emblemNode = SCNNode(geometry: emblem)
        emblemNode.eulerAngles = SCNVector3(Float.pi / 2.0, 0, 0)
        root.addChildNode(emblemNode)

        root.position = SCNVector3(0, floatHeight, 0)
        applySpinAndBob(to: root)

        return root
    }

    // MARK: - Gem

    /// Octahedron shape (two pyramids joined base-to-base), purple/magenta neon, spinning + bobbing.
    func buildGem() -> SCNNode {
        let root = SCNNode()
        root.name = "gem"

        let gemMat = materials.neonMaterial(
            color: UIColor(red: 0.7, green: 0.0, blue: 1.0, alpha: 1.0), intensity: 2.5
        )

        // Top pyramid
        let topPyramid = SCNPyramid(width: 0.4, height: 0.35, length: 0.4)
        topPyramid.firstMaterial = gemMat
        let topNode = SCNNode(geometry: topPyramid)
        topNode.position = SCNVector3(0, 0, 0)
        root.addChildNode(topNode)

        // Bottom pyramid (inverted)
        let bottomPyramid = SCNPyramid(width: 0.4, height: 0.35, length: 0.4)
        bottomPyramid.firstMaterial = gemMat
        let bottomNode = SCNNode(geometry: bottomPyramid)
        bottomNode.eulerAngles = SCNVector3(Float.pi, 0, 0)
        bottomNode.position = SCNVector3(0, 0, 0)
        root.addChildNode(bottomNode)

        // Inner core glow
        let core = SCNSphere(radius: 0.1)
        core.segmentCount = 12
        core.firstMaterial = materials.neonMaterial(
            color: UIColor(red: 1.0, green: 0.0, blue: 0.8, alpha: 1.0), intensity: 4.0
        )
        let coreNode = SCNNode(geometry: core)
        coreNode.position = SCNVector3(0, 0.175, 0)
        root.addChildNode(coreNode)

        root.position = SCNVector3(0, floatHeight, 0)
        applySpinAndBob(to: root, spinDuration: 2.0)

        return root
    }

    // MARK: - Magnet Power-Up

    /// Horseshoe shape approximated with torus segment + cylinders, blue neon, in a translucent sphere.
    func buildMagnetPowerUp() -> SCNNode {
        let root = SCNNode()
        root.name = "magnetPowerUp"

        let magnetRoot = SCNNode()

        // Horseshoe body (torus -- half ring visible)
        let horseshoe = SCNTorus(ringRadius: 0.2, pipeRadius: 0.05)
        horseshoe.firstMaterial = materials.neonMaterial(
            color: UIColor(red: 0.1, green: 0.4, blue: 1.0, alpha: 1.0), intensity: 2.0
        )
        let horseshoeNode = SCNNode(geometry: horseshoe)
        horseshoeNode.eulerAngles = SCNVector3(Float.pi / 2.0, 0, 0)
        magnetRoot.addChildNode(horseshoeNode)

        // Left leg extension
        let leftLeg = SCNCylinder(radius: 0.05, height: 0.15)
        leftLeg.radialSegmentCount = 12
        leftLeg.firstMaterial = materials.neonMaterial(
            color: UIColor(red: 1.0, green: 0.2, blue: 0.2, alpha: 1.0), intensity: 2.0
        )
        let leftLegNode = SCNNode(geometry: leftLeg)
        leftLegNode.position = SCNVector3(-0.2, -0.07, 0)
        magnetRoot.addChildNode(leftLegNode)

        // Right leg extension
        let rightLeg = SCNCylinder(radius: 0.05, height: 0.15)
        rightLeg.radialSegmentCount = 12
        rightLeg.firstMaterial = materials.neonMaterial(
            color: UIColor(red: 1.0, green: 0.2, blue: 0.2, alpha: 1.0), intensity: 2.0
        )
        let rightLegNode = SCNNode(geometry: rightLeg)
        rightLegNode.position = SCNVector3(0.2, -0.07, 0)
        magnetRoot.addChildNode(rightLegNode)

        root.addChildNode(magnetRoot)

        // Translucent sphere shell
        let shell = SCNSphere(radius: 0.35)
        shell.segmentCount = 24
        shell.firstMaterial = materials.glassMaterial(
            color: UIColor(red: 0.1, green: 0.5, blue: 1.0, alpha: 1.0), transparency: 0.2
        )
        let shellNode = SCNNode(geometry: shell)
        root.addChildNode(shellNode)

        root.position = SCNVector3(0, floatHeight, 0)
        applySpinAndBob(to: root, spinDuration: 3.0)

        return root
    }

    // MARK: - Shield Power-Up

    /// Sphere inside a translucent bubble, cyan neon with orbiting ring.
    func buildShieldPowerUp() -> SCNNode {
        let root = SCNNode()
        root.name = "shieldPowerUp"

        // Inner sphere
        let inner = SCNSphere(radius: 0.18)
        inner.segmentCount = 20
        inner.firstMaterial = materials.neonMaterial(
            color: UIColor(red: 0.0, green: 0.9, blue: 1.0, alpha: 1.0), intensity: 2.5
        )
        let innerNode = SCNNode(geometry: inner)
        root.addChildNode(innerNode)

        // Translucent bubble
        let bubble = SCNSphere(radius: 0.35)
        bubble.segmentCount = 24
        bubble.firstMaterial = materials.glassMaterial(
            color: UIColor(red: 0.0, green: 0.8, blue: 1.0, alpha: 1.0), transparency: 0.15
        )
        let bubbleNode = SCNNode(geometry: bubble)
        root.addChildNode(bubbleNode)

        // Orbiting ring
        let ring = SCNTorus(ringRadius: 0.4, pipeRadius: 0.02)
        ring.firstMaterial = materials.neonMaterial(
            color: UIColor(red: 0.0, green: 1.0, blue: 1.0, alpha: 1.0), intensity: 2.0
        )
        let ringNode = SCNNode(geometry: ring)
        ringNode.eulerAngles = SCNVector3(Float.pi * 0.4, 0, 0)
        root.addChildNode(ringNode)

        // Spin the ring
        let ringSpinAction = SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: 2.5)
        ringNode.runAction(SCNAction.repeatForever(ringSpinAction))

        root.position = SCNVector3(0, floatHeight, 0)
        applySpinAndBob(to: root, spinDuration: 4.0)

        return root
    }

    // MARK: - Double Score Power-Up

    /// "2X" made from boxes/geometric shapes, gold neon, rotating.
    func buildDoubleScorePowerUp() -> SCNNode {
        let root = SCNNode()
        root.name = "doubleScorePowerUp"

        let textRoot = SCNNode()
        let goldNeon = materials.neonMaterial(
            color: UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0), intensity: 2.5
        )

        // "2" built from boxes
        let twoTop = SCNBox(width: 0.25, height: 0.05, length: 0.05, chamferRadius: 0)
        twoTop.firstMaterial = goldNeon
        let twoTopNode = SCNNode(geometry: twoTop)
        twoTopNode.position = SCNVector3(-0.15, 0.2, 0)
        textRoot.addChildNode(twoTopNode)

        let twoRight = SCNBox(width: 0.05, height: 0.15, length: 0.05, chamferRadius: 0)
        twoRight.firstMaterial = goldNeon
        let twoRightNode = SCNNode(geometry: twoRight)
        twoRightNode.position = SCNVector3(-0.05, 0.125, 0)
        textRoot.addChildNode(twoRightNode)

        let twoMid = SCNBox(width: 0.25, height: 0.05, length: 0.05, chamferRadius: 0)
        twoMid.firstMaterial = goldNeon
        let twoMidNode = SCNNode(geometry: twoMid)
        twoMidNode.position = SCNVector3(-0.15, 0.05, 0)
        textRoot.addChildNode(twoMidNode)

        let twoLeft = SCNBox(width: 0.05, height: 0.15, length: 0.05, chamferRadius: 0)
        twoLeft.firstMaterial = goldNeon
        let twoLeftNode = SCNNode(geometry: twoLeft)
        twoLeftNode.position = SCNVector3(-0.25, -0.025, 0)
        textRoot.addChildNode(twoLeftNode)

        let twoBottom = SCNBox(width: 0.25, height: 0.05, length: 0.05, chamferRadius: 0)
        twoBottom.firstMaterial = goldNeon
        let twoBottomNode = SCNNode(geometry: twoBottom)
        twoBottomNode.position = SCNVector3(-0.15, -0.1, 0)
        textRoot.addChildNode(twoBottomNode)

        // "X" built from two diagonal boxes
        let xBar1 = SCNBox(width: 0.3, height: 0.05, length: 0.05, chamferRadius: 0)
        xBar1.firstMaterial = goldNeon
        let xBar1Node = SCNNode(geometry: xBar1)
        xBar1Node.position = SCNVector3(0.15, 0.05, 0)
        xBar1Node.eulerAngles = SCNVector3(0, 0, Float.pi * 0.25)
        textRoot.addChildNode(xBar1Node)

        let xBar2 = SCNBox(width: 0.3, height: 0.05, length: 0.05, chamferRadius: 0)
        xBar2.firstMaterial = goldNeon
        let xBar2Node = SCNNode(geometry: xBar2)
        xBar2Node.position = SCNVector3(0.15, 0.05, 0)
        xBar2Node.eulerAngles = SCNVector3(0, 0, -Float.pi * 0.25)
        textRoot.addChildNode(xBar2Node)

        root.addChildNode(textRoot)

        // Background glow disc
        let disc = SCNCylinder(radius: 0.4, height: 0.02)
        disc.radialSegmentCount = 24
        disc.firstMaterial = materials.neonMaterial(
            color: UIColor(red: 1.0, green: 0.9, blue: 0.3, alpha: 1.0), intensity: 1.0
        )
        let discNode = SCNNode(geometry: disc)
        discNode.eulerAngles = SCNVector3(Float.pi / 2.0, 0, 0)
        discNode.position = SCNVector3(0, 0.05, -0.03)
        discNode.opacity = 0.4
        root.addChildNode(discNode)

        root.position = SCNVector3(0, floatHeight, 0)
        applySpinAndBob(to: root, spinDuration: 3.0)

        return root
    }

    // MARK: - Speed Boost Power-Up

    /// Arrow/chevron shape pointing forward, green neon, pulsing.
    func buildSpeedBoostPowerUp() -> SCNNode {
        let root = SCNNode()
        root.name = "speedBoostPowerUp"

        let greenNeon = materials.neonMaterial(
            color: UIColor(red: 0.0, green: 1.0, blue: 0.3, alpha: 1.0), intensity: 2.5
        )

        // Chevron made from two angled boxes
        let barLength: CGFloat = 0.35
        let barThickness: CGFloat = 0.06

        // Left arm of chevron
        let leftArm = SCNBox(width: barLength, height: barThickness, length: barThickness, chamferRadius: 0)
        leftArm.firstMaterial = greenNeon
        let leftArmNode = SCNNode(geometry: leftArm)
        leftArmNode.position = SCNVector3(-0.1, 0, 0.05)
        leftArmNode.eulerAngles = SCNVector3(0, Float.pi * 0.25, 0)
        root.addChildNode(leftArmNode)

        // Right arm of chevron
        let rightArm = SCNBox(width: barLength, height: barThickness, length: barThickness, chamferRadius: 0)
        rightArm.firstMaterial = greenNeon
        let rightArmNode = SCNNode(geometry: rightArm)
        rightArmNode.position = SCNVector3(0.1, 0, 0.05)
        rightArmNode.eulerAngles = SCNVector3(0, -Float.pi * 0.25, 0)
        root.addChildNode(rightArmNode)

        // Second chevron (slightly behind for depth)
        let leftArm2 = SCNBox(width: barLength * 0.8, height: barThickness, length: barThickness, chamferRadius: 0)
        leftArm2.firstMaterial = greenNeon
        let leftArm2Node = SCNNode(geometry: leftArm2)
        leftArm2Node.position = SCNVector3(-0.08, 0, -0.15)
        leftArm2Node.eulerAngles = SCNVector3(0, Float.pi * 0.25, 0)
        leftArm2Node.opacity = 0.7
        root.addChildNode(leftArm2Node)

        let rightArm2 = SCNBox(width: barLength * 0.8, height: barThickness, length: barThickness, chamferRadius: 0)
        rightArm2.firstMaterial = greenNeon
        let rightArm2Node = SCNNode(geometry: rightArm2)
        rightArm2Node.position = SCNVector3(0.08, 0, -0.15)
        rightArm2Node.eulerAngles = SCNVector3(0, -Float.pi * 0.25, 0)
        rightArm2Node.opacity = 0.7
        root.addChildNode(rightArm2Node)

        // Pulse animation
        let pulseUp = SCNAction.scale(to: 1.15, duration: 0.5)
        pulseUp.timingMode = .easeInEaseOut
        let pulseDown = SCNAction.scale(to: 0.9, duration: 0.5)
        pulseDown.timingMode = .easeInEaseOut
        root.runAction(SCNAction.repeatForever(SCNAction.sequence([pulseUp, pulseDown])))

        root.position = SCNVector3(0, floatHeight, 0)
        applySpinAndBob(to: root, spinDuration: 2.5)

        return root
    }

    // MARK: - Mystery Box

    /// Cube with "?" made from small geometry on front face, purple neon, rotating and pulsing.
    func buildMysteryBox() -> SCNNode {
        let root = SCNNode()
        root.name = "mysteryBox"

        // Main cube
        let cube = SCNBox(width: 0.5, height: 0.5, length: 0.5, chamferRadius: 0.05)
        cube.firstMaterial = materials.neonMaterial(
            color: UIColor(red: 0.5, green: 0.0, blue: 0.8, alpha: 1.0), intensity: 1.5
        )
        let cubeNode = SCNNode(geometry: cube)
        root.addChildNode(cubeNode)

        // Build "?" on the front face from small boxes
        let qMarkColor = materials.neonMaterial(
            color: UIColor(red: 1.0, green: 0.0, blue: 1.0, alpha: 1.0), intensity: 3.0
        )

        // Top curve of ?
        let qTop = SCNBox(width: 0.18, height: 0.04, length: 0.02, chamferRadius: 0)
        qTop.firstMaterial = qMarkColor
        let qTopNode = SCNNode(geometry: qTop)
        qTopNode.position = SCNVector3(0, 0.14, 0.26)
        root.addChildNode(qTopNode)

        // Right side of curve
        let qRight = SCNBox(width: 0.04, height: 0.1, length: 0.02, chamferRadius: 0)
        qRight.firstMaterial = qMarkColor
        let qRightNode = SCNNode(geometry: qRight)
        qRightNode.position = SCNVector3(0.08, 0.09, 0.26)
        root.addChildNode(qRightNode)

        // Middle horizontal
        let qMid = SCNBox(width: 0.12, height: 0.04, length: 0.02, chamferRadius: 0)
        qMid.firstMaterial = qMarkColor
        let qMidNode = SCNNode(geometry: qMid)
        qMidNode.position = SCNVector3(0.02, 0.04, 0.26)
        root.addChildNode(qMidNode)

        // Stem going down
        let qStem = SCNBox(width: 0.04, height: 0.08, length: 0.02, chamferRadius: 0)
        qStem.firstMaterial = qMarkColor
        let qStemNode = SCNNode(geometry: qStem)
        qStemNode.position = SCNVector3(0, -0.02, 0.26)
        root.addChildNode(qStemNode)

        // Dot at bottom
        let qDot = SCNSphere(radius: 0.03)
        qDot.segmentCount = 12
        qDot.firstMaterial = qMarkColor
        let qDotNode = SCNNode(geometry: qDot)
        qDotNode.position = SCNVector3(0, -0.12, 0.26)
        root.addChildNode(qDotNode)

        // Edge glow (thin torus frame around cube)
        let frame = SCNTorus(ringRadius: 0.38, pipeRadius: 0.015)
        frame.firstMaterial = materials.neonMaterial(
            color: UIColor(red: 0.8, green: 0.0, blue: 1.0, alpha: 1.0), intensity: 2.0
        )
        let frameNode = SCNNode(geometry: frame)
        root.addChildNode(frameNode)

        // Pulsing animation
        let pulse = SCNAction.sequence([
            SCNAction.fadeOpacity(to: 0.6, duration: 0.8),
            SCNAction.fadeOpacity(to: 1.0, duration: 0.8)
        ])
        root.runAction(SCNAction.repeatForever(pulse))

        root.position = SCNVector3(0, floatHeight, 0)
        applySpinAndBob(to: root, spinDuration: 3.5)

        return root
    }

    // MARK: - Animation Helpers

    /// Applies a continuous Y-axis spin and vertical bobbing to a node.
    private func applySpinAndBob(to node: SCNNode, spinDuration: TimeInterval = 2.0, bobHeight: CGFloat = 0.15) {
        // Spin around Y axis
        let spin = SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: spinDuration)
        node.runAction(SCNAction.repeatForever(spin), forKey: "spin")

        // Bob up and down
        let baseY = CGFloat(node.position.y)
        let bobUp = SCNAction.move(to: SCNVector3(node.position.x, Float(baseY + bobHeight), node.position.z),
                                    duration: 0.8)
        bobUp.timingMode = .easeInEaseOut
        let bobDown = SCNAction.move(to: SCNVector3(node.position.x, Float(baseY - bobHeight), node.position.z),
                                      duration: 0.8)
        bobDown.timingMode = .easeInEaseOut
        node.runAction(SCNAction.repeatForever(SCNAction.sequence([bobUp, bobDown])), forKey: "bob")
    }
}
