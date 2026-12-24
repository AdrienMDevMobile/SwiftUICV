import SwiftUI

struct WelcomeScreen: View {
    let repository: any WelcomeRepository

    var body: some View {
        LoadableView(load: repository.welcome) { welcome in
            ZStack(alignment: .top) {
                Color.clear
                    .frame(height: 250)
                    .overlay { RemoteImage(url: welcome.backgroundPictureURL, contentMode: .fill) }
                    .clipped()
                    .ignoresSafeArea(edges: .top)
                ScrollView {
                    VStack(spacing: 0) {
                        // La photo chevauche le haut de la feuille.
                        ZStack(alignment: .bottomLeading) {
                            UnevenRoundedRectangle(topTrailingRadius: 32)
                                .fill(Color.screenBackground)
                                .frame(height: 32)
                            RemoteImage(url: welcome.profilePictureURL, contentMode: .fill)
                                .frame(width: 128, height: 128)
                                .clipShape(.circle)
                                .padding(6)
                                .background(Color.screenBackground, in: .circle)
                                .padding(.leading, 10)
                        }
                        .padding(.top, 20)
                        VStack(alignment: .leading, spacing: 5) {
                            ForEach(Array(welcome.elements.enumerated()), id: \.offset) { _, element in
                                WelcomeElementView(element: element)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.screenBackground)
                    }
                }
            }
        }
    }
}

#if DEBUG
private struct WelcomeScreenPreview: View {
    var body: some View {
        WelcomeScreen(repository: FakeWelcomeRepository(scenario: .content))
            .environment(\.loadImage, UITestScenario.grayImage)
    }
}

#Preview("Clair") {
    WelcomeScreenPreview()
}

#Preview("Sombre") {
    WelcomeScreenPreview().preferredColorScheme(.dark)
}

#Preview("AX3") {
    WelcomeScreenPreview().dynamicTypeSize(.accessibility3)
}
#endif
