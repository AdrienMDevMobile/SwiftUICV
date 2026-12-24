import Foundation

struct PeriodDTO: Decodable {
    let begin: Int
    let end: Int?

    var domain: Period {
        Period(begin: Date(epochMilliseconds: begin), end: end.map(Date.init(epochMilliseconds:)))
    }
}

extension Date {
    init(epochMilliseconds: Int) {
        self.init(timeIntervalSince1970: Double(epochMilliseconds) / 1000)
    }
}
