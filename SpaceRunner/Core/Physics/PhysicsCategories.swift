import SceneKit

// MARK: - PhysicsCategory

/// Bitmask categories for SceneKit physics collision and contact detection.
/// Used with `categoryBitMask`, `collisionBitMask`, and `contactTestBitMask`
/// on `SCNPhysicsBody` instances throughout the game.
struct PhysicsCategory {

    private init() {}

    // MARK: - Individual Categories

    static let none:        Int = 0
    static let player:      Int = 1 << 0   // 1
    static let obstacle:    Int = 1 << 1   // 2
    static let collectible: Int = 1 << 2   // 4
    static let ground:      Int = 1 << 3   // 8
    static let wall:        Int = 1 << 4   // 16
    static let trigger:     Int = 1 << 5   // 32 (laser gate triggers, gap triggers)

    // MARK: - Composite Masks

    /// Categories the player physically collides with (blocks movement).
    static let playerCollision = obstacle | ground | wall

    /// Categories the player detects contact with (triggers callbacks without blocking).
    static let playerContact = collectible | trigger | obstacle

    /// Everything combined, useful for raycasts that should hit anything.
    static let all = player | obstacle | collectible | ground | wall | trigger
}
