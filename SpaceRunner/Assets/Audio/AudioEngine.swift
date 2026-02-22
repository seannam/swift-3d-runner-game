import AVFoundation

/// Low-level audio engine wrapping AVAudioEngine.
/// Manages a pool of player nodes for concurrent SFX playback
/// and a dedicated player node for looping music.
final class AudioEngine {

    // MARK: - Singleton

    static let shared = AudioEngine()

    // MARK: - Public Properties

    var musicVolume: Float = 0.7 {
        didSet {
            let clamped = max(0, min(1, musicVolume))
            if musicVolume != clamped { musicVolume = clamped; return }
            musicPlayerNode.volume = musicVolume
        }
    }

    var sfxVolume: Float = 1.0 {
        didSet {
            let clamped = max(0, min(1, sfxVolume))
            if sfxVolume != clamped { sfxVolume = clamped; return }
            sfxPlayerNodes.forEach { $0.volume = sfxVolume }
        }
    }

    var isRunning: Bool {
        engine.isRunning
    }

    // MARK: - Private Properties

    private let engine = AVAudioEngine()
    private let musicPlayerNode = AVAudioPlayerNode()
    private let sfxPlayerNodes: [AVAudioPlayerNode]
    private let sfxPoolSize = 8

    /// Tracks which SFX node to use next (round-robin).
    private var nextSFXNodeIndex = 0

    /// Standard format used across the engine: mono Float32 @ 44100 Hz.
    private let standardFormat: AVAudioFormat

    /// Whether the engine was running before an interruption.
    private var wasRunningBeforeInterruption = false

    // MARK: - Initialization

    private init() {
        guard let format = AVAudioFormat(
            standardFormatWithSampleRate: 44100,
            channels: 1
        ) else {
            fatalError("AudioEngine: Failed to create standard audio format.")
        }
        self.standardFormat = format

        var nodes: [AVAudioPlayerNode] = []
        for _ in 0..<sfxPoolSize {
            nodes.append(AVAudioPlayerNode())
        }
        self.sfxPlayerNodes = nodes

        setupAudioSession()
        setupEngine()
        registerForNotifications()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        stop()
    }

    // MARK: - Audio Session

    private func setupAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.ambient, options: .mixWithOthers)
            try session.setActive(true)
        } catch {
            print("AudioEngine: Failed to configure audio session - \(error.localizedDescription)")
        }
    }

    // MARK: - Engine Setup

    private func setupEngine() {
        let mainMixer = engine.mainMixerNode

        // Attach and connect the music player node.
        engine.attach(musicPlayerNode)
        engine.connect(musicPlayerNode, to: mainMixer, format: standardFormat)
        musicPlayerNode.volume = musicVolume

        // Attach and connect each SFX player node.
        for node in sfxPlayerNodes {
            engine.attach(node)
            engine.connect(node, to: mainMixer, format: standardFormat)
            node.volume = sfxVolume
        }
    }

    // MARK: - Lifecycle

    func start() {
        guard !engine.isRunning else { return }
        do {
            try engine.start()
        } catch {
            print("AudioEngine: Failed to start engine - \(error.localizedDescription)")
        }
    }

    func stop() {
        musicPlayerNode.stop()
        for node in sfxPlayerNodes {
            node.stop()
        }
        engine.stop()
    }

    func pause() {
        musicPlayerNode.pause()
        for node in sfxPlayerNodes {
            node.pause()
        }
        engine.pause()
    }

    func resume() {
        do {
            try engine.start()
            musicPlayerNode.play()
            // SFX nodes that were paused mid-play will resume;
            // nodes that had finished naturally do not need to be restarted.
            for node in sfxPlayerNodes {
                node.play()
            }
        } catch {
            print("AudioEngine: Failed to resume engine - \(error.localizedDescription)")
        }
    }

    // MARK: - Playback

    /// Plays a PCM buffer through either the music node or a pooled SFX node.
    ///
    /// - Parameters:
    ///   - buffer: The audio buffer to play.
    ///   - loop: Whether to loop indefinitely.
    ///   - volume: Per-sound volume multiplier (0...1). Combined with category volume.
    ///   - isMusic: If true, uses the dedicated music player node.
    func playBuffer(
        _ buffer: AVAudioPCMBuffer,
        loop: Bool = false,
        volume: Float = 1.0,
        isMusic: Bool = false
    ) {
        if !engine.isRunning {
            start()
        }
        guard engine.isRunning else { return }

        if isMusic {
            playOnMusicNode(buffer, loop: loop, volume: volume)
        } else {
            playOnSFXNode(buffer, loop: loop, volume: volume)
        }
    }

    /// Stops any currently playing music.
    func stopMusic() {
        musicPlayerNode.stop()
    }

    // MARK: - Private Playback Helpers

    private func playOnMusicNode(
        _ buffer: AVAudioPCMBuffer,
        loop: Bool,
        volume: Float
    ) {
        musicPlayerNode.stop()

        let options: AVAudioPlayerNodeBufferOptions = loop ? .loops : []
        musicPlayerNode.volume = musicVolume * volume
        musicPlayerNode.scheduleBuffer(buffer, at: nil, options: options)
        musicPlayerNode.play()
    }

    private func playOnSFXNode(
        _ buffer: AVAudioPCMBuffer,
        loop: Bool,
        volume: Float
    ) {
        let node = sfxPlayerNodes[nextSFXNodeIndex]
        nextSFXNodeIndex = (nextSFXNodeIndex + 1) % sfxPoolSize

        // Stop any previous sound on this node so we can reuse it.
        node.stop()

        let options: AVAudioPlayerNodeBufferOptions = loop ? .loops : []
        node.volume = sfxVolume * volume
        node.scheduleBuffer(buffer, at: nil, options: options)
        node.play()
    }

    // MARK: - Interruption Handling

    private func registerForNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleInterruption),
            name: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance()
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleRouteChange),
            name: AVAudioSession.routeChangeNotification,
            object: AVAudioSession.sharedInstance()
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleMediaServicesWereReset),
            name: AVAudioSession.mediaServicesWereResetNotification,
            object: AVAudioSession.sharedInstance()
        )
    }

    @objc private func handleInterruption(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue)
        else { return }

        switch type {
        case .began:
            wasRunningBeforeInterruption = engine.isRunning
            pause()

        case .ended:
            guard let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt else {
                return
            }
            let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
            if options.contains(.shouldResume), wasRunningBeforeInterruption {
                resume()
            }

        @unknown default:
            break
        }
    }

    @objc private func handleRouteChange(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let reasonValue = userInfo[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue)
        else { return }

        // When headphones are unplugged, pause audio.
        if reason == .oldDeviceUnavailable {
            pause()
        }
    }

    @objc private func handleMediaServicesWereReset(_ notification: Notification) {
        // Media services were reset. Rebuild the engine.
        stop()
        setupAudioSession()
        setupEngine()
        start()
    }
}
