import UIKit
import XCTest

final class AccessibilityTests: XCTestCase {
    @MainActor
    func testWelcomeLight() throws {
        let app = launch()

        XCTAssertTrue(app.staticTexts["Nemo enim"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.tabBars.buttons["Accueil"].isSelected)
        try assertHeader(app.staticTexts["Nemo enim"])
        try assertHeader(app.staticTexts["Ipsam voluptatem"])
        XCTAssertTrue(app.links["quia@example.com"].exists)
        XCTAssertTrue(app.links["example.com/voluptas"].exists)
        XCTAssertTrue(app.staticTexts["Aspernatur aut odit"].exists)
        XCTAssertTrue(app.staticTexts["Sed quia\nconsequuntur magni"].exists)
        XCTAssertTrue(app.staticTexts["Dolores, Ratione sequi, Nesciunt"].exists)
        XCTAssertFalse(app.staticTexts["#Dolores"].exists)
        XCTAssertTrue(app.images["Neque porro"].waitForExistence(timeout: 10))
        // Fond, photo et icônes sont ignorés : seule l'image décrite est exposée.
        XCTAssertEqual(app.scrollViews.images.count, 1)

        try auditWelcome(app)
    }

    @MainActor
    func testWelcomeDark() throws {
        let app = launch(appearance: .dark)
        XCTAssertTrue(app.staticTexts["Nemo enim"].waitForExistence(timeout: 10))
        try auditWelcome(app)
    }

    @MainActor
    func testWelcomeAX3() throws {
        let app = launch(textSize: .accessibilityExtraLarge)
        XCTAssertTrue(app.staticTexts["Nemo enim"].waitForExistence(timeout: 10))
        try auditWelcome(app)
    }

    @MainActor
    func testExperienceLight() throws {
        let app = launch()
        app.tabBars.buttons["Expériences"].tap()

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
        app.tabBars.buttons["Expériences"].tap()
        XCTAssertTrue(app.staticTexts["Lorem ipsum dolor"].waitForExistence(timeout: 10))
        try app.performAccessibilityAudit()
    }

    @MainActor
    func testExperienceAX3() throws {
        let app = launch(textSize: .accessibilityExtraLarge)
        app.tabBars.buttons["Expériences"].tap()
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
    func testOtherLight() throws {
        let app = launch()
        app.tabBars.buttons["Autres"].tap()

        XCTAssertTrue(app.staticTexts["Diplomes"].waitForExistence(timeout: 10))
        try assertHeader(app.staticTexts["Diplomes"])
        try assertHeader(app.staticTexts["Mes citations favorites"])
        try assertHeader(app.staticTexts["Temps libre, passions et santés"])
        try assertHeader(app.staticTexts["Remerciements"])
        XCTAssertTrue(app.staticTexts["At vero, Accusamus et iusto, 14 juil. 2017 - 2 oct. 2019"].exists)
        XCTAssertTrue(app.staticTexts["Similique sunt in culpa., Par Officia Deserunt"].exists)
        XCTAssertTrue(app.staticTexts["Nam libero, Tempore"].exists)
        XCTAssertTrue(app.staticTexts["Impedit quo minus id quod maxime placeat."].exists)
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "Version ")).firstMatch.exists)

        try auditOther(app)
    }

    @MainActor
    func testOtherDark() throws {
        let app = launch(appearance: .dark)
        app.tabBars.buttons["Autres"].tap()
        XCTAssertTrue(app.staticTexts["Mes citations favorites"].waitForExistence(timeout: 10))
        try auditOther(app)
    }

    @MainActor
    func testOtherAX3() throws {
        let app = launch(textSize: .accessibilityExtraLarge)
        app.tabBars.buttons["Autres"].tap()
        XCTAssertTrue(app.staticTexts["Mes citations favorites"].waitForExistence(timeout: 10))
        try app.performAccessibilityAudit()
    }

    @MainActor
    func testOtherXXXL() throws {
        let app = launch(textSize: .extraExtraExtraLarge)
        app.tabBars.buttons["Autres"].tap()
        XCTAssertTrue(app.staticTexts["Mes citations favorites"].waitForExistence(timeout: 10))
        try auditOther(app)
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

    /// Trois exceptions ; tout autre problème fait échouer l'audit.
    @MainActor
    private func auditWelcome(_ app: XCUIApplication) throws {
        let addresses = ["quia@example.com", "example.com/voluptas", "example.com/sit"]
        var undetectedTexts = 0
        try app.performAccessibilityAudit { issue in
            switch issue.auditType {
            case .sufficientElementDescription:
                // « Label not human-readable » : le libellé est l'adresse affichée, telle que le serveur l'envoie.
                guard let element = issue.element, element.elementType == .link else { return false }
                return addresses.contains(element.label)
            case .elementDetection:
                // L'audit lit « in » dans le logo LinkedIn, icône décorative ignorée par VoiceOver.
                // Il ne donne pas l'élément : un seul texte non détecté est donc toléré.
                undetectedTexts += 1
                return issue.element == nil && undetectedTexts == 1
            case .contrast:
                // Texte en cours de défilement, mesuré à travers la barre d'onglets translucide du système.
                guard let element = issue.element else { return false }
                return element.frame.intersects(app.tabBars.firstMatch.frame)
            default:
                return false
            }
        }
    }

    /// Deux exceptions ; tout autre problème fait échouer l'audit.
    @MainActor
    private func auditOther(_ app: XCUIApplication) throws {
        var clippedTexts = 0
        try app.performAccessibilityAudit { issue in
            switch issue.auditType {
            case .contrast:
                // Date à cheval sur le bord du logo de fond, qui fausse la mesure.
                // Contraste calculé sur ce logo : environ 13:1 en clair, 10:1 en sombre.
                return issue.element?.label == "14 juil. 2017 - 2 oct. 2019"
            case .textClipped:
                // Citation dans une carte de hauteur fixe : son texte rétrécit (`minimumScaleFactor`) au lieu d'être coupé.
                // L'audit ne donne pas l'élément : un seul signalement est donc toléré.
                clippedTexts += 1
                return issue.element == nil && clippedTexts == 1
            default:
                return false
            }
        }
    }

    /// XCUITest n'expose pas les traits : seule leur valeur brute, lue par KVC, distingue un titre d'un texte.
    @MainActor
    private func assertHeader(_ element: XCUIElement, line: UInt = #line) throws {
        let snapshot = try XCTUnwrap(element.snapshot() as? NSObject, line: line)
        let traits = try XCTUnwrap(snapshot.value(forKey: "traits") as? UInt64, line: line)
        XCTAssertNotEqual(traits & UIAccessibilityTraits.header.rawValue, 0, "Trait titre absent", line: line)
    }
}
