import Foundation

/// Готовые цифры для экрана «Отчёт».
struct Report {
    struct Bar {
        let label: String
        let value: Int
    }

    struct TopStore {
        let name: String
        let sold: Int
    }

    let sold: Int
    let replaced: Int
    let revenue: Int
    let profit: Int
    let bars: [Bar]
    let chartTitle: String
    let topStores: [TopStore]

    var isEmpty: Bool { sold == 0 && replaced == 0 }
}

/// Считает отчёт за период. Чистая логика без UIKit — её легко объяснить и проверить.
struct ReportBuilder {
    let settings: AppSettings
    var calendar: Calendar = .reportCalendar

    func build(from deliveries: [Delivery], in interval: DateInterval, period: ReportPeriod) -> Report {
        let items = deliveries.filter { interval.contains($0.date) && $0.date < interval.end }

        let sold = items.totalSold
        let replaced = items.totalReplaced
        let revenue = items.totalRevenue(using: settings)
        let profit = items.totalProfit(using: settings)

        let (title, bars) = makeBars(items, interval: interval, period: period)

        return Report(
            sold: sold,
            replaced: replaced,
            revenue: revenue,
            profit: profit,
            bars: bars,
            chartTitle: title,
            topStores: topStores(items)
        )
    }

    // MARK: - Chart

    private func makeBars(_ items: [Delivery], interval: DateInterval, period: ReportPeriod) -> (String, [Report.Bar]) {
        switch period {
        case .day:
            let stores = topStores(items).prefix(6)
            return ("По магазинам", stores.map { Report.Bar(label: $0.name, value: $0.sold) })
        case .week:
            return ("По дням", dailyBars(items, interval: interval, format: "EE"))
        case .month:
            return ("По неделям", weeklyBars(items, interval: interval))
        case .custom:
            let days = calendar.dateComponents([.day], from: interval.start, to: interval.end).day ?? 0
            if days <= 14 {
                return ("По дням", dailyBars(items, interval: interval, format: "d"))
            }
            return ("По неделям", weeklyBars(items, interval: interval))
        }
    }

    private func dailyBars(_ items: [Delivery], interval: DateInterval, format: String) -> [Report.Bar] {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = format

        var bars: [Report.Bar] = []
        var day = calendar.startOfDay(for: interval.start)
        while day < interval.end {
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            let value = items.filter { $0.date >= day && $0.date < next }.totalSold
            bars.append(Report.Bar(label: formatter.string(from: day).capitalized, value: value))
            day = next
        }
        return bars
    }

    private func weeklyBars(_ items: [Delivery], interval: DateInterval) -> [Report.Bar] {
        var bars: [Report.Bar] = []
        var start = interval.start
        while start < interval.end {
            let weekEnd = calendar.date(byAdding: .day, value: 7, to: start) ?? interval.end
            let end = min(weekEnd, interval.end)
            let value = items.filter { $0.date >= start && $0.date < end }.totalSold
            let lastDay = calendar.date(byAdding: .day, value: -1, to: end) ?? end
            let first = calendar.component(.day, from: start)
            let last = calendar.component(.day, from: lastDay)
            let label = first == last ? "\(first)" : "\(first)–\(last)"
            bars.append(Report.Bar(label: label, value: value))
            start = end
        }
        return bars
    }

    private func topStores(_ items: [Delivery]) -> [Report.TopStore] {
        let grouped = Dictionary(grouping: items, by: { $0.storeName })
        return grouped
            .map { Report.TopStore(name: $0.key, sold: $0.value.totalSold) }
            .filter { $0.sold > 0 }
            .sorted { $0.sold > $1.sold }
    }
}
