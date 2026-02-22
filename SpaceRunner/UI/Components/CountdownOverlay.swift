import SwiftUI

// MARK: - Countdown Overlay

/// Full-screen 3-2-1-GO countdown displayed before gameplay begins.
/// Calls `onComplete` after the "GO!" animation finishes so the engine
/// can transition into the playing phase.
struct CountdownOverlay: View {

    let onComplete: () -> Void

    @State private var countdownValue: Int = 3
    @State private var scale: CGFloat = 2.0
    @State private var opacity: Double = 0.0
    @State private var showGo: Bool = false

    var body: some View {
        ZStack {
            // Semi-transparent backdrop.
            Color.black.opacity(0.4)
                .ignoresSafeArea()

            if showGo {
                goText
            } else if countdownValue > 0 {
                numberText
            }
        }
        .onAppear {
            startCountdown()
        }
    }

    // MARK: - Subviews

    private var numberText: some View {
        Text("\(countdownValue)")
            .font(.system(size: 100, weight: .black, design: .rounded))
            .foregroundStyle(.white)
            .shadow(color: Color.neonCyan.opacity(0.8), radius: 20)
            .scaleEffect(scale)
            .opacity(opacity)
    }

    private var goText: some View {
        Text("GO!")
            .font(.system(size: 80, weight: .black, design: .rounded))
            .foregroundStyle(Color.neonCyan)
            .shadow(color: Color.neonCyan.opacity(0.8), radius: 20)
            .scaleEffect(scale)
            .opacity(opacity)
    }

    // MARK: - Animation Logic

    private func startCountdown() {
        // Animate the initial "3".
        animateNumber()
        AudioManager.shared.playCountdownBeep()

        // Schedule "2" at 1s, "1" at 2s, "GO!" at 3s.
        for tick in 1...3 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(tick)) {
                if tick < 3 {
                    countdownValue = 3 - tick
                    animateNumber()
                    AudioManager.shared.playCountdownBeep()
                } else {
                    showGo = true
                    animateNumber()
                    AudioManager.shared.playCountdownGo()

                    // Notify completion after the GO animation settles.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                        onComplete()
                    }
                }
            }
        }
    }

    private func animateNumber() {
        scale = 2.0
        opacity = 0.0
        withAnimation(.easeOut(duration: 0.3)) {
            scale = 1.0
            opacity = 1.0
        }
        withAnimation(.easeIn(duration: 0.3).delay(0.5)) {
            opacity = 0.0
            scale = 0.5
        }
    }
}
