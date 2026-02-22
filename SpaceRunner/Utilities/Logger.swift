import Foundation
import os

// MARK: - Log Level

enum LogLevel: Int, Comparable {
    case debug = 0
    case info = 1
    case warning = 2
    case error = 3

    var prefix: String {
        switch self {
        case .debug:   return "🔍 [DEBUG]"
        case .info:    return "ℹ️ [INFO]"
        case .warning: return "⚠️ [WARNING]"
        case .error:   return "❌ [ERROR]"
        }
    }

    var osLogType: OSLogType {
        switch self {
        case .debug:   return .debug
        case .info:    return .info
        case .warning: return .default
        case .error:   return .error
        }
    }

    static func < (lhs: LogLevel, rhs: LogLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

// MARK: - Log Category

enum LogCategory: String {
    case general = "General"
    case gameplay = "Gameplay"
    case physics = "Physics"
    case rendering = "Rendering"
    case audio = "Audio"
    case haptics = "Haptics"
    case network = "Network"
    case iap = "IAP"
    case ads = "Ads"
    case gameCenter = "GameCenter"
    case persistence = "Persistence"
    case performance = "Performance"
}

// MARK: - Game Logger

final class GameLogger {

    static let shared = GameLogger()

    #if DEBUG
    private var minimumLevel: LogLevel = .debug
    #else
    private var minimumLevel: LogLevel = .warning
    #endif

    private let subsystem = Bundle.main.bundleIdentifier ?? "com.spacerunner"
    private var osLoggers: [LogCategory: os.Logger] = [:]

    private init() {}

    // MARK: - Configuration

    func setMinimumLevel(_ level: LogLevel) {
        minimumLevel = level
    }

    // MARK: - Private

    private func logger(for category: LogCategory) -> os.Logger {
        if let existing = osLoggers[category] {
            return existing
        }
        let newLogger = os.Logger(subsystem: subsystem, category: category.rawValue)
        osLoggers[category] = newLogger
        return newLogger
    }

    private func log(
        _ level: LogLevel,
        category: LogCategory,
        message: String,
        file: String,
        function: String,
        line: Int
    ) {
        guard level >= minimumLevel else { return }

        let osLog = logger(for: category)
        let fileName = (file as NSString).lastPathComponent
        let formatted = "\(level.prefix) [\(category.rawValue)] \(fileName):\(line) \(function) - \(message)"

        switch level {
        case .debug:
            osLog.debug("\(formatted, privacy: .public)")
        case .info:
            osLog.info("\(formatted, privacy: .public)")
        case .warning:
            osLog.warning("\(formatted, privacy: .public)")
        case .error:
            osLog.error("\(formatted, privacy: .public)")
        }

        #if DEBUG
        print(formatted)
        #endif
    }

    // MARK: - Public API

    func debug(
        _ message: String,
        category: LogCategory = .general,
        file: String = #file,
        function: String = #function,
        line: Int = #line
    ) {
        #if DEBUG
        log(.debug, category: category, message: message, file: file, function: function, line: line)
        #endif
    }

    func info(
        _ message: String,
        category: LogCategory = .general,
        file: String = #file,
        function: String = #function,
        line: Int = #line
    ) {
        log(.info, category: category, message: message, file: file, function: function, line: line)
    }

    func warning(
        _ message: String,
        category: LogCategory = .general,
        file: String = #file,
        function: String = #function,
        line: Int = #line
    ) {
        log(.warning, category: category, message: message, file: file, function: function, line: line)
    }

    func error(
        _ message: String,
        category: LogCategory = .general,
        file: String = #file,
        function: String = #function,
        line: Int = #line
    ) {
        log(.error, category: category, message: message, file: file, function: function, line: line)
    }
}

// MARK: - Convenience Global Functions

func logDebug(
    _ message: String,
    category: LogCategory = .general,
    file: String = #file,
    function: String = #function,
    line: Int = #line
) {
    GameLogger.shared.debug(message, category: category, file: file, function: function, line: line)
}

func logInfo(
    _ message: String,
    category: LogCategory = .general,
    file: String = #file,
    function: String = #function,
    line: Int = #line
) {
    GameLogger.shared.info(message, category: category, file: file, function: function, line: line)
}

func logWarning(
    _ message: String,
    category: LogCategory = .general,
    file: String = #file,
    function: String = #function,
    line: Int = #line
) {
    GameLogger.shared.warning(message, category: category, file: file, function: function, line: line)
}

func logError(
    _ message: String,
    category: LogCategory = .general,
    file: String = #file,
    function: String = #function,
    line: Int = #line
) {
    GameLogger.shared.error(message, category: category, file: file, function: function, line: line)
}
