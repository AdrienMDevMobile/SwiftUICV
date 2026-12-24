import Foundation

extension AttributedString {
    /// HTML léger du serveur : seulement `<b>` et `<br>`.
    init(lightHTML html: String) {
        // Comme en HTML, les espaces autour d'un retour à la ligne ne comptent pas.
        let text = html.replacing(#/\s*<br>\s*/#, with: "\n")
        self.init()
        for (index, part) in text.components(separatedBy: "<b>").enumerated() {
            let pieces = part.components(separatedBy: "</b>")
            var first = AttributedString(pieces[0])
            if index > 0 { first.inlinePresentationIntent = .stronglyEmphasized }
            self += first + AttributedString(pieces.dropFirst().joined())
        }
    }
}
