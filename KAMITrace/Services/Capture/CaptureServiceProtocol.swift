import Foundation

@MainActor
protocol CaptureServiceProtocol: AnyObject {
    func captureAndSave() async -> CaptureResult
}
