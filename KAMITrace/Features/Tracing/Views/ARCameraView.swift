import Foundation
import RealityKit
import SwiftUI

struct ARCameraView: UIViewRepresentable {
    let onReady: (ARView) -> Void

    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        DispatchQueue.main.async {
            onReady(arView)
        }
        return arView
    }

    func updateUIView(_ uiView: ARView, context: Context) {}
}
