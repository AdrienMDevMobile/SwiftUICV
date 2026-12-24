import SwiftUI

struct SkillBar: View {
    let skillName: String
    let targetValue: Float
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isFilled = false

    var body: some View {
        // Calcul en `Float`, comme sur Android, pour tronquer au même entier.
        let percentage = "\(Int(targetValue * 100))%"
        HStack(spacing: 12) {
            SkillSegments(progress: 1)
                .fill(color.opacity(0.25))
                .overlay {
                    SkillSegments(progress: isFilled || reduceMotion ? CGFloat(targetValue) : 0)
                        .fill(color)
                }
                .clipShape(.rect(cornerRadius: 10))
                .frame(height: 20)
            Text(percentage)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(.skillBarDescription(percentage, skillName)))
        .onAppear {
            withAnimation(.easeOut(duration: 1)) { isFilled = true }
        }
    }

    private var color: Color {
        switch targetValue {
        case 0.8...: .skillHigh
        case 0.6...: .skillMedium
        default: .skillLow
        }
    }
}

private nonisolated struct SkillSegments: Shape {
    private static let count = 8
    private static let gap: CGFloat = 8

    /// De 0 à 1.
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let width = (rect.width - Self.gap * CGFloat(Self.count - 1)) / CGFloat(Self.count)
        return Path { path in
            for index in 0..<Self.count {
                let filled = min(max(progress * CGFloat(Self.count) - CGFloat(index), 0), 1)
                path.addRect(CGRect(
                    x: rect.minX + CGFloat(index) * (width + Self.gap), y: rect.minY,
                    width: width * filled, height: rect.height
                ))
            }
        }
    }
}
