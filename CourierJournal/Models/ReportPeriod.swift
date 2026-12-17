import Foundation

/// Период отчёта: день, неделя, месяц или свой диапазон дат.
enum ReportPeriod: Int, CaseIterable {
    case day
    case week
    case month
    case custom

    /// Интервал дат, в который попадает `date`.
    /// Для `.custom` диапазон задаёт пользователь, поэтому он передаётся отдельно.
    func interval(containing date: Date, calendar: Calendar = .reportCalendar) -> DateInterval? {
        switch self {
        case .day: return calendar.dateInterval(of: .day, for: date)
        case .week: return calendar.dateInterval(of: .weekOfYear, for: date)
        case .month: return calendar.dateInterval(of: .month, for: date)
        case .custom: return nil
        }
    }

    /// Сдвигает дату на один период назад (-1) или вперёд (+1).
    func shift(_ date: Date, by value: Int, calendar: Calendar = .reportCalendar) -> Date {
        let component: Calendar.Component
        switch self {
        case .day: component = .day
        case .week: component = .weekOfYear
        case .month: component = .month
        case .custom: return date
        }
        return calendar.date(byAdding: component, value: value, to: date) ?? date
    }
}

extension Calendar {
    /// Календарь с понедельником как первым днём недели.
    static var reportCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "ru_RU")
        calendar.firstWeekday = 2
        return calendar
    }
}
