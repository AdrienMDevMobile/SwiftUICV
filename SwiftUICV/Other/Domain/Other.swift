import Foundation

struct Other {
    let studies: [Study]
    let quotes: [Quote]
    let hobbies: [Hobby]
    let gratitudes: [String]

    var isEmpty: Bool {
        studies.isEmpty && quotes.isEmpty && hobbies.isEmpty && gratitudes.isEmpty
    }
}

struct Study {
    let logoURL: URL
    let name: String
    let diploma: String
    let period: Period
}

struct Quote {
    let text: String
    let author: String
    let imageURL: URL
}

struct Hobby {
    let name: String
    let pictureURL: URL
    let category: String
}
