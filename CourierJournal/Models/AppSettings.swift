import Foundation

/// Настройки курьера. Хранятся в UserDefaults как JSON.
struct AppSettings: Codable, Equatable {
    /// Цена и себестоимость по умолчанию: из них создаётся первый товар,
    /// и по ним считаются старые записи, сделанные до появления списка товаров.
    var price: Int = 450
    var cost: Int = 280
    var subtractReplacement: Bool = true
    var faceIDEnabled: Bool = false

    private static let key = "app.settings"

    static func load(from defaults: UserDefaults = .standard) -> AppSettings {
        guard let data = defaults.data(forKey: key),
              let settings = try? JSONDecoder().decode(AppSettings.self, from: data) else {
            return AppSettings()
        }
        return settings
    }

    func save(to defaults: UserDefaults = .standard) {
        if let data = try? JSONEncoder().encode(self) {
            defaults.set(data, forKey: AppSettings.key)
        }
    }
}
