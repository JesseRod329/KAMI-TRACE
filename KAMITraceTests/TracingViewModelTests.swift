import ARKit
import RealityKit
import SwiftData
import UIKit
import XCTest
@testable import KAMITrace

@MainActor
final class TracingViewModelTests: XCTestCase {
    func testDragChangesTransformWhenUnlocked() throws {
        let harness = try makeHarness()
        let viewModel = harness.viewModel

        viewModel.dragChanged(CGSize(width: 120, height: -60))
        viewModel.dragEnded()

        XCTAssertEqual(viewModel.transform.translation.width, 120, accuracy: 0.001)
        XCTAssertEqual(viewModel.transform.translation.height, -60, accuracy: 0.001)
        let lastTransform = try XCTUnwrap(harness.arService.lastTransform)
        XCTAssertEqual(lastTransform.translation.width, 120, accuracy: 0.001)
    }

    func testDragIgnoredWhenLocked() throws {
        let harness = try makeHarness()
        let viewModel = harness.viewModel

        viewModel.toggleLock()
        viewModel.dragChanged(CGSize(width: 100, height: 100))
        viewModel.dragEnded()

        XCTAssertEqual(viewModel.transform.translation, .zero)
    }

    func testCapturePermissionDeniedFlow() async throws {
        let harness = try makeHarness(captureResult: .permissionDenied)
        let viewModel = harness.viewModel

        viewModel.setSelectedImage(UIImage(systemName: "scribble")!)
        await viewModel.performCapture()

        XCTAssertEqual(viewModel.captureResult, .permissionDenied)
        XCTAssertTrue(viewModel.isShowingCaptureAlert)
    }

    private func makeHarness(captureResult: CaptureResult = .success) throws -> TestHarness {
        let logger = MockLogger()
        let arService = MockARTracingService()
        let captureService = MockCaptureService(result: captureResult)
        let sessionStore = MockSessionStore()
        let container = try ModelContainer(
            for: TraceSessionModel.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )

        let viewModel = TracingViewModel(
            arService: arService,
            captureService: captureService,
            sessionStore: sessionStore,
            logger: logger,
            buildChannel: .debug
        )

        viewModel.configure(modelContext: ModelContext(container))
        return TestHarness(viewModel: viewModel, arService: arService)
    }
}

private struct TestHarness {
    let viewModel: TracingViewModel
    let arService: MockARTracingService
}

@MainActor
private final class MockARTracingService: ARTracingServiceProtocol {
    var isLocked = false
    var hasImage: Bool = false
    var lastTransform: TraceTransform?

    func attach(to arView: ARView) {}

    func updateImage(_ image: UIImage?) {
        hasImage = image != nil
    }

    func updateOpacity(_ opacity: Double) {}

    func updateLockState(_ locked: Bool) {
        isLocked = locked
    }

    func updateTransform(_ transform: TraceTransform) {
        lastTransform = transform
    }

    func resetTransform() {}

    func setOverlayVisible(_ isVisible: Bool) {}
}

@MainActor
private final class MockCaptureService: CaptureServiceProtocol {
    let result: CaptureResult

    init(result: CaptureResult) {
        self.result = result
    }

    func captureAndSave() async -> CaptureResult {
        result
    }
}

@MainActor
private final class MockSessionStore: SessionStoreProtocol {
    func loadLatest(in context: ModelContext) throws -> PersistedTracingSession? {
        nil
    }

    func saveLatest(_ session: PersistedTracingSession, in context: ModelContext) throws {}
}

@MainActor
private final class MockLogger: DiagnosticsLoggerProtocol {
    var entries: [DebugLogEntry] = []

    func log(_ level: DiagnosticLevel, category: String, message: String) {
        entries.append(DebugLogEntry(level: level, category: category, message: message))
    }
}
