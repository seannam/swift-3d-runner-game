import Foundation

struct AdConfig {
    // MARK: - Test Ad Unit IDs (Google's official test IDs)
    static let bannerAdUnitID = "ca-app-pub-3940256099942544/2435281174"
    static let interstitialAdUnitID = "ca-app-pub-3940256099942544/4411468910"
    static let rewardedAdUnitID = "ca-app-pub-3940256099942544/1712485313"

    // MARK: - Production Ad Unit IDs (replace before release)
    // static let bannerAdUnitID = "ca-app-pub-XXXXX/XXXXX"
    // static let interstitialAdUnitID = "ca-app-pub-XXXXX/XXXXX"
    // static let rewardedAdUnitID = "ca-app-pub-XXXXX/XXXXX"

    /// Device identifiers for testing (add your test device IDs here)
    static let testDeviceIdentifiers: [String] = []

    // MARK: - Ad Frequency
    /// Show interstitial every N deaths
    static let interstitialFrequency = 5
    /// Minimum seconds between interstitial ads
    static let minTimeBetweenInterstitials: TimeInterval = 120
}
