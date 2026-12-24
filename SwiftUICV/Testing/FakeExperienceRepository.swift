#if DEBUG
import Foundation

struct FakeExperienceRepository: ExperienceRepository {
    let scenario: UITestScenario

    func experiences() async throws -> [Experience] {
        let logoURL = URL(filePath: "/logo.png")
        return try await scenario.result([
            Experience(
                name: "Lorem ipsum dolor",
                employer: "Consectetur",
                logoURL: logoURL,
                period: Period(begin: Date(timeIntervalSince1970: 1_600_000_000), end: nil),
                isProfessional: true,
                informations: ["Sed do <b>eiusmod</b> tempor", "Incididunt ut labore<br>et dolore"]
            ),
            Experience(
                name: "Magna aliqua",
                employer: nil,
                logoURL: logoURL,
                period: Period(
                    begin: Date(timeIntervalSince1970: 1_500_000_000),
                    end: Date(timeIntervalSince1970: 1_570_000_000)
                ),
                isProfessional: false,
                informations: ["Ut enim ad minim veniam"]
            ),
        ])
    }
}
#endif
