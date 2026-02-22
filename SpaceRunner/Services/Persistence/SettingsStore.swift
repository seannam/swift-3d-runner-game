import Foundation
import Observation

// MARK: - Graphics Quality

enum GraphicsQuality: String, Codable, CaseIterable, Identifiable {
    case low
    case medium
    case high

    var id: String { rawValue }

    /// Shadow map resolution in pixels.
    var shadowMapSize: Int {
        switch self {
        case .low:    return 512
        case .medium: return 1024
        case .high:   return 2048
        }
    }

    /// Number of antialiasing samples (0 means disabled).
    var antialiasing: Int {
        switch self {
        case .low:    return 0
        case .medium: return 2
        case .high:   return 4
        }
    }

    /// Multiplier applied to the base particle count.
    var particleMultiplier: Float {
        switch self {
        case .low:    return 0.25
        case .medium: return 0.6
        case .high:   return 1.0
        }
    }
}

// MARK: - Settings Store

@Observable
final class SettingsStore {

    // MARK: Keys

    private enum Key {
        static let musicVolume          = "settings.musicVolume"
        static let sfxVolume            = "settings.sfxVolume"
        static let hapticsEnabled       = "settings.hapticsEnabled"
        static let musicEnabled         = "settings.musicEnabled"
        static let sfxEnabled           = "settings.sfxEnabled"
        static let selectedQuality      = "settings.selectedQuality"
        static let showFPS              = "settings.showFPS"
        static let notificationsEnabled = "settings.notificationsEnabled"
    }

    // MARK: Backing Store

    private let defaults: UserDefaults

    // MARK: Properties

    var musicVolume: Float {
        didSet { defaults.set(musicVolume, forKey: Key.musicVolume) }
    }

    var sfxVolume: Float {
        didSet { defaults.set(sfxVolume, forKey: Key.sfxVolume) }
    }

    var hapticsEnabled: Bool {
        didSet { defaults.set(hapticsEnabled, forKey: Key.hapticsEnabled) }
    }

    var musicEnabled: Bool {
        didSet { defaults.set(musicEnabled, forKey: Key.musicEnabled) }
    }

    var sfxEnabled: Bool {
        didSet { defaults.set(sfxEnabled, forKey: Key.sfxEnabled) }
    }

    var selectedQuality: GraphicsQuality {
        didSet { defaults.set(selectedQuality.rawValue, forKey: Key.selectedQuality) }
    }

    var showFPS: Bool {
        didSet { defaults.set(showFPS, forKey: Key.showFPS) }
    }

    var notificationsEnabled: Bool {
        didSet { defaults.set(notificationsEnabled, forKey: Key.notificationsEnabled) }
    }

    // MARK: Initialization

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        // Register defaults so first-launch values are correct even before any
        // explicit write has occurred.
        defaults.register(defaults: [
            Key.musicVolume: Float(0.7),
            Key.sfxVolume: Float(1.0),
            Key.hapticsEnabled: true,
            Key.musicEnabled: true,
            Key.sfxEnabled: true,
            Key.selectedQuality: GraphicsQuality.high.rawValue,
            Key.showFPS: false,
            Key.notificationsEnabled: true
        ])

        self.musicVolume = defaults.float(forKey: Key.musicVolume)
        self.sfxVolume = defaults.float(forKey: Key.sfxVolume)
        self.hapticsEnabled = defaults.bool(forKey: Key.hapticsEnabled)
        self.musicEnabled = defaults.bool(forKey: Key.musicEnabled)
        self.sfxEnabled = defaults.bool(forKey: Key.sfxEnabled)
        self.showFPS = defaults.bool(forKey: Key.showFPS)
        self.notificationsEnabled = defaults.bool(forKey: Key.notificationsEnabled)

        if let qualityRaw = defaults.string(forKey: Key.selectedQuality),
           let quality = GraphicsQuality(rawValue: qualityRaw) {
            self.selectedQuality = quality
        } else {
            self.selectedQuality = .high
        }
    }
}
