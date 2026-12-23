// PROTOTYPE — jetable, branche `prototype/welcome-screen`, ne jamais merger.
// Question : à quoi ressemble l'écran Accueil en SwiftUI, dans le langage visuel retenu
// (variante A d'Expérience : couleurs Android, polices et composants système), en clair, sombre, 200 % ?
// 3 variantes de mise en page, switcher flottant en bas (ou launch arg `-proto.welcome.variant N`).
// A = parité Android (feuille qui glisse sur l'image de fond, photo qui chevauche),
// B = en-tête étirable iOS (image qui s'agrandit au tirage, photo centrée),
// C = List native (en-tête en ligne, éléments en lignes de liste).
// Les éléments serveur sont rendus dans l'ordre du JSON dans les 3 variantes.

import SwiftUI

// MARK: - Données en dur (extrait de /fr/welcome/welcome.json)

enum ProtoTypography: CaseIterable {
    case h1, h2, h3, h4, h5, h6, subtitle1, subtitle2, body1, body2, body1Bold, button, caption, overline

    /// Table TypographyEnum (Material 2) → text styles iOS, Dynamic Type inclus.
    var font: Font {
        switch self {
        case .h1, .h2, .h3, .h4: .largeTitle          // M2 96/60/48/34 sp ; iOS plafonne à 34 pt
        case .h5: .title2                               // 24 sp → 22 pt
        case .h6: .title3                               // 20 sp → 20 pt
        case .subtitle1: .callout                       // 16 sp
        case .subtitle2: .subheadline.weight(.medium)   // 14 sp medium
        case .body1: .body                              // 16 sp → 17 pt
        case .body2: .subheadline                       // 14 sp → 15 pt
        case .body1Bold: .body.bold()
        case .button: .callout.weight(.medium)
        case .caption: .caption                         // 12 sp
        case .overline: .caption2                       // 10 sp (+ majuscules)
        }
    }
    var uppercased: Bool { self == .overline || self == .button }
}

enum ProtoIcon { case mail, location, github, linkedin
    // Pas de logos de marque dans SF Symbols : à remplacer par les vector drawables Android exportés en asset.
    var symbol: String {
        switch self {
        case .mail: "envelope"
        case .location: "mappin.and.ellipse"
        case .github: "chevron.left.forwardslash.chevron.right"
        case .linkedin: "person.text.rectangle"
        }
    }
}

enum ProtoWelcomeElement: Identifiable {
    case text(String, ProtoTypography, ProtoIcon?, URL?)
    case birthday(Date)
    case quote(String)
    case keywords([String])
    case image(URL, String?, tint: Bool)
    var id: String { "\(self)" }
}

private let r2 = "https://pub-fba7df2a6bea4ada805f19cb1dc2292b.r2.dev/fr/welcome/"
let protoProfileURL = URL(string: r2 + "profile_picture.jpeg")!
let protoBackgroundURL = URL(string: r2 + "background_picture.jpeg")!

let protoWelcome: [ProtoWelcomeElement] = [
    .text("Adrien MICHEL", .h4, nil, nil),
    .text("Ingénieur développeur Android", .h5, nil, nil),
    .birthday(Date(timeIntervalSince1970: 800056800)),
    .text("adrienpmichel@gmail.com", .body1, .mail, URL(string: "mailto:adrienpmichel@gmail.com")),
    .text("Paris, France", .body1, .location, nil),
    .text("github.com/AdrienMDevMobile", .body1, .github, URL(string: "https://github.com/AdrienMDevMobile")),
    .text("linkedin.com/adrien-michel-android", .body1, .linkedin, URL(string: "https://www.linkedin.com/in/adrien-michel-android/")),
    .quote("Ingénieur en informatique,<br>j'ai développé une <b>passion</b> et acquis une véritable <b>expérience</b> dans le développement <b>Android:</b> au travers de <b>nombreux projets</b><br> professionnels et personnels.<br><br> Très <b>curieux</b>, je ne cesse d'enrichir mes compétences en développement Android.<br> C'est cette curiosité et envie d'apprendre qui m'ont motivé à développer cette application avec le nouvel outil de Google : <b>Jetpack compose</b>."),
    .text("Keywords:", .body1Bold, nil, nil),
    .keywords(["Android", "Kotlin", "Compose", "Growth mindset", "Creativity"]),
    .image(URL(string: r2 + "auboulotavelo.png")!, "Au boulot à velo", tint: true),
]

// MARK: - Thème (hex Android)

private extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}

private struct ProtoTheme {
    let scheme: ColorScheme
    var surface: Color { scheme == .dark ? Color(hex: 0x284E11) : Color(hex: 0xADE350) }
    var border: Color { scheme == .dark ? Color(hex: 0xADE350) : Color(hex: 0x284E11) }
    var onSurface: Color { scheme == .dark ? .white : .black }
}

