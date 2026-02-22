import Foundation

// MARK: - Daily Reward

struct DailyReward: Equatable {
    let day: Int
    let coins: Int
    let gems: Int
    let hasMysteryBox: Bool
}

// MARK: - Daily Reward Tracker

struct DailyRewardTracker {

    // MARK: - Reward Table

    /// The seven-day reward cycle. After day 7 the cycle repeats.
    static let rewardTable: [DailyReward] = [
        DailyReward(day: 1, coins: 50,  gems: 0, hasMysteryBox: false),
        DailyReward(day: 2, coins: 100, gems: 0, hasMysteryBox: false),
        DailyReward(day: 3, coins: 0,   gems: 1, hasMysteryBox: false),
        DailyReward(day: 4, coins: 200, gems: 0, hasMysteryBox: false),
        DailyReward(day: 5, coins: 0,   gems: 2, hasMysteryBox: false),
        DailyReward(day: 6, coins: 500, gems: 0, hasMysteryBox: false),
        DailyReward(day: 7, coins: 0,   gems: 5, hasMysteryBox: true)
    ]

    // MARK: - Dependencies

    private let dataStore: PlayerDataStore
    private let calendar: Calendar
    private let now: () -> Date

    // MARK: - Initialization

    init(
        dataStore: PlayerDataStore = .shared,
        calendar: Calendar = .current,
        now: @escaping () -> Date = { .now }
    ) {
        self.dataStore = dataStore
        self.calendar = calendar
        self.now = now
    }

    // MARK: - Public API

    /// Returns the current streak day (1-7). Resets to 1 when the player has
    /// missed a calendar day since their last claim.
    func getCurrentStreak() -> Int {
        guard let lastClaim = dataStore.profile.lastDailyReward else {
            return 0
        }

        let currentDate = now()

        // If the last claim was today, the streak is still valid but no new
        // reward is available yet.
        if calendar.isDate(lastClaim, inSameDayAs: currentDate) {
            return dataStore.profile.dailyRewardStreak
        }

        // If the last claim was yesterday the streak continues.
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: currentDate),
           calendar.isDate(lastClaim, inSameDayAs: yesterday) {
            return dataStore.profile.dailyRewardStreak
        }

        // More than one day has passed -- streak is broken.
        return 0
    }

    /// Whether the player is eligible to claim a reward right now.
    func canClaimReward() -> Bool {
        guard let lastClaim = dataStore.profile.lastDailyReward else {
            // First-time player can always claim.
            return true
        }

        let currentDate = now()

        // Already claimed today.
        if calendar.isDate(lastClaim, inSameDayAs: currentDate) {
            return false
        }

        // A new calendar day has started, so a claim is available.
        return true
    }

    /// Claims the daily reward, updates the player profile, and returns the
    /// reward that was granted.
    @discardableResult
    func claimReward() -> DailyReward? {
        guard canClaimReward() else { return nil }

        let currentDate = now()
        var streak = getCurrentStreak()

        // Advance the streak (wrapping around after day 7).
        streak = (streak % 7) + 1

        let reward = Self.rewardTable[streak - 1]

        // Apply reward to profile.
        if reward.coins > 0 {
            dataStore.addCoins(reward.coins)
        }
        if reward.gems > 0 {
            dataStore.addGems(reward.gems)
        }

        // Update tracking fields.
        dataStore.profile.lastDailyReward = currentDate
        dataStore.profile.dailyRewardStreak = streak
        dataStore.save()

        return reward
    }

    /// Returns the reward the player will receive on their next claim without
    /// actually claiming it.
    func nextReward() -> DailyReward {
        let streak = getCurrentStreak()
        let nextDay = (streak % 7) + 1
        return Self.rewardTable[nextDay - 1]
    }
}
