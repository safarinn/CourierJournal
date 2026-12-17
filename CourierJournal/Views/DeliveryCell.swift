import UIKit

/// Ячейка истории записей на экране магазина.
final class DeliveryCell: UITableViewCell {
    static let identifier = "DeliveryCell"

    @IBOutlet private weak var dayLabel: UILabel!
    @IBOutlet private weak var monthLabel: UILabel!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var timeLabel: UILabel!
    @IBOutlet private weak var soldLabel: UILabel!
    @IBOutlet private weak var replacedLabel: UILabel!

    func configure(with delivery: Delivery) {
        dayLabel.text = DateText.day(delivery.date)
        monthLabel.text = DateText.month(delivery.date)
        titleLabel.text = Calendar.current.isDateInToday(delivery.date)
            ? "Сегодня"
            : DateText.header(delivery.date)
        timeLabel.text = [DateText.time(delivery.date), delivery.productName]
            .compactMap { $0 }
            .joined(separator: " · ")
        soldLabel.text = "+\(delivery.sold)"
        replacedLabel.text = "↺ \(delivery.replaced)"
    }
}
