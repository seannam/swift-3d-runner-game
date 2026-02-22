import Foundation

struct AchievementDefinitions {
    struct Achievement {
        let id: String
        let title: String
        let description: String
        let maxProgress: Double  // 100.0 for one-time, accumulative for progressive
        let isProgressive: Bool
    }

    // Score achievements
    static let score1000 = Achievement(id: "com.spacerunner.score.1000", title: "Getting Started", description: "Score 1,000 points", maxProgress: 100, isProgressive: false)
    static let score10000 = Achievement(id: "com.spacerunner.score.10000", title: "Veteran Runner", description: "Score 10,000 points", maxProgress: 100, isProgressive: false)
    static let score50000 = Achievement(id: "com.spacerunner.score.50000", title: "Space Legend", description: "Score 50,000 points", maxProgress: 100, isProgressive: false)
    static let score100000 = Achievement(id: "com.spacerunner.score.100000", title: "Galactic Champion", description: "Score 100,000 points", maxProgress: 100, isProgressive: false)

    // Distance achievements
    static let distance500 = Achievement(id: "com.spacerunner.distance.500", title: "First Steps", description: "Run 500 meters", maxProgress: 100, isProgressive: false)
    static let distance5000 = Achievement(id: "com.spacerunner.distance.5000", title: "Marathon Runner", description: "Run 5,000 meters", maxProgress: 100, isProgressive: false)
    static let distance10000 = Achievement(id: "com.spacerunner.distance.10000", title: "Ultra Runner", description: "Run 10,000 meters", maxProgress: 100, isProgressive: false)

    // Coin achievements (progressive)
    static let coins1000 = Achievement(id: "com.spacerunner.coins.1000", title: "Coin Collector", description: "Collect 1,000 total coins", maxProgress: 1000, isProgressive: true)
    static let coins10000 = Achievement(id: "com.spacerunner.coins.10000", title: "Treasure Hunter", description: "Collect 10,000 total coins", maxProgress: 10000, isProgressive: true)

    // Gameplay achievements
    static let firstRun = Achievement(id: "com.spacerunner.first.run", title: "Welcome Aboard", description: "Complete your first run", maxProgress: 100, isProgressive: false)
    static let noHitRun500 = Achievement(id: "com.spacerunner.nohit.500", title: "Untouchable", description: "Run 500m without hitting an obstacle", maxProgress: 100, isProgressive: false)
    static let collect50InOneRun = Achievement(id: "com.spacerunner.collect50", title: "Greedy", description: "Collect 50 coins in a single run", maxProgress: 100, isProgressive: false)
    static let usePowerUp = Achievement(id: "com.spacerunner.powerup", title: "Powered Up", description: "Use your first power-up", maxProgress: 100, isProgressive: false)
    static let survive60s = Achievement(id: "com.spacerunner.survive60", title: "Survivor", description: "Survive for 60 seconds", maxProgress: 100, isProgressive: false)
    static let gamesPlayed100 = Achievement(id: "com.spacerunner.games.100", title: "Dedicated", description: "Play 100 games", maxProgress: 100, isProgressive: true)

    static let allAchievements: [Achievement] = [
        score1000, score10000, score50000, score100000,
        distance500, distance5000, distance10000,
        coins1000, coins10000,
        firstRun, noHitRun500, collect50InOneRun, usePowerUp, survive60s, gamesPlayed100
    ]
}
