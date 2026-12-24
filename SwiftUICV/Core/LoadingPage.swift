import SwiftUI

struct LoadingPage: View {
    var body: some View {
        ProgressView()
            .accessibilityLabel(Text(.loading))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview("Clair") {
    LoadingPage()
}

#Preview("Sombre") {
    LoadingPage().preferredColorScheme(.dark)
}

#Preview("AX3") {
    LoadingPage().dynamicTypeSize(.accessibility3)
}
