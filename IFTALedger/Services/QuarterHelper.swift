import Foundation

struct QuarterSelection: Hashable, Codable {
    var year: Int
    var quarter: Int // 1...4

    var label: String { "Q\(quarter) \(year)" }

    var dateInterval: DateInterval {
        let calendar = Calendar.current
        let startMonth = (quarter - 1) * 3 + 1
        let startComponents = DateComponents(year: year, month: startMonth, day: 1)
        guard let start = calendar.date(from: startComponents) else {
            return DateInterval(start: .now, duration: 0)
        }
        let endMonth = startMonth + 2
        let endComponents = DateComponents(year: year, month: endMonth + 1, day: 1)
        let endExclusive = calendar.date(from: endComponents) ?? start
        let end = calendar.date(byAdding: .second, value: -1, to: endExclusive) ?? endExclusive
        return DateInterval(start: start, end: end)
    }

    /// IFTA filing due dates (calendar days commonly used by jurisdictions).
    var filingDeadline: Date {
        let calendar = Calendar.current
        switch quarter {
        case 1: return calendar.date(from: DateComponents(year: year, month: 4, day: 30)) ?? .now
        case 2: return calendar.date(from: DateComponents(year: year, month: 7, day: 31)) ?? .now
        case 3: return calendar.date(from: DateComponents(year: year, month: 10, day: 31)) ?? .now
        default: return calendar.date(from: DateComponents(year: year + 1, month: 1, day: 31)) ?? .now
        }
    }

    static func current(reference: Date = .now) -> QuarterSelection {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: reference)
        let month = calendar.component(.month, from: reference)
        let quarter = ((month - 1) / 3) + 1
        return QuarterSelection(year: year, quarter: quarter)
    }

    func contains(_ date: Date) -> Bool {
        dateInterval.contains(date)
    }
}

enum QuarterHelper {
    static func years(around year: Int = Calendar.current.component(.year, from: .now)) -> [Int] {
        Array((year - 4)...(year + 1))
    }
}
