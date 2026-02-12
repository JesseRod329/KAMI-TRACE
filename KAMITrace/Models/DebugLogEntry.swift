import Foundation

enum DiagnosticLevel: String, CaseIterable, Codable {
    case debug
    case info
    case warning
    case error
}

struct DebugLogEntry: Identifiable, Equatable {
    let id: UUID
    let timestamp: Date
    let level: DiagnosticLevel
    let category: String
    let message: String

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        level: DiagnosticLevel,
        category: String,
        message: String
    ) {
        self.id = id
        self.timestamp = timestamp
        self.level = level
        self.category = category
        self.message = message
    }
}
