import SceneKit
import UIKit

// MARK: - EnvironmentBuilder
/// Builds corridor/environment chunks for the SpaceRunner game.
/// Corridor: 10 wide, 6 tall, chunks are 50 units long.
/// 3 lanes at x = [-2.5, 0, 2.5].
final class EnvironmentBuilder {

    private let materials = MaterialLibrary.shared

    // MARK: - Constants

    private let corridorWidth: Float = 10.0
    private let corridorHeight: Float = 6.0
    private let wallThickness: Float = 0.3
    private let floorThickness: Float = 0.2
    private let ceilingThickness: Float = 0.2
    private let wallXOffset: Float = 5.15
    private let neonTrimThickness: Float = 0.04
    private let neonTrimWidth: Float = 0.08
    private let ceilingLightInterval: Float = 10.0
    private let lanePositions: [Float] = [-2.5, 0.0, 2.5]

    // MARK: - Corridor Chunk

    /// Builds a complete corridor segment of the given length.
    /// The chunk is centered at the origin along its Z axis (from -length/2 to +length/2).
    func buildCorridorChunk(length: Float = 50.0) -> SCNNode {
        let root = SCNNode()
        root.name = "corridorChunk"

        let halfLength = length / 2.0

        // Floor
        let floor = buildFloor(width: corridorWidth, length: length)
        floor.position = SCNVector3(0, 0, 0)
        root.addChildNode(floor)

        // Left wall
        let leftWall = buildWallPanel(height: corridorHeight, length: length)
        leftWall.name = "leftWall"
        leftWall.position = SCNVector3(-wallXOffset, corridorHeight / 2.0, 0)
        root.addChildNode(leftWall)

        // Right wall
        let rightWall = buildWallPanel(height: corridorHeight, length: length)
        rightWall.name = "rightWall"
        rightWall.position = SCNVector3(wallXOffset, corridorHeight / 2.0, 0)
        root.addChildNode(rightWall)

        // Ceiling
        let ceiling = buildCeiling(width: corridorWidth, length: length)
        ceiling.position = SCNVector3(0, corridorHeight, 0)
        root.addChildNode(ceiling)

        // Neon trim strips along wall-floor edges
        let trimColor = UIColor(red: 0.0, green: 0.85, blue: 1.0, alpha: 1.0)

        // Bottom-left trim
        let blTrim = buildNeonTrimStrip(length: length, color: trimColor)
        blTrim.position = SCNVector3(-wallXOffset + wallThickness / 2.0 + neonTrimWidth / 2.0,
                                      floorThickness / 2.0 + neonTrimThickness / 2.0, 0)
        root.addChildNode(blTrim)

        // Bottom-right trim
        let brTrim = buildNeonTrimStrip(length: length, color: trimColor)
        brTrim.position = SCNVector3(wallXOffset - wallThickness / 2.0 - neonTrimWidth / 2.0,
                                      floorThickness / 2.0 + neonTrimThickness / 2.0, 0)
        root.addChildNode(brTrim)

        // Top-left trim
        let tlTrim = buildNeonTrimStrip(length: length, color: trimColor)
        tlTrim.position = SCNVector3(-wallXOffset + wallThickness / 2.0 + neonTrimWidth / 2.0,
                                      corridorHeight - ceilingThickness / 2.0 - neonTrimThickness / 2.0, 0)
        root.addChildNode(tlTrim)

        // Top-right trim
        let trTrim = buildNeonTrimStrip(length: length, color: trimColor)
        trTrim.position = SCNVector3(wallXOffset - wallThickness / 2.0 - neonTrimWidth / 2.0,
                                      corridorHeight - ceilingThickness / 2.0 - neonTrimThickness / 2.0, 0)
        root.addChildNode(trTrim)

        // Ceiling light strips every ~10 units
        let lightCount = Int(length / ceilingLightInterval)
        for i in 0..<lightCount {
            let z = -halfLength + ceilingLightInterval * Float(i) + ceilingLightInterval / 2.0
            let ceilingLight = buildCeilingLight()
            ceilingLight.position = SCNVector3(0, corridorHeight - ceilingThickness - 0.02, z)
            root.addChildNode(ceilingLight)
        }

        // Lane divider markers on the floor
        addLaneDividers(to: root, length: length)

        return root
    }

