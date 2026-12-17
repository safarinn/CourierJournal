import Foundation

enum NetworkError: LocalizedError {
    case badURL
    case badStatus(Int)
    case decoding
    case noConnection

    var errorDescription: String? {
        switch self {
        case .badURL:
            return "Неверный адрес запроса."
        case .badStatus(let code):
            return "Сервер OpenStreetMap ответил ошибкой \(code). Возможно, он перегружен."
        case .decoding:
            return "Не удалось прочитать ответ сервера."
        case .noConnection:
            return "Нет подключения к интернету."
        }
    }
}

/// Загружает продуктовые магазины Талдыкоргана из Overpass API (OpenStreetMap).
/// Ключ API не нужен: сервис открытый.
protocol StoreService {
    func fetchStores() async throws -> [Store]
}

final class OverpassService: StoreService {
    private let session: URLSession
    /// Основной сервер и зеркало: если первый перегружен, пробуем второй.
    private let endpoints = [
        "https://overpass-api.de/api/interpreter",
        "https://lz4.overpass-api.de/api/interpreter"
    ]

    /// Центр Талдыкоргана и радиус поиска в метрах.
    private let latitude = 45.0156
    private let longitude = 78.3739
    private let radius = 7000

    /// Последний удачный ответ сервера. Overpass бесплатный и часто перегружен,
    /// поэтому если он не ответил, показываем магазины из этого файла.
    private let cacheURL = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?
        .appendingPathComponent("overpass_stores.json")

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchStores() async throws -> [Store] {
        let query = """
        [out:json][timeout:50];
        (nwr["shop"~"supermarket|convenience|grocery"](around:\(radius),\(latitude),\(longitude)););
        out tags center;
        """
        var lastError: Error = NetworkError.noConnection
        for endpoint in endpoints {
            do {
                let data = try await request(endpoint: endpoint, query: query)
                let result = try stores(from: data)
                if let cacheURL { try? data.write(to: cacheURL, options: .atomic) }
                return result
            } catch {
                lastError = error
            }
        }

        // Оба сервера не ответили — берём магазины из кэша, если он есть.
        if let cacheURL, let cached = try? Data(contentsOf: cacheURL), let result = try? stores(from: cached) {
            return result
        }
        throw lastError
    }

    private func stores(from data: Data) throws -> [Store] {
        guard let decoded = try? JSONDecoder().decode(OverpassResponse.self, from: data) else {
            throw NetworkError.decoding
        }
        return decoded.elements
            .compactMap { $0.toStore() }
            .sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
    }

    private func request(endpoint: String, query: String) async throws -> Data {
        var components = URLComponents(string: endpoint)
        components?.queryItems = [URLQueryItem(name: "data", value: query)]
        guard let url = components?.url else { throw NetworkError.badURL }

        var request = URLRequest(url: url)
        request.timeoutInterval = 60
        // Overpass блокирует запросы без понятного User-Agent, поэтому представляемся.
        request.setValue("CourierJournal/1.0 (iOS; student project)", forHTTPHeaderField: "User-Agent")

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw NetworkError.noConnection
        }

        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw NetworkError.badStatus(http.statusCode)
        }

        return data
    }
}
