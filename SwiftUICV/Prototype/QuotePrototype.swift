// PROTOTYPE — jetable, branche `prototype/quote-carousel`, ne jamais merger.
// Question : la carte de citation + carrousel décidés dans « Parité écran par écran » tiennent-ils
// sur les vraies citations de /fr/others/others.json, en clair, sombre, standard et tailles d'accessibilité ?
// La barre flottante change : variante, taille de texte, clair/sombre, minimumScaleFactor.
// A = la décision telle quelle (hauteur 200 pt scalée + réduction ; aux tailles d'accessibilité la carte suit
//     son contenu, image à côté, carrousel calé sur la plus haute citation).
// B = comme A, mais aux tailles d'accessibilité l'image passe au-dessus du texte.
// C = comme A, mais aux tailles d'accessibilité plus de carrousel : cartes empilées verticalement.

import SwiftUI

// MARK: - Données en dur (extrait de /fr/others/others.json, texte non retouché)

struct ProtoQuote: Identifiable {
    let text: String, author: String, imageURL: URL
    var id: String { author }
}

private let r2 = "https://pub-fba7df2a6bea4ada805f19cb1dc2292b.r2.dev/fr/others/"
let protoQuotes: [ProtoQuote] = { let all: [ProtoQuote] = [
    .init(text: "Intelligence is the ability to adapt to change.", author: "Stephen Hawking",
          imageURL: URL(string: r2 + "quote_stephen_hawing.png")!),
    .init(text: "I've lived through some terrible things in my life, some of which actually happened.", author: "Mark Twain",
          imageURL: URL(string: r2 + "quote_mark_twain.jpg")!),
    .init(text: " Become a better person and be sure to know who you are, before meeting someone new and hoping that person knows who you are",
          author: "Gabriel Garcia Marquez", imageURL: URL(string: r2 + "quote_gabriel_garcia.jpg")!),
]
    // launch arg -proto.quote.first N : met la citation N en tête (scrollPosition initial non appliqué au premier affichage)
    let n = UserDefaults.standard.integer(forKey: "proto.quote.first") % all.count
    return Array(all[n...] + all[..<n])
}()

// MARK: - Thème (Theme.kt Android : quoteBackground Black / DarkGray, onQuoteBackground White)

private extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}

private struct QuoteTheme {
    let scheme: ColorScheme
    var background: Color { scheme == .dark ? Color(hex: 0x444444) : .black }
    var accent: Color { scheme == .dark ? Color(hex: 0xADE350) : Color(hex: 0x284E11) }
}

// MARK: - Carte

enum QuoteVariant: Int, CaseIterable { case a, b, c
    var name: String { ["A (décision)", "B (image dessus)", "C (pile verticale)"][rawValue] }
}

private struct QuoteCard: View {
    let quote: ProtoQuote
    let index: Int
    let variant: QuoteVariant
    let minScale: Double
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric private var height: CGFloat = 200

    private var imageOnTop: Bool { variant == .b && typeSize.isAccessibilitySize }

    var body: some View {
        let shrink = !typeSize.isAccessibilitySize
        let text = QuoteTextBlock(quote: quote, shrink: shrink, minScale: minScale)
            .frame(maxWidth: .infinity)
            .frame(height: shrink ? height : nil)
        let image = AsyncImage(url: quote.imageURL) { $0.resizable().scaledToFill() } placeholder: { ProgressView().tint(.white) }
            .accessibilityHidden(true)
        let imageLeading = index % 2 == 1 // Android : position paire = texte à gauche

        Group {
            if imageOnTop {
                VStack(spacing: 0) {
                    image.frame(height: 140).frame(maxWidth: .infinity).clipped()
                    text
                }
            } else {
                // Le texte fixe la hauteur ; l'image occupe 1/3 de la largeur (weight 1f / 2f Android) derrière lui.
                // Pas de mesure en @State (onGeometryChange → boucle de layout) : largeur relative au conteneur.
                let third = Color.clear.frame(height: 0).containerRelativeFrame(.horizontal) { w, _ in (w - 20) / 3 }
                HStack(spacing: 0) {
                    if imageLeading { third }
                    text
                    if !imageLeading { third }
                }
                .background(alignment: imageLeading ? .leading : .trailing) {
                    Color.clear.containerRelativeFrame(.horizontal) { w, _ in (w - 20) / 3 }
                        .overlay { image }.clipped()
                }
            }
        }
        .background(QuoteTheme(scheme: scheme).background)
        .clipShape(RoundedRectangle(cornerRadius: 25))
        .shadow(radius: 5)
        .padding(10)
    }
}

private struct QuoteTextBlock: View {
    let quote: ProtoQuote
    let shrink: Bool
    let minScale: Double
    // Font.system(size:relativeTo:) n'existe pas (seulement .custom) : taille scalée via @ScaledMetric.
    @ScaledMetric(relativeTo: .title2) private var quoteSize: CGFloat = 24
    @ScaledMetric(relativeTo: .caption) private var authorSize: CGFloat = 12
    var body: some View {
        VStack(spacing: 4) {
            Text(quote.text)
                .font(.system(size: quoteSize))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(shrink ? minScale : 1)
                .frame(maxHeight: shrink ? .infinity : nil)
            Text(quote.author)
                .font(.system(size: authorSize))
                .frame(maxWidth: .infinity, alignment: .trailing)
                .accessibilityLabel("Par \(quote.author)") // strings.xml : quote_accessibility_author
        }
        .foregroundStyle(.white)
        .padding(16)
        .background(alignment: .topLeading) { mark("quote.opening") }
        .overlay(alignment: .bottomTrailing) { mark("quote.closing") }
        .accessibilityElement(children: .combine)
    }
    private func mark(_ symbol: String) -> some View {
        Image(systemName: symbol).font(.system(size: 28)).foregroundStyle(.gray).padding(4).accessibilityHidden(true)
    }
}

