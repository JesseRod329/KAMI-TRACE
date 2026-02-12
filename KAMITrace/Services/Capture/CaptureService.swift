import Foundation
import Photos
import UIKit

@MainActor
final class CaptureService: CaptureServiceProtocol {
    private let logger: DiagnosticsLoggerProtocol

    init(logger: DiagnosticsLoggerProtocol) {
        self.logger = logger
    }

    func captureAndSave() async -> CaptureResult {
        let accessGranted = await ensurePhotoAccess()
        guard accessGranted else {
            logger.warning("Photo add permission denied", category: "capture")
            return .permissionDenied
        }

        guard let image = captureKeyWindow() else {
            logger.error("Failed to capture key window", category: "capture")
            return .captureFailed("No active window available")
        }

        let (saved, error) = await saveToPhotoLibrary(image)
        if saved {
            logger.info("Capture saved to photo library", category: "capture")
            return .success
        }

        let message = error?.localizedDescription ?? "Unknown save error"
        logger.error("Photo save failed: \(message)", category: "capture")
        return .saveFailed(message)
    }

    private func ensurePhotoAccess() async -> Bool {
        let status = PHPhotoLibrary.authorizationStatus(for: .addOnly)

        switch status {
        case .authorized, .limited:
            return true
        case .notDetermined:
            return await withCheckedContinuation { continuation in
                PHPhotoLibrary.requestAuthorization(for: .addOnly) { newStatus in
                    continuation.resume(returning: newStatus == .authorized || newStatus == .limited)
                }
            }
        case .denied, .restricted:
            return false
        @unknown default:
            return false
        }
    }

    private func captureKeyWindow() -> UIImage? {
        guard let windowScene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }),
              let window = windowScene.windows.first(where: { $0.isKeyWindow }) else {
            return nil
        }

        let renderer = UIGraphicsImageRenderer(size: window.bounds.size)
        return renderer.image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
    }

    private func saveToPhotoLibrary(_ image: UIImage) async -> (Bool, Error?) {
        await withCheckedContinuation { continuation in
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }, completionHandler: { success, error in
                continuation.resume(returning: (success, error))
            })
        }
    }
}
