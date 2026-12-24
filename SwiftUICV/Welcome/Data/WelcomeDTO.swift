import Foundation

// Une valeur inconnue fait échouer le décodage du fichier entier.
extension WelcomeTextStyle: Decodable {}
extension WelcomeIcon: Decodable {}

struct WelcomeDTO: Decodable {
    struct Header: Decodable {
        let profilePictureUrl: URL
        let backgroundPictureUrl: URL
    }

    struct Element: Decodable {
        let type: String
        let value: String?
        let style: WelcomeTextStyle?
        let icon: WelcomeIcon?
        let clickable: Clickable?
        let keywords: [String]?
        let imageDescription: String?
        let tint: Bool?
    }

    struct Clickable: Decodable {
        let type: String?
        let value: String?
    }

    let header: Header
    let body: [Element]

    var domain: Welcome {
        Welcome(
            profilePictureURL: header.profilePictureUrl,
            backgroundPictureURL: header.backgroundPictureUrl,
            elements: body.compactMap(\.domain)
        )
    }
}

private extension WelcomeDTO.Element {
    /// `nil` = type inconnu ou élément incomplet : l'élément est ignoré.
    var domain: WelcomeElement? {
        switch type {
        case "TEXT":
            guard let value, let style else { return nil }
            return .text(value, style: style, icon: icon, link: clickable?.url)
        case "BIRTHDAY":
            return value.flatMap { Int($0) }.map { .birthday(Date(epochMilliseconds: $0)) }
        case "QUOTE":
            return value.map { .quote($0) }
        case "KEYWORDS":
            return keywords.map { .keywords($0) }
        case "IMAGE":
            return value.flatMap { URL(string: $0) }
                .map { .image($0, description: imageDescription, isTinted: tint ?? false) }
        default:
            return nil
        }
    }
}

private extension WelcomeDTO.Clickable {
    /// `nil` = texte non cliquable.
    var url: URL? {
        guard let value else { return nil }
        switch type {
        case "Mail": return URL(string: "mailto:" + value)
        case "Web":
            let hasScheme = value.prefixMatch(of: #/https?:\/\//#.ignoresCase()) != nil
            return URL(string: hasScheme ? value : "https://" + value)
        default: return nil
        }
    }
}
