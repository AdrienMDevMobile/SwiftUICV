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
#Preview("Clair") {
    ExperienceScreen(repository: FakeExperienceRepository(scenario: .content))
}

#Preview("Sombre") {
    ExperienceScreen(repository: FakeExperienceRepository(scenario: .content)).preferredColorScheme(.dark)
}

#Preview("AX3") {
    ExperienceScreen(repository: FakeExperienceRepository(scenario: .content)).dynamicTypeSize(.accessibility3)
}
#endif
