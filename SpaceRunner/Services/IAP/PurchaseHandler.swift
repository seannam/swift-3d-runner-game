import StoreKit
import Observation

// MARK: - Purchase Handler

/// High-level purchase coordinator that ties ``StoreManager`` transactions to
/// the game's ``PlayerDataStore``. UI code calls into this class to buy a
/// product; on success the handler grants the appropriate coins, gems, skins,
/// or flags and persists the change.
@Observable
final class PurchaseHandler {

    // MARK: - Singleton

    static let shared = PurchaseHandler()

    // MARK: - Dependencies

    private let storeManager: StoreManager
    private let dataStore: PlayerDataStore
    private let logger = GameLogger.shared

    // MARK: - Observable State

    var isPurchasing: Bool = false
    var lastError: String?

    // MARK: - Initialization

    init(
        storeManager: StoreManager = .shared,
        dataStore: PlayerDataStore = .shared
    ) {
        self.storeManager = storeManager
        self.dataStore = dataStore
    }

    // MARK: - Purchase Flow

    /// Attempts to purchase the product identified by `productID`. Returns
    /// `true` when the purchase succeeds and rewards have been granted.
    @discardableResult
    func purchaseProduct(_ productID: String) async -> Bool {
        isPurchasing = true
        lastError = nil
        defer { isPurchasing = false }

        guard let product = storeManager.product(for: productID) else {
            lastError = "Product not found. Please try again later."
            logger.error("Product not found for ID: \(productID)", category: .iap)
            return false
        }

        do {
            if let transaction = try await storeManager.purchase(product) {
                await fulfillPurchase(productID: productID, transaction: transaction)
                logger.info("Fulfilled purchase for \(productID)", category: .iap)
                return true
            } else {
                // User cancelled or purchase is pending -- not an error.
                return false
            }
        } catch StoreManager.StoreError.verificationFailed {
            lastError = "Purchase could not be verified. Please contact support."
            logger.error("Verification failed during purchase of \(productID)", category: .iap)
        } catch {
            lastError = error.localizedDescription
            logger.error("Purchase error for \(productID): \(error.localizedDescription)", category: .iap)
        }
        return false
    }

    // MARK: - Fulfillment

    /// Grants the appropriate in-game rewards based on the purchased product
    /// and persists the player profile.
    private func fulfillPurchase(productID: String, transaction: StoreKit.Transaction) async {

        // -- Consumable currency packs --
        if ProductCatalog.consumableIDs.contains(productID) {
            let coins = ProductCatalog.coinsForProduct(productID)
            let gems  = ProductCatalog.gemsForProduct(productID)
            if coins > 0 { dataStore.addCoins(coins) }
            if gems > 0  { dataStore.addGems(gems) }
            logger.info("Granted \(coins) coins and \(gems) gems", category: .iap)
        }

        // -- Non-consumable and special items --
        switch productID {

        case ProductCatalog.removeAds:
            dataStore.profile.adsRemoved = true
            logger.info("Ads removed", category: .iap)

        case ProductCatalog.starterPack:
            dataStore.addCoins(5_000)
            dataStore.addGems(20)
            dataStore.unlockSkin("fire")
            logger.info("Starter pack fulfilled (5,000 coins, 20 gems, fire skin)", category: .iap)

        case ProductCatalog.vipMonthly, ProductCatalog.vipYearly:
            dataStore.profile.isVIP = true
            dataStore.profile.vipExpiry = transaction.expirationDate
            logger.info(
                "VIP subscription activated, expires \(transaction.expirationDate?.description ?? "unknown")",
                category: .iap
            )

        default:
            break
        }

        dataStore.save()
    }

    // MARK: - Restore

    /// Restores previous purchases and re-applies entitlements.
    func restorePurchases() async {
        logger.info("User initiated restore purchases", category: .iap)
        await storeManager.restorePurchases()
        await reapplyEntitlements()
    }

    // MARK: - Re-apply Entitlements

    /// Walks through all currently entitled transactions and ensures the
    /// profile flags (adsRemoved, isVIP, etc.) are up to date. Called after
    /// restore and on app launch.
    func reapplyEntitlements() async {
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }

            switch transaction.productID {
            case ProductCatalog.removeAds:
                dataStore.profile.adsRemoved = true

            case ProductCatalog.starterPack:
                dataStore.unlockSkin("fire")

            case ProductCatalog.vipMonthly, ProductCatalog.vipYearly:
                // Only mark VIP if the subscription has not been revoked.
                if transaction.revocationDate == nil {
                    dataStore.profile.isVIP = true
                    dataStore.profile.vipExpiry = transaction.expirationDate
                }

            default:
                break
            }
        }

        dataStore.save()
        logger.info("Entitlements re-applied", category: .iap)
    }
}
