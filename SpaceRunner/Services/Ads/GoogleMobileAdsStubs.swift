import UIKit

// MARK: - Stub types for Google Mobile Ads SDK
// Replace with real SDK import when ready for production

// MARK: - Banner

class GADBannerView: UIView {
    var adUnitID: String?
    var rootViewController: UIViewController?
    weak var delegate: GADBannerViewDelegate?

    init(adSize: GADAdSize) {
        super.init(frame: CGRect(origin: .zero, size: adSize.size))
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    func load(_ request: GADRequest) {}
}

struct GADAdSize {
    var size: CGSize
}

func GADAdSizeFromCGSize(_ size: CGSize) -> GADAdSize {
    GADAdSize(size: size)
}

// MARK: - Banner Delegate

protocol GADBannerViewDelegate: AnyObject {
    func bannerViewDidReceiveAd(_ bannerView: GADBannerView)
    func bannerView(_ bannerView: GADBannerView, didFailToReceiveAdWithError error: Error)
}

extension GADBannerViewDelegate {
    func bannerViewDidReceiveAd(_ bannerView: GADBannerView) {}
    func bannerView(_ bannerView: GADBannerView, didFailToReceiveAdWithError error: Error) {}
}

// MARK: - Request

class GADRequest {
    init() {}
}

// MARK: - Full Screen Content

protocol GADFullScreenPresentingAd: AnyObject {}

protocol GADFullScreenContentDelegate: AnyObject {
    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd)
    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error)
}

extension GADFullScreenContentDelegate {
    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {}
    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {}
}

// MARK: - Interstitial

class GADInterstitialAd: NSObject, GADFullScreenPresentingAd {
    var fullScreenContentDelegate: GADFullScreenContentDelegate?

    static func load(
        withAdUnitID adUnitID: String,
        request: GADRequest,
        completionHandler: @escaping (GADInterstitialAd?, Error?) -> Void
    ) {
        // Stub: immediately return a stub ad
        completionHandler(GADInterstitialAd(), nil)
    }

    func present(fromRootViewController viewController: UIViewController) {}
}

// MARK: - Rewarded

class GADRewardedAd: NSObject, GADFullScreenPresentingAd {
    var fullScreenContentDelegate: GADFullScreenContentDelegate?

    static func load(
        withAdUnitID adUnitID: String,
        request: GADRequest,
        completionHandler: @escaping (GADRewardedAd?, Error?) -> Void
    ) {
        // Stub: immediately return a stub ad
        completionHandler(GADRewardedAd(), nil)
    }

    func present(fromRootViewController viewController: UIViewController, userDidEarnRewardHandler: @escaping () -> Void) {
        userDidEarnRewardHandler()
    }

    var adReward: GADAdReward {
        GADAdReward(rewardType: "", rewardAmount: 1)
    }
}

// MARK: - Reward

class GADAdReward: NSObject {
    let type: String
    let amount: NSDecimalNumber

    init(rewardType: String, rewardAmount: NSDecimalNumber) {
        self.type = rewardType
        self.amount = rewardAmount
    }
}

// MARK: - Mobile Ads SDK

class GADMobileAds: NSObject {
    static func sharedInstance() -> GADMobileAds { GADMobileAds() }
    func start(completionHandler: ((GADInitializationStatus?) -> Void)?) {
        completionHandler?(nil)
    }
}

class GADInitializationStatus: NSObject {}
