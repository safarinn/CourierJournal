import Foundation

/// Одна запись курьера: в такой-то день в магазине продано N штук и заменено M штук.
struct Delivery: Codable, Equatable {
    let id: UUID
    let storeId: String
    let storeName: String
    let date: Date
    let sold: Int
    /// Замена: старые штуки забрали и отдали свежие бесплатно.
    let replaced: Int

    /// Какой товар и по какой цене. Цена запоминается в момент записи,
    /// поэтому если потом поменять цену товара, старые отчёты не изменятся.
    /// Поля optional: у записей, сделанных до появления товаров, их нет.
    var productId: String?
    var productName: String?
    var price: Int?
    var cost: Int?

    init(id: UUID = UUID(), storeId: String, storeName: String, date: Date, sold: Int, replaced: Int, product: Product?) {
        self.id = id
        self.storeId = storeId
        self.storeName = storeName
        self.date = date
        self.sold = sold
        self.replaced = replaced
        self.productId = product?.id
        self.productName = product?.name
        self.price = product?.price
        self.cost = product?.cost
    }

    func revenue(using settings: AppSettings) -> Int {
        sold * (price ?? settings.price)
    }

    /// Прибыль = продано × (цена − себестоимость) − замена × себестоимость.
    func profit(using settings: AppSettings) -> Int {
        let itemPrice = price ?? settings.price
        let itemCost = cost ?? settings.cost
        let fromSales = sold * (itemPrice - itemCost)
        let replacementCost = settings.subtractReplacement ? replaced * itemCost : 0
        return fromSales - replacementCost
    }
}

// MARK: - Итоги по списку записей

/// Одно место, где считаются суммы. Ими пользуются список магазинов, экран магазина и отчёт.
extension Array where Element == Delivery {
    var totalSold: Int { reduce(0) { $0 + $1.sold } }
    var totalReplaced: Int { reduce(0) { $0 + $1.replaced } }

    func totalRevenue(using settings: AppSettings) -> Int {
        reduce(0) { $0 + $1.revenue(using: settings) }
    }

    func totalProfit(using settings: AppSettings) -> Int {
        reduce(0) { $0 + $1.profit(using: settings) }
    }
}
