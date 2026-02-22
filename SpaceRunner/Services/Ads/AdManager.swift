import SwiftUI

@Observable
class AdManager {
    static let shared = AdManager()

    let interstitialService = InterstitialAdService()
    let rewardedService = RewardedAdService()

    private var lastInterstitialTime: Date?
    private var deathsSinceLastAd: Int = 0

    /// Set to true when the user purchases the remove-ads IAP
    var adsRemoved: Bool = false

    // MARK: - Initialization

    private init() {}

    func initialize() {
        if !adsRemoved {
            interstitialService.loadAd()
        }
        // Always load rewarded ads since they are opt-in by the user
        rewardedService.loadAd()
    }

    // MARK: - Interstitial Logic

    func shouldShowInterstitial() -> Bool {
        guard !adsRemoved else { return false }
        guard deathsSinceLastAd >= AdConfig.interstitialFrequency else { return false }

        if let lastTime = lastInterstitialTime {
            let elapsed = Date().timeIntervalSince(lastTime)
            guard elapsed >= AdConfig.minTimeBetweenInterstitials else { return false }
        }

        return interstitialService.isReady
    }

    func showInterstitialIfNeeded(
        from viewController: UIViewController,
        deathCount: Int,
        completion: @escaping () -> Void
    ) {
        deathsSinceLastAd = deathCount - (deathsSinceLastAd > 0 ? deathCount - deathsSinceLastAd : 0)
        deathsSinceLastAd += 1

        guard shouldShowInterstitial() else {
            completion()
            return
        }

        interstitialService.showAd(from: viewController) { [weak self] shown in
            if shown {
                self?.lastInterstitialTime = Date()
                self?.deathsSinceLastAd = 0
            }
            completion()
        }
    }

    // MARK: - Rewarded Ads

    func showRewardedAd(
        from viewController: UIViewController,
        type: RewardType,
        completion: @escaping (Bool) -> Void
    ) {
        rewardedService.showAd(from: viewController) { success, baseAmount in
            if success {
                let totalReward = max(baseAmount, 1) * type.rewardMultiplier
                print("[AdManager] Reward granted: \(totalReward) for \(type)")
                completion(true)
            } else {
                completion(false)
            }
        }
    }

    // MARK: - Reward Types

    enum RewardType: CustomStringConvertible {
        case revive
        case doubleCoins
        case dailyBonus
        case mysteryBox

        var rewardMultiplier: Int {
            switch self {
            case .revive: return 1
            case .doubleCoins: return 2
            case .dailyBonus: return 1
            case .mysteryBox: return 1
            }
        }

        var description: String {
            switch self {
            case .revive: return "Revive"
            case .doubleCoins: return "Double Coins"
            case .dailyBonus: return "Daily Bonus"
            case .mysteryBox: return "Mystery Box"
            }
        }
    }

    // MARK: - Helpers

    func getRootViewController() -> UIViewController? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }?.rootViewController
    }
}
