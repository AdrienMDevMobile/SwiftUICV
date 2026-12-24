#if DEBUG
import Foundation

struct FakeOtherRepository: OtherRepository {
    let scenario: UITestScenario

    func other() async throws -> Other {
        let imageURL = URL(filePath: "/image.png")
        let period = Period(
            begin: Date(timeIntervalSince1970: 1_500_000_000),
            end: Date(timeIntervalSince1970: 1_570_000_000)
        )
        return try await scenario.result(Other(
            studies: [
                Study(logoURL: imageURL, name: "At vero", diploma: "Accusamus et iusto", period: period),
                Study(
                    logoURL: imageURL, name: "Dignissimos ducimus",
                    diploma: "Blanditiis praesentium voluptatum", period: period
                ),
                Study(logoURL: imageURL, name: "Deleniti", diploma: "Atque corrupti", period: period),
            ],
            quotes: [
                Quote(text: "Similique sunt in culpa.", author: "Officia Deserunt", imageURL: imageURL),
                Quote(
                    text: "Mollitia animi, id est laborum et dolorum fuga, harum quidem rerum facilis est.",
                    author: "Expedita Distinctio", imageURL: imageURL
                ),
            ],
            hobbies: [
                Hobby(name: "Nam libero", pictureURL: imageURL, category: "Tempore"),
                Hobby(name: "Cum soluta nobis", pictureURL: imageURL, category: "Eligendi, optio"),
                Hobby(name: "Cumque", pictureURL: imageURL, category: "Nihil"),
            ],
            gratitudes: ["Impedit quo minus id quod maxime placeat.", "Facere possimus, omnis voluptas."]
        ))
    }
}
#endif
