#if DEBUG
import Foundation

struct FakeWelcomeRepository: WelcomeRepository {
    let scenario: UITestScenario

    func welcome() async throws -> Welcome {
        let imageURL = URL(filePath: "/image.png")
        return try await scenario.result(Welcome(
            profilePictureURL: imageURL,
            backgroundPictureURL: imageURL,
            elements: [
                .text("Nemo enim", style: .h4, icon: nil, link: nil),
                .text("Ipsam voluptatem", style: .h5, icon: nil, link: nil),
                .birthday(Date(timeIntervalSince1970: 800_056_800)),
                .text("quia@example.com", style: .body1, icon: .mail, link: URL(string: "mailto:quia@example.com")),
                .text("Aspernatur aut odit", style: .body1, icon: .location, link: nil),
                .text(
                    "example.com/voluptas", style: .body1, icon: .github,
                    link: URL(string: "https://example.com/voluptas")
                ),
                .text("example.com/sit", style: .body1, icon: .linkedin, link: URL(string: "https://example.com/sit")),
                .quote("Sed <b>quia</b><br>consequuntur magni"),
                .text("Eos qui", style: .body1Bold, icon: nil, link: nil),
                .keywords(["Dolores", "Ratione sequi", "Nesciunt"]),
                .image(imageURL, description: "Neque porro", isTinted: true),
            ]
        ))
    }
}
#endif
