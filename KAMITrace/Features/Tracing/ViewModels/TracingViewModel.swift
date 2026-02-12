import ARKit
import Foundation
import RealityKit
import SwiftUI
import SwiftData
import UIKit

@MainActor
final class TracingViewModel: ObservableObject {
    @Published var selectedImage: UIImage? {
        didSet {
            arService.updateImage(selectedImage)
        }
    }

    @Published var imageOpacity: Double = 0.58 {
        didSet {
            arService.updateOpacity(imageOpacity)
        }
    }

    @Published var isLocked = false
    @Published var transform: TraceTransform = .identity
    @Published var guideSettings = GuideOverlaySettings()

    @Published var isShowingGuidePanel = false
    @Published var isShowingDebugConsole = false

    @Published var isShowingCaptureAlert = false
    @Published var captureResult: CaptureResult?

    let buildChannel: AppBuildChannel

    var canCapture: Bool {
        selectedImage != nil
    }

    var debugConsoleEnabled: Bool {
        buildChannel.allowsDebugConsole
    }

    private let arService: ARTracingServiceProtocol
    private let captureService: CaptureServiceProtocol
    private let sessionStore: SessionStoreProtocol
    private let logger: DiagnosticsLoggerProtocol

    private var modelContext: ModelContext?
    private var hasRestoredSession = false

    private var dragBaseline: TraceTransform?
    private var magnifyBaselineScale: CGFloat?
    private var rotationBaselineRadians: CGFloat?

    init(
        arService: ARTracingServiceProtocol,
        captureService: CaptureServiceProtocol,
        sessionStore: SessionStoreProtocol,
        logger: DiagnosticsLoggerProtocol,
        buildChannel: AppBuildChannel = .current
    ) {
        self.arService = arService
        self.captureService = captureService
        self.sessionStore = sessionStore
        self.logger = logger
        self.buildChannel = buildChannel
    }

    func configure(modelContext: ModelContext) {
        self.modelContext = modelContext

        guard !hasRestoredSession else { return }
        hasRestoredSession = true
        restoreSession()
    }

    func attachARView(_ arView: ARView) {
        arService.attach(to: arView)
        arService.updateImage(selectedImage)
        arService.updateOpacity(imageOpacity)
        arService.updateTransform(transform)
        arService.updateLockState(isLocked)
    }

    func setSelectedImage(_ image: UIImage?) {
        selectedImage = image
        persistSession()
    }

    func setOpacity(_ opacity: Double) {
        imageOpacity = min(max(opacity, 0.05), 1.0)
        persistSession()
    }

    func toggleLock() {
        isLocked.toggle()
        arService.updateLockState(isLocked)
        logger.info("Lock toggled: \(isLocked)", category: "tracing")
        persistSession()
    }

    func resetTransform() {
        transform = .identity
        arService.resetTransform()
        logger.info("Transform reset", category: "tracing")
        persistSession()
    }

    func toggleGrid() {
        guideSettings.showGrid.toggle()
        persistSession()
    }

    func toggleCrosshair() {
        guideSettings.showCrosshair.toggle()
        persistSession()
    }

    func setGuideIntensity(_ intensity: Double) {
        guideSettings.intensity = min(max(intensity, 0.1), 1.0)
        persistSession()
    }

    func toggleGuidePanel() {
        isShowingGuidePanel.toggle()
    }

    func openDebugConsoleIfAllowed() {
        guard debugConsoleEnabled else { return }
        isShowingDebugConsole = true
    }

    func dragChanged(_ translation: CGSize) {
        guard !isLocked else { return }

        if dragBaseline == nil {
            dragBaseline = transform
        }

        guard let dragBaseline else { return }

        let updated = TraceTransform(
            translation: CGSize(
                width: dragBaseline.translation.width + translation.width,
                height: dragBaseline.translation.height + translation.height
            ),
            scale: transform.scale,
            rotationRadians: transform.rotationRadians
        ).clamped()

        applyTransform(updated)
    }

    func dragEnded() {
        dragBaseline = nil
        persistSession()
    }

    func magnifyChanged(_ magnification: CGFloat) {
        guard !isLocked else { return }

        if magnifyBaselineScale == nil {
            magnifyBaselineScale = transform.scale
        }

        guard let magnifyBaselineScale else { return }

        var updated = transform
        updated.scale = magnifyBaselineScale * magnification
        applyTransform(updated.clamped())
    }

    func magnifyEnded() {
        magnifyBaselineScale = nil
        persistSession()
    }

    func rotationChanged(_ rotation: Angle) {
        guard !isLocked else { return }

        if rotationBaselineRadians == nil {
            rotationBaselineRadians = transform.rotationRadians
        }

        guard let rotationBaselineRadians else { return }

        var updated = transform
        updated.rotationRadians = rotationBaselineRadians + CGFloat(rotation.radians)
        applyTransform(updated.clamped())
    }

    func rotationEnded() {
        rotationBaselineRadians = nil
        persistSession()
    }

    func captureArtwork() {
        guard selectedImage != nil else { return }

        Task {
            await performCapture()
        }
    }

    func performCapture() async {
        guard selectedImage != nil else { return }

        arService.setOverlayVisible(false)
        let result = await captureService.captureAndSave()
        arService.setOverlayVisible(true)

        captureResult = result
        isShowingCaptureAlert = true

        if result == .success {
            logger.info("Capture completed", category: "capture")
        }

        persistSession()
    }

    private func applyTransform(_ updated: TraceTransform) {
        transform = updated
        arService.updateTransform(updated)
    }

    private func restoreSession() {
        guard let modelContext else { return }

        do {
            guard let session = try sessionStore.loadLatest(in: modelContext) else {
                return
            }

            selectedImage = session.image
            imageOpacity = session.opacity
            isLocked = session.isLocked
            transform = session.transform.clamped()
            guideSettings = session.guideSettings.clamped()

            arService.updateImage(selectedImage)
            arService.updateOpacity(imageOpacity)
            arService.updateTransform(transform)
            arService.updateLockState(isLocked)

            logger.info("Session restored", category: "persistence")
        } catch {
            logger.error("Failed to restore session: \(error.localizedDescription)", category: "persistence")
        }
    }

    private func persistSession() {
        guard let modelContext else { return }

        do {
            let session = PersistedTracingSession(
                image: selectedImage,
                opacity: imageOpacity,
                isLocked: isLocked,
                transform: transform,
                guideSettings: guideSettings
            )

            try sessionStore.saveLatest(session, in: modelContext)
        } catch {
            logger.error("Failed to save session: \(error.localizedDescription)", category: "persistence")
        }
    }
}
