import Foundation

/// Товар, который развозит курьер: французский хот-дог, бургер и т. п.
/// У каждого товара своя цена продажи и себестоимость.
struct Product: Codable, Equatable {
    let id: String
    var name: String
    var price: Int
    var cost: Int

    var profitPerItem: Int { price - cost }

    /// «450 ₸ · себест. 280 ₸»
    var priceText: String { "\(price.tenge) · себест. \(cost.tenge)" }

    /// Первый товар по умолчанию. Цены берутся из старых настроек,
    /// чтобы у тех, кто уже вёл журнал, ничего не поменялось.
    static func standard(from settings: AppSettings) -> Product {
        Product(id: "default", name: "Французский хот-дог", price: settings.price, cost: settings.cost)
    }
}
