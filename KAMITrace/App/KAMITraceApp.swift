import SwiftData
import SwiftUI

@main
struct KAMITraceApp: App {
    private let modelContainer: ModelContainer

    @StateObject private var diagnosticsLogger: DiagnosticsLogger
    @StateObject private var tracingViewModel: TracingViewModel

    init() {
        let diagnostics = DiagnosticsLogger(subsystem: "com.kamitrace.app")
        let arService = ARTracingService(logger: diagnostics)
        let captureService = CaptureService(logger: diagnostics)
        let sessionStore = SwiftDataSessionStore(logger: diagnostics)

        _diagnosticsLogger = StateObject(wrappedValue: diagnostics)
        _tracingViewModel = StateObject(
            wrappedValue: TracingViewModel(
                arService: arService,
                captureService: captureService,
                sessionStore: sessionStore,
                logger: diagnostics
            )
        )

        do {
            modelContainer = try ModelContainer(for: TraceSessionModel.self)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            TracingScreen(
                viewModel: tracingViewModel,
                diagnosticsLogger: diagnosticsLogger
            )
        }
        .modelContainer(modelContainer)
    }
}
