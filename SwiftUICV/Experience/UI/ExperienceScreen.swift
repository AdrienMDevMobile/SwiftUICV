import SwiftUI

struct ExperienceScreen: View {
    let repository: any ExperienceRepository

    var body: some View {
        LoadableView(load: repository.experiences) { experiences in
            List(Array(experiences.enumerated()), id: \.offset) { _, experience in
                VStack(alignment: .leading) {
                    Text(experience.name).font(.headline)
                    if let employer = experience.employer {
                        Text(employer)
                    }
                }
                .accessibilityElement(children: .combine)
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
