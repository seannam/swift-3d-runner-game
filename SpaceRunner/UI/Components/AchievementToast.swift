import SwiftUI

// MARK: - Achievement Toast

/// A slide-down toast notification that appears when an achievement is
/// unlocked. Automatically dismisses after 3 seconds.
struct AchievementToast: View {

    let title: String
    let description: String
    @Binding var isShowing: Bool

    var body: some View {
        if isShowing {
            VStack {
                toastContent
                    .transition(.move(edge: .top).combined(with: .opacity))

                Spacer()
            }
            .onAppear {
                scheduleDismissal()
            }
        }
    }

    // MARK: - Subviews

    private var toastContent: some View {
        HStack(spacing: 12) {
            Image(systemName: "trophy.fill")
                .font(.title2)
                .foregroundStyle(.yellow)

            VStack(alignment: .leading, spacing: 2) {
                Text("Achievement Unlocked!")
                    .font(.caption)
                    .foregroundStyle(.yellow)
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Color.textPrimary)
                Text(description)
                    .font(.caption2)
                    .foregroundStyle(Color.textSecondary)
            }

            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.yellow.opacity(0.3), lineWidth: 1)
                )
        )
        .padding(.horizontal)
    }

    // MARK: - Dismissal

    private func scheduleDismissal() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            withAnimation(.easeOut(duration: 0.3)) {
                isShowing = false
            }
        }
    }
}
