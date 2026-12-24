import Foundation

struct ExperienceDTO: Decodable {
    struct Information: Decodable {
        let name: String
    }

    let name: String
    let employer: String?
    let logoUrl: URL
    let expDates: PeriodDTO
    let professional: Bool
    let informations: [Information]

    var domain: Experience {
        Experience(
            name: name,
            employer: employer,
            logoURL: logoUrl,
            period: expDates.domain,
            isProfessional: professional,
            informations: informations.map(\.name)
        )
    }
}
