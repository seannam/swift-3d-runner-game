import CoreHaptics
import UIKit

// MARK: - HapticsManager

final class HapticsManager {

    // MARK: - Singleton

    static let shared = HapticsManager()

    // MARK: - Properties

    private var engine: CHHapticEngine?
    private var isSupported: Bool
    private var isEngineRunning = false

    // MARK: - Initialization

    private init() {
        isSupported = CHHapticEngine.capabilitiesForHardware().supportsHaptics

        guard isSupported else {
            logInfo("Haptics not supported on this device.", category: .haptics)
            return
        }

        prepareEngine()
        registerForAppLifecycleEvents()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        engine?.stop(completionHandler: nil)
    }

    // MARK: - Engine Setup

    /// Initializes and starts the haptic engine.
    func prepareEngine() {
        guard isSupported else { return }

        do {
            engine = try CHHapticEngine()

            engine?.stoppedHandler = { [weak self] reason in
                logDebug("Haptic engine stopped: \(reason.rawValue)", category: .haptics)
                self?.isEngineRunning = false
            }

            engine?.resetHandler = { [weak self] in
                logDebug("Haptic engine reset, restarting...", category: .haptics)
                self?.startEngine()
            }

            startEngine()
        } catch {
            logError("Failed to create haptic engine: \(error.localizedDescription)", category: .haptics)
            isSupported = false
        }
    }

    private func startEngine() {
        guard isSupported, let engine = engine else { return }

        do {
            try engine.start()
            isEngineRunning = true
            logDebug("Haptic engine started.", category: .haptics)
        } catch {
            logError("Failed to start haptic engine: \(error.localizedDescription)", category: .haptics)
            isEngineRunning = false
        }
    }

    private func ensureEngineRunning() {
        guard isSupported else { return }
        if !isEngineRunning {
            startEngine()
        }
    }

    // MARK: - App Lifecycle

    private func registerForAppLifecycleEvents() {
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
        engine?.stop(completionHandler: { [weak self] error in
            if let error = error {
                logWarning("Error stopping haptic engine: \(error.localizedDescription)", category: .haptics)
            }
            self?.isEngineRunning = false
        })
    }

    @objc private func appWillEnterForeground() {
        startEngine()
    }

    // MARK: - UIKit Feedback Generators (Fallback)

    /// Plays an impact haptic using UIKit's UIImpactFeedbackGenerator.
    /// - Parameter style: The impact feedback style.
    func playImpact(style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }

    /// Plays a notification haptic using UIKit's UINotificationFeedbackGenerator.
    /// - Parameter type: The notification feedback type.
    func playNotification(type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(type)
    }

    /// Plays a selection changed haptic.
    func playSelection() {
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
    }

    // MARK: - Game-specific Haptics (CoreHaptics)

    /// Plays a collision haptic -- sharp intense hit.
    func playCollision() {
        playCustomPattern(
            intensity: 1.0,
            sharpness: 1.0,
            duration: 0.15,
            attackTime: 0.0,
            releaseTime: 0.05
        )
    }

    /// Plays a collectible pickup haptic -- light, satisfying tap.
    func playCollect() {
        playCustomPattern(
            intensity: 0.5,
            sharpness: 0.7,
            duration: 0.08,
            attackTime: 0.0,
            releaseTime: 0.02
        )
    }

    /// Plays a power-up activation haptic -- rising buzz.
    func playPowerUp() {
        guard isSupported, let engine = engine else {
            playNotification(type: .success)
            return
        }
        ensureEngineRunning()

        do {
            let events = buildPowerUpEvents()
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            logWarning("Failed to play power-up haptic: \(error.localizedDescription)", category: .haptics)
            playNotification(type: .success)
        }
    }

    /// Plays a death/game-over haptic -- heavy descending rumble.
    func playDeath() {
        guard isSupported, let engine = engine else {
            playNotification(type: .error)
            return
        }
        ensureEngineRunning()

        do {
            let events = buildDeathEvents()
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            logWarning("Failed to play death haptic: \(error.localizedDescription)", category: .haptics)
            playNotification(type: .error)
        }
    }

    /// Plays a lane-change haptic -- quick, light tick.
    func playLaneChange() {
        playCustomPattern(
            intensity: 0.3,
            sharpness: 0.5,
            duration: 0.05,
            attackTime: 0.0,
            releaseTime: 0.01
        )
    }

