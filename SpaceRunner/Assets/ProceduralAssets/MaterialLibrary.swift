import SceneKit
import SpriteKit
import UIKit

// MARK: - MaterialLibrary
/// Singleton that creates and caches SCNMaterial instances for the SpaceRunner game.
/// All materials use emission properties for sci-fi neon glow effects.
final class MaterialLibrary {

    static let shared = MaterialLibrary()

    private let cache = NSCache<NSString, SCNMaterial>()

    private init() {
        cache.countLimit = 200
    }

    // MARK: - Cache Helpers

    private func cached(_ key: String, build: () -> SCNMaterial) -> SCNMaterial {
        let nsKey = key as NSString
        if let hit = cache.object(forKey: nsKey) {
            return hit
        }
        let mat = build()
        cache.setObject(mat, forKey: nsKey)
        return mat
    }

    // MARK: - Core Materials

    /// Bright neon glow material -- diffuse + emission with configurable intensity.
    func neonMaterial(color: UIColor, intensity: CGFloat = 2.0) -> SCNMaterial {
        let key = "neon_\(color.hexString)_\(intensity)"
        return cached(key) {
            let m = SCNMaterial()
            m.diffuse.contents = color
            m.emission.contents = color
            m.emission.intensity = intensity
            m.lightingModel = .physicallyBased
            m.metalness.contents = 0.0
            m.roughness.contents = 0.3
            m.isDoubleSided = false
            return m
        }
    }

    /// Metallic look with specular highlights.
    func metalMaterial(color: UIColor, roughness: CGFloat = 0.3) -> SCNMaterial {
        let key = "metal_\(color.hexString)_\(roughness)"
        return cached(key) {
            let m = SCNMaterial()
            m.diffuse.contents = color
            m.metalness.contents = 0.9
            m.roughness.contents = roughness
            m.lightingModel = .physicallyBased
            m.specular.contents = UIColor.white
            m.specular.intensity = 0.8
            m.isDoubleSided = false
            return m
        }
    }

    /// Transparent glass material with fresnel effect.
    func glassMaterial(color: UIColor, transparency: CGFloat = 0.3) -> SCNMaterial {
        let key = "glass_\(color.hexString)_\(transparency)"
        return cached(key) {
            let m = SCNMaterial()
            m.diffuse.contents = color
            m.transparency = transparency
            m.lightingModel = .physicallyBased
            m.metalness.contents = 0.1
            m.roughness.contents = 0.05
            m.fresnelExponent = 2.0
            m.specular.contents = UIColor.white
            m.specular.intensity = 1.0
            m.isDoubleSided = true
            m.blendMode = .add
            m.writesToDepthBuffer = false
            m.readsFromDepthBuffer = true
            return m
        }
    }

    /// Wireframe-like hologram: semi-transparent with strong emission.
    func hologramMaterial(color: UIColor) -> SCNMaterial {
        let key = "holo_\(color.hexString)"
        return cached(key) {
            let m = SCNMaterial()
            m.diffuse.contents = color.withAlphaComponent(0.15)
            m.emission.contents = color
            m.emission.intensity = 3.0
            m.lightingModel = .constant
            m.transparency = 0.5
            m.isDoubleSided = true
            m.blendMode = .add
            m.writesToDepthBuffer = false
            m.readsFromDepthBuffer = true
            m.fillMode = .lines
            return m
        }
    }

    // MARK: - Environment Materials

    /// Dark grid-pattern floor material using an SKScene-generated texture.
    func floorMaterial() -> SCNMaterial {
        return cached("floor") {
            let m = SCNMaterial()

            let texSize: CGFloat = 512
            let skScene = SKScene(size: CGSize(width: texSize, height: texSize))
            skScene.backgroundColor = UIColor(white: 0.04, alpha: 1.0)

            let gridSpacing: CGFloat = texSize / 8
            let lineColor = UIColor(red: 0.0, green: 0.6, blue: 0.8, alpha: 0.12)

            for i in 0...8 {
                let pos = CGFloat(i) * gridSpacing
                let hLine = SKShapeNode(rectOf: CGSize(width: texSize, height: 1.0))
                hLine.fillColor = lineColor
                hLine.strokeColor = .clear
                hLine.position = CGPoint(x: texSize / 2, y: pos)
                skScene.addChild(hLine)

                let vLine = SKShapeNode(rectOf: CGSize(width: 1.0, height: texSize))
                vLine.fillColor = lineColor
                vLine.strokeColor = .clear
                vLine.position = CGPoint(x: pos, y: texSize / 2)
                skScene.addChild(vLine)
            }

            let texture = SKView().texture(from: skScene)
            m.diffuse.contents = texture
            m.diffuse.wrapS = .repeat
            m.diffuse.wrapT = .repeat
            m.diffuse.contentsTransform = SCNMatrix4MakeScale(5, 25, 1)

            m.lightingModel = .physicallyBased
            m.metalness.contents = 0.4
            m.roughness.contents = 0.6
            m.isDoubleSided = false
            return m
        }
    }

