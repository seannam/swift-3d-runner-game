import SceneKit
import UIKit

// MARK: - CharacterBuilder
/// Builds the player astronaut character from SceneKit primitives.
/// Total height is approximately 1.8 units, centered at origin.
final class CharacterBuilder {

    private let materials = MaterialLibrary.shared

    // MARK: - Public API

    /// Builds a full astronaut character node with the given skin.
    /// Named child nodes: "body", "head", "leftArm", "rightArm", "leftLeg", "rightLeg", "jetpack"
    func buildCharacter(skinId: String = "default") -> SCNNode {
        let colors = SkinManager.shared.colorForSkin(id: skinId)
        let primary = colors.primary
        let accent = colors.accent
        let isPhantom = (skinId == "phantom")
        let isGold = (skinId == "gold")

        let root = SCNNode()
        root.name = "character"

        // Body / Torso -- center of mass around y = 0.9 (legs below, head above)
        let body = buildBody(primary: primary, isPhantom: isPhantom, isGold: isGold)
        body.name = "body"
        body.position = SCNVector3(0, 0.75, 0)
        root.addChildNode(body)

        // Head
        let head = buildHead(accent: accent, isPhantom: isPhantom)
        head.name = "head"
        head.position = SCNVector3(0, 1.5, 0)
        root.addChildNode(head)

        // Arms
        let leftArm = buildArm(primary: primary, isPhantom: isPhantom, isGold: isGold)
        leftArm.name = "leftArm"
        leftArm.position = SCNVector3(-0.38, 0.95, 0)
        leftArm.eulerAngles = SCNVector3(0, 0, Float.pi * 0.08)
        root.addChildNode(leftArm)

        let rightArm = buildArm(primary: primary, isPhantom: isPhantom, isGold: isGold)
        rightArm.name = "rightArm"
        rightArm.position = SCNVector3(0.38, 0.95, 0)
        rightArm.eulerAngles = SCNVector3(0, 0, -Float.pi * 0.08)
        root.addChildNode(rightArm)

        // Legs
        let leftLeg = buildLeg(primary: primary, isPhantom: isPhantom, isGold: isGold)
        leftLeg.name = "leftLeg"
        leftLeg.position = SCNVector3(-0.15, 0.25, 0)
        root.addChildNode(leftLeg)

        let rightLeg = buildLeg(primary: primary, isPhantom: isPhantom, isGold: isGold)
        rightLeg.name = "rightLeg"
        rightLeg.position = SCNVector3(0.15, 0.25, 0)
        root.addChildNode(rightLeg)

        // Jetpack
        let jetpack = buildJetpack(accent: accent)
        jetpack.name = "jetpack"
        jetpack.position = SCNVector3(0, 0.8, -0.3)
        root.addChildNode(jetpack)

        return root
    }

    // MARK: - Body Parts

    private func buildBody(primary: UIColor, isPhantom: Bool, isGold: Bool) -> SCNNode {
        let capsule = SCNCapsule(capRadius: 0.25, height: 1.2)
        capsule.radialSegmentCount = 24
        let node = SCNNode(geometry: capsule)

        if isGold {
            capsule.firstMaterial = materials.metalMaterial(color: primary, roughness: 0.2)
        } else if isPhantom {
            capsule.firstMaterial = materials.glassMaterial(color: primary, transparency: 0.5)
        } else {
            capsule.firstMaterial = materials.neonMaterial(color: primary, intensity: 0.8)
        }

        // Belt detail -- thin torus around the waist
        let belt = SCNTorus(ringRadius: 0.26, pipeRadius: 0.03)
        belt.firstMaterial = materials.neonMaterial(color: .white, intensity: 1.5)
        let beltNode = SCNNode(geometry: belt)
        beltNode.position = SCNVector3(0, -0.1, 0)
        node.addChildNode(beltNode)

        return node
    }

    private func buildHead(accent: UIColor, isPhantom: Bool) -> SCNNode {
        let headRoot = SCNNode()

        // Helmet sphere
        let helmet = SCNSphere(radius: 0.22)
        helmet.segmentCount = 24
        helmet.firstMaterial = materials.metalMaterial(color: UIColor(white: 0.25, alpha: 1.0), roughness: 0.4)
        let helmetNode = SCNNode(geometry: helmet)
        headRoot.addChildNode(helmetNode)

        // Visor -- half-sphere (front facing)
        let visor = SCNSphere(radius: 0.19)
        visor.segmentCount = 24
        if isPhantom {
            visor.firstMaterial = materials.glassMaterial(color: accent, transparency: 0.4)
        } else {
            visor.firstMaterial = materials.glassMaterial(color: accent, transparency: 0.3)
        }
        let visorNode = SCNNode(geometry: visor)
        visorNode.position = SCNVector3(0, 0.02, 0.08)
        visorNode.scale = SCNVector3(1.0, 0.85, 0.6)
        headRoot.addChildNode(visorNode)

        // Antenna nub on top
        let antenna = SCNCylinder(radius: 0.015, height: 0.1)
        antenna.firstMaterial = materials.metalMaterial(color: UIColor(white: 0.5, alpha: 1.0), roughness: 0.3)
        let antennaNode = SCNNode(geometry: antenna)
        antennaNode.position = SCNVector3(0, 0.25, 0)
        headRoot.addChildNode(antennaNode)

        // Antenna tip glow
        let antennaTip = SCNSphere(radius: 0.025)
        antennaTip.firstMaterial = materials.neonMaterial(color: accent, intensity: 3.0)
        let tipNode = SCNNode(geometry: antennaTip)
        tipNode.position = SCNVector3(0, 0.31, 0)
        headRoot.addChildNode(tipNode)

        return headRoot
    }

