import SwiftUI

struct QuoteCard: View {
    let quote: Quote
    let isImageLeading: Bool
    private let horizontalMargin: CGFloat = 12
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric private var height: CGFloat = 200
    @ScaledMetric(relativeTo: .title2) private var textSize: CGFloat = 24
    @ScaledMetric(relativeTo: .caption) private var authorSize: CGFloat = 12

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: 0) {
                    image
                        .frame(height: 140)
                        .clipped()
                    text
                }
            } else {
                HStack(spacing: 0) {
                    if isImageLeading { sideImage }
                    text
                    if !isImageLeading { sideImage }
                }
                .frame(height: height)
            }
        }
        .foregroundStyle(Color.onQuoteBackground)
        // Le spinner prend la teinte de l'app, illisible sur ce fond en clair.
        .tint(.onQuoteBackground)
        .background(Color.quoteBackground)
        .clipShape(.rect(cornerRadius: 20))
        .padding(.horizontal, horizontalMargin)
    }

    /// En overlay : une image `.fill` ne doit pas agrandir la carte.
    private var image: some View {
        Color.clear.overlay {
            RemoteImage(url: quote.imageURL, contentMode: .fill)
        }
    }

    private var sideImage: some View {
        image
            // Un tiers de la carte, marges latérales déduites.
            .containerRelativeFrame(.horizontal) { width, _ in (width - 2 * horizontalMargin) / 3 }
            .clipped()
    }

    private var text: some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        return VStack(alignment: .leading, spacing: 4) {
            quotationMark("quote.opening")
            Text(quote.text)
                .font(.system(size: textSize))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(isLarge ? 1 : 0.5)
                .frame(maxWidth: .infinity, maxHeight: isLarge ? nil : .infinity)
            HStack(alignment: .bottom) {
                Text(quote.author)
                    .font(.system(size: authorSize))
                    .multilineTextAlignment(.trailing)
                    .accessibilityLabel(Text(.quoteAccessibilityAuthor(quote.author)))
                    .frame(maxWidth: .infinity, alignment: .trailing)
                quotationMark("quote.closing")
            }
        }
        .padding(12)
        .accessibilityElement(children: .combine)
    }

    private func quotationMark(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .foregroundStyle(.gray)
            .accessibilityHidden(true)
    }
}

#if DEBUG
private struct QuoteCardPreview: View {
    var body: some View {
        LoadableView(load: FakeOtherRepository(scenario: .content).other) { other in
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(Array(other.quotes.enumerated()), id: \.offset) { index, quote in
                        QuoteCard(quote: quote, isImageLeading: !index.isMultiple(of: 2))
                            .containerRelativeFrame(.horizontal)
                    }
                }
            }
        }
        .environment(\.loadImage, UITestScenario.grayImage)
    }
}

#Preview("Clair") {
    QuoteCardPreview()
}

#Preview("Sombre") {
    QuoteCardPreview().preferredColorScheme(.dark)
}

#Preview("AX3") {
    QuoteCardPreview().dynamicTypeSize(.accessibility3)
}
#endif
