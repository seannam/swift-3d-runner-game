import SceneKit
import UIKit

// MARK: - ParticleFactory
/// Creates SCNParticleSystem instances programmatically with no external image files.
/// All particles use built-in shapes (.sphere, .circle) and procedural configuration.
final class ParticleFactory {

    // MARK: - Coin Collect Particles

    /// Small gold sparkles burst when a coin is collected.
    func coinCollectParticles() -> SCNParticleSystem {
        let ps = SCNParticleSystem()
        ps.birthRate = 200
        ps.emissionDuration = 0.15
        ps.loops = false

        ps.emitterShape = SCNSphere(radius: 0.2)

        ps.particleLifeSpan = 0.6
        ps.particleLifeSpanVariation = 0.2
        ps.particleSize = 0.04
        ps.particleSizeVariation = 0.02

        ps.particleVelocity = 3.0
        ps.particleVelocityVariation = 1.5
        ps.spreadingAngle = 180

        ps.particleColor = UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        ps.particleColorVariation = SCNVector4(0.1, 0.1, 0.0, 0.0)

        ps.particleImage = createCircleImage(color: UIColor(red: 1.0, green: 0.9, blue: 0.3, alpha: 1.0), size: 16)
        ps.blendMode = .additive

        ps.isAffectedByGravity = true
        ps.acceleration = SCNVector3(0, -5, 0)

        configureLifetimeFade(ps)

        return ps
    }

    // MARK: - Gem Collect Particles

    /// Purple sparkle burst when a gem is collected.
    func gemCollectParticles() -> SCNParticleSystem {
        let ps = SCNParticleSystem()
        ps.birthRate = 267
        ps.emissionDuration = 0.15
        ps.loops = false

        ps.emitterShape = SCNSphere(radius: 0.25)

        ps.particleLifeSpan = 0.8
        ps.particleLifeSpanVariation = 0.3
        ps.particleSize = 0.05
        ps.particleSizeVariation = 0.03

        ps.particleVelocity = 4.0
        ps.particleVelocityVariation = 2.0
        ps.spreadingAngle = 180

        ps.particleColor = UIColor(red: 0.7, green: 0.0, blue: 1.0, alpha: 1.0)
        ps.particleColorVariation = SCNVector4(0.2, 0.0, 0.2, 0.0)

        ps.particleImage = createCircleImage(color: UIColor(red: 0.8, green: 0.2, blue: 1.0, alpha: 1.0), size: 16)
        ps.blendMode = .additive

        ps.isAffectedByGravity = false

        configureLifetimeFade(ps)

        return ps
    }

    // MARK: - Death Particles

    /// Red explosion with debris when the player dies.
    func deathParticles() -> SCNParticleSystem {
        let ps = SCNParticleSystem()
        ps.birthRate = 267
        ps.emissionDuration = 0.3
        ps.loops = false

        ps.emitterShape = SCNSphere(radius: 0.5)

        ps.particleLifeSpan = 1.5
        ps.particleLifeSpanVariation = 0.5
        ps.particleSize = 0.08
        ps.particleSizeVariation = 0.06

        ps.particleVelocity = 6.0
        ps.particleVelocityVariation = 3.0
        ps.spreadingAngle = 180

        ps.particleColor = UIColor(red: 1.0, green: 0.15, blue: 0.0, alpha: 1.0)
        ps.particleColorVariation = SCNVector4(0.1, 0.15, 0.0, 0.0)

        ps.particleImage = createCircleImage(color: UIColor(red: 1.0, green: 0.3, blue: 0.1, alpha: 1.0), size: 16)
        ps.blendMode = .additive

        ps.isAffectedByGravity = true
        ps.acceleration = SCNVector3(0, -8, 0)
        ps.dampingFactor = 0.3

        // Debris-like angular velocity
        ps.particleAngularVelocity = 5.0
        ps.particleAngularVelocityVariation = 3.0

        configureLifetimeFade(ps)

        return ps
    }

    // MARK: - Shield Particles

    /// Cyan orbiting particles attached to the player during shield.
    func shieldParticles() -> SCNParticleSystem {
        let ps = SCNParticleSystem()
        ps.birthRate = 60
        ps.emissionDuration = 0
        ps.loops = true

        ps.emitterShape = SCNTorus(ringRadius: 0.8, pipeRadius: 0.05)

        ps.particleLifeSpan = 1.0
        ps.particleLifeSpanVariation = 0.3
        ps.particleSize = 0.03
        ps.particleSizeVariation = 0.01

        ps.particleVelocity = 0.5
        ps.particleVelocityVariation = 0.2
        ps.spreadingAngle = 30

        ps.particleColor = UIColor(red: 0.0, green: 0.9, blue: 1.0, alpha: 1.0)
        ps.particleColorVariation = SCNVector4(0.0, 0.1, 0.1, 0.0)

        ps.particleImage = createCircleImage(color: UIColor(red: 0.0, green: 1.0, blue: 1.0, alpha: 1.0), size: 12)
        ps.blendMode = .additive

        ps.isAffectedByGravity = false

        // Orbital motion simulated via angular velocity
        ps.particleAngularVelocity = 3.0
        ps.particleAngularVelocityVariation = 1.0

        configureLifetimeFade(ps)

        return ps
    }

    // MARK: - Speed Trail Particles

