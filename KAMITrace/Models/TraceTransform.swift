import CoreGraphics
import Foundation

struct TraceTransform: Equatable, Codable {
    static let identity = TraceTransform()

    var translation: CGSize
    var scale: CGFloat
    var rotationRadians: CGFloat

    init(
        translation: CGSize = .zero,
        scale: CGFloat = 1.0,
        rotationRadians: CGFloat = 0.0
    ) {
        self.translation = translation
        self.scale = scale
        self.rotationRadians = rotationRadians
    }

    func clamped(
        scaleRange: ClosedRange<CGFloat> = 0.35...3.0,
        translationLimit: CGFloat = 600
    ) -> TraceTransform {
        TraceTransform(
            translation: CGSize(
                width: min(max(translation.width, -translationLimit), translationLimit),
                height: min(max(translation.height, -translationLimit), translationLimit)
            ),
            scale: min(max(scale, scaleRange.lowerBound), scaleRange.upperBound),
            rotationRadians: rotationRadians
        )
    }
}
