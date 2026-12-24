import SwiftUI

struct HobbyRow: View {
    let hobbies: [Hobby]

    var body: some View {
        ScrollView(.horizontal) {
            // Pas de `LazyHStack` : la rangée prendrait la hauteur des seules cartes visibles.
            HStack(alignment: .top, spacing: 12) {
                ForEach(Array(hobbies.enumerated()), id: \.offset) { _, hobby in
                    VStack(spacing: 4) {
                        RemoteImage(url: hobby.pictureURL, contentMode: .fill)
                            .frame(width: 200, height: 200)
                            .clipped()
                        Text(hobby.name)
                            .bold()
                        Text(hobby.category)
                    }
                    .multilineTextAlignment(.center)
                    .frame(width: 200)
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.horizontal, 12)
        }
        .scrollIndicators(.hidden)
    }
}

#if DEBUG
private struct HobbyRowPreview: View {
    var body: some View {
        LoadableView(load: FakeOtherRepository(scenario: .content).other) { other in
            ScrollView {
                HobbyRow(hobbies: other.hobbies)
            }
        }
        .environment(\.loadImage, UITestScenario.grayImage)
    }
}

#Preview("Clair") {
    HobbyRowPreview()
}

#Preview("Sombre") {
    HobbyRowPreview().preferredColorScheme(.dark)
}

#Preview("AX3") {
    HobbyRowPreview().dynamicTypeSize(.accessibility3)
}
#endif
