import Foundation

struct GuideOverlaySettings: Equatable, Codable {
    var showCrosshair: Bool
    var showGrid: Bool
    var intensity: Double

    init(
        showCrosshair: Bool = true,
        showGrid: Bool = false,
        intensity: Double = 0.6
    ) {
        self.showCrosshair = showCrosshair
        self.showGrid = showGrid
        self.intensity = min(max(intensity, 0.1), 1.0)
    }

    func clamped() -> GuideOverlaySettings {
        GuideOverlaySettings(
            showCrosshair: showCrosshair,
            showGrid: showGrid,
            intensity: min(max(intensity, 0.1), 1.0)
        )
    }
}
