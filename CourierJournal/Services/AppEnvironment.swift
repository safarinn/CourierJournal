import Foundation

/// Одно место, где создаются сервисы. Контроллеры берут их отсюда,
/// поэтому замена локального хранилища на Firebase затронет только этот файл.
enum AppEnvironment {
    static let auth: AuthService = LocalAuthService.shared
    static let storeService: StoreService = makeStoreService()

    /// Хранилище текущего пользователя.
    static func storage() -> DeliveryStorage {
        LocalDeliveryStorage(userId: auth.currentUser?.email ?? "guest")
    }

    private static func makeStoreService() -> StoreService {
        #if DEBUG
        // Запуск с аргументом -simulateOffline показывает экран ошибки (для скриншотов и защиты).
        if ProcessInfo.processInfo.arguments.contains("-simulateOffline") {
            return OfflineStoreService()
        }
        #endif
        return OverpassService()
    }
}

#if DEBUG
/// Сервис-заглушка, который всегда возвращает ошибку сети.
struct OfflineStoreService: StoreService {
    func fetchStores() async throws -> [Store] {
        try await Task.sleep(nanoseconds: 1_000_000_000)
        throw NetworkError.noConnection
    }
}
#endif
