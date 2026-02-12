import XCTest

final class KAMITraceUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testSmokeFlowAndDebugConsole() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.buttons["photoPickerButton"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["guidePanelButton"].exists)
        XCTAssertTrue(app.buttons["captureButton"].exists)

        app.buttons["guidePanelButton"].tap()
        XCTAssertTrue(app.switches["gridToggle"].waitForExistence(timeout: 2))

        let hotspot = app.otherElements["debugHotspot"]
        XCTAssertTrue(hotspot.waitForExistence(timeout: 2))
        hotspot.press(forDuration: 1.1)

        XCTAssertTrue(app.navigationBars["Debug Console"].waitForExistence(timeout: 5))
    }
}