// MARK: - Helpers (versions prototype)

private func protoHTML(_ s: String) -> AttributedString {
    var out = AttributedString()
    var bold = false
    var rest = Substring(s.replacingOccurrences(of: "<br>", with: "\n"))
    while !rest.isEmpty {
        let r = rest.range(of: bold ? "</b>" : "<b>")
        var chunk = AttributedString(String(rest[..<(r?.lowerBound ?? rest.endIndex)]))
        if bold { chunk.inlinePresentationIntent = .stronglyEmphasized }
        out += chunk
        guard let r else { break }
        rest = rest[r.upperBound...]
        bold.toggle()
    }
    return out
}

private func protoAge(_ birth: Date) -> String {
    var cal = Calendar(identifier: .gregorian); cal.timeZone = TimeZone(identifier: "Europe/Paris")!
    return "\(cal.dateComponents([.year], from: birth, to: .now).year ?? 0) ans"
}

private struct RemoteImage: View {
    let url: URL
    var body: some View {
        AsyncImage(url: url) { $0.resizable().scaledToFill() } placeholder: { ProgressView() }
    }
}

// MARK: - Rendu d'un élément serveur (commun aux variantes A et B)

private struct WelcomeElementView: View {
    let element: ProtoWelcomeElement
    @Environment(\.colorScheme) private var scheme
    @ScaledMetric private var iconSize: CGFloat = 24
    @ScaledMetric private var imageSize: CGFloat = 80

    var body: some View {
        let t = ProtoTheme(scheme: scheme)
        switch element {
        case let .text(value, style, icon, url):
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                if let icon {
                    Image(systemName: icon.symbol).frame(width: iconSize).accessibilityHidden(true)
                }
                let text = Text(style.uppercased ? value.uppercased() : value).font(style.font)
                if let url {
                    Link(destination: url) { text.underline() }.tint(.primary)
                } else {
                    text.accessibilityAddTraits(style == .h4 ? .isHeader : [])
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        case let .birthday(date):
            Text(protoAge(date)).font(.body).frame(maxWidth: .infinity, alignment: .leading)
        case let .quote(html):
            Text(protoHTML(html))
                .font(.body).multilineTextAlignment(.center).foregroundStyle(t.onSurface)
                .padding(16).frame(maxWidth: .infinity)
                .background(t.surface)
                .overlay(Rectangle().stroke(t.border, lineWidth: 2))
        case let .keywords(words):
            ProtoFlow(spacing: 10) {
                ForEach(words, id: \.self) { w in
                    Text("#\(w)").font(.body.bold()).foregroundStyle(t.onSurface)
                        .padding(.horizontal, 12).padding(.vertical, 5)
                        .background(t.surface, in: Capsule())
                        .overlay(Capsule().stroke(t.border, lineWidth: 2))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        case let .image(url, description, tint):
            AsyncImage(url: url) { img in
                if tint { img.resizable().renderingMode(.template).scaledToFit().foregroundStyle(.primary) }
                else { img.resizable().scaledToFit() }
            } placeholder: { Color.clear }
            .frame(width: imageSize, height: imageSize)
            .accessibilityLabel(description ?? "")
            .accessibilityHidden(description == nil)
        }
    }
}

/// FlowRow minimal (Layout iOS 16+).
private struct ProtoFlow: Layout {
    var spacing: CGFloat
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        rows(proposal.width ?? .infinity, subviews).size
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (i, p) in rows(bounds.width, subviews).points.enumerated() {
            subviews[i].place(at: CGPoint(x: bounds.minX + p.x, y: bounds.minY + p.y), proposal: .unspecified)
        }
    }
    private func rows(_ width: CGFloat, _ subviews: Subviews) -> (points: [CGPoint], size: CGSize) {
        var points: [CGPoint] = [], x: CGFloat = 0, y: CGFloat = 0, rowH: CGFloat = 0, maxX: CGFloat = 0
        for s in subviews {
            let sz = s.sizeThatFits(.init(width: width, height: nil))
            if x > 0, x + sz.width > width { x = 0; y += rowH + spacing; rowH = 0 }
            points.append(CGPoint(x: x, y: y))
            x += sz.width + spacing; rowH = max(rowH, sz.height); maxX = max(maxX, min(x, width))
        }
        return (points, CGSize(width: maxX, height: y + rowH))
    }
}

// MARK: - Variante A : parité Android (feuille sur image de fond)

struct WelcomeVariantA: View {
    var body: some View {
        ZStack(alignment: .top) {
            Color.clear.frame(height: 250).overlay { RemoteImage(url: protoBackgroundURL) }.clipped()
                .ignoresSafeArea(edges: .top)
                .accessibilityHidden(true)
            ScrollView {
                VStack(spacing: 0) {
                    Spacer().frame(height: 20)
                    // Photo 140 pt (image 128 + anneau fond) qui chevauche une bande de 32 pt au coin haut-droit arrondi.
                    ZStack(alignment: .bottom) {
                        UnevenRoundedRectangle(topTrailingRadius: 32).fill(.background).frame(height: 32)
                        RemoteImage(url: protoProfileURL)
                            .frame(width: 128, height: 128).clipShape(Circle())
                            .padding(6).background(.background, in: Circle())
                            .accessibilityHidden(true)
                            .frame(maxWidth: .infinity, alignment: .leading).padding(.leading, 10)
                    }
                    VStack(spacing: 5) {
                        ForEach(protoWelcome) { WelcomeElementView(element: $0) }
                    }
                    .padding(.horizontal, 10).padding(.top, 5).padding(.bottom, 40)
                    .background(.background)
                }
            }
        }
        .background(.background)
    }
}

// MARK: - Variante B : en-tête étirable iOS

struct WelcomeVariantB: View {
    @ScaledMetric private var photo: CGFloat = 120
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                GeometryReader { g in
                    let pull = max(0, g.frame(in: .scrollView).minY)
                    RemoteImage(url: protoBackgroundURL)
                        .frame(width: g.size.width, height: 220 + pull).clipped()
                        .offset(y: -pull)
                }
                .frame(height: 220)
                .accessibilityHidden(true)
                RemoteImage(url: protoProfileURL)
                    .frame(width: photo, height: photo).clipShape(Circle())
                    .overlay(Circle().stroke(.background, lineWidth: 5))
                    .shadow(radius: 4)
                    .padding(.top, -photo / 2)
                    .accessibilityHidden(true)
                VStack(spacing: 12) {
                    ForEach(protoWelcome) { WelcomeElementView(element: $0) }
                }
                .padding(20)
            }
        }
        .ignoresSafeArea(edges: .top)
    }
}

