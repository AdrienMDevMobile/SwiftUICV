import SwiftUI
import UIKit

extension Color {
    static let screenBackground = Color(light: 0xFFFFFF, dark: 0x121212)
    static let surface = Color(light: 0xADE350, dark: 0x284E11)
    /// Bordures et éléments actifs posés sur le fond : onglet sélectionné, spinner, page courante.
    static let border = Color(light: 0x284E11, dark: 0xADE350)

    static let professionalHeader = Color(hex: 0xADE350)
    static let onProfessionalHeader = Color.black
    static let personalHeader = Color(hex: 0x3D5E05)
    static let onPersonalHeader = Color.white

    static let quoteBackground = Color(light: 0x000000, dark: 0x444444)
    static let onQuoteBackground = Color.white

    static let signature = Color(hex: 0x284E11)

    static let skillHigh = Color(hex: 0x49BF66)
    static let skillMedium = Color(hex: 0xF2D22E)
    static let skillLow = Color(hex: 0xF25749)

    private init(hex: UInt32) {
        self.init(uiColor: UIColor(hex: hex))
    }

    private init(light: UInt32, dark: UInt32) {
        // `@Sendable` : UIKit peut résoudre la couleur hors du main actor.
        self.init(uiColor: UIColor { @Sendable traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

private extension UIColor {
    nonisolated convenience init(hex: UInt32) {
        self.init(
            red: CGFloat(hex >> 16 & 0xFF) / 255,
            green: CGFloat(hex >> 8 & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
