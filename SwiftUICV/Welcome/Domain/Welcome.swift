import Foundation

struct Welcome {
    let profilePictureURL: URL
    let backgroundPictureURL: URL
    let elements: [WelcomeElement]
}

enum WelcomeElement {
    case text(String, style: WelcomeTextStyle, icon: WelcomeIcon?, link: URL?)
    case birthday(Date)
    /// HTML léger.
    case quote(String)
    case keywords([String])
    case image(URL, description: String?, isTinted: Bool)
}

enum WelcomeTextStyle: String {
    case h1 = "H1"
    case h2 = "H2"
    case h3 = "H3"
    case h4 = "H4"
    case h5 = "H5"
    case h6 = "H6"
    case subtitle1 = "SUBTITLE1"
    case subtitle2 = "SUBTITLE2"
    case body1 = "BODY1"
    case body2 = "BODY2"
    case body1Bold = "BODY1BOLD"
    case button = "BUTTON"
    case caption = "CAPTION"
    case overline = "OVERLINE"
}

enum WelcomeIcon: String {
    case mail = "MAIL"
    case location = "LOCATION"
    case github = "GITHUB"
    case linkedin = "LINKEDIN"
}
