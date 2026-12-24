import Foundation

struct OtherDTO: Decodable {
    struct Study: Decodable {
        let logoUrl: URL
        let name: String
        let diploma: String
        let dates: PeriodDTO
    }

    struct Quote: Decodable {
        let text: String
        let author: String
        let imageUrl: URL
    }

    struct Hobby: Decodable {
        let name: String
        let pictureUrl: URL
        let category: String
    }

    struct Gratitude: Decodable {
        let text: String
    }

    let studies: [Study]
    let quotes: [Quote]
    let hobbies: [Hobby]
    let gratitudes: [Gratitude]

    var domain: Other {
        Other(
            studies: studies.map {
                .init(logoURL: $0.logoUrl, name: $0.name, diploma: $0.diploma, period: $0.dates.domain)
            },
            quotes: quotes.map {
                .init(
                    text: $0.text.trimmingCharacters(in: .whitespacesAndNewlines),
                    author: $0.author, imageURL: $0.imageUrl
                )
            },
            hobbies: hobbies.map { .init(name: $0.name, pictureURL: $0.pictureUrl, category: $0.category) },
            gratitudes: gratitudes.map { $0.text.trimmingCharacters(in: .whitespacesAndNewlines) }
        )
    }
}
