import SwiftUI

struct DailyRewardView: View {
    @State private var router = AppRouter.shared
    @State private var dataStore = PlayerDataStore.shared
    @State private var tracker = DailyRewardTracker(dataStore: PlayerDataStore.shared)
    @State private var claimedReward: DailyReward?
    @State private var showClaimed: Bool = false
    @State private var canClaim: Bool = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.9)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                // Header
                HStack {
                    Button(action: { router.goBack() }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundStyle(.white)
                    }
                    Spacer()
                    Text("DAILY REWARD")
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                    Spacer()
                    Color.clear.frame(width: 28)
                }
                .padding()

                // Current streak
                Text("Day \(tracker.getCurrentStreak() + 1) of 7")
                    .font(.title3.bold())
                    .foregroundStyle(.cyan)

                // Reward grid (7 days)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4), spacing: 12) {
                    ForEach(1...7, id: \.self) { day in
                        let reward = DailyRewardTracker.rewardTable[day - 1]
                        let currentDay = (tracker.getCurrentStreak() % 7) + 1
                        let isPast = day < currentDay
                        let isCurrent = day == currentDay

                        VStack(spacing: 6) {
                            Text("Day \(day)")
                                .font(.caption2.bold())
                                .foregroundStyle(isCurrent ? .cyan : .gray)

                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(isCurrent ? Color.cyan.opacity(0.2) : Color.white.opacity(0.05))
                                    .frame(height: 70)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(isCurrent ? Color.cyan : Color.clear, lineWidth: 2)
                                    )

                                VStack(spacing: 4) {
                                    if reward.coins > 0 {
                                        Image(systemName: "dollarsign.circle.fill")
                                            .foregroundStyle(.yellow)
                                        Text("\(reward.coins)")
                                            .font(.caption.bold())
                                            .foregroundStyle(.yellow)
                                    }
                                    if reward.gems > 0 {
                                        Image(systemName: "diamond.fill")
                                            .foregroundStyle(.purple)
                                        Text("\(reward.gems)")
                                            .font(.caption.bold())
                                            .foregroundStyle(.purple)
                                    }
                                    if reward.hasMysteryBox {
                                        Image(systemName: "gift.fill")
                                            .foregroundStyle(.pink)
                                    }
                                }

                                if isPast {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.green)
                                        .font(.title3)
                                        .background(Circle().fill(.black))
                                        .offset(x: 25, y: -25)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal)

                Spacer()

                // Claim button or "come back tomorrow" message
                if canClaim {
                    Button(action: claimReward) {
                        HStack {
                            Image(systemName: "gift.fill")
                            Text("CLAIM REWARD")
                                .bold()
                        }
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            Capsule().fill(
                                LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing)
                            )
                        )
                    }
                    .padding(.horizontal, 40)

                    // Watch ad for bonus
                    Button(action: {
                        if let vc = AdManager.shared.getRootViewController() {
                            AdManager.shared.showRewardedAd(from: vc, type: .dailyBonus) { success in
                                if success, let reward = claimedReward {
                                    dataStore.addCoins(reward.coins)
                                    dataStore.addGems(reward.gems)
                                    dataStore.save()
                                }
                            }
                        }
                    }) {
                        HStack {
                            Image(systemName: "play.rectangle.fill")
                            Text("Watch Ad for 2x Bonus")
                        }
                        .foregroundStyle(.yellow)
                        .font(.subheadline)
                    }
                } else {
                    Text("Come back tomorrow!")
                        .foregroundStyle(.gray)
                        .font(.headline)
                }

                Spacer()
            }

            // Claimed animation overlay
            if showClaimed, let reward = claimedReward {
                VStack(spacing: 16) {
                    Image(systemName: "gift.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.cyan)

                    Text("Reward Claimed!")
                        .font(.title2.bold())
                        .foregroundStyle(.white)

                    if reward.coins > 0 {
                        Text("+\(reward.coins) Coins")
                            .font(.title3.bold())
                            .foregroundStyle(.yellow)
                    }
                    if reward.gems > 0 {
                        Text("+\(reward.gems) Gems")
                            .font(.title3.bold())
                            .foregroundStyle(.purple)
                    }
                }
                .padding(40)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(.ultraThickMaterial)
                )
                .transition(.scale.combined(with: .opacity))
                .onTapGesture {
                    withAnimation { showClaimed = false }
                }
            }
        }
        .onAppear {
            canClaim = tracker.canClaimReward()
        }
    }

    // MARK: - Claim Reward Action

    private func claimReward() {
        guard let reward = tracker.claimReward() else { return }
        claimedReward = reward
        dataStore.addCoins(reward.coins)
        dataStore.addGems(reward.gems)
        dataStore.save()
        canClaim = false

        withAnimation(.spring()) { showClaimed = true }
        AudioManager.shared.playPurchase()
        HapticsManager.shared.playPowerUp()
    }
}
