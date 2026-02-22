import SwiftUI

struct ShopView: View {
    @State private var router = AppRouter.shared
    @State private var dataStore = PlayerDataStore.shared
    @State private var purchaseHandler = PurchaseHandler.shared
    @State private var selectedTab: ShopTab = .skins

    enum ShopTab: String, CaseIterable {
        case skins = "Skins"
        case coins = "Coins"
        case gems = "Gems"
        case special = "Special"
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button(action: { router.goBack() }) {
                    Image(systemName: "xmark")
                        .font(.title2)
                        .foregroundStyle(.white)
                }

                Spacer()

                Text("SHOP")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(.white)

                Spacer()

                CurrencyDisplay(coins: dataStore.profile.coins, gems: dataStore.profile.gems)
            }
            .padding()
            .background(.ultraThinMaterial)

            // Tab picker
            Picker("Category", selection: $selectedTab) {
                ForEach(ShopTab.allCases, id: \.self) { tab in
                    Text(tab.rawValue).tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .padding()

            // Content
            ScrollView {
                LazyVStack(spacing: 12) {
                    switch selectedTab {
                    case .skins:
                        skinsSection
                    case .coins:
                        coinsSection
                    case .gems:
                        gemsSection
                    case .special:
                        specialSection
                    }
                }
                .padding(.horizontal)
            }

            // Restore purchases button
            Button("Restore Purchases") {
                Task { await purchaseHandler.restorePurchases() }
            }
            .font(.caption)
            .foregroundStyle(.gray)
            .padding(.bottom, 8)
        }
        .background(Color.black.opacity(0.9))
    }

    // MARK: - Skins Section

    private var skinsSection: some View {
        ForEach(SkinManager.shared.allSkins) { skin in
            ShopItemCell(
                title: skin.name,
                description: skin.description,
                price: skin.premiumPrice > 0 ? "\(skin.premiumPrice) Gems" : "\(skin.price) Coins",
                iconName: "person.fill",
                accentColor: skinColor(for: skin.rarity),
                isOwned: dataStore.profile.ownedSkins.contains(skin.id),
                isEquipped: dataStore.profile.equippedSkin == skin.id,
                action: {
                    if dataStore.profile.ownedSkins.contains(skin.id) {
                        dataStore.profile.equipSkin(skin.id)
                        dataStore.save()
                    } else if skin.premiumPrice > 0 {
                        if dataStore.profile.spendGems(skin.premiumPrice) {
                            dataStore.profile.unlockSkin(skin.id)
                            dataStore.save()
                        }
                    } else {
                        if dataStore.profile.spendCoins(skin.price) {
                            dataStore.profile.unlockSkin(skin.id)
                            dataStore.save()
                        }
                    }
                }
            )
        }
    }

    // MARK: - Coins Section (IAP)

    private var coinsSection: some View {
        Group {
            iapItem(title: "Small Coin Pack", desc: "1,000 Coins", price: "$0.99",
                    productID: ProductCatalog.smallCoinPack, icon: "dollarsign.circle.fill", color: .yellow)
            iapItem(title: "Medium Coin Pack", desc: "5,000 Coins", price: "$3.99",
                    productID: ProductCatalog.mediumCoinPack, icon: "dollarsign.circle.fill", color: .yellow)
            iapItem(title: "Large Coin Pack", desc: "15,000 Coins", price: "$9.99",
                    productID: ProductCatalog.largeCoinPack, icon: "dollarsign.circle.fill", color: .orange)
        }
    }

    // MARK: - Gems Section (IAP)

    private var gemsSection: some View {
        Group {
            iapItem(title: "Small Gem Pack", desc: "10 Gems", price: "$0.99",
                    productID: ProductCatalog.smallGemPack, icon: "diamond.fill", color: .purple)
            iapItem(title: "Medium Gem Pack", desc: "50 Gems", price: "$3.99",
                    productID: ProductCatalog.mediumGemPack, icon: "diamond.fill", color: .purple)
            iapItem(title: "Large Gem Pack", desc: "150 Gems", price: "$9.99",
                    productID: ProductCatalog.largeGemPack, icon: "diamond.fill", color: .pink)
        }
    }

    // MARK: - Special Offers Section

    private var specialSection: some View {
        Group {
            if !dataStore.profile.adsRemoved {
                iapItem(title: "Remove Ads", desc: "No more banner or interstitial ads", price: "$2.99",
                        productID: ProductCatalog.removeAds, icon: "nosign", color: .green)
            }
            iapItem(title: "Starter Pack", desc: "5,000 Coins + 20 Gems + Fire Skin", price: "$4.99",
                    productID: ProductCatalog.starterPack, icon: "star.fill", color: .cyan)
            iapItem(title: "VIP Monthly", desc: "2x Coins, No Ads, Exclusive Skins, Daily Gems", price: "$4.99/mo",
                    productID: ProductCatalog.vipMonthly, icon: "crown.fill", color: .yellow)
            iapItem(title: "VIP Yearly", desc: "Same as Monthly - Save 33%!", price: "$39.99/yr",
                    productID: ProductCatalog.vipYearly, icon: "crown.fill", color: .orange)
        }
    }

    // MARK: - Helpers

    private func iapItem(title: String, desc: String, price: String, productID: String, icon: String, color: Color) -> some View {
        ShopItemCell(
            title: title,
            description: desc,
            price: price,
            iconName: icon,
            accentColor: color,
            isOwned: false,
            isEquipped: false,
            action: {
                Task { await purchaseHandler.purchaseProduct(productID) }
            }
        )
    }

    private func skinColor(for rarity: SkinRarity) -> Color {
        switch rarity {
        case .common: return .gray
        case .rare: return .blue
        case .epic: return .purple
        case .legendary: return .orange
        }
    }
}
