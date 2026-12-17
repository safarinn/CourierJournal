import UIKit

/// Цвета иконки магазина. Модель `StoreType` не знает про UIKit,
/// поэтому цвета вынесены в расширение рядом с темой. Используют ячейка списка и экран магазина.
extension StoreType {
    var tileColor: UIColor {
        switch self {
        case .supermarket: return Theme.accentSoft
        case .convenience: return Theme.blueBg
        }
    }

    var iconColor: UIColor {
        switch self {
        case .supermarket: return Theme.accentText
        case .convenience: return Theme.blue
        }
    }
}
