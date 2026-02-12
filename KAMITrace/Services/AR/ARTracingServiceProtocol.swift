import ARKit
import RealityKit
import UIKit

@MainActor
protocol ARTracingServiceProtocol: AnyObject {
    var isLocked: Bool { get }
    var hasImage: Bool { get }

    func attach(to arView: ARView)
    func updateImage(_ image: UIImage?)
    func updateOpacity(_ opacity: Double)
    func updateLockState(_ locked: Bool)
    func updateTransform(_ transform: TraceTransform)
    func resetTransform()
    func setOverlayVisible(_ isVisible: Bool)
}
