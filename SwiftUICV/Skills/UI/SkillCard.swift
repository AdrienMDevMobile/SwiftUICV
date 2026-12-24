import SwiftUI

struct SkillCard: View {
    let skill: Skill
    @Binding var isExpanded: Bool
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(spacing: 0) {
            Text(skill.name)
                .font(.title3)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(Color.surface)
            VStack(alignment: .leading, spacing: 8) {
                switch skill.detail {
                case .percentage(let targetValue):
                    SkillBar(skillName: skill.name, targetValue: targetValue)
                case .subSkills(let first, let second):
                    let isStacked = dynamicTypeSize.isAccessibilitySize
                    let layout = isStacked
                        ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                        : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
                    layout {
                        Text(first)
                        Text(second)
                            .multilineTextAlignment(isStacked ? .leading : .trailing)
                            .frame(maxWidth: .infinity, alignment: isStacked ? .leading : .trailing)
                    }
                    .accessibilityElement(children: .combine)
                }
                DisclosureGroup(isExpanded: $isExpanded) {
                    Text(AttributedString(lightHTML: skill.explanation))
                        .frame(maxWidth: .infinity, alignment: .leading)
                } label: {
                    Text(.showMore)
                        .multilineTextAlignment(.leading)
                        .frame(minHeight: 44)
                        .accessibilityLabel(Text(.buttonShowMoreDescription(skill.name)))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
        }
        .background(Color.screenBackground)
        .clipShape(.rect(cornerRadius: 20))
        .shadow(radius: 2)
    }
}

#if DEBUG
private struct SkillCardPreview: View {
    var body: some View {
        LoadableView(load: FakeSkillsRepository(scenario: .content).skills) { skills in
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(Array(skills.enumerated()), id: \.offset) { _, skill in
                        SkillCard(skill: skill, isExpanded: .constant(true))
                    }
                }
                .padding(12)
            }
        }
    }
}

#Preview("Clair") {
    SkillCardPreview()
}

#Preview("Sombre") {
    SkillCardPreview().preferredColorScheme(.dark)
}

#Preview("AX3") {
    SkillCardPreview().dynamicTypeSize(.accessibility3)
}
#endif
