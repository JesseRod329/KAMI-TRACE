import UIKit
import SwiftUI
import PhotosUI
import ARKit
import RealityKit

@MainActor
class ARViewModel: ObservableObject {
    @Published var selectedImage: UIImage?
    @Published var imageOpacity: Double = 0.5
    @Published var isLocked = false
    @Published var showFlash = false
    @Published var showSavedAlert = false
    
    // References for AR capture
    weak var arView: ARView?
    weak var planeEntity: ModelEntity?
    
    func capturePhoto() {
        // Flash effect
        withAnimation(.easeInOut(duration: 0.1)) {
            showFlash = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            guard let self = self else { return }
            
            // Hide the ghost image briefly for clean capture
            let wasEnabled = self.planeEntity?.isEnabled ?? true
            self.planeEntity?.isEnabled = false
            
            // Capture
            if let image = ScreenshotHelper.capture() {
                self.saveToPhotoLibrary(image)
            }
            
            // Restore ghost image
            self.planeEntity?.isEnabled = wasEnabled
            
            withAnimation(.easeInOut(duration: 0.2)) {
                self.showFlash = false
            }
        }
    }
    
    private func saveToPhotoLibrary(_ image: UIImage) {
        UIImageWriteToSavedPhotosAlbum(
            image,
            self,
            #selector(saveCompleted(_:didFinishSavingWithError:contextInfo:)),
            nil
        )
    }
    
    @objc private func saveCompleted(
        _ image: UIImage,
        didFinishSavingWithError error: Error?,
        contextInfo: UnsafeRawPointer
    ) {
        if error == nil {
            showSavedAlert = true
        }
    }
}
