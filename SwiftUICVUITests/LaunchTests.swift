import XCTest

final class LaunchTests: XCTestCase {
    @MainActor
    func testLaunchShowsFirstScreen() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.staticTexts["SwiftUICV"].waitForExistence(timeout: 10))
    }
}
