import Foundation

struct Experience {
    let name: String
    let employer: String?
    let logoURL: URL
    let period: Period
    let isProfessional: Bool
    /// HTML léger.
    let informations: [String]
}
