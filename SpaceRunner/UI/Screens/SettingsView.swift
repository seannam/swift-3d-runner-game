import SwiftUI

struct SettingsView: View {
    @State private var router = AppRouter.shared
    @State private var dataStore = PlayerDataStore.shared
    @State private var showResetAlert: Bool = false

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
                Text("SETTINGS")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Spacer()
                // Spacer for balance
                Color.clear.frame(width: 28, height: 28)
            }
            .padding()
            .background(.ultraThinMaterial)

            ScrollView {
                VStack(spacing: 24) {
                    // Audio section
                    settingsSection(title: "Audio") {
                        Toggle("Music", isOn: Binding(
                            get: { dataStore.settings.musicEnabled },
                            set: { dataStore.settings.musicEnabled = $0 }
                        ))

                        if dataStore.settings.musicEnabled {
                            HStack {
                                Image(systemName: "speaker.fill")
                                    .foregroundStyle(.gray)
                                Slider(value: Binding(
                                    get: { dataStore.settings.musicVolume },
                                    set: { dataStore.settings.musicVolume = $0 }
                                ), in: 0...1)
                                .tint(.cyan)
                                Image(systemName: "speaker.wave.3.fill")
                                    .foregroundStyle(.gray)
                            }
                        }

                        Toggle("Sound Effects", isOn: Binding(
                            get: { dataStore.settings.sfxEnabled },
                            set: { dataStore.settings.sfxEnabled = $0 }
                        ))

                        if dataStore.settings.sfxEnabled {
                            HStack {
                                Image(systemName: "speaker.fill")
                                    .foregroundStyle(.gray)
                                Slider(value: Binding(
                                    get: { dataStore.settings.sfxVolume },
                                    set: { dataStore.settings.sfxVolume = $0 }
                                ), in: 0...1)
                                .tint(.cyan)
                                Image(systemName: "speaker.wave.3.fill")
                                    .foregroundStyle(.gray)
                            }
                        }
                    }

                    // Gameplay section
                    settingsSection(title: "Gameplay") {
                        Toggle("Haptic Feedback", isOn: Binding(
                            get: { dataStore.settings.hapticsEnabled },
                            set: { dataStore.settings.hapticsEnabled = $0 }
                        ))

                        Picker("Graphics Quality", selection: Binding(
                            get: { dataStore.settings.selectedQuality },
                            set: { dataStore.settings.selectedQuality = $0 }
                        )) {
                            Text("Low").tag(GraphicsQuality.low)
                            Text("Medium").tag(GraphicsQuality.medium)
                            Text("High").tag(GraphicsQuality.high)
                        }
                        .pickerStyle(.segmented)

                        #if DEBUG
                        Toggle("Show FPS", isOn: Binding(
                            get: { dataStore.settings.showFPS },
                            set: { dataStore.settings.showFPS = $0 }
                        ))
                        #endif
                    }

                    // Account section
                    settingsSection(title: "Account") {
                        Button("Reset Progress") {
                            showResetAlert = true
                        }
                        .foregroundStyle(.red)

                        HStack {
                            Text("Games Played")
                                .foregroundStyle(.gray)
                            Spacer()
                            Text("\(dataStore.profile.totalGamesPlayed)")
                                .foregroundStyle(.white)
                        }

                        HStack {
                            Text("Total Distance")
                                .foregroundStyle(.gray)
                            Spacer()
                            Text("\(Int(dataStore.profile.totalDistance))m")
                                .foregroundStyle(.white)
                        }
                    }

                    // About section
                    settingsSection(title: "About") {
                        HStack {
                            Text("Version")
                                .foregroundStyle(.gray)
                            Spacer()
                            Text("1.0.0")
                                .foregroundStyle(.white)
                        }
                    }
                }
                .padding()
            }
        }
        .background(Color.black.opacity(0.9))
        .alert("Reset Progress?", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) {
                dataStore.resetProgress()
            }
        } message: {
            Text("This will erase all your progress, coins, and unlocked items. This cannot be undone.")
        }
    }

    // MARK: - Settings Section Builder

    private func settingsSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title.uppercased())
                .font(.caption.bold())
                .foregroundStyle(.cyan)
                .tracking(2)

            VStack(spacing: 16) {
                content()
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    )
            )
        }
    }
}
