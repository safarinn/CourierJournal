import Foundation

/// Ответ Overpass API (OpenStreetMap). Пример:
/// { "elements": [ { "type": "node", "id": 1, "lat": 45.0, "lon": 78.3,
///                   "tags": { "name": "Молдир", "shop": "convenience", "addr:street": "..." } } ] }
struct OverpassResponse: Codable {
    let elements: [OverpassElement]
}

struct OverpassElement: Codable {
    let type: String
    let id: Int
    let lat: Double?
    let lon: Double?
    /// У зданий (way) координат нет, Overpass присылает центр.
    let center: Center?
    let tags: Tags?

    struct Center: Codable {
        let lat: Double
        let lon: Double
    }

    struct Tags: Codable {
        let name: String?
        let shop: String?
        let street: String?
        let houseNumber: String?
        let openingHours: String?
        let phone: String?

        // Ключи в JSON содержат двоеточия, поэтому переименовываем их.
        enum CodingKeys: String, CodingKey {
            case name
            case shop
            case phone
            case street = "addr:street"
            case houseNumber = "addr:housenumber"
            case openingHours = "opening_hours"
        }
    }

    /// Превращает элемент OSM в модель приложения.
    func toStore() -> Store? {
        guard let tags else { return nil }
        let address: String?
        if let street = tags.street {
            address = [street, tags.houseNumber].compactMap { $0 }.joined(separator: ", ")
        } else {
            address = nil
        }
        return Store(
            id: "osm-\(type)-\(id)",
            name: tags.name ?? "Продукты",
            type: tags.shop == "supermarket" ? .supermarket : .convenience,
            street: address,
            openingHours: tags.openingHours,
            phone: tags.phone,
            latitude: lat ?? center?.lat,
            longitude: lon ?? center?.lon,
            isCustom: false
        )
    }
}
