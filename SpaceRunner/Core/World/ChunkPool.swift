import SceneKit

// MARK: - ChunkPool

/// A fixed-size pool of reusable `Chunk` objects.
///
/// Chunks are pre-allocated at initialization so the world generator never
/// needs to allocate during gameplay. Call `get()` to retrieve an available
/// chunk and `returnToPool(_:)` when it scrolls off-screen.
final class ChunkPool {

    // MARK: - Properties

    /// Chunks not currently in the scene.
    private var available: [Chunk] = []

    /// Chunks currently placed in the scene.
    private(set) var active: [Chunk] = []

    /// Total number of chunk objects in the pool.
    private let poolSize: Int

    // MARK: - Initialization

    /// Creates the pool and pre-allocates chunk objects.
    /// - Parameter poolSize: How many chunks to pre-create.
    ///   Defaults to `GameConfig.World.activeChunks + 3` for headroom.
    init(poolSize: Int = GameConfig.World.activeChunks + 3) {
        self.poolSize = poolSize
        for _ in 0..<poolSize {
            available.append(Chunk())
        }
    }

    // MARK: - Public API

    /// Returns an available chunk from the pool.
    /// If the pool is empty, creates a new chunk on demand (should be rare).
    func get() -> Chunk {
        let chunk: Chunk
        if !available.isEmpty {
            chunk = available.removeLast()
        } else {
            logWarning(
                "ChunkPool exhausted, creating new chunk on demand",
                category: .performance
            )
            chunk = Chunk()
        }
        active.append(chunk)
        return chunk
    }

    /// Returns a single chunk back to the pool for reuse.
    /// This does NOT call teardown -- the caller is responsible for that.
    func returnToPool(_ chunk: Chunk) {
        active.removeAll { $0 === chunk }
        available.append(chunk)
    }

    /// Returns all active chunks to the pool.
    /// This does NOT call teardown -- the caller is responsible for that.
    func returnAll() {
        available.append(contentsOf: active)
        active.removeAll()
    }

    // MARK: - Computed Properties

    /// All chunks currently placed in the scene.
    var activeChunks: [Chunk] { active }

    /// Number of chunks available for retrieval.
    var availableCount: Int { available.count }

    /// Number of chunks currently in the scene.
    var activeCount: Int { active.count }
}