    /// Blue streak lines behind the player during speed boost.
    func speedTrailParticles() -> SCNParticleSystem {
        let ps = SCNParticleSystem()
        ps.birthRate = 100
        ps.emissionDuration = 0
        ps.loops = true

        ps.emitterShape = SCNBox(width: 0.5, height: 0.5, length: 0.1, chamferRadius: 0)

        ps.particleLifeSpan = 0.4
        ps.particleLifeSpanVariation = 0.15
        ps.particleSize = 0.02
        ps.particleSizeVariation = 0.01

        ps.particleVelocity = 8.0
        ps.particleVelocityVariation = 2.0
        ps.spreadingAngle = 5

        // Particles go backward (positive Z, since world moves toward player)
        ps.emittingDirection = SCNVector3(0, 0, 1)

        ps.particleColor = UIColor(red: 0.2, green: 0.5, blue: 1.0, alpha: 1.0)
        ps.particleColorVariation = SCNVector4(0.1, 0.2, 0.1, 0.0)

        ps.particleImage = createCircleImage(color: UIColor(red: 0.3, green: 0.6, blue: 1.0, alpha: 1.0), size: 8)
        ps.blendMode = .additive

        ps.isAffectedByGravity = false

        // Stretch particles along motion direction
        ps.stretchFactor = 0.3

        configureLifetimeFade(ps)

        return ps
    }

    // MARK: - Jetpack Particles

    /// Small flame/glow from jetpack thrusters, orange-yellow.
    func jetpackParticles() -> SCNParticleSystem {
        let ps = SCNParticleSystem()
        ps.birthRate = 80
        ps.emissionDuration = 0
        ps.loops = true

        ps.emitterShape = SCNSphere(radius: 0.04)

        ps.particleLifeSpan = 0.3
        ps.particleLifeSpanVariation = 0.1
        ps.particleSize = 0.04
        ps.particleSizeVariation = 0.02

        ps.particleVelocity = 2.0
        ps.particleVelocityVariation = 0.8
        ps.spreadingAngle = 20

        // Fire goes downward
        ps.emittingDirection = SCNVector3(0, -1, 0)

        ps.particleColor = UIColor(red: 1.0, green: 0.6, blue: 0.1, alpha: 1.0)
        ps.particleColorVariation = SCNVector4(0.1, 0.3, 0.1, 0.0)

        ps.particleImage = createCircleImage(color: UIColor(red: 1.0, green: 0.7, blue: 0.2, alpha: 1.0), size: 12)
        ps.blendMode = .additive

        ps.isAffectedByGravity = false

        configureLifetimeFade(ps)

        return ps
    }

    // MARK: - Power-Up Activate Particles

    /// Generic activation burst in a given color.
    func powerUpActivateParticles(color: UIColor) -> SCNParticleSystem {
        let ps = SCNParticleSystem()
        ps.birthRate = 250
        ps.emissionDuration = 0.2
        ps.loops = false

        ps.emitterShape = SCNSphere(radius: 0.3)

        ps.particleLifeSpan = 0.8
        ps.particleLifeSpanVariation = 0.3
        ps.particleSize = 0.05
        ps.particleSizeVariation = 0.03

        ps.particleVelocity = 5.0
        ps.particleVelocityVariation = 2.0
        ps.spreadingAngle = 180

        ps.particleColor = color
        ps.particleColorVariation = SCNVector4(0.1, 0.1, 0.1, 0.0)

        ps.particleImage = createCircleImage(color: color, size: 16)
        ps.blendMode = .additive

        ps.isAffectedByGravity = false

        configureLifetimeFade(ps)

        return ps
    }

    // MARK: - Laser Particles

    /// Red sparks for laser gates.
    func laserParticles() -> SCNParticleSystem {
        let ps = SCNParticleSystem()
        ps.birthRate = 40
        ps.emissionDuration = 0
        ps.loops = true

        ps.emitterShape = SCNBox(width: 2.0, height: 0.1, length: 0.1, chamferRadius: 0)

        ps.particleLifeSpan = 0.5
        ps.particleLifeSpanVariation = 0.2
        ps.particleSize = 0.03
        ps.particleSizeVariation = 0.02

        ps.particleVelocity = 1.5
        ps.particleVelocityVariation = 1.0
        ps.spreadingAngle = 90

        ps.particleColor = UIColor(red: 1.0, green: 0.1, blue: 0.1, alpha: 1.0)
        ps.particleColorVariation = SCNVector4(0.1, 0.05, 0.0, 0.0)

        ps.particleImage = createCircleImage(color: UIColor(red: 1.0, green: 0.2, blue: 0.1, alpha: 1.0), size: 10)
        ps.blendMode = .additive

        ps.isAffectedByGravity = true
        ps.acceleration = SCNVector3(0, -3, 0)

        configureLifetimeFade(ps)

        return ps
    }

    // MARK: - Helpers

    /// Creates a small circular image in memory to use as particle texture.
    private func createCircleImage(color: UIColor, size: Int) -> UIImage {
        let cgSize = CGSize(width: size, height: size)
        let renderer = UIGraphicsImageRenderer(size: cgSize)
        return renderer.image { context in
            let rect = CGRect(origin: .zero, size: cgSize)
            let path = UIBezierPath(ovalIn: rect)
            color.setFill()
            path.fill()

            // Add a soft radial gradient by drawing a smaller brighter circle
            let innerRect = rect.insetBy(dx: CGFloat(size) * 0.25, dy: CGFloat(size) * 0.25)
            let innerPath = UIBezierPath(ovalIn: innerRect)
            color.withAlphaComponent(0.8).setFill()
            innerPath.fill()
        }
    }

    /// Configures standard lifetime fade-out for particles.
    private func configureLifetimeFade(_ ps: SCNParticleSystem) {
        // Use property controllers to fade opacity over lifetime
        let opacityController = SCNParticlePropertyController(
            animation: {
                let anim = CAKeyframeAnimation()
                anim.values = [1.0, 1.0, 0.0]
                anim.keyTimes = [0.0, 0.5, 1.0]
                anim.duration = 1.0
                return anim
            }()
        )
        ps.propertyControllers = [
            .opacity: opacityController
        ]
    }
}
