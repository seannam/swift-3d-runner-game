import UIKit

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        // Initialize Google Mobile Ads SDK
        GADMobileAds.sharedInstance().start(completionHandler: nil)

        // Initialize Game Center
        GameCenterManager.shared.authenticate()

        // Initialize Audio
        AudioManager.shared.updateSettings(
            music: true, sfx: true, musicVol: 0.7, sfxVol: 1.0
        )

        // Preload ads
        AdManager.shared.initialize()

        // Check subscription status
        Task {
            await SubscriptionManager.shared.checkSubscriptionStatus()
            await StoreManager.shared.loadProducts()
        }

        return true
    }
}