// MARK: - Variante C : List native

struct WelcomeVariantC: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric private var photo: CGFloat = 72
    var body: some View {
        List {
            Section {
                let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading)) : AnyLayout(HStackLayout(spacing: 14))
                layout {
                    RemoteImage(url: protoProfileURL).frame(width: photo, height: photo).clipShape(Circle())
                        .accessibilityHidden(true)
                    VStack(alignment: .leading) {
                        WelcomeElementView(element: protoWelcome[0])
                        WelcomeElementView(element: protoWelcome[1])
                    }
                }
                .listRowBackground(ProtoTheme(scheme: scheme).surface.opacity(0.35))
            }
            Section {
                ForEach(protoWelcome.dropFirst(2)) { WelcomeElementView(element: $0) }
            }
        }
        #if os(iOS)
        .listStyle(.insetGrouped)
        #endif
    }
}

// MARK: - Table de typographie (pour juger la correspondance)

struct WelcomeTypographyTable: View {
    var body: some View {
        List(ProtoTypography.allCases, id: \.self) { s in
            Text(s.uppercased ? "\(s)".uppercased() : "\(s)").font(s.font)
        }
    }
}

// MARK: - Switcher flottant (prototype seulement)

struct WelcomePrototypeSwitcher: View {
    @AppStorage("proto.welcome.variant") private var variant = 0
    private let names = ["A (parité Android)", "B (en-tête étirable)", "C (List iOS)", "Typo"]
    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch variant {
                case 1: WelcomeVariantB()
                case 2: WelcomeVariantC()
                case 3: WelcomeTypographyTable()
                default: WelcomeVariantA()
                }
            }
            HStack(spacing: 16) {
                Button { variant = (variant + names.count - 1) % names.count } label: { Image(systemName: "chevron.left") }
                Text(names[variant]).font(.footnote.monospaced())
                Button { variant = (variant + 1) % names.count } label: { Image(systemName: "chevron.right") }
            }
            .dynamicTypeSize(.large)
            .padding(.horizontal, 16).padding(.vertical, 10)
            .background(.black.opacity(0.85), in: Capsule())
            .foregroundStyle(.white)
            .padding(.bottom, 8)
        }
    }
}

#Preview("A clair") { WelcomeVariantA() }
#Preview("A sombre") { WelcomeVariantA().preferredColorScheme(.dark) }
#Preview("A 200 %") { WelcomeVariantA().dynamicTypeSize(.accessibility3) }
#Preview("B clair") { WelcomeVariantB() }
#Preview("B sombre") { WelcomeVariantB().preferredColorScheme(.dark) }
#Preview("B 200 %") { WelcomeVariantB().dynamicTypeSize(.accessibility3) }
#Preview("C clair") { WelcomeVariantC() }
#Preview("C sombre") { WelcomeVariantC().preferredColorScheme(.dark) }
#Preview("C 200 %") { WelcomeVariantC().dynamicTypeSize(.accessibility3) }
#Preview("Typo") { WelcomeTypographyTable() }
