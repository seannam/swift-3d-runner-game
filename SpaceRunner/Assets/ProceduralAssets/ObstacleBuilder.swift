import SceneKit
import UIKit

// MARK: - ObstacleBuilder
/// Builds obstacle 3D models from SceneKit primitives.
/// Visual language: RED = danger. Uses neon-red and warning-orange materials.
final class ObstacleBuilder {

    private let materials = MaterialLibrary.shared

    // MARK: - Barrier (Jump Over)

    /// Wide barrier the player must jump over.
    /// Width = 2.2 (one lane), height = 1.5, depth = 0.5. Sits on the floor.
    func buildBarrier() -> SCNNode {
        let root = SCNNode()
        root.name = "barrier"

        // Main body
        let body = SCNBox(width: 2.2, height: 1.5, length: 0.5, chamferRadius: 0.05)
        body.firstMaterial = materials.darkMetalMaterial()
        let bodyNode = SCNNode(geometry: body)
        bodyNode.position = SCNVector3(0, 0.75, 0)
        root.addChildNode(bodyNode)

        // Red neon trim on top edge
        let topTrim = SCNBox(width: 2.2, height: 0.06, length: 0.52, chamferRadius: 0)
        topTrim.firstMaterial = materials.dangerRedNeon()
        let topTrimNode = SCNNode(geometry: topTrim)
        topTrimNode.position = SCNVector3(0, 1.5, 0)
        root.addChildNode(topTrimNode)

        // Red neon trim on front face (horizontal stripe)
        let frontStripe = SCNBox(width: 2.1, height: 0.04, length: 0.01, chamferRadius: 0)
        frontStripe.firstMaterial = materials.dangerRedNeon()
        let frontStripeNode = SCNNode(geometry: frontStripe)
        frontStripeNode.position = SCNVector3(0, 1.0, 0.26)
        root.addChildNode(frontStripeNode)

        // Warning chevrons (V shapes using rotated boxes)
        for xOff: Float in stride(from: -0.8, through: 0.8, by: 0.4) {
            let chevronLeft = SCNBox(width: 0.15, height: 0.04, length: 0.01, chamferRadius: 0)
            chevronLeft.firstMaterial = materials.warningOrangeNeon()
            let clNode = SCNNode(geometry: chevronLeft)
            clNode.position = SCNVector3(xOff - 0.05, 0.5, 0.26)
            clNode.eulerAngles = SCNVector3(0, 0, Float.pi * 0.15)
            root.addChildNode(clNode)

            let chevronRight = SCNBox(width: 0.15, height: 0.04, length: 0.01, chamferRadius: 0)
            chevronRight.firstMaterial = materials.warningOrangeNeon()
            let crNode = SCNNode(geometry: chevronRight)
            crNode.position = SCNVector3(xOff + 0.05, 0.5, 0.26)
            crNode.eulerAngles = SCNVector3(0, 0, -Float.pi * 0.15)
            root.addChildNode(crNode)
        }

        return root
    }

    // MARK: - Low Barrier (Slide Under)

    /// Horizontal bar at y=2.0 height with vertical supports.
    func buildLowBarrier() -> SCNNode {
        let root = SCNNode()
        root.name = "lowBarrier"

        // Horizontal bar
        let bar = SCNBox(width: 2.2, height: 0.4, length: 0.5, chamferRadius: 0.04)
        bar.firstMaterial = materials.darkMetalMaterial()
        let barNode = SCNNode(geometry: bar)
        barNode.position = SCNVector3(0, 2.0, 0)
        root.addChildNode(barNode)

        // Red neon underside
        let underTrim = SCNBox(width: 2.2, height: 0.04, length: 0.52, chamferRadius: 0)
        underTrim.firstMaterial = materials.dangerRedNeon()
        let underTrimNode = SCNNode(geometry: underTrim)
        underTrimNode.position = SCNVector3(0, 1.78, 0)
        root.addChildNode(underTrimNode)

        // Left vertical support
        let leftSupport = SCNCylinder(radius: 0.06, height: 6.0)
        leftSupport.radialSegmentCount = 12
        leftSupport.firstMaterial = materials.metalMaterial(color: UIColor(white: 0.2, alpha: 1.0), roughness: 0.5)
        let leftNode = SCNNode(geometry: leftSupport)
        leftNode.position = SCNVector3(-1.0, 3.0, 0)
        root.addChildNode(leftNode)

        // Right vertical support
        let rightSupport = SCNCylinder(radius: 0.06, height: 6.0)
        rightSupport.radialSegmentCount = 12
        rightSupport.firstMaterial = materials.metalMaterial(color: UIColor(white: 0.2, alpha: 1.0), roughness: 0.5)
        let rightNode = SCNNode(geometry: rightSupport)
        rightNode.position = SCNVector3(1.0, 3.0, 0)
        root.addChildNode(rightNode)

        // Dangling warning strips
        let dangleGeo = SCNBox(width: 0.04, height: 0.4, length: 0.01, chamferRadius: 0)
        dangleGeo.firstMaterial = materials.warningOrangeNeon()
        for x: Float in stride(from: -0.9, through: 0.9, by: 0.3) {
            let dangle = SCNNode(geometry: dangleGeo)
            dangle.position = SCNVector3(x, 1.58, 0.25)
            root.addChildNode(dangle)
        }

        return root
    }

