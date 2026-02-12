import SwiftData
import UIKit

struct PersistedTracingSession {
    var image: UIImage?
    var opacity: Double
    var isLocked: Bool
    var transform: TraceTransform
    var guideSettings: GuideOverlaySettings
}

@MainActor
protocol SessionStoreProtocol: AnyObject {
    func loadLatest(in context: ModelContext) throws -> PersistedTracingSession?
    func saveLatest(_ session: PersistedTracingSession, in context: ModelContext) throws
}
