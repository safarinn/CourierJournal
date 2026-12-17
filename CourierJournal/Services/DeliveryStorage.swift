import Foundation

/// Где хранятся записи курьера и его собственные магазины.
/// Сейчас это JSON-файлы на телефоне; позже можно добавить реализацию с Firebase,
/// не меняя контроллеры: они знают только про этот протокол.
protocol DeliveryStorage {
    func deliveries() -> [Delivery]
    func add(_ delivery: Delivery)
    func customStores() -> [Store]
    func add(_ store: Store)
    func products() -> [Product]
    func save(_ product: Product)
    func deleteProduct(id: String)
}

final class LocalDeliveryStorage: DeliveryStorage {
    private let deliveriesFile: URL
    private let storesFile: URL
    private let productsFile: URL
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    /// У каждого пользователя свои файлы, чтобы записи не смешивались.
    init(userId: String) {
        let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        let safeId = userId.replacingOccurrences(of: "[^a-zA-Z0-9]", with: "_", options: .regularExpression)
        deliveriesFile = folder.appendingPathComponent("deliveries_\(safeId).json")
        storesFile = folder.appendingPathComponent("stores_\(safeId).json")
        productsFile = folder.appendingPathComponent("products_\(safeId).json")
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }

    func deliveries() -> [Delivery] {
        read([Delivery].self, from: deliveriesFile) ?? []
    }

    func add(_ delivery: Delivery) {
        var all = deliveries()
        all.append(delivery)
        write(all, to: deliveriesFile)
    }

    func customStores() -> [Store] {
        read([Store].self, from: storesFile) ?? []
    }

    func add(_ store: Store) {
        var all = customStores()
        all.append(store)
        write(all, to: storesFile)
    }

    /// Список никогда не пустой: если товаров ещё нет, возвращаем хот-дог по умолчанию.
    func products() -> [Product] {
        let saved = read([Product].self, from: productsFile) ?? []
        return saved.isEmpty ? [Product.standard(from: AppSettings.load())] : saved
    }

    /// Добавляет новый товар или обновляет существующий с тем же id.
    func save(_ product: Product) {
        var all = products()
        if let index = all.firstIndex(where: { $0.id == product.id }) {
            all[index] = product
        } else {
            all.append(product)
        }
        write(all, to: productsFile)
    }

    func deleteProduct(id: String) {
        let rest = products().filter { $0.id != id }
        write(rest, to: productsFile)
    }

    // MARK: - Files

    private func read<T: Decodable>(_ type: T.Type, from url: URL) -> T? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? decoder.decode(type, from: data)
    }

    private func write<T: Encodable>(_ value: T, to url: URL) {
        guard let data = try? encoder.encode(value) else { return }
        try? data.write(to: url, options: .atomic)
    }
}