    // MARK: - Wall (Full Height)

    /// Full-height wall blocking lanes. Width scales with lane count.
    func buildWall(lanes: Int = 1) -> SCNNode {
        let root = SCNNode()
        root.name = "wall"

        let wallWidth: CGFloat = CGFloat(lanes) * 2.5 + 0.2
        let wallHeight: CGFloat = 6.0

        let wallGeo = SCNBox(width: wallWidth, height: wallHeight, length: 0.4, chamferRadius: 0)
        wallGeo.firstMaterial = materials.metalMaterial(color: UIColor(white: 0.12, alpha: 1.0), roughness: 0.6)
        let wallNode = SCNNode(geometry: wallGeo)
        wallNode.position = SCNVector3(0, Float(wallHeight) / 2.0, 0)
        root.addChildNode(wallNode)

        // Red neon edges
        let edgeMat = materials.dangerRedNeon()

        // Left edge
        let leftEdge = SCNBox(width: 0.06, height: wallHeight, length: 0.42, chamferRadius: 0)
        leftEdge.firstMaterial = edgeMat
        let leftEdgeNode = SCNNode(geometry: leftEdge)
        leftEdgeNode.position = SCNVector3(-Float(wallWidth) / 2.0, Float(wallHeight) / 2.0, 0)
        root.addChildNode(leftEdgeNode)

        // Right edge
        let rightEdge = SCNBox(width: 0.06, height: wallHeight, length: 0.42, chamferRadius: 0)
        rightEdge.firstMaterial = edgeMat
        let rightEdgeNode = SCNNode(geometry: rightEdge)
        rightEdgeNode.position = SCNVector3(Float(wallWidth) / 2.0, Float(wallHeight) / 2.0, 0)
        root.addChildNode(rightEdgeNode)

        // Horizontal red stripes on face
        for y: Float in stride(from: 1.0, through: 5.0, by: 2.0) {
            let stripe = SCNBox(width: wallWidth - 0.2, height: 0.04, length: 0.01, chamferRadius: 0)
            stripe.firstMaterial = edgeMat
            let stripeNode = SCNNode(geometry: stripe)
            stripeNode.position = SCNVector3(0, y, 0.21)
            root.addChildNode(stripeNode)
        }

        // X pattern on the face using two diagonal boxes
        let diagLength = sqrt(Float(wallWidth * wallWidth) + Float(wallHeight * wallHeight)) * 0.5
        let diagGeo = SCNBox(width: CGFloat(diagLength), height: 0.04, length: 0.01, chamferRadius: 0)
        diagGeo.firstMaterial = materials.neonMaterial(
            color: UIColor(red: 1.0, green: 0.2, blue: 0.2, alpha: 1.0), intensity: 1.5
        )

        let diag1 = SCNNode(geometry: diagGeo)
        diag1.position = SCNVector3(0, Float(wallHeight) / 2.0, 0.21)
        let angle = atan2(Float(wallHeight), Float(wallWidth))
        diag1.eulerAngles = SCNVector3(0, 0, angle)
        root.addChildNode(diag1)

        let diag2 = SCNNode(geometry: diagGeo)
        diag2.position = SCNVector3(0, Float(wallHeight) / 2.0, 0.21)
        diag2.eulerAngles = SCNVector3(0, 0, -angle)
        root.addChildNode(diag2)

        return root
    }

    // MARK: - Laser Gate