    private func buildArm(primary: UIColor, isPhantom: Bool, isGold: Bool) -> SCNNode {
        let capsule = SCNCapsule(capRadius: 0.08, height: 0.5)
        capsule.radialSegmentCount = 12

        if isGold {
            capsule.firstMaterial = materials.metalMaterial(color: primary, roughness: 0.2)
        } else if isPhantom {
            capsule.firstMaterial = materials.glassMaterial(color: primary, transparency: 0.5)
        } else {
            capsule.firstMaterial = materials.neonMaterial(color: primary, intensity: 0.6)
        }

        let node = SCNNode(geometry: capsule)

        // Shoulder joint sphere
        let shoulder = SCNSphere(radius: 0.09)
        shoulder.firstMaterial = materials.metalMaterial(color: UIColor(white: 0.3, alpha: 1.0), roughness: 0.4)
        let shoulderNode = SCNNode(geometry: shoulder)
        shoulderNode.position = SCNVector3(0, 0.22, 0)
        node.addChildNode(shoulderNode)

        return node
    }

    private func buildLeg(primary: UIColor, isPhantom: Bool, isGold: Bool) -> SCNNode {
        let capsule = SCNCapsule(capRadius: 0.1, height: 0.5)
        capsule.radialSegmentCount = 12

        if isGold {
            capsule.firstMaterial = materials.metalMaterial(color: primary, roughness: 0.2)
        } else if isPhantom {
            capsule.firstMaterial = materials.glassMaterial(color: primary, transparency: 0.5)
        } else {
            let darkerPrimary = primary.darkened(by: 0.2)
            capsule.firstMaterial = materials.neonMaterial(color: darkerPrimary, intensity: 0.5)
        }

        let node = SCNNode(geometry: capsule)

        // Boot detail at bottom
        let boot = SCNBox(width: 0.14, height: 0.08, length: 0.18, chamferRadius: 0.02)
        boot.firstMaterial = materials.metalMaterial(color: UIColor(white: 0.2, alpha: 1.0), roughness: 0.5)
        let bootNode = SCNNode(geometry: boot)
        bootNode.position = SCNVector3(0, -0.25, 0.02)
        node.addChildNode(bootNode)

        return node
    }

    private func buildJetpack(accent: UIColor) -> SCNNode {
        let jpRoot = SCNNode()

        // Main body
        let body = SCNBox(width: 0.3, height: 0.4, length: 0.15, chamferRadius: 0.03)
        body.firstMaterial = materials.metalMaterial(color: UIColor(white: 0.2, alpha: 1.0), roughness: 0.4)
        let bodyNode = SCNNode(geometry: body)
        jpRoot.addChildNode(bodyNode)

        // Left thruster
        let leftThruster = buildThruster(accent: accent)
        leftThruster.position = SCNVector3(-0.12, -0.25, 0)
        jpRoot.addChildNode(leftThruster)

        // Right thruster
        let rightThruster = buildThruster(accent: accent)
        rightThruster.position = SCNVector3(0.12, -0.25, 0)
        jpRoot.addChildNode(rightThruster)

        // Top detail -- small cylinder
        let topCap = SCNCylinder(radius: 0.06, height: 0.05)
        topCap.firstMaterial = materials.neonMaterial(color: accent, intensity: 1.5)
        let topCapNode = SCNNode(geometry: topCap)
        topCapNode.position = SCNVector3(0, 0.22, 0)
        jpRoot.addChildNode(topCapNode)

        return jpRoot
    }

    private func buildThruster(accent: UIColor) -> SCNNode {
        let thrusterRoot = SCNNode()

        let cylinder = SCNCylinder(radius: 0.06, height: 0.15)
        cylinder.radialSegmentCount = 16
        cylinder.firstMaterial = materials.metalMaterial(color: UIColor(white: 0.15, alpha: 1.0), roughness: 0.3)
        let cylNode = SCNNode(geometry: cylinder)
        thrusterRoot.addChildNode(cylNode)

        // Neon glow tip at the bottom
        let tip = SCNCylinder(radius: 0.055, height: 0.02)
        tip.firstMaterial = materials.neonMaterial(color: accent, intensity: 3.0)
        let tipNode = SCNNode(geometry: tip)
        tipNode.position = SCNVector3(0, -0.08, 0)
        thrusterRoot.addChildNode(tipNode)

        // Inner glow sphere
        let glow = SCNSphere(radius: 0.04)
        glow.firstMaterial = materials.neonMaterial(
            color: UIColor(red: 1.0, green: 0.6, blue: 0.1, alpha: 1.0),
            intensity: 4.0
        )
        let glowNode = SCNNode(geometry: glow)
        glowNode.position = SCNVector3(0, -0.09, 0)
        thrusterRoot.addChildNode(glowNode)

        return thrusterRoot
    }
}

// MARK: - UIColor Helpers

extension UIColor {
    func darkened(by factor: CGFloat) -> UIColor {
        var r: CGFloat = 0; var g: CGFloat = 0; var b: CGFloat = 0; var a: CGFloat = 0
        getRed(&r, green: &g, blue: &b, alpha: &a)
        return UIColor(
            red: max(r - factor, 0),
            green: max(g - factor, 0),
            blue: max(b - factor, 0),
            alpha: a
        )
    }

    func lightened(by factor: CGFloat) -> UIColor {
        var r: CGFloat = 0; var g: CGFloat = 0; var b: CGFloat = 0; var a: CGFloat = 0
        getRed(&r, green: &g, blue: &b, alpha: &a)
        return UIColor(
            red: min(r + factor, 1),
            green: min(g + factor, 1),
            blue: min(b + factor, 1),
            alpha: a
        )
    }
}
