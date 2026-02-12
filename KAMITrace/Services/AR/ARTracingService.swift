import ARKit
import RealityKit
import UIKit

@MainActor
final class ARTracingService: ARTracingServiceProtocol {
    var isLocked: Bool = false
    var hasImage: Bool { imageEntity != nil }

    private weak var arView: ARView?

    private let logger: DiagnosticsLoggerProtocol
    private let cameraAnchor = AnchorEntity(.camera)
    private var worldAnchor: AnchorEntity?
    private let contentEntity = Entity()

    private var imageEntity: ModelEntity?
    private var currentTexture: TextureResource?
    private var currentOpacity: Double = 0.58
    private var currentTransform: TraceTransform = .identity

    init(logger: DiagnosticsLoggerProtocol) {
        self.logger = logger
    }

    func attach(to arView: ARView) {
        self.arView = arView

        let configuration = ARWorldTrackingConfiguration()
        configuration.planeDetection = [.horizontal]
        configuration.environmentTexturing = .automatic
        arView.session.run(configuration)

        arView.scene.anchors.removeAll()

        arView.scene.addAnchor(cameraAnchor)
        if contentEntity.parent == nil {
            cameraAnchor.addChild(contentEntity)
        }

        applyCurrentTransform()
        logger.info("AR session attached", category: "ar")
    }

    func updateImage(_ image: UIImage?) {
        imageEntity?.removeFromParent()
        imageEntity = nil
        currentTexture = nil

        guard let image else {
            logger.info("Tracing image cleared", category: "ar")
            return
        }

        let aspectRatio = max(image.size.width / max(image.size.height, 1), 0.1)
        let width: Float = 0.28
        let height = width / Float(aspectRatio)

        let mesh = MeshResource.generatePlane(width: width, height: height)
        let model = ModelEntity(mesh: mesh, materials: [material(opacity: currentOpacity)])

        if let cgImage = image.cgImage {
            do {
                let options = TextureResource.CreateOptions(semantic: .color)
                let texture = try TextureResource(image: cgImage, options: options)
                currentTexture = texture
                model.model?.materials = [material(opacity: currentOpacity)]
            } catch {
                logger.warning("Texture generation failed: \(error.localizedDescription)", category: "ar")
            }
        }

        imageEntity = model
        contentEntity.addChild(model)

        logger.info("Tracing image updated", category: "ar")
    }

    func updateOpacity(_ opacity: Double) {
        currentOpacity = min(max(opacity, 0.05), 1.0)
        guard let imageEntity else { return }
        imageEntity.model?.materials = [material(opacity: currentOpacity)]
    }

    func updateLockState(_ locked: Bool) {
        guard locked != isLocked else { return }
        guard let arView else {
            isLocked = locked
            return
        }

        if locked {
            if worldAnchor == nil {
                let anchor = AnchorEntity(world: .zero)
                worldAnchor = anchor
                arView.scene.addAnchor(anchor)
            }

            guard let worldAnchor else { return }
            contentEntity.setParent(worldAnchor, preservingWorldTransform: true)
            isLocked = true
            logger.info("Overlay locked in world space", category: "ar")
            return
        }

        contentEntity.setParent(cameraAnchor, preservingWorldTransform: false)
        isLocked = false
        applyCurrentTransform()
        logger.info("Overlay unlocked and camera-follow resumed", category: "ar")
    }

    func updateTransform(_ transform: TraceTransform) {
        currentTransform = transform.clamped()
        guard !isLocked else { return }
        applyCurrentTransform()
    }

    func resetTransform() {
        currentTransform = .identity
        guard !isLocked else { return }
        applyCurrentTransform()
    }

    func setOverlayVisible(_ isVisible: Bool) {
        imageEntity?.isEnabled = isVisible
    }

    private func applyCurrentTransform() {
        let clamped = currentTransform.clamped()

        let translationFactor: Float = 0.0009
        let translation = SIMD3<Float>(
            Float(clamped.translation.width) * translationFactor,
            Float(-clamped.translation.height) * translationFactor,
            -0.45
        )

        let scaleValue = Float(clamped.scale)
        let rotation = simd_quatf(angle: Float(clamped.rotationRadians), axis: [0, 0, 1])

        contentEntity.transform = Transform(
            scale: SIMD3<Float>(repeating: scaleValue),
            rotation: rotation,
            translation: translation
        )
    }

    private func material(opacity: Double) -> UnlitMaterial {
        var unlit = UnlitMaterial()

        if let currentTexture {
            unlit.color = .init(texture: .init(currentTexture))
        } else {
            unlit.color = .init(tint: .white)
        }

        unlit.blending = .transparent(opacity: .init(floatLiteral: Float(opacity)))
        return unlit
    }
}