    /// Two vertical posts with a horizontal laser beam between them.
    func buildLaserGate() -> SCNNode {
        let root = SCNNode()
        root.name = "laserGate"

        let postHeight: Float = 3.0
        let postRadius: CGFloat = 0.08
        let gateWidth: Float = 2.2

        // Left post
        let leftPost = SCNCylinder(radius: postRadius, height: CGFloat(postHeight))
        leftPost.radialSegmentCount = 16
        leftPost.firstMaterial = materials.metalMaterial(color: UIColor(white: 0.2, alpha: 1.0), roughness: 0.4)
        let leftPostNode = SCNNode(geometry: leftPost)
        leftPostNode.position = SCNVector3(-gateWidth / 2.0, postHeight / 2.0, 0)
        root.addChildNode(leftPostNode)

        // Right post
        let rightPost = SCNCylinder(radius: postRadius, height: CGFloat(postHeight))
        rightPost.radialSegmentCount = 16
        rightPost.firstMaterial = materials.metalMaterial(color: UIColor(white: 0.2, alpha: 1.0), roughness: 0.4)
        let rightPostNode = SCNNode(geometry: rightPost)
        rightPostNode.position = SCNVector3(gateWidth / 2.0, postHeight / 2.0, 0)
        root.addChildNode(rightPostNode)

        // Laser beam (horizontal cylinder)
        let beamRadius: CGFloat = 0.04
        let beam = SCNCylinder(radius: beamRadius, height: CGFloat(gateWidth))
        beam.radialSegmentCount = 12
        beam.firstMaterial = materials.hologramMaterial(color: UIColor(red: 1.0, green: 0.0, blue: 0.0, alpha: 1.0))
        let beamNode = SCNNode(geometry: beam)
        beamNode.position = SCNVector3(0, 1.2, 0)
        beamNode.eulerAngles = SCNVector3(0, 0, Float.pi / 2.0)
        beamNode.name = "laserBeam"
        root.addChildNode(beamNode)

        // Second beam higher up
        let beam2 = SCNCylinder(radius: beamRadius, height: CGFloat(gateWidth))
        beam2.radialSegmentCount = 12
        beam2.firstMaterial = materials.hologramMaterial(color: UIColor(red: 1.0, green: 0.0, blue: 0.0, alpha: 1.0))
        let beam2Node = SCNNode(geometry: beam2)
        beam2Node.position = SCNVector3(0, 2.0, 0)
        beam2Node.eulerAngles = SCNVector3(0, 0, Float.pi / 2.0)
        root.addChildNode(beam2Node)

        // Glow core in the beam center
        let glowCore = SCNBox(width: CGFloat(gateWidth), height: 0.15, length: 0.15, chamferRadius: 0.07)
        glowCore.firstMaterial = materials.neonMaterial(
            color: UIColor(red: 1.0, green: 0.0, blue: 0.0, alpha: 1.0), intensity: 3.0
        )
        let glowNode = SCNNode(geometry: glowCore)
        glowNode.position = SCNVector3(0, 1.6, 0)
        glowNode.opacity = 0.6
        root.addChildNode(glowNode)

        // Emitter spheres at connection points
        let emitterGeo = SCNSphere(radius: 0.1)
        emitterGeo.segmentCount = 16
        emitterGeo.firstMaterial = materials.neonMaterial(
            color: UIColor(red: 1.0, green: 0.15, blue: 0.15, alpha: 1.0), intensity: 3.0
        )

        let emitterPositions: [SCNVector3] = [
            SCNVector3(-gateWidth / 2.0, 1.2, 0),
            SCNVector3(gateWidth / 2.0, 1.2, 0),
            SCNVector3(-gateWidth / 2.0, 2.0, 0),
            SCNVector3(gateWidth / 2.0, 2.0, 0)
        ]

        for pos in emitterPositions {
            let emitter = SCNNode(geometry: emitterGeo)
            emitter.position = pos
            root.addChildNode(emitter)
        }

        // Pulse animation on the beams
        let pulseAction = SCNAction.sequence([
            SCNAction.fadeOpacity(to: 0.3, duration: 0.4),
            SCNAction.fadeOpacity(to: 1.0, duration: 0.4)
        ])
        beamNode.runAction(SCNAction.repeatForever(pulseAction))
        beam2Node.runAction(SCNAction.repeatForever(pulseAction))

        return root
    }

    // MARK: - Moving Obstacle

    /// Floating drone/orb with orbiting ring. Neon-orange, bobs up and down.
    func buildMovingObstacle() -> SCNNode {
        let root = SCNNode()
        root.name = "movingObstacle"

        // Core sphere
        let core = SCNSphere(radius: 0.4)
        core.segmentCount = 24
        core.firstMaterial = materials.warningOrangeNeon()
        let coreNode = SCNNode(geometry: core)
        coreNode.position = SCNVector3(0, 1.5, 0)
        root.addChildNode(coreNode)

        // Orbiting ring (torus)
        let ring = SCNTorus(ringRadius: 0.65, pipeRadius: 0.04)
        ring.firstMaterial = materials.neonMaterial(
            color: UIColor(red: 1.0, green: 0.4, blue: 0.0, alpha: 1.0), intensity: 2.5
        )
        let ringNode = SCNNode(geometry: ring)
        ringNode.position = SCNVector3(0, 1.5, 0)
        ringNode.eulerAngles = SCNVector3(Float.pi * 0.3, 0, 0)
        root.addChildNode(ringNode)

        // Inner eye glow
        let eye = SCNSphere(radius: 0.15)
        eye.segmentCount = 16
        eye.firstMaterial = materials.neonMaterial(
            color: UIColor(red: 1.0, green: 0.0, blue: 0.0, alpha: 1.0), intensity: 4.0
        )
        let eyeNode = SCNNode(geometry: eye)
        eyeNode.position = SCNVector3(0, 1.5, 0.3)
        root.addChildNode(eyeNode)

        // Spin the ring
        let spinAction = SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: 2.0)
        ringNode.runAction(SCNAction.repeatForever(spinAction))

