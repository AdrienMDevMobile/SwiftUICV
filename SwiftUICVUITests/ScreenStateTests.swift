import XCTest

final class ScreenStateTests: XCTestCase {
    @MainActor
    func testErrorPage() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTestScenario", "error"]
        app.launch()
        XCTAssertTrue(
            app.staticTexts["Erreur de chargement. Verifiez votre connection internet."].waitForExistence(timeout: 10)
        )
    }

    @MainActor
    func testLoadingState() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTestScenario", "loading"]
        app.launch()
        XCTAssertTrue(app.activityIndicators["Chargement"].waitForExistence(timeout: 10))
    }
}
