import Foundation

extension Int {
    /// 7520 → «7 520 ₸»
    var tenge: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        formatter.groupingSize = 3
        let number = formatter.string(from: NSNumber(value: abs(self))) ?? "\(abs(self))"
        return (self < 0 ? "−" : "") + number + " ₸"
    }

    /// 64 → «64 шт»
    var pieces: String { "\(self) шт" }
}

enum DateText {
    private static func formatter(_ format: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = format
        return formatter
    }

    private static let dayMonth = formatter("d MMMM")
    private static let weekdayDayMonth = formatter("EE, d MMMM")
    private static let monthYear = formatter("LLLL yyyy")
    private static let time = formatter("HH:mm")
    private static let shortMonth = formatter("MMM")

    /// «Пн, 15 декабря»
    static func header(_ date: Date) -> String {
        weekdayDayMonth.string(from: date).capitalizedFirst
    }

    static func time(_ date: Date) -> String { time.string(from: date) }

    static func day(_ date: Date) -> String { "\(Calendar.current.component(.day, from: date))" }

    static func month(_ date: Date) -> String { shortMonth.string(from: date).replacingOccurrences(of: ".", with: "") }

    /// Подпись периода отчёта: «Сегодня, 15 декабря», «8 – 14 декабря», «Декабрь 2026».
    static func range(_ interval: DateInterval, period: ReportPeriod) -> String {
        let calendar = Calendar.reportCalendar
        let lastDay = calendar.date(byAdding: .second, value: -1, to: interval.end) ?? interval.end
        switch period {
        case .day:
            let prefix = calendar.isDateInToday(interval.start) ? "Сегодня, " : ""
            return prefix + dayMonth.string(from: interval.start)
        case .month:
            return monthYear.string(from: interval.start).capitalizedFirst
        case .week, .custom:
            return "\(dayMonth.string(from: interval.start)) – \(dayMonth.string(from: lastDay))"
        }
    }
}

extension String {
    var capitalizedFirst: String {
        prefix(1).uppercased() + dropFirst()
    }
}