        // Bob up and down
        let bobUp = SCNAction.moveBy(x: 0, y: 0.3, z: 0, duration: 1.0)
        bobUp.timingMode = .easeInEaseOut
        let bobDown = SCNAction.moveBy(x: 0, y: -0.3, z: 0, duration: 1.0)
        bobDown.timingMode = .easeInEaseOut
        let bobAction = SCNAction.sequence([bobUp, bobDown])
        root.runAction(SCNAction.repeatForever(bobAction))

        return root
    }

    // MARK: - Gap

    /// Invisible trigger node for gap obstacles (the floor is removed separately).
    func buildGap() -> SCNNode {
        let root = SCNNode()
        root.name = "gap"

        // Invisible trigger volume
        let triggerGeo = SCNBox(width: 2.5, height: 2.0, length: 3.0, chamferRadius: 0)
        let invisMat = SCNMaterial()
        invisMat.diffuse.contents = UIColor.clear
        invisMat.transparency = 0.0
        invisMat.lightingModel = .constant
        triggerGeo.firstMaterial = invisMat
        let triggerNode = SCNNode(geometry: triggerGeo)
        triggerNode.position = SCNVector3(0, 1.0, 0)
        triggerNode.name = "gapTrigger"
        triggerNode.opacity = 0.0
        root.addChildNode(triggerNode)

        // Warning edge neon strips (visible edges of the gap)
        let edgeGeo = SCNBox(width: 2.6, height: 0.06, length: 0.06, chamferRadius: 0)
        edgeGeo.firstMaterial = materials.dangerRedNeon()

        let frontEdge = SCNNode(geometry: edgeGeo)
        frontEdge.position = SCNVector3(0, 0.1, 1.5)
        root.addChildNode(frontEdge)

        let backEdge = SCNNode(geometry: edgeGeo)
        backEdge.position = SCNVector3(0, 0.1, -1.5)
        root.addChildNode(backEdge)

        return root
    }

    // MARK: - Double Barrier

    /// Two barriers side by side, blocking two lanes.
    func buildDoubleBarrier() -> SCNNode {
        let root = SCNNode()
        root.name = "doubleBarrier"

        // Build two barriers slightly wider total coverage
        let body = SCNBox(width: 4.8, height: 1.5, length: 0.5, chamferRadius: 0.05)
        body.firstMaterial = materials.darkMetalMaterial()
        let bodyNode = SCNNode(geometry: body)
        bodyNode.position = SCNVector3(0, 0.75, 0)
        root.addChildNode(bodyNode)

        // Red neon top edge
        let topTrim = SCNBox(width: 4.8, height: 0.06, length: 0.52, chamferRadius: 0)
        topTrim.firstMaterial = materials.dangerRedNeon()
        let topTrimNode = SCNNode(geometry: topTrim)
        topTrimNode.position = SCNVector3(0, 1.5, 0)
        root.addChildNode(topTrimNode)

        // Center divider neon
        let divider = SCNBox(width: 0.06, height: 1.5, length: 0.52, chamferRadius: 0)
        divider.firstMaterial = materials.dangerRedNeon()
        let dividerNode = SCNNode(geometry: divider)
        dividerNode.position = SCNVector3(0, 0.75, 0)
        root.addChildNode(dividerNode)

        // Front warning stripes
        let stripeGeo = SCNBox(width: 0.3, height: 0.04, length: 0.01, chamferRadius: 0)
        stripeGeo.firstMaterial = materials.warningOrangeNeon()
        for x: Float in stride(from: -2.0, through: 2.0, by: 0.5) {
            let stripe = SCNNode(geometry: stripeGeo)
            stripe.position = SCNVector3(x, 0.5, 0.26)
            stripe.eulerAngles = SCNVector3(0, 0, Float.pi * 0.25)
            root.addChildNode(stripe)
        }

        return root
    }
}
