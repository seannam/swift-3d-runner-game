import Foundation
import Observation

@Observable
final class PlayerDataStore {

    // MARK: - Singleton

    static let shared = PlayerDataStore()

    // MARK: - Persisted State

    var profile: PlayerProfile
    let settings: SettingsStore

    // MARK: - Session Stats (reset each run)

    var currentScore: Int = 0
    var currentDistance: Double = 0
    var currentCoins: Int = 0

    // MARK: - Private

    private static let profileKey = "playerProfile"
    private let defaults: UserDefaults

    // MARK: - Initialization

    init(defaults: UserDefaults = .standard, settings: SettingsStore? = nil) {
        self.defaults = defaults
        self.settings = settings ?? SettingsStore(defaults: defaults)

        if let data = defaults.data(forKey: Self.profileKey),
           let decoded = try? JSONDecoder().decode(PlayerProfile.self, from: data) {
            self.profile = decoded
        } else {
            self.profile = PlayerProfile()
        }
    }

    // MARK: - Persistence

    func save() {
        guard let data = try? JSONEncoder().encode(profile) else { return }
        defaults.set(data, forKey: Self.profileKey)
    }

    func load() {
        guard let data = defaults.data(forKey: Self.profileKey),
              let decoded = try? JSONDecoder().decode(PlayerProfile.self, from: data) else {
            return
        }
        profile = decoded
    }

    func resetProgress() {
        profile = PlayerProfile()
        save()
    }

    // MARK: - Currency Helpers

    func addCoins(_ amount: Int) {
        profile.addCoins(amount)
        save()
    }

    func addGems(_ amount: Int) {
        profile.addGems(amount)
        save()
    }

    @discardableResult
    func spendCoins(_ amount: Int) -> Bool {
        let success = profile.spendCoins(amount)
        if success { save() }
        return success
    }

    @discardableResult
    func spendGems(_ amount: Int) -> Bool {
        let success = profile.spendGems(amount)
        if success { save() }
        return success
    }

    // MARK: - Cosmetics Helpers

    func unlockSkin(_ skinID: String) {
        profile.unlockSkin(skinID)
        save()
    }

    func equipSkin(_ skinID: String) {
        profile.equipSkin(skinID)
        save()
    }

    // MARK: - Score Helpers

    @discardableResult
    func updateHighScore(_ newScore: Int) -> Bool {
        let isNewRecord = profile.updateHighScore(newScore)
        if isNewRecord { save() }
        return isNewRecord
    }

    // MARK: - Session Lifecycle

    func startSession() {
        currentScore = 0
        currentDistance = 0
        currentCoins = 0
        profile.totalGamesPlayed += 1
        profile.lastPlayedAt = .now
        save()
    }

    func endSession() {
        profile.totalDistance += currentDistance
        updateHighScore(currentScore)
        save()
    }
}
