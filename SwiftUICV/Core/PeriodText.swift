import Foundation

extension Period {
    /// « 14 juil. 2017 - 2 oct. 2019 » ou « 13 sept. 2020 - A ce jour ».
    var datesText: String {
        let style = Date.FormatStyle(
            date: .abbreviated, time: .omitted,
            locale: .french, calendar: .paris, timeZone: Calendar.paris.timeZone
        )
        return "\(begin.formatted(style)) - \(end?.formatted(style) ?? String(localized: .expUpToToday))"
    }

    /// Jusqu'à aujourd'hui si la période est en cours.
    var durationText: String {
        let (years, months) = Calendar.paris.yearsAndMonths(from: begin, to: end ?? .now)
        let yearsText = String(localized: .years(years))
        let monthsText = String(localized: .months(months))
        return if years > 0, months > 0 {
            String(localized: .yearsAndMonths(yearsText, monthsText))
        } else if years > 0 {
            yearsText
        } else if months > 0 {
            monthsText
        } else {
            String(localized: .expLessThanMonth)
        }
    }
}
