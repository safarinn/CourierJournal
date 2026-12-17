import UIKit

/// Поле ввода с внутренними отступами — как карточки-поля в дизайне.
/// Класс указан в Storyboard (Custom Class), размеры задаются там же.
final class PaddedTextField: UITextField {
    private let padding = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)

    override func textRect(forBounds bounds: CGRect) -> CGRect {
        bounds.inset(by: padding)
    }

    override func editingRect(forBounds bounds: CGRect) -> CGRect {
        bounds.inset(by: padding)
    }

    override func placeholderRect(forBounds bounds: CGRect) -> CGRect {
        bounds.inset(by: padding)
    }

    /// Красная рамка при ошибке.
    func setError(_ hasError: Bool) {
        layer.borderWidth = hasError ? 2 : 0
        layer.borderColor = hasError ? UIColor.systemRed.cgColor : UIColor.clear.cgColor
    }
}