    /// Plays a jump haptic -- medium upward-feeling tap.
    func playJump() {
        playCustomPattern(
            intensity: 0.6,
            sharpness: 0.4,
            duration: 0.1,
            attackTime: 0.0,
            releaseTime: 0.03
        )
    }

    /// Plays a slide haptic -- low sustained buzz.
    func playSlide() {
        playCustomPattern(
            intensity: 0.35,
            sharpness: 0.2,
            duration: 0.25,
            attackTime: 0.05,
            releaseTime: 0.1
        )
    }

    // MARK: - Custom Pattern Support

    /// Plays a custom haptic pattern with specified parameters.
    /// - Parameters:
    ///   - intensity: The haptic intensity (0.0 to 1.0).
    ///   - sharpness: The haptic sharpness (0.0 to 1.0).
    ///   - duration: The duration of the haptic event.
    ///   - attackTime: The attack time for the envelope.
    ///   - releaseTime: The release time for the envelope.
    func playCustomPattern(
        intensity: Float,
        sharpness: Float,
        duration: TimeInterval,
        attackTime: Float = 0.0,
        releaseTime: Float = 0.0
    ) {
        guard isSupported, let engine = engine else {
            // Fallback to UIKit
            if intensity > 0.7 {
                playImpact(style: .heavy)
            } else if intensity > 0.4 {
                playImpact(style: .medium)
            } else {
                playImpact(style: .light)
            }
            return
        }
        ensureEngineRunning()

        do {
            let intensityParam = CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity)
            let sharpnessParam = CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
            let attackParam = CHHapticEventParameter(parameterID: .attackTime, value: attackTime)
            let releaseParam = CHHapticEventParameter(parameterID: .releaseTime, value: releaseTime)

            let event = CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: [intensityParam, sharpnessParam, attackParam, releaseParam],
                relativeTime: 0,
                duration: duration
            )

            let pattern = try CHHapticPattern(events: [event], parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            logWarning("Failed to play custom haptic: \(error.localizedDescription)", category: .haptics)
        }
    }

    /// Plays a custom haptic pattern from an array of events.
    /// - Parameter events: An array of CHHapticEvent objects.
    func playPattern(events: [CHHapticEvent]) {
        guard isSupported, let engine = engine else { return }
        ensureEngineRunning()

        do {
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            logWarning("Failed to play haptic pattern: \(error.localizedDescription)", category: .haptics)
        }
    }

    // MARK: - Event Builders

    private func buildPowerUpEvents() -> [CHHapticEvent] {
        var events: [CHHapticEvent] = []
        let steps = 6
        let totalDuration: TimeInterval = 0.4

        for i in 0..<steps {
            let t = Float(i) / Float(steps - 1)
            let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.3 + t * 0.7)
            let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.4 + t * 0.5)

            let event = CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [intensity, sharpness],
                relativeTime: totalDuration * Double(t)
            )
            events.append(event)
        }

        // Final sustained buzz
        let sustainIntensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.8)
        let sustainSharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.6)
        let sustain = CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [sustainIntensity, sustainSharpness],
            relativeTime: totalDuration,
            duration: 0.2
        )
        events.append(sustain)

        return events
    }

    private func buildDeathEvents() -> [CHHapticEvent] {
        var events: [CHHapticEvent] = []

        // Initial heavy hit
        let hitIntensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0)
        let hitSharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 1.0)
        let hit = CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [hitIntensity, hitSharpness],
            relativeTime: 0
        )
        events.append(hit)

        // Descending rumble
        let rumbleSteps = 5
        let rumbleDuration: TimeInterval = 0.6

        for i in 0..<rumbleSteps {
            let t = Float(i) / Float(rumbleSteps - 1)
            let intensity = CHHapticEventParameter(
                parameterID: .hapticIntensity,
                value: 0.8 * (1.0 - t)
            )
            let sharpness = CHHapticEventParameter(
                parameterID: .hapticSharpness,
                value: 0.3 * (1.0 - t)
            )

            let event = CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: [intensity, sharpness],
                relativeTime: 0.1 + rumbleDuration * Double(t),
                duration: rumbleDuration / Double(rumbleSteps) + 0.02
            )
            events.append(event)
        }

        return events
    }
}
