import UIKit

/// Своя ячейка списка магазинов. Разметка — в Main.storyboard (прототип «StoreCell»).
final class StoreCell: UITableViewCell {
    static let identifier = "StoreCell"

    @IBOutlet private weak var iconTile: UIView!
    @IBOutlet private weak var iconView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var todayLabel: UILabel!
    @IBOutlet private weak var captionLabel: UILabel!

    func configure(with store: Store, soldToday: Int) {
        nameLabel.text = store.name
        subtitleLabel.text = store.subtitle
        iconView.image = UIImage(systemName: store.type.iconName)
        iconTile.backgroundColor = store.type.tileColor
        iconView.tintColor = store.type.iconColor

        if soldToday > 0 {
            todayLabel.text = "\(soldToday)"
            todayLabel.textColor = Theme.sold
            captionLabel.text = "шт сегодня"
        } else {
            todayLabel.text = "—"
            todayLabel.textColor = Theme.subText
            captionLabel.text = "не был"
        }
    }
}
