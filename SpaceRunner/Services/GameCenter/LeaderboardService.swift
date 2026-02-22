import GameKit

class LeaderboardService {
    static let highScoreLeaderboardID = "com.spacerunner.leaderboard.highscore"
    static let totalDistanceLeaderboardID = "com.spacerunner.leaderboard.distance"

    func submitScore(_ score: Int) async {
        do {
            try await GKLeaderboard.submitScore(
                score,
                context: 0,
                player: GKLocalPlayer.local,
                leaderboardIDs: [Self.highScoreLeaderboardID]
            )
        } catch {
            print("Failed to submit score: \(error)")
        }
    }

    func submitDistance(_ distance: Int) async {
        do {
            try await GKLeaderboard.submitScore(
                distance,
                context: 0,
                player: GKLocalPlayer.local,
                leaderboardIDs: [Self.totalDistanceLeaderboardID]
            )
        } catch {
            print("Failed to submit distance: \(error)")
        }
    }

    func loadTopScores(count: Int = 10) async -> [(playerName: String, score: Int)] {
        do {
            let leaderboards = try await GKLeaderboard.loadLeaderboards(IDs: [Self.highScoreLeaderboardID])
            guard let leaderboard = leaderboards.first else { return [] }
            let (_, entries, _) = try await leaderboard.loadEntries(for: .global, timeScope: .allTime, range: NSRange(location: 1, length: count))
            return entries.map { (playerName: $0.player.displayName, score: $0.score) }
        } catch {
            return []
        }
    }
}
