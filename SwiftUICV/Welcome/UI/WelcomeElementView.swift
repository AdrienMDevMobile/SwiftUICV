import SwiftUI

struct WelcomeElementView: View {
    let element: WelcomeElement
    @ScaledMetric private var iconSize: CGFloat = 24
    @ScaledMetric private var imageSize: CGFloat = 80

    var body: some View {
        switch element {
        case .text(let value, let style, let icon, let link):
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                if let icon {
                    icon.image
                        .resizable()
                        .scaledToFit()
                        .frame(width: iconSize, height: iconSize)
                        // Centre l'icône sur la première ligne du texte.
                        .alignmentGuide(.firstTextBaseline) { $0.height * 0.75 }
                        .accessibilityHidden(true)
                }
                let text = Text(value)
                    .font(style.font)
                    .textCase(style.isUppercase ? .uppercase : nil)
                if let link {
                    Link(destination: link) {
                        text
                            .underline()
                            // Sans langue, pas de césure : un tiret ajouté fausserait l'adresse affichée.
                            .typesettingLanguage(.init(languageCode: .unavailable))
                            .multilineTextAlignment(.leading)
                            .frame(minWidth: 44, minHeight: 44, alignment: .leading)
                            .contentShape(.rect)
                    }
                    .tint(.primary)
                    .accessibilityAddTraits(style.isHeading ? .isHeader : [])
                } else {
                    text.accessibilityAddTraits(style.isHeading ? .isHeader : [])
                }
            }
            // Même hauteur pour les coordonnées, avec ou sans lien.
            .frame(minHeight: icon == nil ? nil : 44)
        case .birthday(let date):
            // Une app restée ouverte change d'âge à minuit.
            TimelineView(.everyMinute) { context in
                Text(.birthYears(Calendar.paris.yearsAndMonths(from: date, to: context.date).years))
            }
        case .quote(let html):
            Text(AttributedString(lightHTML: html))
                .multilineTextAlignment(.center)
                .padding(16)
                .frame(maxWidth: .infinity)
                .background(Color.surface)
                .border(Color.border, width: 2)
        case .keywords(let keywords):
            FlowLayout(spacing: 10) {
                ForEach(Array(keywords.enumerated()), id: \.offset) { _, keyword in
                    Text(verbatim: "#\(keyword)")
                        .bold()
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(Color.surface, in: .capsule)
                        .overlay { Capsule().strokeBorder(Color.border, lineWidth: 2) }
                }
            }
            // `children: .ignore` laisserait « #mot » dans l'arbre d'accessibilité.
            .accessibilityRepresentation {
                Color.clear
                    .accessibilityLabel(keywords.joined(separator: ", "))
                    .accessibilityAddTraits(.isStaticText)
            }
        case .image(let url, let description, let isTinted):
            RemoteImage(url: url, description: description, renderingMode: isTinted ? .template : .original)
                .frame(width: imageSize, height: imageSize)
        }
    }
}

private extension WelcomeIcon {
    var image: Image {
        switch self {
        case .mail: Image(systemName: "envelope")
        case .location: Image(systemName: "mappin.and.ellipse")
        case .github: Image(.github)
        case .linkedin: Image(.linkedin)
        }
    }
}

private extension WelcomeTextStyle {
    var font: Font {
        switch self {
        case .h1, .h2, .h3, .h4: .largeTitle
        case .h5: .title2
        case .h6: .title3
        case .subtitle1: .callout
        case .subtitle2: .subheadline.weight(.medium)
        case .body1: .body
        case .body2: .subheadline
        case .body1Bold: .body.bold()
        case .button: .callout.weight(.medium)
        case .caption: .caption
        case .overline: .caption2
        }
    }

    var isUppercase: Bool {
        self == .button || self == .overline
    }

    var isHeading: Bool {
        switch self {
        case .h1, .h2, .h3, .h4, .h5, .h6: true
        default: false
        }
    }
}

#if DEBUG
private struct WelcomeElementPreview: View {
    var body: some View {
        LoadableView(load: FakeWelcomeRepository(scenario: .content).welcome) { welcome in
            ScrollView {
                VStack(alignment: .leading) {
                    ForEach(Array(welcome.elements.enumerated()), id: \.offset) { _, element in
                        WelcomeElementView(element: element)
                    }
                }
                .padding(10)
            }
        }
        .environment(\.loadImage, UITestScenario.grayImage)
    }
}

#Preview("Clair") {
    WelcomeElementPreview()
}

#Preview("Sombre") {
    WelcomeElementPreview().preferredColorScheme(.dark)
}

#Preview("AX3") {
    WelcomeElementPreview().dynamicTypeSize(.accessibility3)
}
#endif
