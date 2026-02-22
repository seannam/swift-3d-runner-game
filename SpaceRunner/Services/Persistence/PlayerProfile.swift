import Foundation

struct PlayerProfile: Codable, Equatable {

    // MARK: - Score & Currency

    var highScore: Int
    var totalDistance: Double
    var coins: Int
    var gems: Int

    // MARK: - Cosmetics

    var ownedSkins: [String]
    var equippedSkin: String

    // MARK: - Monetization

    var adsRemoved: Bool
    var isVIP: Bool
    var vipExpiry: Date?

    // MARK: - Lifetime Stats

    var totalGamesPlayed: Int
    var totalCoinsEarned: Int
    var totalGemsEarned: Int

    // MARK: - Achievements & Rewards

    var achievements: [String: Bool]
    var lastDailyReward: Date?
    var dailyRewardStreak: Int

    // MARK: - Timestamps

    var createdAt: Date
    var lastPlayedAt: Date

    // MARK: - Initialization

    init(
        highScore: Int = 0,
        totalDistance: Double = 0,
        coins: Int = 100,
        gems: Int = 0,
        ownedSkins: [String] = ["default"],
        equippedSkin: String = "default",
        adsRemoved: Bool = false,
        isVIP: Bool = false,
        vipExpiry: Date? = nil,
        totalGamesPlayed: Int = 0,
        totalCoinsEarned: Int = 0,
        totalGemsEarned: Int = 0,
        achievements: [String: Bool] = [:],
        lastDailyReward: Date? = nil,
        dailyRewardStreak: Int = 0,
        createdAt: Date = .now,
        lastPlayedAt: Date = .now
    ) {
        self.highScore = highScore
        self.totalDistance = totalDistance
        self.coins = coins
        self.gems = gems
        self.ownedSkins = ownedSkins
        self.equippedSkin = equippedSkin
        self.adsRemoved = adsRemoved
        self.isVIP = isVIP
        self.vipExpiry = vipExpiry
        self.totalGamesPlayed = totalGamesPlayed
        self.totalCoinsEarned = totalCoinsEarned
        self.totalGemsEarned = totalGemsEarned
        self.achievements = achievements
        self.lastDailyReward = lastDailyReward
        self.dailyRewardStreak = dailyRewardStreak
        self.createdAt = createdAt
        self.lastPlayedAt = lastPlayedAt
    }

    // MARK: - Currency Methods

    mutating func addCoins(_ amount: Int) {
        guard amount > 0 else { return }
        coins += amount
        totalCoinsEarned += amount
    }

    mutating func addGems(_ amount: Int) {
        guard amount > 0 else { return }
        gems += amount
        totalGemsEarned += amount
    }

    /// Attempts to spend the given number of coins. Returns `true` if the
    /// player had enough coins and the transaction succeeded.
    mutating func spendCoins(_ amount: Int) -> Bool {
        guard amount > 0, coins >= amount else { return false }
        coins -= amount
        return true
    }

    /// Attempts to spend the given number of gems. Returns `true` if the
    /// player had enough gems and the transaction succeeded.
    mutating func spendGems(_ amount: Int) -> Bool {
        guard amount > 0, gems >= amount else { return false }
        gems -= amount
        return true
    }

    // MARK: - Cosmetics Methods

    mutating func unlockSkin(_ skinID: String) {
        guard !ownedSkins.contains(skinID) else { return }
        ownedSkins.append(skinID)
    }

    mutating func equipSkin(_ skinID: String) {
        guard ownedSkins.contains(skinID) else { return }
        equippedSkin = skinID
    }

    // MARK: - Score Methods

    /// Updates the high score if the new value exceeds the current record.
    /// Returns `true` when a new record is set.
    @discardableResult
    mutating func updateHighScore(_ newScore: Int) -> Bool {
        guard newScore > highScore else { return false }
        highScore = newScore
        return true
    }
}
