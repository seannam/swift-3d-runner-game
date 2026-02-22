import GameKit

class AchievementService {
    private var reportedAchievements: Set<String> = []

    func reportAchievement(_ achievement: AchievementDefinitions.Achievement, progress: Double = 100.0) {
        guard !reportedAchievements.contains(achievement.id) || achievement.isProgressive else { return }

        let gkAchievement = GKAchievement(identifier: achievement.id)
        if achievement.isProgressive {
            gkAchievement.percentComplete = min((progress / achievement.maxProgress) * 100.0, 100.0)
        } else {
            gkAchievement.percentComplete = progress >= achievement.maxProgress ? 100.0 : 0.0
        }
        gkAchievement.showsCompletionBanner = true

        GKAchievement.report([gkAchievement]) { [weak self] error in
            if error == nil && gkAchievement.percentComplete >= 100.0 {
                self?.reportedAchievements.insert(achievement.id)
            }
        }
    }

    // Convenience methods for checking game events
    func checkScoreAchievements(score: Int) {
        if score >= 1000 { reportAchievement(AchievementDefinitions.score1000) }
        if score >= 10000 { reportAchievement(AchievementDefinitions.score10000) }
        if score >= 50000 { reportAchievement(AchievementDefinitions.score50000) }
        if score >= 100000 { reportAchievement(AchievementDefinitions.score100000) }
    }

    func checkDistanceAchievements(distance: Double) {
        if distance >= 500 { reportAchievement(AchievementDefinitions.distance500) }
        if distance >= 5000 { reportAchievement(AchievementDefinitions.distance5000) }
        if distance >= 10000 { reportAchievement(AchievementDefinitions.distance10000) }
    }

    func checkCoinAchievements(totalCoins: Int) {
        reportAchievement(AchievementDefinitions.coins1000, progress: Double(totalCoins))
        reportAchievement(AchievementDefinitions.coins10000, progress: Double(totalCoins))
    }

    func reportFirstRun() { reportAchievement(AchievementDefinitions.firstRun) }
    func reportPowerUpUsed() { reportAchievement(AchievementDefinitions.usePowerUp) }
    func reportNoHitRun(distance: Double) {
        if distance >= 500 { reportAchievement(AchievementDefinitions.noHitRun500) }
    }
    func reportCoinsInRun(count: Int) {
        if count >= 50 { reportAchievement(AchievementDefinitions.collect50InOneRun) }
    }
    func reportSurvivalTime(seconds: Double) {
        if seconds >= 60 { reportAchievement(AchievementDefinitions.survive60s) }
    }
    func reportGamesPlayed(count: Int) {
        reportAchievement(AchievementDefinitions.gamesPlayed100, progress: Double(count))
    }

    func loadAchievements() async -> [GKAchievement] {
        do {
            return try await GKAchievement.loadAchievements()
        } catch {
            return []
        }
    }

    func resetAchievements() async {
        try? await GKAchievement.resetAchievements()
        reportedAchievements.removeAll()
    }
}
