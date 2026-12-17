import UIKit

/// Модальный экран «Новый товар» / «Изменить товар».
/// Результат возвращается через замыкание `onSave`.
final class ProductFormViewController: UIViewController {
    /// Если задан — редактируем существующий товар, иначе создаём новый.
    var product: Product?
    var onSave: ((Product) -> Void)?

    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var nameField: PaddedTextField!
    @IBOutlet private weak var priceField: PaddedTextField!
    @IBOutlet private weak var costField: PaddedTextField!
    @IBOutlet private weak var profitLabel: UILabel!
    @IBOutlet private weak var errorLabel: UILabel!
    @IBOutlet private weak var saveButton: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()
        hideKeyboardOnTap()
        errorLabel.isHidden = true

        if let product {
            titleLabel.text = "Изменить товар"
            nameField.text = product.name
            priceField.text = "\(product.price)"
            costField.text = "\(product.cost)"
            saveButton.setTitle("Сохранить", for: .normal)
        }
        updateProfit()
    }

    private var price: Int { Int(priceField.text ?? "") ?? 0 }
    private var cost: Int { Int(costField.text ?? "") ?? 0 }

    private func updateProfit() {
        let profit = price - cost
        profitLabel.text = "Прибыль с 1 шт: \(profit.tenge)"
        profitLabel.textColor = profit >= 0 ? Theme.sold : Theme.repl
    }

    private func showError(_ text: String, field: PaddedTextField) {
        errorLabel.text = text
        errorLabel.isHidden = false
        field.setError(true)
    }

    // MARK: - Actions

    @IBAction private func valueChanged(_ sender: UITextField) {
        (sender as? PaddedTextField)?.setError(false)
        errorLabel.isHidden = true
        updateProfit()
    }

    @IBAction private func closeTapped(_ sender: UIButton) {
        dismiss(animated: true)
    }

    @IBAction private func saveTapped(_ sender: UIButton) {
        let name = (nameField.text ?? "").trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else {
            showError("Введите название товара.", field: nameField)
            return
        }
        guard price > 0 else {
            showError("Укажите цену продажи.", field: priceField)
            return
        }

        let saved = Product(
            id: product?.id ?? "product-\(UUID().uuidString)",
            name: name,
            price: price,
            cost: cost
        )
        onSave?(saved)
        dismiss(animated: true)
    }
}
