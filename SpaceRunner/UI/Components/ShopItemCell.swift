import SwiftUI

// MARK: - Shop Item Cell

/// A single row in the shop list showing an item's icon, name, description,
/// and a contextual action button (buy, equip, or equipped badge).
struct ShopItemCell: View {

    let title: String
    let description: String
    let price: String
    let iconName: String
    let accentColor: Color
    let isOwned: Bool
    let isEquipped: Bool
    let action: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            iconView
            infoSection
            Spacer()
            actionButton
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(accentColor.opacity(0.2), lineWidth: 1)
                )
        )
    }

    // MARK: - Subviews

    private var iconView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(accentColor.opacity(0.2))
                .frame(width: 56, height: 56)

            Image(systemName: iconName)
                .font(.title2)
                .foregroundStyle(accentColor)
        }
    }

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline)
                .foregroundStyle(Color.textPrimary)
            Text(description)
                .font(.caption)
                .foregroundStyle(Color.textSecondary)
                .lineLimit(2)
        }
    }

    @ViewBuilder
    private var actionButton: some View {
        if isEquipped {
            equippedBadge
        } else if isOwned {
            equipButton
        } else {
            buyButton
        }
    }

    private var equippedBadge: some View {
        Text("EQUIPPED")
            .font(.caption.bold())
            .foregroundStyle(Color.neonGreen)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                Capsule().stroke(Color.neonGreen, lineWidth: 1)
            )
    }

    private var equipButton: some View {
        Button("EQUIP", action: action)
            .font(.caption.bold())
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Capsule().fill(accentColor))
    }

    private var buyButton: some View {
        Button(action: action) {
            Text(price)
                .font(.caption.bold())
                .foregroundStyle(.black)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Capsule().fill(.yellow))
        }
    }
}
