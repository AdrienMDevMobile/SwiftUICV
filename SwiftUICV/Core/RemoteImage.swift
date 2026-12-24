import SwiftUI
import UIKit

/// Le cadre est fixé par l'appelant ; spinner et placeholder le remplissent comme l'image.
struct RemoteImage: View {
    private enum Phase {
        case loading
        case failure
        case success(UIImage)
    }

    let url: URL
    /// `nil` = image ignorée par VoiceOver.
    var description: String?
    /// `.template` = image teintée par le `foregroundStyle` de l'appelant.
    var renderingMode = Image.TemplateRenderingMode.original
    /// `.fill` déborde du cadre : l'appelant découpe.
    var contentMode = ContentMode.fit
    @Environment(\.loadImage) private var loadImage
    @State private var phase = Phase.loading

    var body: some View {
        Group {
            switch phase {
            case .loading:
                ProgressView()
                    .accessibilityHidden(true)
            case .failure:
                Image(systemName: "photo")
                    .accessibilityHidden(true)
            case .success(let image):
                Image(uiImage: image)
                    .renderingMode(renderingMode)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
                    .accessibilityLabel(description ?? "")
                    .accessibilityHidden(description == nil)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // Relancée à chaque réapparition : une image en échec est alors redemandée.
        .task {
            if case .success = phase { return }
            phase = .loading
            do {
                phase = .success(try await loadImage(url))
            } catch {
                if !Task.isCancelled { phase = .failure }
            }
        }
    }
}

#if DEBUG
private struct RemoteImagePreview: View {
    @ScaledMetric private var size: CGFloat = 40

    var body: some View {
        HStack(spacing: 24) {
            RemoteImage(url: URL(filePath: "/image.png"))
                .environment(\.loadImage, UITestScenario.grayImage)
                .frame(width: size, height: size)
            RemoteImage(url: URL(filePath: "/image.png"))
                .environment(\.loadImage) { _ in throw URLError(.notConnectedToInternet) }
                .frame(width: size, height: size)
            RemoteImage(url: URL(filePath: "/image.png"))
                .environment(\.loadImage) { _ in
                    try await Task.sleep(for: .seconds(3600))
                    return UIImage()
                }
                .frame(width: size, height: size)
        }
    }
}

#Preview("Clair") {
    RemoteImagePreview()
}

#Preview("Sombre") {
    RemoteImagePreview().preferredColorScheme(.dark)
}

#Preview("AX3") {
    RemoteImagePreview().dynamicTypeSize(.accessibility3)
}
#endif
