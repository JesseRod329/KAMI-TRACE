import CoreGraphics
import XCTest
@testable import KAMITrace

final class TraceTransformTests: XCTestCase {
    func testClampedLimitsScaleAndTranslation() {
        let input = TraceTransform(
            translation: CGSize(width: 900, height: -900),
            scale: 8.0,
            rotationRadians: .pi
        )

        let clamped = input.clamped()

        XCTAssertEqual(clamped.scale, 3.0, accuracy: 0.001)
        XCTAssertEqual(clamped.translation.width, 600, accuracy: 0.001)
        XCTAssertEqual(clamped.translation.height, -600, accuracy: 0.001)
        XCTAssertEqual(clamped.rotationRadians, .pi, accuracy: 0.001)
    }

    func testBuildChannelDetection() {
        XCTAssertEqual(AppBuildChannel.detect(isDebug: true, receiptLastPathComponent: nil), .debug)
        XCTAssertEqual(AppBuildChannel.detect(isDebug: false, receiptLastPathComponent: "sandboxReceipt"), .testFlight)
        XCTAssertEqual(AppBuildChannel.detect(isDebug: false, receiptLastPathComponent: "receipt"), .release)
    }
}
