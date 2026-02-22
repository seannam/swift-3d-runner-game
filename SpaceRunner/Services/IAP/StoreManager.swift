import StoreKit
import Observation

// MARK: - Store Manager

/// Manages the StoreKit 2 product lifecycle: fetching products, executing
/// purchases, verifying transactions, and listening for real-time updates.
///
/// All App Store communication funnels through this class so that higher-level
/// code (``PurchaseHandler``, ``SubscriptionManager``) never touches StoreKit
/// directly.
@Observable
final class StoreManager {

    // MARK: - Singleton

    static let shared = StoreManager()

    // MARK: - Published State

    private(set) var products: [Product] = []
    private(set) var purchasedProductIDs: Set<String> = []
    private(set) var isLoaded: Bool = false

    // MARK: - Private

    private var updateListenerTask: Task<Void, Error>?
    private let logger = GameLogger.shared

    // MARK: - Initialization

    init() {
        updateListenerTask = listenForTransactions()
    }

    deinit {
        updateListenerTask?.cancel()
    }

    // MARK: - Load Products

    /// Fetches the full product set from the App Store and sorts them by price
    /// (ascending). Call this once during app launch.
    func loadProducts() async {
        do {
            let storeProducts = try await Product.products(for: ProductCatalog.allProductIDs)
            products = storeProducts.sorted { $0.price < $1.price }
            isLoaded = true
            logger.info("Loaded \(storeProducts.count) products from App Store", category: .iap)
        } catch {
            logger.error("Failed to load products: \(error.localizedDescription)", category: .iap)
        }
    }

    // MARK: - Purchase

    /// Initiates a purchase for the given ``Product``. Returns the verified
    /// ``StoreKit.Transaction`` on success, or `nil` if the user cancelled.
    /// Throws on purchase or verification failure.
    @discardableResult
    func purchase(_ product: Product) async throws -> StoreKit.Transaction? {
        logger.info("Starting purchase for \(product.id)", category: .iap)

        let result = try await product.purchase()

        switch result {
        case .success(let verificationResult):
            guard let transaction = verifyTransaction(verificationResult) else {
                logger.error("Transaction verification failed for \(product.id)", category: .iap)
                throw StoreError.verificationFailed
            }
            await transaction.finish()
            await updatePurchasedProducts()
            logger.info("Purchase successful: \(product.id)", category: .iap)
            return transaction

        case .userCancelled:
            logger.info("User cancelled purchase of \(product.id)", category: .iap)
            return nil

        case .pending:
            logger.info("Purchase pending for \(product.id)", category: .iap)
            return nil

        @unknown default:
            logger.warning("Unknown purchase result for \(product.id)", category: .iap)
            return nil
        }
    }

    // MARK: - Query Helpers

    /// Whether the given product ID has been purchased (non-consumable or
    /// active subscription). Consumables are not tracked here because they are
    /// finished immediately after fulfillment.
    func isPurchased(_ productID: String) -> Bool {
        purchasedProductIDs.contains(productID)
    }

    /// Returns the ``Product`` matching the given identifier, if loaded.
    func product(for id: String) -> Product? {
        products.first { $0.id == id }
    }

    /// Returns all loaded products that belong to the given category.
    func products(in category: ProductCatalog.ProductInfo.Category) -> [Product] {
        let ids: Set<String>
        switch category {
        case .coins:        ids = Set(ProductCatalog.productInfos.filter { $0.category == .coins }.map(\.id))
        case .gems:         ids = Set(ProductCatalog.productInfos.filter { $0.category == .gems }.map(\.id))
        case .special:      ids = ProductCatalog.nonConsumableIDs
        case .subscription: ids = ProductCatalog.subscriptionIDs
        }
        return products.filter { ids.contains($0.id) }
    }

    // MARK: - Restore Purchases

    /// Iterates through the user's current entitlements and rebuilds the set of
    /// purchased product IDs. Useful for the "Restore Purchases" button
    /// required by App Store guidelines.
    func restorePurchases() async {
        logger.info("Restoring purchases", category: .iap)
        await updatePurchasedProducts()
        logger.info("Restore complete -- \(purchasedProductIDs.count) active entitlements", category: .iap)
    }

    // MARK: - Transaction Listener

    /// Listens for transaction updates that arrive outside of the normal
    /// purchase flow (e.g. subscription renewals, family sharing grants,
    /// refunds, Ask to Buy approvals).
    private func listenForTransactions() -> Task<Void, Error> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                guard let self else { return }

                if let transaction = self.verifyTransaction(result) {
                    await transaction.finish()
                    await self.updatePurchasedProducts()
                    self.logger.info(
                        "Processed transaction update for \(transaction.productID)",
                        category: .iap
                    )
                }
            }
        }
    }

    // MARK: - Verification

    /// Checks StoreKit's automatic verification result. Returns the inner
    /// ``StoreKit.Transaction`` when verification succeeds; `nil` otherwise.
    private func verifyTransaction(_ result: VerificationResult<StoreKit.Transaction>) -> StoreKit.Transaction? {
        switch result {
        case .unverified(let transaction, let error):
            logger.error(
                "Unverified transaction \(transaction.productID): \(error.localizedDescription)",
                category: .iap
            )
            return nil
        case .verified(let transaction):
            return transaction
        }
    }

    // MARK: - Internal State Update

    /// Rebuilds ``purchasedProductIDs`` from the current entitlements. Only
    /// non-consumable and active subscription entitlements are tracked.
    private func updatePurchasedProducts() async {
        var purchased: Set<String> = []

        for await result in Transaction.currentEntitlements {
            if let transaction = verifyTransaction(result) {
                // Only track non-consumables and active subscriptions.
                // Consumables are not part of currentEntitlements after they
                // have been finished, so this naturally excludes them.
                purchased.insert(transaction.productID)
            }
        }

        purchasedProductIDs = purchased
    }
}

// MARK: - Store Errors

extension StoreManager {

    enum StoreError: LocalizedError {
        case verificationFailed
        case productNotFound

        var errorDescription: String? {
            switch self {
            case .verificationFailed:
                return "The transaction could not be verified by the App Store."
            case .productNotFound:
                return "The requested product was not found."
            }
        }
    }
}
