import Foundation

// MARK: - Product Catalog

/// Central catalog of all In-App Purchase product identifiers and metadata.
/// Every product ID, pricing tier, and reward amount is defined here so that
/// the rest of the IAP layer never hard-codes these values.
struct ProductCatalog {

    // MARK: - Consumable -- Coin Packs

    static let smallCoinPack  = "com.spacerunner.coins.small"   // 1,000 coins  -- $0.99
    static let mediumCoinPack = "com.spacerunner.coins.medium"  // 5,000 coins  -- $3.99
    static let largeCoinPack  = "com.spacerunner.coins.large"   // 15,000 coins -- $9.99

    // MARK: - Consumable -- Gem Packs

    static let smallGemPack  = "com.spacerunner.gems.small"     // 10 gems  -- $0.99
    static let mediumGemPack = "com.spacerunner.gems.medium"    // 50 gems  -- $3.99
    static let largeGemPack  = "com.spacerunner.gems.large"     // 150 gems -- $9.99

    // MARK: - Non-Consumable

    static let removeAds   = "com.spacerunner.removeads"        // $2.99
    static let starterPack = "com.spacerunner.starterpack"      // $4.99 (5,000 coins + 20 gems + fire skin)

    // MARK: - Auto-Renewable Subscriptions

    static let vipMonthly = "com.spacerunner.vip.monthly"       // $4.99/month
    static let vipYearly  = "com.spacerunner.vip.yearly"        // $39.99/year

    // MARK: - Grouped Sets

    static let allProductIDs: Set<String> = [
        smallCoinPack, mediumCoinPack, largeCoinPack,
        smallGemPack, mediumGemPack, largeGemPack,
        removeAds, starterPack,
        vipMonthly, vipYearly
    ]

    static let consumableIDs: Set<String> = [
        smallCoinPack, mediumCoinPack, largeCoinPack,
        smallGemPack, mediumGemPack, largeGemPack
    ]

    static let nonConsumableIDs: Set<String> = [
        removeAds, starterPack
    ]

    static let subscriptionIDs: Set<String> = [
        vipMonthly, vipYearly
    ]

    // MARK: - Reward Lookup

    /// Returns the number of coins granted by the given product. Zero if the
    /// product does not award coins.
    static func coinsForProduct(_ id: String) -> Int {
        switch id {
        case smallCoinPack:  return 1_000
        case mediumCoinPack: return 5_000
        case largeCoinPack:  return 15_000
        case starterPack:    return 5_000
        default:             return 0
        }
    }

    /// Returns the number of gems granted by the given product. Zero if the
    /// product does not award gems.
    static func gemsForProduct(_ id: String) -> Int {
        switch id {
        case smallGemPack:  return 10
        case mediumGemPack: return 50
        case largeGemPack:  return 150
        case starterPack:   return 20
        default:            return 0
        }
    }

    // MARK: - Display Info

    struct ProductInfo {
        let id: String
        let displayName: String
        let description: String
        let category: Category

        enum Category: String, CaseIterable {
            case coins
            case gems
            case special
            case subscription
        }
    }

    static let productInfos: [ProductInfo] = [
        // Coin Packs
        ProductInfo(
            id: smallCoinPack,
            displayName: "Small Coin Pack",
            description: "1,000 coins to spend on upgrades and skins.",
            category: .coins
        ),
        ProductInfo(
            id: mediumCoinPack,
            displayName: "Medium Coin Pack",
            description: "5,000 coins -- the popular choice!",
            category: .coins
        ),
        ProductInfo(
            id: largeCoinPack,
            displayName: "Large Coin Pack",
            description: "15,000 coins -- best value for serious runners.",
            category: .coins
        ),

        // Gem Packs
        ProductInfo(
            id: smallGemPack,
            displayName: "Small Gem Pack",
            description: "10 gems for rare items and power-ups.",
            category: .gems
        ),
        ProductInfo(
            id: mediumGemPack,
            displayName: "Medium Gem Pack",
            description: "50 gems -- unlock exclusive content.",
            category: .gems
        ),
        ProductInfo(
            id: largeGemPack,
            displayName: "Large Gem Pack",
            description: "150 gems -- the ultimate gem bundle.",
            category: .gems
        ),

        // Special
        ProductInfo(
            id: removeAds,
            displayName: "Remove Ads",
            description: "Enjoy an ad-free experience forever.",
            category: .special
        ),
        ProductInfo(
            id: starterPack,
            displayName: "Starter Pack",
            description: "5,000 coins, 20 gems, and the exclusive Fire skin.",
            category: .special
        ),

        // Subscriptions
        ProductInfo(
            id: vipMonthly,
            displayName: "VIP Monthly",
            description: "2x coins, daily gems, exclusive skins, and no ads.",
            category: .subscription
        ),
        ProductInfo(
            id: vipYearly,
            displayName: "VIP Yearly",
            description: "All VIP perks for a full year at a discount.",
            category: .subscription
        )
    ]

    /// Convenience lookup by product ID.
    static func productInfo(for id: String) -> ProductInfo? {
        productInfos.first { $0.id == id }
    }
}