    // MARK: - Skybox

    /// Builds a large dark sphere with small emissive star points scattered inside.
    func buildSkybox() -> SCNNode {
        let root = SCNNode()
        root.name = "skybox"

        // Large inverted dark sphere
        let skyGeo = SCNSphere(radius: 500)
        skyGeo.segmentCount = 48
        let skyMat = SCNMaterial()
        skyMat.diffuse.contents = UIColor(white: 0.005, alpha: 1.0)
        skyMat.isDoubleSided = true
        skyMat.lightingModel = .constant
        skyGeo.firstMaterial = skyMat
        let skyNode = SCNNode(geometry: skyGeo)
        root.addChildNode(skyNode)

        // Scatter star points
        let starCount = 300
        let starGeo = SCNSphere(radius: 0.3)
        starGeo.segmentCount = 6
        let starMat = SCNMaterial()
        starMat.diffuse.contents = UIColor.white
        starMat.emission.contents = UIColor.white
        starMat.emission.intensity = 2.0
        starMat.lightingModel = .constant
        starGeo.firstMaterial = starMat

        for _ in 0..<starCount {
            let starNode = SCNNode(geometry: starGeo)
            let radius: Float = Float.random(in: 200...480)
            let theta = Float.random(in: 0...(2 * .pi))
            let phi = Float.random(in: 0...Float.pi)
            starNode.position = SCNVector3(
                radius * sin(phi) * cos(theta),
                radius * sin(phi) * sin(theta),
                radius * cos(phi)
            )
            let s = Float.random(in: 0.5...2.0)
            starNode.scale = SCNVector3(s, s, s)
            root.addChildNode(starNode)
        }

        return root
    }

    // MARK: - Start Platform

    /// A slightly wider/special corridor start piece with extra neon details.
    func buildStartPlatform() -> SCNNode {
        let root = buildCorridorChunk(length: 20.0)
        root.name = "startPlatform"

        // Extra decorative arches at the start
        let archColor = UIColor(red: 0.0, green: 0.9, blue: 1.0, alpha: 1.0)

        for z: Float in stride(from: -8, through: 8, by: 8) {
            let arch = buildArch(width: corridorWidth - 1.0, height: corridorHeight - 0.5, color: archColor)
            arch.position = SCNVector3(0, 0, z)
            root.addChildNode(arch)
        }

        // "START" platform glow strip on floor
        let startStrip = SCNBox(width: CGFloat(corridorWidth - 2), height: 0.02, length: 1.0, chamferRadius: 0)
        startStrip.firstMaterial = materials.neonMaterial(color: UIColor(red: 0.0, green: 1.0, blue: 0.5, alpha: 1.0), intensity: 3.0)
        let stripNode = SCNNode(geometry: startStrip)
        stripNode.position = SCNVector3(0, floorThickness / 2.0 + 0.02, 0)
        root.addChildNode(stripNode)

        return root
    }

    // MARK: - Private Helpers

    private func buildFloor(width: Float, length: Float) -> SCNNode {
        let box = SCNBox(width: CGFloat(width), height: CGFloat(floorThickness),
                         length: CGFloat(length), chamferRadius: 0)
        box.firstMaterial = materials.floorMaterial()
        let node = SCNNode(geometry: box)
        node.name = "floor"
        node.position = SCNVector3(0, floorThickness / 2.0, 0)
        return node
    }

    private func buildWallPanel(height: Float, length: Float) -> SCNNode {
        let box = SCNBox(width: CGFloat(wallThickness), height: CGFloat(height),
                         length: CGFloat(length), chamferRadius: 0)
        box.firstMaterial = materials.wallMaterial()
        let node = SCNNode(geometry: box)
        node.name = "wallPanel"
        return node
    }

