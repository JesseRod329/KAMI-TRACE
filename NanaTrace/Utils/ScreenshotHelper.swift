import UIKit
import SwiftUI

// Helper to get the window for screenshot capture
extension UIApplication {
    var keyWindow: UIWindow? {
        connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }
}

// Screenshot helper
struct ScreenshotHelper {
    static func capture() -> UIImage? {
        guard let window = UIApplication.shared.keyWindow else { return nil }
        
        let renderer = UIGraphicsImageRenderer(size: window.bounds.size)
        return renderer.image { context in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
    }
}
