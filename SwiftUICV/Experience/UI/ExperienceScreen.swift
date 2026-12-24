import SwiftUI

struct ExperienceScreen: View {
    let repository: any ExperienceRepository

    var body: some View {
        LoadableView(load: repository.experiences) { experiences in
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(Array(experiences.enumerated()), id: \.offset) { _, experience in
                        ExperienceCard(experience: experience)
                    }
                }
                .padding(12)
            }
        }
    }
}

#if DEBUG
private struct ExperienceScreenPreview: View {
    var body: some View {
        ExperienceScreen(repository: FakeExperienceRepository(scenario: .content))
            .environment(\.loadImage, UITestScenario.grayImage)
    }
}

#Preview("Clair") {
    ExperienceScreenPreview()
}

#Preview("Sombre") {
    ExperienceScreenPreview().preferredColorScheme(.dark)
}

#Preview("AX3") {
    ExperienceScreenPreview().dynamicTypeSize(.accessibility3)
}
#endif
