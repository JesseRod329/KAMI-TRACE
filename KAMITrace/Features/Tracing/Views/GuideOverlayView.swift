import SwiftUI

struct GuideOverlayView: View {
    let settings: GuideOverlaySettings

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                if settings.showGrid {
                    grid(in: proxy.size)
                }

                if settings.showCrosshair {
                    crosshair(in: proxy.size)
                }
            }
            .drawingGroup(opaque: false)
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }

    @ViewBuilder
    private func grid(in size: CGSize) -> some View {
        let alpha = settings.intensity * 0.45
        Canvas { context, canvasSize in
            let columns = 8
            let rows = 14

            for index in 1..<columns {
                let x = canvasSize.width * CGFloat(index) / CGFloat(columns)
                var path = Path()
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: canvasSize.height))
                context.stroke(path, with: .color(.white.opacity(alpha)), lineWidth: 1)
            }

            for index in 1..<rows {
                let y = canvasSize.height * CGFloat(index) / CGFloat(rows)
                var path = Path()
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: canvasSize.width, y: y))
                context.stroke(path, with: .color(.white.opacity(alpha)), lineWidth: 1)
            }
        }
    }

    @ViewBuilder
    private func crosshair(in size: CGSize) -> some View {
        let alpha = settings.intensity
        ZStack {
            Rectangle()
                .fill(.white.opacity(alpha * 0.9))
                .frame(width: 2, height: size.height * 0.35)

            Rectangle()
                .fill(.white.opacity(alpha * 0.9))
                .frame(width: size.width * 0.35, height: 2)

            Circle()
                .stroke(.white.opacity(alpha), lineWidth: 2)
                .frame(width: 48, height: 48)
        }
    }
}
