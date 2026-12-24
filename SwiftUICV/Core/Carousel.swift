import SwiftUI

/// Une carte par page, toutes à la hauteur de la plus haute. À poser sur toute la largeur de l'écran.
struct Carousel<Card: View>: View {
    let count: Int
    @ViewBuilder let card: (Int) -> Card
    @State private var page: Int? = 0

    var body: some View {
        VStack(spacing: 0) {
            // Copies invisibles : elles donnent leur hauteur au ScrollView, qui n'en a pas à lui.
            // Mesurer les cartes dans un `@State` ferait boucler le layout.
            ZStack { cards }
                .hidden()
                // Pour ne pas télécharger deux fois les images.
                .environment(\.loadImage) { _ in throw CancellationError() }
                .overlay {
                    ScrollView(.horizontal) {
                        HStack(spacing: 0) { cards }
                            .scrollTargetLayout()
                    }
                    .scrollTargetBehavior(.paging)
                    .scrollIndicators(.hidden)
                    .scrollPosition(id: $page)
                }
            PageControl(count: count, page: $page)
        }
    }

    private var cards: some View {
        ForEach(0..<count, id: \.self) { index in
            card(index)
                .containerRelativeFrame(.horizontal)
        }
    }
}

#if DEBUG
private struct CarouselPreview: View {
    var body: some View {
        ScrollView {
            Carousel(count: 3) { index in
                Text(String(repeating: "Lorem ipsum ", count: 4 * (index + 1)))
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.surface)
                    .padding(.horizontal, 12)
            }
        }
    }
}

#Preview("Clair") {
    CarouselPreview()
}

#Preview("Sombre") {
    CarouselPreview().preferredColorScheme(.dark)
}

#Preview("AX3") {
    CarouselPreview().dynamicTypeSize(.accessibility3)
}
#endif