    private func buildCeiling(width: Float, length: Float) -> SCNNode {
        let box = SCNBox(width: CGFloat(width), height: CGFloat(ceilingThickness),
                         length: CGFloat(length), chamferRadius: 0)
        box.firstMaterial = materials.ceilingMaterial()
        let node = SCNNode(geometry: box)
        node.name = "ceiling"
        return node
    }

    private func buildNeonTrimStrip(length: Float, color: UIColor) -> SCNNode {
        let box = SCNBox(width: CGFloat(neonTrimWidth), height: CGFloat(neonTrimThickness),
                         length: CGFloat(length), chamferRadius: 0)
        box.firstMaterial = materials.neonMaterial(color: color, intensity: 2.5)
        let node = SCNNode(geometry: box)
        node.name = "neonTrim"
        return node
    }

    private func buildCeilingLight() -> SCNNode {
        let light = SCNBox(width: 4.0, height: 0.03, length: 0.3, chamferRadius: 0)
        light.firstMaterial = materials.neonMaterial(
            color: UIColor(red: 0.7, green: 0.9, blue: 1.0, alpha: 1.0),
            intensity: 2.0
        )
        let node = SCNNode(geometry: light)
        node.name = "ceilingLight"

        // Add a subtle omni light for actual illumination
        let omni = SCNLight()
        omni.type = .omni
        omni.color = UIColor(red: 0.6, green: 0.85, blue: 1.0, alpha: 1.0)
        omni.intensity = 150
        omni.attenuationStartDistance = 1.0
        omni.attenuationEndDistance = 8.0
        node.light = omni

        return node
    }

    private func addLaneDividers(to root: SCNNode, length: Float) {
        let halfLength = length / 2.0
        let dividerColor = UIColor(red: 0.0, green: 0.4, blue: 0.5, alpha: 1.0)
        let dotGeo = SCNBox(width: 0.06, height: 0.01, length: 0.3, chamferRadius: 0)
        dotGeo.firstMaterial = materials.neonMaterial(color: dividerColor, intensity: 0.8)

        // Dividers between lanes: at x = -1.25 and x = 1.25
        let dividerXPositions: [Float] = [-1.25, 1.25]

        for xPos in dividerXPositions {
            for z in stride(from: -halfLength + 1, to: halfLength, by: 2.0) {
                let dot = SCNNode(geometry: dotGeo)
                dot.position = SCNVector3(xPos, floorThickness / 2.0 + 0.01, z)
                root.addChildNode(dot)
            }
        }
    }

    private func buildArch(width: Float, height: Float, color: UIColor) -> SCNNode {
        let archRoot = SCNNode()
        archRoot.name = "arch"
        let thickness: Float = 0.06

        let mat = materials.neonMaterial(color: color, intensity: 2.0)

        // Left pillar
        let leftPillar = SCNBox(width: CGFloat(thickness), height: CGFloat(height),
                                length: CGFloat(thickness), chamferRadius: 0)
        leftPillar.firstMaterial = mat
        let leftNode = SCNNode(geometry: leftPillar)
        leftNode.position = SCNVector3(-width / 2.0, height / 2.0, 0)
        archRoot.addChildNode(leftNode)

        // Right pillar
        let rightPillar = SCNBox(width: CGFloat(thickness), height: CGFloat(height),
                                 length: CGFloat(thickness), chamferRadius: 0)
        rightPillar.firstMaterial = mat
        let rightNode = SCNNode(geometry: rightPillar)
        rightNode.position = SCNVector3(width / 2.0, height / 2.0, 0)
        archRoot.addChildNode(rightNode)

        // Top beam
        let topBeam = SCNBox(width: CGFloat(width), height: CGFloat(thickness),
                             length: CGFloat(thickness), chamferRadius: 0)
        topBeam.firstMaterial = mat
        let topNode = SCNNode(geometry: topBeam)
        topNode.position = SCNVector3(0, height, 0)
        archRoot.addChildNode(topNode)

        return archRoot
    }
}
