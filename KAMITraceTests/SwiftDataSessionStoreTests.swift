import SwiftData
import UIKit
import XCTest
@testable import KAMITrace

@MainActor
final class SwiftDataSessionStoreTests: XCTestCase {
    func testSaveAndLoadRoundTrip() throws {
        let logger = TestLogger()
        let store = SwiftDataSessionStore(logger: logger)

        let container = try ModelContainer(
            for: TraceSessionModel.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = ModelContext(container)

        let session = PersistedTracingSession(
            image: UIImage(systemName: "scribble")!,
            opacity: 0.42,
            isLocked: true,
            transform: TraceTransform(
                translation: CGSize(width: 25, height: -30),
                scale: 1.5,
                rotationRadians: .pi / 4
            ),
            guideSettings: GuideOverlaySettings(showCrosshair: false, showGrid: true, intensity: 0.8)
        )

        try store.saveLatest(session, in: context)
        let loaded = try store.loadLatest(in: context)

        let restored = try XCTUnwrap(loaded)
        XCTAssertEqual(restored.opacity, 0.42, accuracy: 0.001)
        XCTAssertEqual(restored.isLocked, true)
        XCTAssertEqual(Double(restored.transform.scale), 1.5, accuracy: 0.001)
        XCTAssertEqual(restored.guideSettings.showGrid, true)
        XCTAssertNotNil(restored.image)
    }
}

@MainActor
private final class TestLogger: DiagnosticsLoggerProtocol {
    var entries: [DebugLogEntry] = []

    func log(_ level: DiagnosticLevel, category: String, message: String) {
        entries.append(DebugLogEntry(level: level, category: category, message: message))
    }
}
