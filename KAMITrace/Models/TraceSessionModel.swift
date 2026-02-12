import Foundation
import SwiftData

@Model
final class TraceSessionModel {
    @Attribute(.unique) var key: String
    var imagePath: String?

    var opacity: Double
    var isLocked: Bool

    var showCrosshair: Bool
    var showGrid: Bool
    var guideIntensity: Double

    var translationX: Double
    var translationY: Double
    var scale: Double
    var rotationRadians: Double

    var updatedAt: Date

    init(
        key: String = "latest",
        imagePath: String? = nil,
        opacity: Double = 0.58,
        isLocked: Bool = false,
        showCrosshair: Bool = true,
        showGrid: Bool = false,
        guideIntensity: Double = 0.6,
        translationX: Double = 0,
        translationY: Double = 0,
        scale: Double = 1,
        rotationRadians: Double = 0,
        updatedAt: Date = .now
    ) {
        self.key = key
        self.imagePath = imagePath
        self.opacity = opacity
        self.isLocked = isLocked
        self.showCrosshair = showCrosshair
        self.showGrid = showGrid
        self.guideIntensity = guideIntensity
        self.translationX = translationX
        self.translationY = translationY
        self.scale = scale
        self.rotationRadians = rotationRadians
        self.updatedAt = updatedAt
    }
}
