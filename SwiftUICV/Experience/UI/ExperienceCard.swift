import SwiftUI

struct ExperienceCard: View {
    let experience: Experience
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric private var logoSize: CGFloat = 40

    var body: some View {
        let headerLayout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))
        let headerContent = experience.isProfessional ? Color.onProfessionalHeader : .onPersonalHeader
        VStack(spacing: 0) {
            headerLayout {
                RemoteImage(url: experience.logoURL, renderingMode: .template)
                    .frame(width: logoSize, height: logoSize)
                Text(experience.name)
                    .font(.title3.bold())
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                    .frame(maxWidth: .infinity)
            }
            .padding(12)
            .foregroundStyle(headerContent)
            // Le spinner prend la teinte de l'app, illisible sur le bandeau.
            .tint(headerContent)
            .background(experience.isProfessional ? Color.professionalHeader : .personalHeader)
            VStack(alignment: .leading, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(experience.period.datesText)
                    Text(experience.period.durationText)
                    if let employer = experience.employer {
                        Text(employer)
                    }
                }
                .bold()
                .accessibilityElement(children: .combine)
                ForEach(Array(experience.informations.enumerated()), id: \.offset) { _, information in
                    Text(AttributedString(lightHTML: information))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
        }
        .background(Color.screenBackground)
        .clipShape(.rect(cornerRadius: 20))
        .shadow(radius: experience.isProfessional ? 6 : 2)
    }
}

#if DEBUG
private struct ExperienceCardPreview: View {
    var body: some View {
        LoadableView(load: FakeExperienceRepository(scenario: .content).experiences) { experiences in
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(Array(experiences.enumerated()), id: \.offset) { _, experience in
                        ExperienceCard(experience: experience)
                    }
                }
                .padding(12)
            }
        }
        .environment(\.loadImage, UITestScenario.grayImage)
    }
}

#Preview("Clair") {
    ExperienceCardPreview()
}

#Preview("Sombre") {
    ExperienceCardPreview().preferredColorScheme(.dark)
}

#Preview("AX3") {
    ExperienceCardPreview().dynamicTypeSize(.accessibility3)
}
#endif
