import SwiftUI

struct OtherScreen: View {
    let repository: any OtherRepository

    var body: some View {
        LoadableView(load: repository.other) { other in
            ScrollView {
                VStack(spacing: 24) {
                    if !other.studies.isEmpty {
                        section(.titleDiplomas) {
                            Carousel(count: other.studies.count) { StudyCard(study: other.studies[$0]) }
                        }
                    }
                    if !other.hobbies.isEmpty {
                        section(.titleHobbies) {
                            HobbyRow(hobbies: other.hobbies)
                        }
                    }
                    if !other.gratitudes.isEmpty {
                        section(.titleGratitude) {
                            ForEach(Array(other.gratitudes.enumerated()), id: \.offset) { _, gratitude in
                                Text(gratitude)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 12)
                            }
                        }
                    }
                    Text(.version(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""))
                        .font(.subheadline)
                    Signature()
                }
                .padding(.vertical, 12)
            }
        }
    }

    private func section(_ title: LocalizedStringResource, @ViewBuilder content: () -> some View) -> some View {
        VStack(spacing: 8) {
            Text(title)
                .bold()
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
            content()
        }
    }
}

#if DEBUG
private struct OtherScreenPreview: View {
    var body: some View {
        OtherScreen(repository: FakeOtherRepository(scenario: .content))
            .environment(\.loadImage, UITestScenario.grayImage)
    }
}

#Preview("Clair") {
    OtherScreenPreview()
}

#Preview("Sombre") {
    OtherScreenPreview().preferredColorScheme(.dark)
}

#Preview("AX3") {
    OtherScreenPreview().dynamicTypeSize(.accessibility3)
}
#endif
