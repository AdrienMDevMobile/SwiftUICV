import Accessibility
import SwiftUI

struct ErrorPage: View {
    var body: some View {
        ContentUnavailableView {
            Label {
                Text(.errorPage)
            } icon: {
                Image(systemName: "wifi.slash")
            }
        }
        .onAppear {
            var message = AttributedString(localized: .errorPage)
            // Sans quoi la lecture de l'écran qui s'ouvre coupe l'annonce.
            message.accessibilitySpeechAnnouncementPriority = .high
            AccessibilityNotification.Announcement(message).post()
        }
    }
}

#Preview("Clair") {
    ErrorPage()
}

#Preview("Sombre") {
    ErrorPage().preferredColorScheme(.dark)
}

#Preview("AX3") {
    ErrorPage().dynamicTypeSize(.accessibility3)
}
