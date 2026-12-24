import SwiftUI

struct SkillsScreen: View {
    let repository: any SkillsRepository
    /// Positions des compétences dépliées : dans l'écran, car une carte perd son état en défilant.
    @State private var expanded: Set<Int> = []

    var body: some View {
        LoadableView(load: repository.skills) { skills in
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(Array(skills.enumerated()), id: \.offset) { index, skill in
                        SkillCard(skill: skill, isExpanded: Binding(
                            get: { expanded.contains(index) },
                            set: { isExpanded in
                                if isExpanded { expanded.insert(index) } else { expanded.remove(index) }
                            }
                        ))
                    }
                }
                .padding(12)
            }
        }
    }
}

#if DEBUG
#Preview("Clair") {
    SkillsScreen(repository: FakeSkillsRepository(scenario: .content))
}

#Preview("Sombre") {
    SkillsScreen(repository: FakeSkillsRepository(scenario: .content)).preferredColorScheme(.dark)
}

#Preview("AX3") {
    SkillsScreen(repository: FakeSkillsRepository(scenario: .content)).dynamicTypeSize(.accessibility3)
}
#endif
