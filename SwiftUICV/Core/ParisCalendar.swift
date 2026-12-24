import Foundation

extension Locale {
    static let french = Locale(identifier: "fr_FR")
}

extension Calendar {
    static let paris: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = .french
        calendar.timeZone = TimeZone(identifier: "Europe/Paris")!
        return calendar
    }()

    /// Années et mois révolus, comptés de jour à jour : l'heure ne compte pas.
    func yearsAndMonths(from begin: Date, to end: Date) -> (years: Int, months: Int) {
        let elapsed = dateComponents([.year, .month], from: startOfDay(for: begin), to: startOfDay(for: end))
        return (elapsed.year ?? 0, elapsed.month ?? 0)
    }
}
