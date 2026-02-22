import SceneKit

// MARK: - CollisionHandlerDelegate

protocol CollisionHandlerDelegate: AnyObject {
    func playerHitObstacle(_ obstacle: SCNNode, type: ObstacleType)
    func playerCollectedItem(_ item: SCNNode, type: CollectibleType)
    func playerEnteredTrigger(_ trigger: SCNNode)
}

// MARK: - CollisionHandler

/// Processes SCNPhysicsContact events and routes them to the appropriate
/// delegate callback based on physics category bitmasks.
///
/// Contact deduplication prevents the same pair of nodes from triggering
/// multiple callbacks within a single physics step.
final class CollisionHandler: NSObject, SCNPhysicsContactDelegate {

    // MARK: - Properties

    weak var delegate: CollisionHandlerDelegate?

    /// Tracks contact pairs already processed this frame to avoid duplicates.
    private var processedContacts: Set<String> = []

    // MARK: - SCNPhysicsContactDelegate

    func physicsWorld(_ world: SCNPhysicsWorld, didBegin contact: SCNPhysicsContact) {
        // Identify which node is the player and which is the other object.
        let (playerNode, otherNode) = resolvePlayerAndOther(from: contact)
        guard let player = playerNode, let other = otherNode else { return }

        // Build a stable identifier for this contact pair so we skip duplicates.
        let contactID = contactIdentifier(nodeA: player, nodeB: other)
        guard !processedContacts.contains(contactID) else { return }
        processedContacts.insert(contactID)

        // Route based on the other node's physics category.
        guard let otherCategory = other.physicsBody?.categoryBitMask else { return }

        if otherCategory & PhysicsCategory.obstacle != 0 {
            if let type = obstacleType(from: other) {
                delegate?.playerHitObstacle(other, type: type)
            }
        } else if otherCategory & PhysicsCategory.collectible != 0 {
            if let type = collectibleType(from: other) {
                delegate?.playerCollectedItem(other, type: type)
            }
        } else if otherCategory & PhysicsCategory.trigger != 0 {
            delegate?.playerEnteredTrigger(other)
        }
    }

    func physicsWorld(_ world: SCNPhysicsWorld, didEnd contact: SCNPhysicsContact) {
        // Clean up the contact pair from the processed set so it can fire
        // again if the player re-enters the same trigger/collectible volume.
        let (playerNode, otherNode) = resolvePlayerAndOther(from: contact)
        guard let player = playerNode, let other = otherNode else { return }

        let contactID = contactIdentifier(nodeA: player, nodeB: other)
        processedContacts.remove(contactID)
    }

    // MARK: - Frame Reset

    /// Clears processed contacts at the start of each frame so contacts
    /// that persist across frames can fire again.
    func resetProcessedContacts() {
        processedContacts.removeAll(keepingCapacity: true)
    }

    // MARK: - Private Helpers

    /// Given a physics contact, returns a (player, other) tuple. The player
    /// node is whichever participant has the `PhysicsCategory.player` bitmask.
    /// Returns nils if neither node is the player.
    private func resolvePlayerAndOther(
        from contact: SCNPhysicsContact
    ) -> (player: SCNNode?, other: SCNNode?) {
        let catA = contact.nodeA.physicsBody?.categoryBitMask ?? 0
        let catB = contact.nodeB.physicsBody?.categoryBitMask ?? 0

        if catA & PhysicsCategory.player != 0 {
            return (contact.nodeA, contact.nodeB)
        } else if catB & PhysicsCategory.player != 0 {
            return (contact.nodeB, contact.nodeA)
        }
        return (nil, nil)
    }

    /// Produces a deterministic string key for a pair of nodes, regardless of
    /// argument order, so that (A, B) and (B, A) map to the same identifier.
    private func contactIdentifier(nodeA: SCNNode, nodeB: SCNNode) -> String {
        let a = ObjectIdentifier(nodeA).hashValue
        let b = ObjectIdentifier(nodeB).hashValue
        let lo = min(a, b)
        let hi = max(a, b)
        return "\(lo)_\(hi)"
    }

    /// Extracts the `ObstacleType` from a node by matching its name prefix.
    private func obstacleType(from node: SCNNode) -> ObstacleType? {
        guard let name = node.name else { return nil }
        return ObstacleType.allCases.first { name.hasPrefix($0.nodeNamePrefix) }
    }

    /// Extracts the `CollectibleType` from a node by matching its name prefix.
    private func collectibleType(from node: SCNNode) -> CollectibleType? {
        guard let name = node.name else { return nil }
        return CollectibleType.allCases.first { name.hasPrefix($0.nodeNamePrefix) }
    }
}
