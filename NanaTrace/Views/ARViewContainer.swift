import UIKit
import SwiftUI
import ARKit
import RealityKit

struct ARViewContainer: UIViewRepresentable {
    @ObservedObject var viewModel: ARViewModel
    
    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        
        // Configure AR session for world tracking
        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal]
        arView.session.run(config)
        
        arView.session.delegate = context.coordinator
        context.coordinator.arView = arView
        
        // Store reference in view model
        viewModel.arView = arView
        
        return arView
    }
    
    func updateUIView(_ uiView: ARView, context: Context) {
        context.coordinator.updateContent(
            image: viewModel.selectedImage,
            opacity: Float(viewModel.imageOpacity),
            isLocked: viewModel.isLocked
        )
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self, viewModel: viewModel)
    }
    
    class Coordinator: NSObject, ARSessionDelegate {
        var parent: ARViewContainer
        var viewModel: ARViewModel
        var arView: ARView?
        var imageAnchor: AnchorEntity?
        var planeEntity: ModelEntity?
        var lastTransform: Transform?
        var isLocked = false
        
        init(_ parent: ARViewContainer, viewModel: ARViewModel) {
            self.parent = parent
            self.viewModel = viewModel
        }
        
        @MainActor func updateContent(image: UIImage?, opacity: Float, isLocked: Bool) {
            guard let arView = arView else { return }
            
            // Handle lock state
            if isLocked != self.isLocked {
                self.isLocked = isLocked
                if isLocked, let plane = planeEntity {
                    lastTransform = plane.transform
                }
            }
            
            // If locked, only update opacity
            if self.isLocked {
                updateOpacity(opacity)
                return
            }
            
            // Remove existing content
            if let anchor = imageAnchor {
                arView.scene.removeAnchor(anchor)
                imageAnchor = nil
                planeEntity = nil
            }
            
            guard let image = image else { return }
            
            // Create new anchor in front of camera
            let anchor = AnchorEntity(world: [0, 0, -0.5])
            
            // Create plane with image
            let plane = createTexturedPlane(image: image, opacity: opacity)
            anchor.addChild(plane)
            
            arView.scene.addAnchor(anchor)
            imageAnchor = anchor
            planeEntity = plane
            
            // Store reference in view model for capture
            Task { @MainActor in
                viewModel.planeEntity = plane
            }
        }
        
        func createTexturedPlane(image: UIImage, opacity: Float) -> ModelEntity {
            // Calculate size maintaining aspect ratio
            let aspectRatio = image.size.width / image.size.height
            let width: Float = 0.25 // 25cm width
            let height = width / Float(aspectRatio)
            
            // Create plane
            let mesh = MeshResource.generatePlane(width: width, height: height)
            
            // Create material
            var material = UnlitMaterial()
            material.color = .init(tint: .white)
            material.blending = .transparent(opacity: .init(floatLiteral: opacity))
            
            // Try to apply texture
            if let cgImage = image.cgImage {
                do {
                    let textureOptions = TextureResource.CreateOptions(semantic: .color)
                    let texture = try TextureResource.generate(from: cgImage, options: textureOptions)
                    material.color = .init(texture: .init(texture))
                } catch {
                    print("Texture error: \(error)")
                    // Fallback: use white plane with opacity
                }
            }
            
            return ModelEntity(mesh: mesh, materials: [material])
        }
        
        func updateOpacity(_ opacity: Float) {
            guard let plane = planeEntity,
                  var material = plane.model?.materials.first as? UnlitMaterial else { return }
            
            material.blending = .transparent(opacity: .init(floatLiteral: opacity))
            plane.model?.materials = [material]
        }
    }
}
