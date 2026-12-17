import Foundation

/// Состояние загрузки данных из сети. По нему экран решает, что показать.
enum LoadState: Equatable {
    case loading
    case loaded
    /// Сеть не ответила, но у курьера есть свои магазины — показываем их и плашку сверху.
    case offline(message: String)
    /// Сеть не ответила и показать нечего — экран ошибки.
    case failed(message: String)
}
