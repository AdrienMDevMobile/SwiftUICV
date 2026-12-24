import SwiftUI

struct StudyCard: View {
    let study: Study
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(spacing: 12)) : AnyLayout(HStackLayout(spacing: 12))
        layout {
            RemoteImage(url: study.logoURL)
                .frame(width: 80, height: 80)
            VStack(alignment: .leading, spacing: 10) {
                Text(study.name)
                Text(study.diploma)
                Text(study.period.datesText)
            }
            .font(study.name.count > 10 ? .subheadline : .body)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 150, maxHeight: .infinity)
        .background(alignment: .trailing) {
            if !isLarge {
                RemoteImage(url: study.logoURL)
                    .frame(width: 150)
                    // 50 % sur Android : en sombre, un logo clair laisserait le texte sous 4,5:1 au-delà de 42 %.
                    .opacity(0.4)
            }
        }
        .background(Color.screenBackground)
        .clipShape(.rect(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20).strokeBorder(Color.border)
        }
        .padding(.horizontal, 12)
    }
}

#if DEBUG
private struct StudyCardPreview: View {
    var body: some View {
        LoadableView(load: FakeOtherRepository(scenario: .content).other) { other in
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(Array(other.studies.enumerated()), id: \.offset) { _, study in
                        StudyCard(study: study)
                    }
                }
            }
        }
        .environment(\.loadImage, UITestScenario.grayImage)
    }
}

#Preview("Clair") {
    StudyCardPreview()
}

#Preview("Sombre") {
    StudyCardPreview().preferredColorScheme(.dark)
}

#Preview("AX3") {
    StudyCardPreview().dynamicTypeSize(.accessibility3)
}
#endif
