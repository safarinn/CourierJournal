import Foundation

/// Тип магазина: из OpenStreetMap приходит тег `shop`.
enum StoreType: String, Codable {
    case supermarket
    case convenience

    var title: String {
        switch self {
        case .supermarket: return "Супермаркет"
        case .convenience: return "У дома"
        }
    }

    var iconName: String {
        switch self {
        case .supermarket: return "cart"
        case .convenience: return "bag"
        }
    }
}

/// Магазин в списке. Приходит из Overpass API или добавлен курьером вручную.
struct Store: Codable, Equatable {
    let id: String
    let name: String
    let type: StoreType
    let street: String?
    let openingHours: String?
    let phone: String?
    let latitude: Double?
    let longitude: Double?
    /// `true`, если магазина не было в API и курьер добавил его сам.
    let isCustom: Bool

    var subtitle: String {
        if isCustom {
            return "Добавлен вами · \(street ?? "адрес не указан")"
        }
        return "\(type.title) · \(street ?? "адрес не указан")"
    }
}