    /// Dark blue-gray wall with faint neon trim feel.
    func wallMaterial() -> SCNMaterial {
        return cached("wall") {
            let m = SCNMaterial()

            let texSize: CGFloat = 256
            let skScene = SKScene(size: CGSize(width: texSize, height: texSize))
            skScene.backgroundColor = UIColor(red: 0.05, green: 0.06, blue: 0.1, alpha: 1.0)

            // Faint horizontal panel lines
            let lineColor = UIColor(red: 0.0, green: 0.5, blue: 0.7, alpha: 0.06)
            for i in stride(from: 0, to: texSize, by: 64) {
                let line = SKShapeNode(rectOf: CGSize(width: texSize, height: 1))
                line.fillColor = lineColor
                line.strokeColor = .clear
                line.position = CGPoint(x: texSize / 2, y: CGFloat(i))
                skScene.addChild(line)
            }

            let texture = SKView().texture(from: skScene)
            m.diffuse.contents = texture
            m.diffuse.wrapS = .repeat
            m.diffuse.wrapT = .repeat
            m.diffuse.contentsTransform = SCNMatrix4MakeScale(1, 3, 1)
            m.lightingModel = .physicallyBased
            m.metalness.contents = 0.5
            m.roughness.contents = 0.7
            m.isDoubleSided = false
            return m
        }
    }

    /// Very dark ceiling with subtle light strip emission hints.
    func ceilingMaterial() -> SCNMaterial {
        return cached("ceiling") {
            let m = SCNMaterial()
            m.diffuse.contents = UIColor(white: 0.03, alpha: 1.0)
            m.lightingModel = .physicallyBased
            m.metalness.contents = 0.3
            m.roughness.contents = 0.8
            m.isDoubleSided = false
            return m
        }
    }

    // MARK: - Convenience Presets

    func dangerRedNeon() -> SCNMaterial {
        return neonMaterial(color: UIColor(red: 1.0, green: 0.1, blue: 0.1, alpha: 1.0), intensity: 2.5)
    }

    func warningOrangeNeon() -> SCNMaterial {
        return neonMaterial(color: UIColor(red: 1.0, green: 0.5, blue: 0.0, alpha: 1.0), intensity: 2.0)
    }

    func cyanNeon() -> SCNMaterial {
        return neonMaterial(color: UIColor(red: 0.0, green: 0.9, blue: 1.0, alpha: 1.0), intensity: 2.0)
    }

    func goldMaterial() -> SCNMaterial {
        return metalMaterial(color: UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0), roughness: 0.2)
    }

    func purpleNeon() -> SCNMaterial {
        return neonMaterial(color: UIColor(red: 0.7, green: 0.0, blue: 1.0, alpha: 1.0), intensity: 2.0)
    }

    func greenNeon() -> SCNMaterial {
        return neonMaterial(color: UIColor(red: 0.0, green: 1.0, blue: 0.3, alpha: 1.0), intensity: 2.0)
    }

    func pinkNeon() -> SCNMaterial {
        return neonMaterial(color: UIColor(red: 1.0, green: 0.0, blue: 0.6, alpha: 1.0), intensity: 2.0)
    }

    func darkMetalMaterial() -> SCNMaterial {
        return metalMaterial(color: UIColor(white: 0.15, alpha: 1.0), roughness: 0.6)
    }
}

// MARK: - UIColor Hex Helper

private extension UIColor {
    var hexString: String {
        var r: CGFloat = 0; var g: CGFloat = 0; var b: CGFloat = 0; var a: CGFloat = 0
        getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(format: "%02X%02X%02X%02X",
                      Int(r * 255), Int(g * 255), Int(b * 255), Int(a * 255))
    }
}
