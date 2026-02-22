import UIKit

@Observable
class RewardedAdService: NSObject {
    private var rewardedAd: GADRewardedAd?
    var isReady: Bool = false

    private var rewardEarned: Bool = false
    private var rewardAmount: Int = 0
    private var dismissCompletion: ((Bool, Int) -> Void)?

    func loadAd() {
        GADRewardedAd.load(
            withAdUnitID: AdConfig.rewardedAdUnitID,
            request: GADRequest()
        ) { [weak self] ad, error in
            guard let self else { return }

            if let error {
                print("[RewardedAd] Failed to load: \(error.localizedDescription)")
                self.isReady = false
                return
            }

            self.rewardedAd = ad
            self.rewardedAd?.fullScreenContentDelegate = self
            self.isReady = true
            print("[RewardedAd] Successfully loaded")
        }
    }

    func showAd(from viewController: UIViewController, completion: @escaping (Bool, Int) -> Void) {
        guard let rewardedAd, isReady else {
            print("[RewardedAd] Not ready to show")
            completion(false, 0)
            return
        }

        rewardEarned = false
        rewardAmount = 0
        dismissCompletion = completion

        rewardedAd.present(fromRootViewController: viewController) { [weak self] in
            guard let self, let rewardedAd = self.rewardedAd else { return }
            let reward = rewardedAd.adReward
            self.rewardEarned = true
            self.rewardAmount = reward.amount.intValue
            print("[RewardedAd] User earned reward: \(reward.amount) \(reward.type)")
        }
    }
}

// MARK: - GADFullScreenContentDelegate

extension RewardedAdService: GADFullScreenContentDelegate {
    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("[RewardedAd] Dismissed (reward earned: \(rewardEarned))")
        isReady = false
        rewardedAd = nil

        let earned = rewardEarned
        let amount = rewardAmount
        dismissCompletion?(earned, amount)
        dismissCompletion = nil

        rewardEarned = false
        rewardAmount = 0

        loadAd()
    }

    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("[RewardedAd] Failed to present: \(error.localizedDescription)")
        isReady = false
        rewardedAd = nil
        dismissCompletion?(false, 0)
        dismissCompletion = nil
        loadAd()
    }
}
