import StoreKit
import Observation

// MARK: - Subscription Manager

/// Tracks VIP subscription state and exposes the perks that come with an
/// active subscription. UI code reads the computed benefit properties (e.g.
/// ``coinMultiplier``, ``hasNoAds``) and the purchase flow is delegated to
/// ``StoreManager``.
@Observable
final class SubscriptionManager {

    // MARK: - Singleton

    static let shared = SubscriptionManager()

    // MARK: - Dependencies

    private let storeManager: StoreManager
    private let dataStore: PlayerDataStore
    private let logger = GameLogger.shared

    // MARK: - Subscription State

    private(set) var isVIP: Bool = false
    private(set) var vipExpiry: Date?
    private(set) var currentSubscription: String?
    private(set) var renewalState: Product.SubscriptionInfo.RenewalState?

    // MARK: - Initialization

    init(
        storeManager: StoreManager = .shared,
        dataStore: PlayerDataStore = .shared
    ) {
        self.storeManager = storeManager
        self.dataStore = dataStore
    }

    // MARK: - Status Check

    /// Examines the user's current entitlements to determine whether a VIP
    /// subscription is active. Updates both local state and the persisted
    /// ``PlayerProfile``.
    func checkSubscriptionStatus() async {
        var foundVIP = false

        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }

            let isSubscription = transaction.productID == ProductCatalog.vipMonthly
                || transaction.productID == ProductCatalog.vipYearly

            guard isSubscription else { continue }

            // Ignore revoked subscriptions.
            if transaction.revocationDate != nil {
                continue
            }

            foundVIP = true
            vipExpiry = transaction.expirationDate
            currentSubscription = transaction.productID
            break
        }

        isVIP = foundVIP

        if !foundVIP {
            vipExpiry = nil
            currentSubscription = nil
        }

        // Sync renewal state from the subscription status API.
        await refreshRenewalState()

        // Persist to profile.
        dataStore.profile.isVIP = isVIP
        dataStore.profile.vipExpiry = vipExpiry
        dataStore.save()

        logger.info(
            "Subscription status: \(isVIP ? "VIP active" : "no active subscription")",
            category: .iap
        )
    }

    // MARK: - Subscribe

    /// Initiates a subscription purchase for the given product ID. Returns
    /// `true` on success.
    @discardableResult
    func subscribe(to productID: String) async -> Bool {
        guard ProductCatalog.subscriptionIDs.contains(productID) else {
            logger.warning("Attempted to subscribe with non-subscription ID: \(productID)", category: .iap)
            return false
        }

        guard let product = storeManager.product(for: productID) else {
            logger.error("Subscription product not found: \(productID)", category: .iap)
            return false
        }

        do {
            if let _ = try await storeManager.purchase(product) {
                await checkSubscriptionStatus()
                logger.info("Subscription purchase successful: \(productID)", category: .iap)
                return true
            }
        } catch {
            logger.error("Subscription purchase failed: \(error.localizedDescription)", category: .iap)
        }
        return false
    }

    // MARK: - Manage Subscription

    /// Opens the App Store subscription management sheet when available.
    @MainActor
    func showManageSubscriptions() async {
        #if os(iOS)
        guard let windowScene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first else {
            logger.warning("No window scene available for manage subscriptions", category: .iap)
            return
        }
        do {
            try await AppStore.showManageSubscriptions(in: windowScene)
        } catch {
            logger.error("Failed to show manage subscriptions: \(error.localizedDescription)", category: .iap)
        }
        #endif
    }

    // MARK: - Renewal State

    /// Fetches the current renewal state for the VIP subscription group.
    private func refreshRenewalState() async {
        guard let subscriptionProductID = currentSubscription,
              let product = storeManager.product(for: subscriptionProductID) else {
            renewalState = nil
            return
        }

        do {
            if let statuses = try await product.subscription?.status {
                for status in statuses {
                    guard case .verified(let renewalInfo) = status.renewalInfo else { continue }

                    // Match by current product to find the relevant status entry.
                    if renewalInfo.currentProductID == subscriptionProductID {
                        renewalState = status.state
                        break
                    }
                }
            }
        } catch {
            logger.error("Failed to refresh renewal state: \(error.localizedDescription)", category: .iap)
        }
    }

    // MARK: - VIP Benefits

    /// Coin earnings multiplier while VIP is active.
    var coinMultiplier: Double { isVIP ? 2.0 : 1.0 }

    /// Number of bonus gems awarded daily for VIP members.
    var dailyGemBonus: Int { isVIP ? 5 : 0 }

    /// Whether the player has access to VIP-exclusive skins.
    var hasExclusiveSkins: Bool { isVIP }

    /// Whether ads are suppressed by the VIP subscription.
    var hasNoAds: Bool { isVIP }

    /// Whether the subscription is set to auto-renew.
    var willAutoRenew: Bool {
        renewalState == .subscribed
    }

    /// A human-readable summary of the current subscription tier and expiry.
    var statusDescription: String {
        guard isVIP else { return "Not subscribed" }

        let tierName: String
        switch currentSubscription {
        case ProductCatalog.vipMonthly: tierName = "VIP Monthly"
        case ProductCatalog.vipYearly:  tierName = "VIP Yearly"
        default:                        tierName = "VIP"
        }

        if let expiry = vipExpiry {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            return "\(tierName) -- renews \(formatter.string(from: expiry))"
        }

        return tierName
    }
}
