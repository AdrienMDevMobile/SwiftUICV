import SwiftUI

/// Les trois états d'un écran : Chargement, Erreur, Contenu.
struct LoadableView<Value, Content: View>: View {
    private enum Phase {
        case loading
        case error
        case content(Value)
    }

    let load: () async throws -> Value
    @ViewBuilder let content: (Value) -> Content
    @State private var phase = Phase.loading

    var body: some View {
        Group {
            switch phase {
            case .loading:
                LoadingPage().task {
                    do {
                        phase = .content(try await load())
                    } catch {
                        // Changer d'onglet annule la tâche : rester en chargement, il reprendra au retour.
                        if !Task.isCancelled { phase = .error }
                    }
                }
            case .error:
                ErrorPage()
            case .content(let value):
                content(value)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.screenBackground)
    }
}
