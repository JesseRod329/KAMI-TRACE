import Foundation
import OSLog

@MainActor
final class DiagnosticsLogger: ObservableObject, DiagnosticsLoggerProtocol {
    @Published private(set) var entries: [DebugLogEntry] = []

    private let subsystem: String
    private let maxEntries: Int

    init(subsystem: String = "com.kamitrace.app", maxEntries: Int = 400) {
        self.subsystem = subsystem
        self.maxEntries = maxEntries
    }

    func log(_ level: DiagnosticLevel, category: String, message: String) {
        let entry = DebugLogEntry(level: level, category: category, message: message)
        entries.append(entry)

        if entries.count > maxEntries {
            entries.removeFirst(entries.count - maxEntries)
        }

        let logger = Logger(subsystem: subsystem, category: category)
        switch level {
        case .debug:
            logger.debug("\(message, privacy: .public)")
        case .info:
            logger.info("\(message, privacy: .public)")
        case .warning:
            logger.notice("\(message, privacy: .public)")
        case .error:
            logger.error("\(message, privacy: .public)")
        }
    }

    func clear() {
        entries.removeAll()
    }
}
