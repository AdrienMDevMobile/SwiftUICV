import SwiftUI

/// Dessin de `Signature.kt`, dont les cotes sont en pixels : à 2,75 px par point, il remplit son cadre.
struct Signature: View {
    var body: some View {
        Canvas { context, _ in
            context.scaleBy(x: 1 / 2.75, y: 1 / 2.75)
            context.fill(Path(ellipseIn: CGRect(x: 50, y: 5, width: 98, height: 49)), with: .color(.signature))
            context.clip(to: Path(ellipseIn: CGRect(x: 21, y: 14, width: 156, height: 165)), options: .inverse)
            context.fill(Path(ellipseIn: CGRect(x: 1, y: 0, width: 196, height: 245)), with: .color(.signature))
        }
        .frame(width: 72, height: 100)
        .accessibilityHidden(true)
    }
}

#Preview("Clair") {
    Signature()
}

#Preview("Sombre") {
    Signature().preferredColorScheme(.dark)
}

#Preview("AX3") {
    Signature().dynamicTypeSize(.accessibility3)
}
