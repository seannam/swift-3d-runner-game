import AVFoundation
import UIKit
import Observation

/// Holds lazily generated audio buffers. Kept separate from AudioManager
/// because `@Observable` is incompatible with `lazy var` properties.
private final class AudioBufferCache {
    lazy var coinCollect = SoundSynthesizer.coinCollectSound()
    lazy var gemCollect = SoundSynthesizer.gemCollectSound()
    lazy var jump = SoundSynthesizer.jumpSound()
    lazy var slide = SoundSynthesizer.slideSound()
    lazy var death = SoundSynthesizer.deathSound()
    lazy var powerUp = SoundSynthesizer.powerUpSound()
    lazy var shieldHit = SoundSynthesizer.shieldHitSound()
    lazy var countdownBeep = SoundSynthesizer.countdownBeep()
    lazy var countdownGo = SoundSynthesizer.countdownGo()
    lazy var menuSelect = SoundSynthesizer.menuSelectSound()
    lazy var purchase = SoundSynthesizer.purchaseSound()
    lazy var gameplayMusic = MusicGenerator.generateGameplayMusic()
    lazy var menuMusic = MusicGenerator.generateMenuMusic()
}

/// High-level audio manager that coordinates the AudioEngine, SoundSynthesizer,
/// and MusicGenerator. Acts as the single entry point for all game audio.
@Observable
final class AudioManager {

    // MARK: - Singleton

    static let shared = AudioManager()

    // MARK: - Observable Settings

    var isMusicEnabled: Bool = true {
        didSet {
            if isMusicEnabled {
                engine.musicVolume = musicVolume
            } else {
                engine.stopMusic()
                engine.musicVolume = 0
            }
        }
    }

    var isSFXEnabled: Bool = true

    var musicVolume: Float = 0.7 {
        didSet {
            let clamped = max(0, min(1, musicVolume))
            if musicVolume != clamped { musicVolume = clamped; return }
            if isMusicEnabled {
                engine.musicVolume = musicVolume
            }
        }
    }

    var sfxVolume: Float = 1.0 {
        didSet {
            let clamped = max(0, min(1, sfxVolume))
            if sfxVolume != clamped { sfxVolume = clamped; return }
            engine.sfxVolume = sfxVolume
        }
    }

    // MARK: - Private Properties

    @ObservationIgnored private let engine = AudioEngine.shared
    @ObservationIgnored private let buffers = AudioBufferCache()

    /// Tracks the active music type so we can resume correctly after backgrounding.
    @ObservationIgnored private var currentMusicType: MusicType = .none

    private enum MusicType {
        case none
        case gameplay
        case menu
    }

    // MARK: - Initialization

    private init() {
        engine.start()
        engine.musicVolume = musicVolume
        engine.sfxVolume = sfxVolume
        registerForAppLifecycle()
    }

    // MARK: - Music Playback

    func startGameplayMusic() {
        currentMusicType = .gameplay
        guard isMusicEnabled else { return }
        guard let buffer = buffers.gameplayMusic else {
            print("AudioManager: Failed to generate gameplay music buffer.")
            return
        }
        engine.playBuffer(buffer, loop: true, volume: 1.0, isMusic: true)
    }

    func startMenuMusic() {
        currentMusicType = .menu
        guard isMusicEnabled else { return }
        guard let buffer = buffers.menuMusic else {
            print("AudioManager: Failed to generate menu music buffer.")
            return
        }
        engine.playBuffer(buffer, loop: true, volume: 1.0, isMusic: true)
    }

    func stopMusic() {
        currentMusicType = .none
        engine.stopMusic()
    }

    func pauseMusic() {
        engine.pause()
    }

    func resumeMusic() {
        engine.resume()
    }

    // MARK: - SFX Playback

    func playCoinCollect() {
        playSFX(buffers.coinCollect)
    }

    func playGemCollect() {
        playSFX(buffers.gemCollect)
    }

    func playJump() {
        playSFX(buffers.jump)
    }

    func playSlide() {
        playSFX(buffers.slide)
    }

    func playDeath() {
        playSFX(buffers.death)
    }

    func playPowerUp() {
        playSFX(buffers.powerUp)
    }

    func playShieldHit() {
        playSFX(buffers.shieldHit)
    }

    func playCountdownBeep() {
        playSFX(buffers.countdownBeep)
    }

    func playCountdownGo() {
        playSFX(buffers.countdownGo)
    }

    func playMenuSelect() {
        playSFX(buffers.menuSelect)
    }

    func playPurchase() {
        playSFX(buffers.purchase)
    }

    // MARK: - Settings

    /// Convenience method to update all audio settings at once.
    func updateSettings(
        music: Bool,
        sfx: Bool,
        musicVol: Float,
        sfxVol: Float
    ) {
        isSFXEnabled = sfx
        sfxVolume = sfxVol
        musicVolume = musicVol
        isMusicEnabled = music
    }

    /// Pre-generates all SFX and music buffers on a background thread.
    /// Call this early (e.g., during a loading screen) so playback is instant.
    func preloadAllBuffers() {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self else { return }
            let cache = self.buffers
            // Touching each lazy property forces generation.
            _ = cache.coinCollect
            _ = cache.gemCollect
            _ = cache.jump
            _ = cache.slide
            _ = cache.death
            _ = cache.powerUp
            _ = cache.shieldHit
            _ = cache.countdownBeep
            _ = cache.countdownGo
            _ = cache.menuSelect
            _ = cache.purchase
            _ = cache.gameplayMusic
            _ = cache.menuMusic
        }
    }

    // MARK: - Private Helpers

    private func playSFX(_ buffer: AVAudioPCMBuffer?) {
        guard isSFXEnabled else { return }
        guard let buffer else { return }
        engine.playBuffer(buffer, loop: false, volume: 1.0, isMusic: false)
    }

    // MARK: - App Lifecycle

    private func registerForAppLifecycle() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appDidEnterBackground),
            name: UIApplication.didEnterBackgroundNotification,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appWillEnterForeground),
            name: UIApplication.willEnterForegroundNotification,
            object: nil
        )
    }

    @objc private func appDidEnterBackground() {
        engine.pause()
    }

    @objc private func appWillEnterForeground() {
        engine.resume()

        // Restart music if it was playing before backgrounding.
        switch currentMusicType {
        case .gameplay:
            startGameplayMusic()
        case .menu:
            startMenuMusic()
        case .none:
            break
        }
    }
}
