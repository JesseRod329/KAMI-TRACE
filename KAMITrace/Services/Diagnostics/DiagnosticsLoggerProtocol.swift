import Foundation

@MainActor
protocol DiagnosticsLoggerProtocol: AnyObject {
    var entries: [DebugLogEntry] { get }
    func log(_ level: DiagnosticLevel, category: String, message: String)
}

extension DiagnosticsLoggerProtocol {
    func debug(_ message: String, category: String = "app") {
        log(.debug, category: category, message: message)
    }

    func info(_ message: String, category: String = "app") {
        log(.info, category: category, message: message)
    }

    func warning(_ message: String, category: String = "app") {
        log(.warning, category: category, message: message)
    }

    func error(_ message: String, category: String = "app") {
        log(.error, category: category, message: message)
    }
}
