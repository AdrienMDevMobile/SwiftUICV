import UIKit
import XCTest

final class AccessibilityTests: XCTestCase {
    @MainActor
    func testExperienceLight() throws {
        let app = launch()

        XCTAssertTrue(app.staticTexts["Lorem ipsum dolor"].waitForExistence(timeout: 10))
        try assertHeader(app.staticTexts["Lorem ipsum dolor"])
        try assertHeader(app.staticTexts["Magna aliqua"])
        XCTAssertTrue(app.staticTexts["14 juil. 2017 - 2 oct. 2019, 2 années, 2 mois"].exists)
        // La durée en cours dépend du jour : elle n'est pas vérifiée.
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(
            format: "label BEGINSWITH %@ AND label ENDSWITH %@", "13 sept. 2020 - A ce jour, ", ", Consectetur"
        )).firstMatch.exists)
        XCTAssertTrue(app.staticTexts["Sed do eiusmod tempor"].exists)
        XCTAssertTrue(app.staticTexts["Incididunt ut labore\net dolore"].exists)

        try app.performAccessibilityAudit()
    }

    @MainActor
    func testExperienceDark() throws {
        let app = launch(appearance: .dark)
        XCTAssertTrue(app.staticTexts["Lorem ipsum dolor"].waitForExistence(timeout: 10))
        try app.performAccessibilityAudit()
    }

    @MainActor
    func testExperienceAX3() throws {
        let app = launch(textSize: .accessibilityExtraLarge)
        XCTAssertTrue(app.staticTexts["Lorem ipsum dolor"].waitForExistence(timeout: 10))
        try app.performAccessibilityAudit()
    }

    @MainActor
    func testSkillsLight() throws {
        let app = launch()
        app.tabBars.buttons["Compétences"].tap()

        XCTAssertTrue(app.staticTexts["Ut enim"].waitForExistence(timeout: 10))
        try assertHeader(app.staticTexts["Ut enim"])
        try assertHeader(app.staticTexts["Minim veniam"])
        XCTAssertTrue(app.descendants(matching: .any)["80% pour la compétence Ut enim"].exists)
        XCTAssertTrue(app.staticTexts["Quis nostrud, Exercitation"].exists)

        let explanation = app.staticTexts["Ullamco laboris\nnisi ut aliquip"]
        XCTAssertFalse(explanation.exists)
        app.buttons["En savoir plus sur Ut enim"].tap()
        XCTAssertTrue(explanation.waitForExistence(timeout: 10))

        try app.performAccessibilityAudit()
    }

    @MainActor
    func testSkillsDark() throws {
        let app = launch(appearance: .dark)
        app.tabBars.buttons["Compétences"].tap()
        app.buttons["En savoir plus sur Ut enim"].tap()
        try app.performAccessibilityAudit()
    }

    @MainActor
    func testSkillsAX3() throws {
        let app = launch(textSize: .accessibilityExtraLarge)
        app.tabBars.buttons["Compétences"].tap()
        app.buttons["En savoir plus sur Ut enim"].tap()
        try app.performAccessibilityAudit()
    }

    @MainActor
    private func launch(
        appearance: XCUIDevice.Appearance = .light,
        textSize: UIContentSizeCategory = .large
    ) -> XCUIApplication {
        XCUIDevice.shared.appearance = appearance
        let app = XCUIApplication()
        app.launchArguments = [
            "-uiTestScenario", "content",
            "-UIPreferredContentSizeCategoryName", textSize.rawValue,
        ]
        app.launch()
        return app
    }

    /// XCUITest n'expose pas les traits : seule leur valeur brute, lue par KVC, distingue un titre d'un texte.
    @MainActor
    private func assertHeader(_ element: XCUIElement, line: UInt = #line) throws {
        let snapshot = try XCTUnwrap(element.snapshot() as? NSObject, line: line)
        let traits = try XCTUnwrap(snapshot.value(forKey: "traits") as? UInt64, line: line)
        XCTAssertNotEqual(traits & UIAccessibilityTraits.header.rawValue, 0, "Trait titre absent", line: line)
    }
}