// MARK: - Carrousel

private struct QuoteCarousel: View {
    let variant: QuoteVariant
    let minScale: Double
    @Binding var page: Int?
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if variant == .c && typeSize.isAccessibilitySize {
            VStack(spacing: 0) {
                ForEach(Array(protoQuotes.enumerated()), id: \.offset) { i, q in
                    QuoteCard(quote: q, index: i, variant: variant, minScale: minScale).containerRelativeFrame(.horizontal)
                }
            }
        } else {
            VStack(spacing: 8) {
                // Hauteur calée sur la citation la plus haute : toutes superposées, invisibles ;
                // le ScrollView en overlay reçoit cette hauteur (dans le ZStack il n'en avait aucune → boucle de layout).
                ZStack {
                    ForEach(Array(protoQuotes.enumerated()), id: \.offset) { i, q in
                        // containerRelativeFrame obligatoire : sans lui, les containerRelativeFrame internes à la carte
                        // se résolvent sur le ScrollView vertical et bouclent (constaté au prototype).
                        QuoteCard(quote: q, index: i, variant: variant, minScale: minScale).containerRelativeFrame(.horizontal).hidden()
                    }
                }
                .accessibilityHidden(true)
                .overlay {
                    ScrollView(.horizontal) {
                        HStack(spacing: 0) {
                            ForEach(Array(protoQuotes.enumerated()), id: \.offset) { i, q in
                                QuoteCard(quote: q, index: i, variant: variant, minScale: minScale)
                                    .frame(maxHeight: .infinity, alignment: .top)
                                    .containerRelativeFrame(.horizontal)
                                    .id(i)
                                    .accessibilityAdjustableAction { dir in
                                        let cur = page ?? 0
                                        withAnimation { page = dir == .increment ? min(cur + 1, protoQuotes.count - 1) : max(cur - 1, 0) }
                                    }
                            }
                        }
                        .scrollTargetLayout()
                    }
                    .scrollTargetBehavior(.paging)
                    .scrollIndicators(.hidden)
                    .scrollPosition(id: $page)
                }
                HStack(spacing: 8) {
                    ForEach(protoQuotes.indices, id: \.self) { i in
                        Circle().fill(i == (page ?? 0) ? QuoteTheme(scheme: scheme).accent : .gray.opacity(0.4))
                            .frame(width: 8, height: 8)
                    }
                }
                .accessibilityHidden(true)
            }
        }
    }
}

// MARK: - Écran hôte + switcher flottant (prototype seulement)

struct QuotePrototypeSwitcher: View {
    @AppStorage("proto.quote.variant") private var variant = 0
    @AppStorage("proto.quote.size") private var sizeIndex = 0
    @AppStorage("proto.quote.dark") private var dark = false
    @AppStorage("proto.quote.minScale") private var minScale = 0.5
    @State private var page: Int? = UserDefaults.standard.integer(forKey: "proto.quote.page") // launch arg pour ouvrir sur une page
    private let sizes: [(String, DynamicTypeSize)] = [
        ("L (défaut)", .large), ("XXXL", .xxxLarge), ("AX1", .accessibility1), ("AX3 ≈200 %", .accessibility3), ("AX5", .accessibility5),
    ]
    private var v: QuoteVariant { QuoteVariant(rawValue: variant) ?? .a }

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Études").font(.title2.bold()).padding(.horizontal)
                    Text("(contenu Études…)").foregroundStyle(.secondary).padding(.horizontal)
                    Text("Mes citations favorites").font(.title2.bold()).padding(.horizontal)
                    QuoteCarousel(variant: v, minScale: minScale, page: $page)
                    Text("Loisirs").font(.title2.bold()).padding(.horizontal)
                    Text("(contenu Loisirs…)").foregroundStyle(.secondary).padding(.horizontal)
                }
                .padding(.vertical)
                .padding(.bottom, 160)
            }
            .dynamicTypeSize(sizes[sizeIndex].1)
            .preferredColorScheme(dark ? .dark : .light)

            VStack(spacing: 8) {
                Text("\(v.name) · \(sizes[sizeIndex].0) · minScale \(minScale, specifier: "%.1f") · page \((page ?? 0) + 1)/\(protoQuotes.count)")
                    .font(.caption2.monospaced())
                HStack(spacing: 14) {
                    Button("Variante") { variant = (variant + 1) % QuoteVariant.allCases.count }
                    Button("Taille") { sizeIndex = (sizeIndex + 1) % sizes.count }
                    Button(dark ? "Clair" : "Sombre") { dark.toggle() }
                    Button("Réduc.") { minScale = minScale >= 0.7 ? 0.3 : minScale + 0.2 }
                }
                .font(.footnote.bold())
            }
            .dynamicTypeSize(.large)
            .padding(.horizontal, 16).padding(.vertical, 10)
            .background(.black.opacity(0.85), in: RoundedRectangle(cornerRadius: 16))
            .foregroundStyle(.white)
            .padding(.bottom, 8)
        }
    }
}

#Preview("Switcher") { QuotePrototypeSwitcher() }
