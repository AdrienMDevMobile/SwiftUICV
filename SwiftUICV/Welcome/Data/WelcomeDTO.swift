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
        enum Kind: String {
            case text = "TEXT"
            case birthday = "BIRTHDAY"
            case quote = "QUOTE"
            case keywords = "KEYWORDS"
            case image = "IMAGE"
        }

        enum CodingKeys: CodingKey {
            case type, value, style, icon, clickable, keywords, imageDescription, tint
        }

        /// `nil` = type inconnu.
        let type: Kind?
        private(set) var value: String?
        private(set) var style: WelcomeTextStyle?
        private(set) var icon: WelcomeIcon?
        private(set) var clickable: Clickable?
        private(set) var keywords: [String]?
        private(set) var imageDescription: String?
        private(set) var tint: Bool?

        init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            type = Kind(rawValue: try container.decode(String.self, forKey: .type))
            // Les autres champs d'un type inconnu peuvent avoir n'importe quelle forme.
            guard let type else { return }
            value = try container.decodeIfPresent(String.self, forKey: .value)
            if type != .birthday {
                style = try container.decodeIfPresent(WelcomeTextStyle.self, forKey: .style)
                icon = try container.decodeIfPresent(WelcomeIcon.self, forKey: .icon)
            }
            clickable = try container.decodeIfPresent(Clickable.self, forKey: .clickable)
            keywords = try container.decodeIfPresent([String].self, forKey: .keywords)
            imageDescription = try container.decodeIfPresent(String.self, forKey: .imageDescription)
            tint = try container.decodeIfPresent(Bool.self, forKey: .tint)
        }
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
        case .text:
            guard let value, let style else { return nil }
            return .text(value, style: style, icon: icon, link: clickable?.url)
        case .birthday:
            return value.flatMap { Int($0) }.map { .birthday(Date(epochMilliseconds: $0)) }
        case .quote:
            return value.map { .quote($0) }
        case .keywords:
            return keywords.map { .keywords($0) }
        case .image:
            return value.flatMap { URL(string: $0) }
                .map { .image($0, description: imageDescription, isTinted: tint ?? false) }
        case nil:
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
