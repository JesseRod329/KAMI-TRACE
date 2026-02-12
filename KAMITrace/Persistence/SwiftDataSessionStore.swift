import Foundation
import SwiftData
import UIKit

@MainActor
final class SwiftDataSessionStore: SessionStoreProtocol {
    private let logger: DiagnosticsLoggerProtocol
    private let sessionKey = "latest"

    init(logger: DiagnosticsLoggerProtocol) {
        self.logger = logger
    }

    func loadLatest(in context: ModelContext) throws -> PersistedTracingSession? {
        var descriptor = FetchDescriptor<TraceSessionModel>(
            predicate: #Predicate { $0.key == "latest" }
        )
        descriptor.fetchLimit = 1

        guard let model = try context.fetch(descriptor).first else {
            return nil
        }

        let image = try loadImage(atRelativePath: model.imagePath)
        let session = PersistedTracingSession(
            image: image,
            opacity: model.opacity,
            isLocked: model.isLocked,
            transform: TraceTransform(
                translation: CGSize(width: model.translationX, height: model.translationY),
                scale: model.scale,
                rotationRadians: model.rotationRadians
            ),
            guideSettings: GuideOverlaySettings(
                showCrosshair: model.showCrosshair,
                showGrid: model.showGrid,
                intensity: model.guideIntensity
            )
        )

        logger.info("Restored persisted tracing session", category: "persistence")
        return session
    }

    func saveLatest(_ session: PersistedTracingSession, in context: ModelContext) throws {
        var descriptor = FetchDescriptor<TraceSessionModel>(
            predicate: #Predicate { $0.key == "latest" }
        )
        descriptor.fetchLimit = 1

        let model = try context.fetch(descriptor).first ?? TraceSessionModel(key: sessionKey)

        if model.modelContext == nil {
            context.insert(model)
        }

        if let image = session.image,
           let data = image.jpegData(compressionQuality: 0.92) {
            model.imagePath = try writeImageData(data)
        } else {
            model.imagePath = nil
        }

        model.opacity = session.opacity
        model.isLocked = session.isLocked

        model.showCrosshair = session.guideSettings.showCrosshair
        model.showGrid = session.guideSettings.showGrid
        model.guideIntensity = session.guideSettings.intensity

        model.translationX = session.transform.translation.width
        model.translationY = session.transform.translation.height
        model.scale = session.transform.scale
        model.rotationRadians = session.transform.rotationRadians
        model.updatedAt = .now

        try context.save()
    }

    private func writeImageData(_ data: Data) throws -> String {
        let directoryURL = try imageDirectoryURL()
        let fileURL = directoryURL.appendingPathComponent("latest-trace.jpg")
        try data.write(to: fileURL, options: .atomic)
        return fileURL.lastPathComponent
    }

    private func loadImage(atRelativePath relativePath: String?) throws -> UIImage? {
        guard let relativePath else {
            return nil
        }

        let directoryURL = try imageDirectoryURL()
        let fileURL = directoryURL.appendingPathComponent(relativePath)

        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return nil
        }

        let data = try Data(contentsOf: fileURL)
        return UIImage(data: data)
    }

    private func imageDirectoryURL() throws -> URL {
        let appSupport = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )

        let directoryURL = appSupport.appendingPathComponent("KAMITrace", isDirectory: true)
        if !FileManager.default.fileExists(atPath: directoryURL.path) {
            try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        }

        return directoryURL
    }
}
