import UIKit

@Observable
class InterstitialAdService: NSObject {
    private var interstitialAd: GADInterstitialAd?
    var isReady: Bool = false

    private var dismissCompletion: ((Bool) -> Void)?

    func loadAd() {
        GADInterstitialAd.load(
            withAdUnitID: AdConfig.interstitialAdUnitID,
            request: GADRequest()
        ) { [weak self] ad, error in
            guard let self else { return }

            if let error {
                print("[InterstitialAd] Failed to load: \(error.localizedDescription)")
                self.isReady = false
                return
            }

            self.interstitialAd = ad
            self.interstitialAd?.fullScreenContentDelegate = self
            self.isReady = true
            print("[InterstitialAd] Successfully loaded")
        }
    }

    func showAd(from viewController: UIViewController, completion: @escaping (Bool) -> Void) {
        guard let interstitialAd, isReady else {
            print("[InterstitialAd] Not ready to show")
            completion(false)
            return
        }

        dismissCompletion = completion
        interstitialAd.present(fromRootViewController: viewController)
    }
}

// MARK: - GADFullScreenContentDelegate

extension InterstitialAdService: GADFullScreenContentDelegate {
    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("[InterstitialAd] Dismissed")
        isReady = false
        interstitialAd = nil
        dismissCompletion?(true)
        dismissCompletion = nil
        loadAd()
    }

    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("[InterstitialAd] Failed to present: \(error.localizedDescription)")
        isReady = false
        interstitialAd = nil
        dismissCompletion?(false)
        dismissCompletion = nil
        loadAd()
    }
}
