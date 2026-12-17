import UIKit

/// Ячейка товара: название, цена / себестоимость и прибыль с одной штуки.
final class ProductCell: UITableViewCell {
    static let identifier = "ProductCell"

    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var priceLabel: UILabel!
    @IBOutlet private weak var profitLabel: UILabel!

    func configure(with product: Product) {
        nameLabel.text = product.name
        priceLabel.text = product.priceText
        let profit = product.profitPerItem
        profitLabel.text = (profit > 0 ? "+" : "") + profit.tenge
        profitLabel.textColor = profit >= 0 ? Theme.sold : Theme.repl
        profitLabel.backgroundColor = profit >= 0 ? Theme.soldBg : Theme.replBg
    }
}
